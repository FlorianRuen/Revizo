import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:revizo_core/revizo_core.dart';

import '../../../l10n/app_localizations.dart';
import '../../catalogue/catalogue_visuals.dart';
import '../../formatting/formats.dart';

/// The app's typeface, Archivo (spec 0003), embedded in the PDF so that
/// every letter prints as in the app (spec 0022, R6). The `pdf` package
/// reads the default instance of the variable font only, one weight.
Future<pw.Font> loadHistoryPdfFont() async => pw.Font.ttf(
  await rootBundle.load('assets/fonts/archivo/Archivo-Variable.ttf'),
);

/// A description longer than this may not fit on one page: its entry may
/// then be split across pages (spec 0022, edge cases).
const _longText = 1500;

const _text = PdfColor.fromInt(0xFF1C1B1F);
const _muted = PdfColor.fromInt(0xFF5F5E66);
const _rule = PdfColor.fromInt(0xFFD0CFD6);
const _failed = PdfColor.fromInt(0xFFB3261E);

/// Lays [report] out as an A4 PDF in the app's language (spec 0022, R3):
/// the car, its maintenance, its tests, its other part references, and a
/// footer on each page.
Future<Uint8List> buildHistoryPdf({
  required HistoryReport report,
  required AppLocalizations l10n,
  required String locale,
  required CalendarDate today,
  required pw.Font font,
}) {
  final vehicle = report.vehicle;
  String date(CalendarDate value) => formatDateIn(locale, value);
  String mileage(int value) => formatMileageIn(locale, value);
  String money(Money value) => formatMoneyIn(locale, value);

  const body = pw.TextStyle(fontSize: 10, color: _text, lineSpacing: 1.5);
  final muted = body.copyWith(color: _muted, fontSize: 9);
  final strong = body.copyWith(fontSize: 11);

  pw.Widget sectionTitle(String title) => pw.Container(
    width: double.infinity,
    margin: const pw.EdgeInsets.only(top: 18, bottom: 6),
    padding: const pw.EdgeInsets.only(bottom: 4),
    decoration: const pw.BoxDecoration(
      border: pw.Border(bottom: pw.BorderSide(color: _text, width: 0.8)),
    ),
    child: pw.Text(title, style: body.copyWith(fontSize: 14)),
  );

  /// "12 Mar 2026 · 84,200 km", and the cost on the right (R4).
  pw.Widget headline(CalendarDate on, int km, Money? cost) => pw.Row(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Expanded(
        child: pw.Text('${date(on)} · ${mileage(km)}', style: strong),
      ),
      if (cost != null) pw.Text(money(cost), style: strong),
    ],
  );

  pw.Widget item(List<pw.Widget> children) => pw.Inseparable(
    child: pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.symmetric(vertical: 6),
      decoration: const pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(color: _rule, width: 0.5)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: children,
      ),
    ),
  );

  /// The type, then how the part reads (spec 0025, R4): "Oil filter
  /// Purflux L358A", "Front tyres   Michelin CrossClimate 2 · 205/55 R16".
  pw.Widget partLine(ReportPart part) => pw.Row(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.SizedBox(
        width: 120,
        child: pw.Text(part.type.label(l10n), style: muted),
      ),
      pw.Expanded(
        child: pw.Text(switch (part.part) {
          final whole? when PartText.hasDetails(whole) => whole.reads(l10n),
          _ => [
            part.brand,
            part.reference,
          ].where((t) => t.isNotEmpty).join(' '),
        }, style: body),
      ),
    ],
  );

  /// A maintenance kept on one page; one with a description too long for
  /// a page is split around its description, which then spans pages.
  List<pw.Widget> maintenance(ReportMaintenance entry) {
    final head = [
      headline(entry.date, entry.mileage, entry.cost),
      // Spec 0023, R11: one line per operation, with its jobs.
      for (final done in entry.operations)
        pw.Text(operationDoneText(done, l10n), style: body),
    ];
    final tail = [
      pw.Text(switch (entry.performer) {
        Performer.myself => l10n.doneMyself,
        Performer.garage when entry.garageName.isNotEmpty => entry.garageName,
        Performer.garage => l10n.atAGarage,
      }, style: muted),
      if (entry.partsFitted.isNotEmpty) ...[
        pw.SizedBox(height: 3),
        pw.Text(l10n.pdfPartsFitted, style: muted),
        for (final part in entry.partsFitted) partLine(part),
      ],
    ];
    if (entry.description.length <= _longText) {
      return [
        item([
          ...head,
          if (entry.description.isNotEmpty)
            pw.Text(entry.description, style: body),
          ...tail,
        ]),
      ];
    }
    return [
      pw.Inseparable(
        child: pw.Padding(
          padding: const pw.EdgeInsets.only(top: 6),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: head,
          ),
        ),
      ),
      pw.Text(entry.description, style: body, overflow: pw.TextOverflow.span),
      item(tail),
    ];
  }

  List<pw.Widget> test(ReportTest test, {bool reinspection = false}) => [
    if (reinspection)
      pw.Padding(
        padding: const pw.EdgeInsets.only(top: 4),
        child: pw.Text(l10n.reinspectionNew, style: muted),
      ),
    headline(test.date, test.mileage, test.cost),
    pw.Text(
      test.result.label(l10n),
      style: body.copyWith(color: test.result.failed ? _failed : _text),
    ),
    if (test.centre.isNotEmpty || test.location.isNotEmpty)
      pw.Text(
        [test.centre, test.location].where((t) => t.isNotEmpty).join(', '),
        style: muted,
      ),
  ];

  final details = <(String, String)>[
    if (vehicle.make.trim().isNotEmpty) (l10n.fieldMake, vehicle.make.trim()),
    if (vehicle.model.trim().isNotEmpty)
      (l10n.fieldModel, vehicle.model.trim()),
    if (vehicle.version.trim().isNotEmpty)
      (l10n.fieldVersion, vehicle.version.trim()),
    if (vehicle.plate.value.isNotEmpty) (l10n.fieldPlate, vehicle.plate.value),
    if (vehicle.vin.isNotEmpty) (l10n.fieldVin, vehicle.vin),
    if (vehicle.firstRegistration != null)
      (l10n.fieldFirstRegistration, date(vehicle.firstRegistration!)),
    if (vehicle.fuel != null) (l10n.fieldFuel, vehicle.fuel!.label(l10n)),
    (l10n.fieldMileage, mileage(vehicle.mileage)),
  ];

  final document = pw.Document(
    title: '${l10n.pdfTitle} — ${vehicle.displayName}',
    creator: 'Revizo',
    producer: 'Revizo',
    theme: pw.ThemeData.withFont(
      base: font,
      bold: font,
      italic: font,
      boldItalic: font,
    ),
  );
  document.addPage(
    pw.MultiPage(
      // A long history: 60 maintenances take about 5 pages.
      maxPages: 1000,
      pageFormat: PdfPageFormat.a4.copyWith(
        marginLeft: 18 * PdfPageFormat.mm,
        marginRight: 18 * PdfPageFormat.mm,
        marginTop: 16 * PdfPageFormat.mm,
        marginBottom: 14 * PdfPageFormat.mm,
      ),
      footer: (context) => pw.Container(
        margin: const pw.EdgeInsets.only(top: 10),
        padding: const pw.EdgeInsets.only(top: 4),
        decoration: const pw.BoxDecoration(
          border: pw.Border(top: pw.BorderSide(color: _rule, width: 0.5)),
        ),
        child: pw.Row(
          children: [
            pw.Expanded(
              child: pw.Text(l10n.pdfFooter(date(today)), style: muted),
            ),
            pw.Text(
              l10n.pdfPage(context.pageNumber, context.pagesCount),
              style: muted,
            ),
          ],
        ),
      ),
      build: (context) => [
        // 1. The title and the car.
        pw.Text(l10n.pdfTitle, style: body.copyWith(fontSize: 20)),
        pw.SizedBox(height: 4),
        pw.Text(vehicle.displayName, style: body.copyWith(fontSize: 15)),
        pw.SizedBox(height: 8),
        pw.Table(
          columnWidths: const {
            0: pw.IntrinsicColumnWidth(),
            1: pw.FlexColumnWidth(),
          },
          children: [
            for (final (label, value) in details)
              pw.TableRow(
                children: [
                  pw.Padding(
                    padding: const pw.EdgeInsets.only(right: 12, bottom: 2),
                    child: pw.Text(label, style: muted),
                  ),
                  pw.Text(value, style: body),
                ],
              ),
          ],
        ),
        // 2. Maintenance, newest first.
        sectionTitle(l10n.pdfMaintenance),
        if (report.maintenance.isEmpty)
          pw.Text(l10n.noMaintenanceYet, style: muted)
        else
          for (final entry in report.maintenance) ...maintenance(entry),
        // 3. Roadworthiness tests, when any.
        if (report.tests.isNotEmpty) ...[
          sectionTitle(l10n.pdfTests),
          for (final one in report.tests)
            item([
              ...test(one),
              for (final reinspection in one.reinspections)
                pw.Padding(
                  padding: const pw.EdgeInsets.only(left: 12),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: test(reinspection, reinspection: true),
                  ),
                ),
            ]),
        ],
        // 4. The part references not linked to a maintenance.
        if (report.parts.isNotEmpty) ...[
          sectionTitle(l10n.pdfParts),
          for (final part in report.parts)
            item([
              partLine(part),
              if (part.notes.isNotEmpty)
                pw.Padding(
                  padding: const pw.EdgeInsets.only(left: 120),
                  child: pw.Text(part.notes, style: muted),
                ),
            ]),
        ],
        // 5. With costs, the costs per year of spec 0021 (R4).
        if (report.costs case final costs?) ...[
          sectionTitle(l10n.costsTitle),
          pw.Inseparable(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Expanded(
                      child: pw.Text(
                        l10n.costsTotal(money(costs.total)),
                        style: body.copyWith(fontSize: 12),
                      ),
                    ),
                    pw.Text(
                      l10n.costsSince('${costs.firstYear}'),
                      style: muted,
                    ),
                  ],
                ),
                pw.SizedBox(height: 4),
              ],
            ),
          ),
          for (final year in costs.years)
            item([
              pw.Row(
                children: [
                  pw.Expanded(child: pw.Text('${year.year}', style: strong)),
                  pw.Text(money(year.total), style: strong),
                ],
              ),
              for (final (label, amount) in [
                (l10n.costsMaintenance, year.maintenance),
                (l10n.costsTests, year.tests),
              ])
                if (amount != null)
                  pw.Row(
                    children: [
                      pw.Expanded(
                        child: pw.Padding(
                          padding: const pw.EdgeInsets.only(left: 8),
                          child: pw.Text(label, style: muted),
                        ),
                      ),
                      pw.Text(money(amount), style: muted),
                    ],
                  ),
            ]),
          pw.SizedBox(height: 6),
          pw.Text(
            [
              l10n.costsNote,
              if (costs.withoutCost > 0) l10n.costsWithout(costs.withoutCost),
            ].join(' '),
            style: muted,
          ),
        ],
      ],
    ),
  );
  return document.save();
}
