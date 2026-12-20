<div align="center">

<!-- Le logo est rendu depuis le code de l'appli (app/test_screenshots/brand_test.dart). -->
<h1>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/brand/wordmark-dark.png">
    <img src="docs/brand/wordmark-light.png" height="64" alt="Revizo">
  </picture>
</h1>

**Le carnet d'entretien de vos voitures. Hors ligne, sans compte, sans pistage.**

<sub><a href="README.md">English</a> · <b>Français</b></sub>

<p>
  <a href="https://github.com/FlorianRuen/Revizo/releases/latest"><img src="https://img.shields.io/github/v/release/FlorianRuen/Revizo?label=release" alt="Latest release"></a>
  <a href="https://github.com/FlorianRuen/Revizo/actions/workflows/ci.yml?query=branch%3Amain"><img src="https://github.com/FlorianRuen/Revizo/actions/workflows/ci.yml/badge.svg?branch=main" alt="CI"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0--only-blue" alt="License: GPL-3.0-only"></a>
</p>

<p><a href="https://github.com/FlorianRuen/Revizo/releases/latest"><b>⬇ Télécharger la dernière APK pour Android</b></a></p>

</div>

> [!NOTE]
> **Revizo est en test et cherche des testeurs.** L'appli Android fait tout
> ce qui suit. Les écrans et les textes peuvent encore changer d'une version
> à l'autre. [Installez-la](#installer), notez-y le prochain entretien de
> votre voiture, et [dites-nous ce que vous en pensez](#donner-son-avis).

<!-- Captures rendues par la CI depuis l'appli (docs/screenshots/README.md). -->
<table>
  <tr>
    <td align="center" valign="top" width="25%">
      <img src="docs/screenshots/fr/light/garage.png" width="180" alt="Le garage, avec trois voitures"><br>
      <sub>Vos voitures, la favorite en premier</sub>
    </td>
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
  </tr>
  <tr>
    <td align="center" valign="top" width="25%">
      <img src="docs/screenshots/fr/dark/part.png" width="180" alt="Une référence de pièce avec son bouton Acheter"><br>
      <sub>La bonne pièce, et Acheter</sub>
    </td>
    <td align="center" valign="top" width="25%">
      <img src="docs/screenshots/fr/dark/reminders.png" width="180" alt="Les réglages des rappels"><br>
      <sub>Des rappels avant l'échéance</sub>
    </td>
    <td align="center" valign="top" width="25%">
      <img src="docs/screenshots/fr/dark/vehicle-parts.png" width="180" alt="Les références de pièces d'une voiture"><br>
      <sub>Les pièces qui vont dessus</sub>
    </td>
    <td align="center" valign="top" width="25%">
      <img src="docs/screenshots/fr/dark/car-lookup.png" width="180" alt="HistoVec et L'argus pour la voiture"><br>
      <sub>La voiture, en ligne</sub>
    </td>
  </tr>
</table>
<p align="center"><sub>Thème clair en haut · thème sombre en bas</sub></p>

## Ce que ça fait

Revizo garde ce qui a été fait sur chacune de vos voitures, et les
références des pièces qui vont dessus, pour que la prochaine révision, la
revente ou la réparation parte de faits.

- **Plusieurs voitures**, chacune reconnue par sa plaque (les plaques
  françaises `AA-123-AA` sont vérifiées et toujours écrites pareil ; les
  autres sont libres). La marque et le modèle se choisissent dans une
  liste de 71 marques vendues en France et en Europe depuis 1990, voitures
  sans permis comprises, avec
  Autre pour le reste. Mettez
  une étoile à votre favorite : Revizo s'ouvre sur elle.
- **Une page par voiture** : kilométrage, dernier entretien, distance par
  an, un graphique du kilométrage sur 1 an, 3 ans ou tout, et l'historique
  par année.
- **Un entretien en quelques gestes** : date, kilométrage, puis une carte
  par opération (vidange, freins, distribution, pneus…) avec ce qui a été
  fait, coché dans une liste (plaquettes avant, liquide de frein, filtre à
  huile…), et les pièces posées, choisies parmi les références de la
  voiture ; puis coût, garage ou fait vous-même, notes. Les
  garages déjà utilisés viennent en premier, puis les enseignes (Norauto,
  Feu Vert, Speedy…). Le kilométrage de la voiture suit.
- **Les références de pièces** de chaque voiture : type, marque dans une
  liste (ou la pièce d'origine), référence, notes (« à partir de
  03/2019 »), et les entretiens lors desquels elle a été posée. Les pneus,
  l'huile, les ampoules, les balais et les batteries ont leurs propres
  champs : « Michelin CrossClimate 2 · 205/55 R16 91V ».
- **Acheter** ouvre la recherche de cette référence chez Oscaro, Autodoc,
  Mister Auto, Piecesauto24 ou Carter-Cash, dans votre navigateur. Sans
  affiliation : Revizo ne gagne rien et n'envoie à la boutique que la
  référence.
- **Le contrôle technique** : chaque contrôle avec son résultat
  (favorable, ou défavorable avec une contre-visite sous 2 mois), et la
  date limite du prochain selon la règle française, ou tous les 5 ans
  pour un véhicule de collection.
- **Les rappels que vous demandez** : activez « Me rappeler le
  prochain » en notant un entretien et dites tous les combien ; la
  voiture montre quand il est dû (« Avant le 2 mars 2027 ou 99 200 km »),
  et une notification arrive 1 semaine avant. Le contrôle technique peut
  vous prévenir 3 mois, 1 mois et 1 semaine avant. Votre téléphone les
  prévoit : rien n'est envoyé.
- **Un fichier de sauvegarde** déplace tout vers un autre téléphone.
- **Français et anglais**, thèmes clair et sombre.

## Pourquoi Revizo

Le carnet d'entretien papier se perd, les factures du garage dorment dans
un tiroir, et la référence du filtre à huile n'est jamais sous la main
quand il le faut. Revizo garde tout sur votre téléphone, avec quelques
promesses :

- **Sans compte, sans serveur.** Vos voitures sont enregistrées sur votre
  téléphone. Il n'y a rien à créer.
- **Sans pistage.** Pas de statistiques, pas de rapport de plantage, pas de
  pub. La seule connexion de Revizo sert à chercher une nouvelle version
  sur GitHub, et seulement si vous dites oui.
- **Sans abonnement.** Revizo est gratuit, et libre (GPL-3.0) : chacun peut
  lire le code, vérifier ce qu'il fait et le compiler.

## Installer

Revizo pour Android (8.0 ou plus) est sur
[GitHub Releases](https://github.com/FlorianRuen/Revizo/releases/latest) :
prenez `revizo-<version>-arm64-v8a.apk` pour presque tous les téléphones
récents, ou l'APK `universal` en cas de doute. Android demande la première
fois d'autoriser l'installation depuis votre navigateur.

Revizo peut chercher une nouvelle version une fois par jour sur GitHub, si
vous dites oui quand il le demande (sur son dernier écran d'introduction,
ou dans Réglages → Mises à jour). Il télécharge alors le nouvel APK,
vérifie sa somme de contrôle et le confie à l'installateur d'Android. Vous
pouvez aussi suivre les versions avec
[Obtainium](https://github.com/ImranR98/Obtainium), avec l'adresse de ce
dépôt.

## Donner son avis

Les testeurs sont les bienvenus, en français ou en anglais. Ce qui aide le
plus, c'est d'utiliser Revizo pour de vrai, avec vos voitures, le temps
d'un entretien ou deux, puis :

- dire ce qui était flou, ce qui manque ou ce qui n'était pas ce que vous
  attendiez, avec le
  [formulaire des testeurs](https://github.com/FlorianRuen/Revizo/issues/new?template=feedback.yml) ;
- signaler ce qui ne va pas (un plantage, un kilométrage faux, un
  entretien perdu) avec le
  [formulaire de bug](https://github.com/FlorianRuen/Revizo/issues/new?template=bug_report.yml) ;
- demander une marque, un modèle, une marque de pièce ou une boutique qui
  manque avec le
  [formulaire de demande](https://github.com/FlorianRuen/Revizo/issues/new?template=feature_request.yml).

Les issues sont publiques : n'y mettez jamais votre vraie plaque ni votre
VIN. Si Revizo vous plaît, une étoile sur le dépôt aide d'autres personnes
à le trouver.

## Confidentialité

Tout ce que vous saisissez reste sur votre téléphone, dans le stockage
propre à l'appli. Revizo n'a ni statistiques, ni télémétrie, ni rapport de
plantage, ni pub, et n'en aura jamais. Il fait un seul appel réseau, la
recherche de mise à jour sur GitHub, et seulement après votre accord.
**Acheter** ouvre la page d'une boutique dans votre navigateur : à partir
de là, c'est le site de la boutique, plus Revizo. Une sauvegarde est un
fichier que vous rangez où vous voulez.

## Contribuer

Revizo est écrit en Flutter. Les règles (plaques, kilométrage, catalogue
des opérations et des pièces, liens des boutiques) sont dans un paquet
Dart pur avec des tests, chaque fonction commence par une spécification
écrite, et les captures ci-dessus sont rendues par la CI depuis l'appli.
La documentation du dépôt est en anglais.

- [Contribuer](CONTRIBUTING.md) : installation, vérifications,
  traductions, commits
- [Feuille de route](docs/ROADMAP.md) et
  [journal des changements](CHANGELOG.fr.md)
- [Spécifications](docs/specs/README.md) et
  [décisions d'architecture](docs/adr/README.md)
- [Guide d'utilisation](docs/USER_GUIDE.fr.md),
  [publier une version](docs/RELEASING.md), [sécurité](SECURITY.md)

## Licence

Revizo est un logiciel libre, publié sous la
[GNU General Public License v3.0](LICENSE) (`GPL-3.0-only`).
