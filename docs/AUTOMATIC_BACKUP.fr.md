# Sauvegarde automatique

[English](AUTOMATIC_BACKUP.md)

Revizo peut enregistrer vos voitures tout seul, dans un dossier de votre
choix, à chaque changement. Si le dossier appartient à une app comme Google
Drive, c'est elle qui envoie les fichiers en ligne : téléphone perdu, vos
voitures sont toujours là.

Revizo n'a pas de compte et n'envoie rien lui-même. Il écrit un fichier dans
le dossier, et l'app à qui appartient ce dossier fait le reste.

**Un dossier qui reste sur le téléphone ne vous protège pas si vous perdez
le téléphone.** Il n'aide qu'après une erreur ou une désinstallation.

## L'activer avec Google Drive

Il faut l'app Google Drive, installée et connectée.

1. Dans Google Drive, créez un dossier pour Revizo, par exemple « Revizo ».
2. Dans Revizo, ouvrez **Réglages → Données et sauvegarde**. Sous
   **Sauvegarde automatique**, touchez **Choisir un dossier**, puis
   **Continuer**.
3. L'écran des dossiers d'Android s'ouvre. Touchez **☰**, en haut à gauche,
   puis **Drive**, puis **Mon Drive**, et ouvrez votre dossier.
4. Touchez **Utiliser ce dossier**, puis **Autoriser**. Revizo n'a accès
   qu'à ce dossier.

Revizo écrit une première sauvegarde et la relit. Si tout va bien, « La
sauvegarde automatique est activée » s'affiche, et la section dit où vont
les fichiers : « Dans Drive ».

Si elle dit **Sur ce téléphone seulement**, vous avez choisi un dossier du
téléphone : touchez **Changer de dossier** et reprenez à l'étape 3.

## Vérifier que les fichiers arrivent

Ouvrez Google Drive, ou [drive.google.com](https://drive.google.com) sur un
ordinateur, puis votre dossier. Un fichier comme
`revizo-auto-2026-12-30-1842-7f3a.json` s'y trouve : la date, l'heure, et un
code pour votre téléphone. Sa taille n'est pas 0.

Regardez de nouveau après quelques jours. Dans Revizo, **Réglages → Données
et sauvegarde** montre la date de la dernière sauvegarde.

## Ce que fait Revizo

- Il fait une sauvegarde quand vous quittez l'app, si une voiture, un
  entretien, un contrôle ou une pièce a changé. Rien n'a changé : pas de
  fichier. Rien ne se passe quand Revizo est fermé.
- Chaque sauvegarde est un nouveau fichier. Revizo le relit, et supprime
  seulement ensuite ses propres fichiers plus anciens. **Sauvegardes
  gardées** dit lesquels restent : **Les 5 derniers jours** (le dernier
  fichier de chacun des 5 derniers jours qui en ont un), ou **Seulement la
  dernière**.
- Il ne touche jamais à un autre fichier du dossier, ni aux sauvegardes d'un
  autre téléphone. Deux téléphones peuvent utiliser le même dossier.
- Sans voiture dans le garage, il ne fait pas de sauvegarde : un garage vide
  ne prend jamais la place d'un garage plein.

Les fichiers contiennent vos plaques et vos VIN en clair : ne partagez pas
le dossier.

## Quand ça ne marche pas

- **Dernière sauvegarde pas encore confirmée** : Revizo n'a pas pu relire le
  fichier, par exemple sans réseau. Il réessaie la prochaine fois que vous
  ouvrez ou quittez l'app. Il n'y a rien à faire.
- **Pas de sauvegarde depuis…**, en rouge, dans les réglages et au-dessus de
  vos voitures : des changements attendent depuis 7 jours ou plus. Ouvrez
  l'app à qui appartient le dossier et vérifiez que vous êtes connecté et
  qu'il reste de la place. Si le dossier a été déplacé ou supprimé, touchez
  **Changer de dossier**.
- **Revizo ne peut pas écrire dans ce dossier** : l'app a refusé le fichier.
  Réessayez, ou choisissez un autre dossier. À partir d'Android 11, Android
  refuse la racine du stockage et le dossier Téléchargements.

Vous pouvez toujours enregistrer une sauvegarde à la main, avec
**Enregistrer une sauvegarde**.

## Restaurer sur un nouveau téléphone

1. Installez Revizo et, sur le nouveau téléphone, l'app Google Drive.
   Connectez-vous.
2. Dans Revizo, ouvrez **Réglages → Données et sauvegarde → Choisir un
   fichier de sauvegarde**. Au premier démarrage, n'ajoutez rien : passez la
   première voiture.
3. Dans l'écran des fichiers d'Android, touchez **☰**, puis **Drive**, et
   ouvrez votre dossier. Choisissez le fichier à la date la plus récente.
4. Revizo montre combien de voitures il contient et demande avant de
   remplacer celles du téléphone.
5. Réactivez la sauvegarde automatique : le nouveau téléphone a besoin de
   son propre accès au dossier. Les fichiers de l'ancien y restent ;
   supprimez-les vous-même quand vous n'en avez plus besoin.

Si vos voitures sont venues par un transfert direct depuis l'ancien
téléphone, il n'y a rien à restaurer, mais le dossier demande de nouveau
votre accord : touchez **Changer de dossier** et choisissez-le encore.

Une voiture supprimée par erreur hier ? Restaurez le fichier de la veille.
Restaurer remplace tout : ce que vous avez noté depuis est perdu.

## La désactiver

**Réglages → Données et sauvegarde → Désactiver**. Revizo rend son accès au
dossier. Les fichiers restent.

## Autres apps

- **Google Drive** : fonctionne, essayé sur un Samsung Galaxy S26 avec
  Revizo 0.10.0 (30 décembre 2026), y compris après un redémarrage et sans
  réseau. Après votre première sauvegarde, vérifiez sur drive.google.com que
  le fichier est là et n'est pas vide.
- **Nextcloud** : son app propose ses dossiers dans le même écran, sous
  **☰**. **Elle n'a pas été essayée avec Revizo.** Si vous l'utilisez,
  vérifiez que les fichiers arrivent et ne sont pas vides, et
  [dites-nous](https://github.com/FlorianRuen/Revizo/issues/new/choose) ce
  que vous voyez.
- Toute autre app qui propose ses dossiers dans l'écran d'Android peut
  marcher. Toutes ne le font pas.
