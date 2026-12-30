<div align="center">

<!-- The banner is composed from the app's screenshots (docs/screenshots/README.md). -->
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/brand/banner-fr-dark.png">
  <img src="docs/brand/banner-fr-light.png" width="860" alt="Revizo, le carnet d'entretien de vos voitures : le garage, une voiture et une référence de pièce">
</picture>

<h1>Revizo</h1>

**Le carnet d'entretien de vos voitures. Hors ligne, sans compte, sans pistage.**

<sub><a href="README.md">English</a> · <b>Français</b></sub>

<p>
  <a href="https://github.com/FlorianRuen/Revizo/releases/latest"><img src="https://img.shields.io/github/v/release/FlorianRuen/Revizo?label=release&color=10535F" alt="Latest release"></a>
  <img src="https://img.shields.io/badge/Android-8.0%2B-10535F?logo=android&logoColor=white" alt="Android 8.0+">
  <a href="https://github.com/FlorianRuen/Revizo/actions/workflows/ci.yml?query=branch%3Amain"><img src="https://github.com/FlorianRuen/Revizo/actions/workflows/ci.yml/badge.svg?branch=main" alt="CI"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0--only-10535F" alt="License: GPL-3.0-only"></a>
  <a href="CONTRIBUTING.md"><img src="https://img.shields.io/badge/PRs-welcome-F2A93B" alt="Pull requests bienvenues"></a>
</p>

<p>
  <a href="https://github.com/FlorianRuen/Revizo/releases/latest"><img src="https://img.shields.io/badge/Télécharger_l'APK-0D3B44?style=for-the-badge&logo=github&logoColor=white" height="40" alt="Télécharger l'APK"></a>
  &nbsp;
  <a href="https://apps.obtainium.imranr.dev/redirect?r=obtainium://add/https://github.com/FlorianRuen/Revizo"><img src="https://img.shields.io/badge/Installer_avec_Obtainium-0D3B44?style=for-the-badge&logo=obtainium&logoColor=white" height="40" alt="Installer avec Obtainium"></a>
</p>

</div>

La courroie de distribution, c'était quand ? Quel filtre à huile va
dessus ? Le prochain contrôle technique, c'est pour quand ? Revizo garde les
réponses sur votre téléphone : ce qui a été fait sur chacune de vos
voitures, les références des pièces qui vont dessus, et ce qui arrive.

> [!NOTE]
> **Revizo est en test et cherche des testeurs.** Tout ce qui suit
> fonctionne déjà ; les écrans et les textes peuvent encore changer.
> [Installez-le](#installer), notez-y le prochain entretien de votre
> voiture, et [dites-nous ce que vous en pensez](#donner-son-avis).

<!-- Captures rendues par la CI depuis l'appli (docs/screenshots/README.md). -->
<table>
  <tr>
    <td align="center" valign="top" width="25%">
      <img src="docs/screenshots/fr/light/vehicle.png" width="180" alt="La page d'une voiture, avec son kilométrage et son contrôle technique"><br>
      <sub>Une voiture en un coup d'œil</sub>
    </td>
    <td align="center" valign="top" width="25%">
      <img src="docs/screenshots/fr/light/next-maintenance.png" width="180" alt="Les prochains entretiens d'une voiture"><br>
      <sub>Ce qui arrive, et quand</sub>
    </td>
    <td align="center" valign="top" width="25%">
      <img src="docs/screenshots/fr/light/maintenance.png" width="180" alt="Un entretien"><br>
      <sub>Ce qui a été fait, quand, pour combien</sub>
    </td>
    <td align="center" valign="top" width="25%">
      <img src="docs/screenshots/fr/light/part.png" width="180" alt="Une référence de pièce avec son bouton Acheter"><br>
      <sub>La bonne pièce, et Acheter</sub>
    </td>
  </tr>
</table>

<details>
<summary><b>D'autres écrans, en thème sombre</b></summary>
<br>

<table>
  <tr>
    <td align="center" valign="top" width="25%">
      <img src="docs/screenshots/fr/dark/garage.png" width="180" alt="Le garage, avec trois voitures"><br>
      <sub>Vos voitures, la favorite en premier</sub>
    </td>
    <td align="center" valign="top" width="25%">
      <img src="docs/screenshots/fr/dark/vehicle-parts.png" width="180" alt="Les références de pièces d'une voiture"><br>
      <sub>Les pièces qui vont dessus</sub>
    </td>
    <td align="center" valign="top" width="25%">
      <img src="docs/screenshots/fr/dark/reminders.png" width="180" alt="Les réglages des rappels"><br>
      <sub>Des rappels avant l'échéance</sub>
    </td>
    <td align="center" valign="top" width="25%">
      <img src="docs/screenshots/fr/dark/car-lookup.png" width="180" alt="HistoVec et L'argus pour la voiture"><br>
      <sub>La voiture, en ligne</sub>
    </td>
  </tr>
</table>

</details>

## Ce que ça fait

<table>
<tr>
<td width="50%" valign="top">

### Vos voitures

- **Plusieurs voitures**, chacune reconnue par sa plaque, la favorite en
  premier
- **71 marques** vendues en France et en Europe depuis 1990, voitures sans
  permis comprises, et Autre pour le reste
- **Graphique du kilométrage** sur 1 an, 3 ans ou tout, et distance par an
- **Historique par année**, avec ce qui a été fait et ce que ça a coûté

</td>
<td width="50%" valign="top">

### Les entretiens

- **Notés en quelques gestes** : vidange, freins, distribution, pneus…
  puis ce qui a été fait, coché dans une liste
- **Pièces posées**, coût, notes, et le garage ou fait vous-même
- Les garages déjà utilisés viennent en premier, puis les enseignes
  (Norauto, Feu Vert, Speedy…)
- Le kilométrage de la voiture suit

</td>
</tr>
<tr>
<td width="50%" valign="top">

### Les pièces

- **Les références de chaque voiture** : « Purflux LS 973 », et quand elle
  a été posée
- **Des champs adaptés** pour les pneus, l'huile, les ampoules, les balais
  et les batteries : « Michelin CrossClimate 2 · 205/55 R16 91V »
- **Acheter** cherche la référence chez Oscaro, Autodoc, Mister Auto,
  Piecesauto24 ou Carter-Cash. Sans affiliation : Revizo ne gagne rien

</td>
<td width="50%" valign="top">

### Ce qui arrive

- **Les rappels que vous demandez**, par date ou kilométrage : « Avant le
  2 mars 2027 ou 99 200 km », avec une notification 1 semaine avant
- **Le contrôle technique** selon la règle française, contre-visites
  comprises, avec des rappels 3 mois, 1 mois et 1 semaine avant
- Prévus par votre téléphone : rien n'est envoyé

</td>
</tr>
</table>

En français et en anglais, en clair et en sombre. Un fichier de sauvegarde
déplace tout vers un autre téléphone. Le
[guide d'utilisation](docs/USER_GUIDE.fr.md) explique chaque écran.

## Pourquoi Revizo

Le carnet d'entretien papier se perd, les factures du garage dorment dans
un tiroir, et la référence du filtre à huile n'est jamais sous la main
quand il le faut. Revizo garde tout sur votre téléphone, avec quelques
promesses :

- **Sans compte, sans serveur.** Il n'y a rien à créer.
- **Sans pistage.** Pas de statistiques, pas de rapport de plantage, pas de
  pub, jamais.
- **Sans abonnement.** Revizo est gratuit, et libre : chacun peut lire le
  code, vérifier ce qu'il fait et le compiler.

## Installer

Revizo demande Android 8.0 ou plus.

| Depuis | Comment |
| --- | --- |
| [GitHub Releases](https://github.com/FlorianRuen/Revizo/releases/latest) | Prenez `revizo-<version>-arm64-v8a.apk` pour presque tous les téléphones récents, ou `universal` en cas de doute. Android demande la première fois d'autoriser l'installation depuis votre navigateur. |
| [Obtainium](https://github.com/ImranR98/Obtainium) | Ajoutez l'adresse de ce dépôt : il installe Revizo et suit les nouvelles versions. |

Revizo peut aussi se mettre à jour : il cherche une nouvelle version sur
GitHub une fois par jour, seulement si vous dites oui quand il le demande
(sur son dernier écran d'introduction, ou dans Réglages → Mises à jour). Il
vérifie la somme de contrôle de l'APK avant de le confier à l'installateur
d'Android.

## Donner son avis

Les testeurs sont les bienvenus, en français ou en anglais. Ce qui aide le
plus, c'est d'utiliser Revizo pour de vrai, le temps d'un entretien ou deux,
puis :

- [dire ce qui était flou ou ce qui manque](https://github.com/FlorianRuen/Revizo/issues/new?template=feedback.yml) ;
- [signaler un bug](https://github.com/FlorianRuen/Revizo/issues/new?template=bug_report.yml) :
  un plantage, un kilométrage faux, un entretien perdu ;
- [demander une fonction](https://github.com/FlorianRuen/Revizo/issues/new?template=feature_request.yml),
  ou une marque, un modèle, une marque de pièce ou une boutique qui manque.

Les issues sont publiques : n'y mettez jamais votre vraie plaque ni votre
VIN.

**Si Revizo vous est utile, une étoile aide d'autres personnes à le
trouver.**

## Confidentialité

Tout ce que vous saisissez reste sur votre téléphone, dans le stockage
propre à l'appli. Revizo fait un seul appel réseau, la recherche de mise à
jour sur GitHub, et seulement après votre accord. **Acheter** ouvre la page
d'une boutique dans votre navigateur : à partir de là, c'est le site de la
boutique, plus Revizo. Une sauvegarde est un fichier que vous rangez où vous
voulez. La [sauvegarde automatique](docs/AUTOMATIC_BACKUP.fr.md), désactivée
par défaut, écrit dans un dossier de votre choix ; l'appli à qui appartient ce
dossier, comme Google Drive, peut l'envoyer en ligne.

## Contribuer

Pas besoin de coder pour aider : une marque qui manque, une traduction ou un
bug bien décrit, ça compte. Pour le code, commencez par les
[good first issues](https://github.com/FlorianRuen/Revizo/issues?q=is%3Aissue+is%3Aopen+label%3A%22good+first+issue%22).
Pour tout ce qui dépasse une petite correction, ouvrez d'abord une issue.

Revizo est écrit en Flutter. Les règles (plaques, kilométrage, opérations,
pièces, liens des boutiques) sont dans un paquet Dart pur avec des tests, et
la CI rend les captures ci-dessus depuis l'appli. La documentation du dépôt
est en anglais.

```sh
git clone https://github.com/FlorianRuen/Revizo.git
cd Revizo
flutter pub get
cd app && flutter run
```

| Pour | Lire |
| --- | --- |
| installer le projet, lancer les vérifications, ajouter une langue | [Contribuer](CONTRIBUTING.md) |
| voir ce qui est prévu et ce qui a changé | [Feuille de route](docs/ROADMAP.md), [journal des changements](CHANGELOG.fr.md) |
| comprendre comment ça marche et pourquoi | [Spécifications](docs/specs/README.md), [décisions d'architecture](docs/adr/README.md) |
| signaler une faille | [Sécurité](SECURITY.md) |

## Licence

Revizo est un logiciel libre, publié sous la
[GNU General Public License v3.0](LICENSE) (`GPL-3.0-only`).
