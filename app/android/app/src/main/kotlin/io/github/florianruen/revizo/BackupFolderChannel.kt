package io.github.florianruen.revizo

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.provider.DocumentsContract
import android.provider.DocumentsContract.Document
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileNotFoundException
import java.util.concurrent.Executors

/**
 * The folder of the automatic backups, chosen with Android's folder picker
 * (docs/adr/0012-folder-chosen-by-the-person.md, spec 0030).
 *
 * Revizo reads and writes in that folder only. It makes no network call: the
 * app the folder belongs to may send the files online. Files and folders are
 * named by their address (a `content://` URI), given back to Dart as text.
 */
class BackupFolderChannel(
    private val activity: Activity,
) : MethodChannel.MethodCallHandler {
    private val resolver get() = activity.contentResolver
    private val main = Handler(Looper.getMainLooper())

    // Another app answers these calls, sometimes slowly or never: one that
    // hangs must not hold the next ones. Dart makes them one after another.
    private val background = Executors.newCachedThreadPool()

    /** The answer to [choose], once the person is back from the picker. */
    private var choosing: MethodChannel.Result? = null

    /**
     * This phone's code, in the files Android never copies to another phone:
     * two phones with the same code would delete each other's backups (R10).
     */
    private val codeFile get() = File(activity.noBackupFilesDir, "automatic_backup_code")

    override fun onMethodCall(
        call: MethodCall,
        result: MethodChannel.Result,
    ) {
        fun uri(name: String): Uri = Uri.parse(call.argument<String>(name)!!)
        when (call.method) {
            "choose" -> choose(result)
            "create" ->
                answer(result) { create(uri("folder"), call.argument<String>("name")!!) }
            "write" -> answer(result) { write(uri("file"), call.argument<ByteArray>("bytes")!!) }
            "read" -> answer(result) { read(uri("file")) }
            "list" -> answer(result) { list(uri("folder")) }
            "delete" -> answer(result) { delete(uri("file")) }
            "release" -> answer(result) { release(uri("folder")) }
            "keepOnly" -> answer(result) { keepOnly(call.argument<String>("folder")) }
            "phoneCode" ->
                answer(result) { codeFile.takeIf { it.isFile }?.readText() }
            "setPhoneCode" -> answer(result) { setPhoneCode(call.argument<String>("code")) }
            else -> result.notImplemented()
        }
    }

    /** Runs [work] away from the main thread, then answers on it. */
    private fun answer(
        result: MethodChannel.Result,
        work: () -> Any?,
    ) {
        background.execute {
            // Any failure of the other app, whatever it throws, is an answer.
            val outcome = runCatching(work)
            main.post {
                outcome.fold(
                    { result.success(if (it is Unit) null else it) },
                    { result.error("folder", "${it.javaClass.simpleName}: ${it.message}", null) },
                )
            }
        }
    }

    private fun choose(result: MethodChannel.Result) {
        choosing?.success(null)
        choosing = result
        val intent =
            Intent(Intent.ACTION_OPEN_DOCUMENT_TREE).addFlags(
                ACCESS or
                    Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION or
                    Intent.FLAG_GRANT_PREFIX_URI_PERMISSION,
            )
        try {
            @Suppress("DEPRECATION") // FlutterActivity has no newer way.
            activity.startActivityForResult(intent, CHOOSE_REQUEST)
        } catch (e: ActivityNotFoundException) {
            choosing = null
            result.error("no_picker", e.message, null)
        }
    }

    /** True when the answer was for this channel. */
    fun onActivityResult(
        requestCode: Int,
        resultCode: Int,
        data: Intent?,
    ): Boolean {
        if (requestCode != CHOOSE_REQUEST) return false
        val result = choosing ?: return true
        choosing = null
        val folder = data?.data
        if (resultCode != Activity.RESULT_OK || folder == null) {
            result.success(null)
            return true
        }
        answer(result) {
            // Kept after a restart, until Revizo gives it back.
            resolver.takePersistableUriPermission(folder, ACCESS)
            describe(folder)
        }
        return true
    }

    private fun describe(folder: Uri): Map<String, Any?> {
        val authority = folder.authority
        val app =
            authority
                ?.let { activity.packageManager.resolveContentProvider(it, 0) }
                ?.applicationInfo
                ?.loadLabel(activity.packageManager)
                ?.toString()
        return mapOf(
            "uri" to folder.toString(),
            // Without a name, the folder still works.
            "name" to runCatching { nameOf(folder) }.getOrNull(),
            "app" to app,
            "onPhone" to (authority in PHONE_AUTHORITIES),
        )
    }

    private fun nameOf(folder: Uri): String? =
        resolver
            .query(documentOf(folder), arrayOf(Document.COLUMN_DISPLAY_NAME), null, null, null)
            ?.use { if (it.moveToFirst()) it.getString(0) else null }

    /** The chosen folder itself, as a document. */
    private fun documentOf(folder: Uri): Uri =
        DocumentsContract.buildDocumentUriUsingTree(
            folder,
            DocumentsContract.getTreeDocumentId(folder),
        )

    /** Creates an empty file, always a new one, and returns its address. */
    private fun create(
        folder: Uri,
        name: String,
    ): String =
        DocumentsContract
            .createDocument(resolver, documentOf(folder), "application/json", name)
            ?.toString()
            ?: throw FileNotFoundException("No file created")

    private fun write(
        file: Uri,
        bytes: ByteArray,
    ) {
        val stream = resolver.openOutputStream(file, "w") ?: throw FileNotFoundException("No stream")
        stream.use { it.write(bytes) }
    }

    private fun read(file: Uri): ByteArray {
        val stream = resolver.openInputStream(file) ?: throw FileNotFoundException("No stream")
        return stream.use { it.readBytes() }
    }

    /** The files of the folder: their address and name. */
    private fun list(folder: Uri): List<Map<String, String>> {
        val children =
            DocumentsContract.buildChildDocumentsUriUsingTree(
                folder,
                DocumentsContract.getTreeDocumentId(folder),
            )
        val columns = arrayOf(Document.COLUMN_DOCUMENT_ID, Document.COLUMN_DISPLAY_NAME)
        val cursor =
            resolver.query(children, columns, null, null, null)
                ?: throw FileNotFoundException("No list")
        return cursor.use {
            buildList {
                while (it.moveToNext()) {
                    val id = it.getString(0) ?: continue
                    val name = it.getString(1) ?: continue
                    val uri = DocumentsContract.buildDocumentUriUsingTree(folder, id)
                    add(mapOf("uri" to uri.toString(), "name" to name))
                }
            }
        }
    }

    private fun delete(file: Uri) {
        if (!DocumentsContract.deleteDocument(resolver, file)) {
            throw FileNotFoundException("Not deleted")
        }
    }

    private fun release(folder: Uri) {
        try {
            resolver.releasePersistableUriPermission(folder, ACCESS)
        } catch (_: SecurityException) {
            // Already lost: the folder was moved or deleted, or its app
            // uninstalled.
        }
    }

    /**
     * Gives back every access but the one to [folder]: Revizo may have been
     * stopped between choosing a folder and using it.
     */
    private fun keepOnly(folder: String?) {
        val kept = folder?.let(Uri::parse)
        val folders = resolver.persistedUriPermissions.map { it.uri }
        // Not found: better one access too many than the wrong one given back.
        if (kept != null && kept !in folders) return
        folders.filter { it != kept }.forEach(::release)
    }

    private fun setPhoneCode(code: String?) {
        if (code == null) {
            codeFile.delete()
            return
        }
        // Whole or not at all: Android may stop Revizo while it writes.
        val whole = File(codeFile.path + ".new")
        whole.writeText(code)
        if (!whole.renameTo(codeFile)) throw FileNotFoundException("No code kept")
    }

    companion object {
        const val NAME = "io.github.florianruen.revizo/backup_folder"

        // Any number no plugin uses.
        private const val CHOOSE_REQUEST = 0x5250

        private const val ACCESS =
            Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION

        /** The folders of the phone and of its SD card, not of another app. */
        private val PHONE_AUTHORITIES =
            setOf(
                "com.android.externalstorage.documents",
                "com.android.providers.downloads.documents",
                "com.android.providers.media.documents",
            )
    }
}
