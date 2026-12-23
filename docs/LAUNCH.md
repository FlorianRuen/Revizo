# Launch: finding testers

This page is the project's memory for presenting Revizo to people: where it
was posted, what is left, and the drafts to post. Update the
[channels table](#channels) each time something is posted. It follows
Envelo's launch page, adapted to a car maintenance app.

## Goal

Find people who log their real cars' maintenance in Revizo and say what
goes wrong or what is missing. Testers first: stars follow from people who
use the app, not from posts.

## Principles

- **One post per community**, written for it. The same text pasted
  everywhere on the same day reads as spam and gets removed.
- **Check the rules of each community before posting.** Many limit
  self-promotion, ask for a flair, or want a ratio of other contributions.
  This page does not list rules it could not verify.
- **Answer every comment**, the same day if possible. Questions and
  criticism are the feedback we are looking for.
- **Be honest about the state**: in testing, Android only, French plates
  and French shops first.
- **No bought stars, no star exchanges.** GitHub removes them, and they
  tell us nothing.
- **No analytics to measure it.** Revizo has no analytics, no telemetry
  and no tracking, ever ([AGENTS.md](../AGENTS.md#rules-for-the-code)),
  and the launch does not add any. We measure with what GitHub already
  shows:
  - stars: `gh repo view FlorianRuen/Revizo --json stargazerCount`;
  - downloads of each release's APKs (the in-app updater's downloads count
    too):

    ```sh
    gh api repos/FlorianRuen/Revizo/releases --jq \
      '.[] | "\(.tag_name) \([.assets[] | select(.name | endswith(".apk")) | .download_count] | add)"'
    ```

  - issues opened with the "Feedback from a tester" form.

## Decisions

Proposed by an agent on 2026-12-18, from Envelo's, for the maintainer to
confirm ([Before posting](#before-posting), step 5):

1. **Every post is made by the maintainer**, from their own account. The
   drafts are written in the maintainer's voice ("I built…"). Agents do
   not post.
2. **Posts do not say how Revizo is built.** The repository shows it
   (AGENTS.md, the specs and ADRs). A question about it in a thread gets a
   plain answer, and a request to a repository that asks for it, such as
   IzzyOnDroid, says it.

## Before posting

1. The README invites testers and says why Revizo: done with the README
   pull request.
2. The repository's description and topics: done on 2026-12-18 (it
   already had android, car, flutter, gpl3, maintenance, offline-first).

   ```sh
   gh repo edit FlorianRuen/Revizo \
     --description "The maintenance log of your cars, for Android. Offline, no account, no tracking." \
     --add-topic car-maintenance --add-topic vehicle --add-topic privacy \
     --add-topic foss
   ```

3. A social preview image: **Settings → General → Social preview** on
   GitHub. It is what Reddit, Mastodon and Discord show for a link to the
   repository. The image is `docs/brand/social-preview.png`
   ([how it is made](screenshots/README.md#the-banners-and-the-social-preview));
   the maintainer uploads it.
4. A release out with the car screen, the lists and the favourite car:
   `v0.2.0`. Testers install the newest version; the first impression is
   the one that counts.
5. The maintainer confirms the [Decisions](#decisions) and the drafts.

## Sequence

1. **French first.** The plates, the garage chains and the shops are
   French, and the maintainer can answer in their own language.
2. **English a week or two later**, after fixing what the French testers
   found. Say plainly that other countries' plates are free text and that
   the shops are French and European.
3. **Directories** at any time after the prerequisites: they bring
   visitors over months, not a spike.

## Channels

Every post is made by the maintainer, from their own account. "Status" is
`not posted`, or the date and the link to the post.

| Channel | Language | Link | Angle | Status |
| --- | --- | --- | --- | --- |
| LinuxFr.org, journal | French | <https://linuxfr.org/> | free software, how it is built | not posted |
| Journal du hacker | French | <https://www.journalduhacker.net/> | link to the LinuxFr journal | not posted |
| Framalibre | French | <https://framalibre.org/> | directory entry | not posted |
| A French car forum or subreddit | French | to find: one that allows a free app to be presented | the maintenance book | not posted |
| r/fossdroid | English | <https://www.reddit.com/r/fossdroid/> | free Android app | not posted |
| r/androidapps | English | <https://www.reddit.com/r/androidapps/> | free Android app | not posted |
| r/opensource | English | <https://www.reddit.com/r/opensource/> | free software | not posted |
| r/FlutterDev | English | <https://www.reddit.com/r/FlutterDev/> | technical | not posted |
| Mastodon | English and French | <https://fosstodon.org/> | short, with hashtags | not posted |
| AlternativeTo | English | <https://alternativeto.net/> | alternative to car maintenance apps with accounts | not listed |
| android-foss list | English | <https://github.com/offa/android-foss> | a pull request to the list, after reading its contribution rules | not listed |
| IzzyOnDroid, F-Droid | English | their own processes; IzzyOnDroid's policy rejects apps made in part with generative AI tools, so ask first, as Envelo did | free Android app | not asked |

Check the rules of each channel before posting: whether self-promotion is
allowed, which flair or tag to use, which day is reserved for it.

## Drafts

Ready to paste once the [prerequisites](#before-posting) are met. Check
the version number and the links before posting.

Sentences about the maintainer's own experience are marked *(you)*. An
agent wrote them without knowing: rewrite them in your own words, or
remove them.

### LinuxFr.org, journal (French)

**Titre** : Revizo, un carnet d'entretien libre pour vos voitures

> Revizo est un carnet d'entretien pour Android, sous GPL-3.0 : on note ce
> qui a été fait sur chaque voiture (vidange, plaquettes, distribution,
> contrôle technique…), quand, à quel kilométrage et pour combien, et on
> garde les références des pièces qui vont dessus. Il marche hors ligne,
> sans compte, sans pub, sans télémétrie ni rapport de plantage. Le seul
> appel réseau est la recherche de nouvelle version sur GitHub, et
> seulement si on l'accepte.
>
> C'est une version de test, Android seulement. Je cherche des testeurs,
> et des avis.
>
> **Ce qu'il fait**
>
> - plusieurs voitures, reconnues par leur plaque (les plaques françaises
>   sont vérifiées), marque et modèle dans une liste ;
> - une page par voiture : kilométrage, dernier entretien, distance par
>   an, graphique du kilométrage, historique ;
> - les garages déjà utilisés puis les enseignes proposés à la saisie ;
> - les références de pièces, avec un bouton Acheter qui ouvre la
>   recherche chez Oscaro, Autodoc, Mister Auto, Piecesauto24 ou
>   Carter-Cash, sans affiliation ;
> - sauvegarde dans un fichier, thèmes clair et sombre, français et
>   anglais.
>
> **Comment il est construit**
>
> - Flutter ; les règles (plaques, kilométrage, catalogue) sont dans un
>   paquet Dart pur, sans Flutter ni I/O ni horloge, testé à part. Les
>   montants sont des entiers en centimes, les dates des dates
>   calendaires.
> - Stockage SQLite avec drift ; les valeurs dérivées (dernier entretien,
>   kilométrage par an) sont recalculées, jamais stockées.
> - Les décisions sont écrites en ADR, chaque fonction en spécification
>   avant d'être codée, et les captures d'écran du README sont générées par
>   la CI depuis l'appli.
>
> Le dépôt : https://github.com/FlorianRuen/Revizo. L'APK est dans les
> Releases (ou via Obtainium). Les retours sont bienvenus ici ou en issue
> sur GitHub, en français.

For Journal du hacker: submit the link to the LinuxFr journal once it is
published, with its title.

### Framalibre (French)

**Nom** : Revizo. **Licence** : GPL-3.0. **Plateforme** : Android.

> Carnet d'entretien pour vos voitures : entretiens, kilométrage, garages
> et références de pièces, hors ligne et sans compte. Le bouton Acheter
> ouvre la recherche d'une pièce chez plusieurs boutiques en ligne, sans
> affiliation. Sans pub, sans télémétrie.

### r/fossdroid, r/androidapps (English)

**Title**: Revizo: a free, offline maintenance log for your cars (GPL-3.0,
no account, looking for testers)

> I built Revizo, an Android app to keep what was done on each of your
> cars: oil changes, brake pads, timing belt, inspections, with the date,
> the mileage, the cost and the garage, plus the part numbers that fit
> each car. *(you: why you built it, in one sentence.)*
>
> - offline, no account, no ads, no analytics, no crash reporting;
> - a page per car with the mileage chart and the history;
> - "Buy" opens a shop's search for a part number in your browser, with
>   no affiliation (French and European shops for now);
> - backup to a file, light and dark themes, English and French.
>
> It is in testing, and French plates and shops come first. APKs are on
> GitHub Releases, or through Obtainium:
> https://github.com/FlorianRuen/Revizo. Feedback is welcome here or in
> an issue.

### Mastodon

> Revizo : le carnet d'entretien de vos voitures, libre (GPL-3.0), hors
> ligne, sans compte ni pistage. Entretiens, kilométrage, références de
> pièces, et un bouton Acheter sans affiliation. En test, je cherche des
> testeurs. https://github.com/FlorianRuen/Revizo #Android #FOSS
> #LogicielLibre #Voiture
