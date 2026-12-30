# Guide d'utilisation de Revizo

[English version](USER_GUIDE.md)

Revizo est un carnet d'entretien et de références de pièces pour vos
voitures. Vous notez ce qui a été fait, quand et à quel kilométrage ; vous
gardez les références des pièces de chaque voiture ; et vous ouvrez la
recherche d'une boutique pour une pièce en un geste.

Tout reste sur votre téléphone. Pas de compte, pas de pub, aucun pistage,
et l'app fonctionne hors ligne.

- [Installer](#installer)
- [Premier lancement](#premier-lancement)
- [Vos voitures](#vos-voitures)
- [Noter un entretien](#noter-un-entretien)
- [Références de pièces et Acheter](#références-de-pièces-et-acheter)
- [Réglages](#réglages)
- [Sauvegarder et restaurer](#sauvegarder-et-restaurer)
- [Mises à jour](#mises-à-jour)
- [Tout recommencer](#tout-recommencer)
- [Vie privée](#vie-privée)
- [Signaler un bug](#signaler-un-bug)

## Installer

Revizo n'est pas sur un store. Téléchargez l'APK depuis la
[dernière version](https://github.com/FlorianRuen/Revizo/releases/latest)
sur GitHub, depuis votre téléphone :

- `revizo-<version>-arm64-v8a.apk` pour presque tous les téléphones de ces
  dernières années ;
- `revizo-<version>-universal.apk` en cas de doute : il fonctionne sur
  tous les téléphones, mais il est plus lourd ;
- `armeabi-v7a` pour les vieux téléphones 32 bits, `x86_64` pour les
  émulateurs.

Ouvrez le fichier. La première fois, Android vous demande d'autoriser
votre navigateur à installer des apps : autorisez-le, puis revenez en
arrière. Revizo demande Android 8.0 ou plus récent.

## Premier lancement

Quatre diapositives présentent Revizo : l'historique de chaque voiture,
les références de pièces, vos données qui restent sur votre téléphone, et
les mises à jour sans store. Faites-les défiler ou touchez **Suivant** ;
**Passer** mène directement à la dernière.

La dernière vous demande si Revizo doit **rechercher les nouvelles
versions une fois par jour sur GitHub**. **Activer** ou **Pas
maintenant** : les deux conviennent, et vous pourrez changer d'avis dans
**Réglages → Mises à jour**. Rien n'est envoyé à GitHub avant votre
accord, et la première recherche a lieu au lancement suivant.

Vient ensuite **Ajoutez votre première voiture** : la plaque, un surnom,
la marque, le modèle et le kilométrage actuel. **Enregistrer** ouvre votre
garage avec cette voiture. **Plus tard** ouvre un garage vide, d'où vous
ajouterez une voiture.

Les diapositives ne s'affichent qu'une fois. Elles ne reviennent qu'après
[Tout effacer](#tout-recommencer).

## Vos voitures

Le garage est le premier écran. Il liste vos voitures dans l'ordre où vous
les avez ajoutées. Chaque carte montre la plaque, le nom, la marque, le
modèle et la version, le kilométrage, et la date du dernier entretien :

> `[F| AB-123-CD]` **Clio** · Renault Clio 1.0 TCe 90 · 84 200 km ·
> Dernier entretien : 2 mars 2026

Le nom est le surnom ; sans surnom, la marque et le modèle ; sans eux, la
plaque. La roue dentée en haut ouvre les Réglages.

**Ajouter une voiture** demande :

- la **plaque** et son **format** :
  - **Française**, pour les plaques depuis 2009, `AA-123-AA`. Tapez-la
    comme vous voulez (`ab123cd`, `AB 123 CD`) : Revizo l'écrit
    `AB-123-CD`. Les plaques qui ne sont jamais attribuées sont refusées
    (lettres I, O ou U, `SS` ou `WW`, `000`).
  - **Autre**, pour toute autre plaque : étrangère, ou ancienne plaque
    française (`123 ABC 45`). Jusqu'à 15 lettres, chiffres, espaces ou
    tirets.

  Pour une nouvelle voiture, le format suit ce que vous tapez : une plaque
  qui se lit comme une plaque française sélectionne Française. Touchez un
  format pour le garder. Les plaques françaises ont une bande bleue avec
  un « F » ; les autres s'affichent sans.
- **Surnom**, **Marque**, **Modèle**, **Version** (le moteur : « 1.0 TCe
  90 »), tous facultatifs. La marque et le modèle se choisissent dans une
  liste : touchez **Marque**, tapez `citro` pour trouver Citroën, puis
  touchez **Modèle** pour les modèles de cette marque. Pour les modèles
  les plus courants, la liste donne chaque génération avec ses années :
  tapez `corsa` pour Corsa A (1982–1993) à Corsa F (2019–), et choisissez
  la vôtre d'après son année. Changer de marque efface le modèle. La
  carrosserie (« SW », « Estate ») va dans **Version**, et la génération
  aussi quand la liste n'en donne pas. Pour une génération vendue à
  partir de 2012 (Clio IV, 208 I, Golf VII…), **Version** est la liste
  de ses motorisations, par énergie, d'après les données ouvertes de
  l'ADEME : touchez « dCi 90 ch » et **Énergie** passe à Diesel.
  **Autre** permet de saisir n'importe quelle version, **Motorisation
  manquante ?** la demande sur GitHub, et une version saisie avant reste.
  Une marque ou un modèle manque ? **Marque ou
  modèle manquant ?**, en bas de la liste, le demande sur GitHub.
- **Énergie**, **Première immatriculation** et **Numéro VIN**,
  facultatifs. Un VIN compte 17 lettres et chiffres, sans I, O ni Q.
- **Contrôle technique** : la règle qui donne la date du prochain
  contrôle. **Règle française : 4 ans, puis tous les 2 ans** ;
  **Véhicule de collection : tous les 5 ans**, pour une voiture
  immatriculée en collection (contrôlée le 14 mai 2025 : au plus tard le
  13 mai 2030 ; rien pour une voiture mise en circulation avant 1960) ;
  **Voiture sans permis : 5 ans, puis tous les 3 ans**, pour une voiture
  sans permis (immatriculée le 2 mars 2023 : premier contrôle au plus
  tard le 1er mars 2028 ; contrôlée le 14 mai 2025 : au plus tard le
  13 mai 2028) ; ou **Ne pas afficher**, qui masque la date, la partie **Contrôle
  technique** et son rappel (les contrôles notés sont gardés). Tant que
  vous ne choisissez pas, elle suit la plaque : règle française pour une
  plaque française, voiture sans permis pour une Aixam, Chatenet, Ligier,
  Microcar ou Citroën Ami à plaque française, véhicule de collection pour une plaque française mise
  en circulation avant 1960, ne pas afficher pour toute autre plaque. Une
  voiture à l'ancienne plaque française (`123 ABC 75`) est classée en
  Autre : choisissez la règle française pour voir sa date.
- **Kilométrage**, obligatoire : `84200`, `84 200` et `84.200` donnent
  tous 84 200 km.

Deux voitures ne peuvent pas avoir la même plaque.

Touchez une voiture pour ouvrir sa page, un seul écran qui défile :

- la plaque, la description, le kilométrage, et trois chiffres : la date
  du **dernier entretien**, le nombre d'**entretiens** et la distance
  **par an** (du plus ancien au plus récent entretien, dès qu'ils sont
  espacés d'au moins 6 mois : 52 000 km en mars 2022 et 84 200 km en mars
  2026 donnent 8 090 km par an) ;
- sauf si son **Contrôle technique** est sur **Ne pas afficher**, la
  date limite de son prochain **contrôle technique**, selon la loi (ici
  la règle française ; un véhicule de collection est à contrôler 5 ans
  après son dernier contrôle) : le premier avant le 4e
  anniversaire de la première immatriculation, puis tous les 2 ans après
  le dernier contrôle. Contrôlée le 14 mai 2025 : au plus tard le
  13 mai 2027. La ligne passe en orange 2 mois avant, et en rouge en
  retard. Une contre-visite ne déplace pas la date. Sans date de départ, les Détails demandent la date
  de première immatriculation ; une voiture de plus de 4 ans sans contrôle
  noté demande le dernier. Après un contrôle défavorable, la ligne donne
  la date de la contre-visite, 2 mois après le contrôle : défavorable le
  14 mai 2026, contre-visite avant le 13 juil. 2026. Avec des
  défaillances critiques, une ligne rouge dit de ne pas rouler avant
  réparation ;
- **+ Entretien** et **+ Pièce**, pour en ajouter un ou une ;
- **Contrôle technique** : les contrôles notés, du plus récent au plus
  ancien, avec leur résultat et leur centre. Un contrôle n'est pas un
  entretien : il n'est pas dans l'historique et n'a pas de pièces posées.
  **Enregistrer un contrôle** demande la date, le kilométrage, le
  **Résultat** (Favorable, Défavorable : défaillances majeures,
  Défavorable : défaillances critiques) et, si vous voulez, le **Centre de
  contrôle**, son **Lieu**, le **Coût** et des **Notes**. Son kilométrage
  fait monter celui de la voiture et compte dans le graphique. Sous un
  contrôle défavorable : « Contre-visite avant le 13 juil. 2026 » et
  **Enregistrer la contre-visite**, qui ouvre le même formulaire avec le
  centre déjà rempli ; une fois favorable, « Contre-visite favorable le
  4 juil. 2026 ». Touchez un contrôle pour le modifier, ou supprimez-le
  depuis son menu (ses contre-visites partent avec lui). Les contrôles
  notés comme entretiens avant la v0.5.0 ont été déplacés ici, avec leur
  date, kilométrage, résultat, coût et garage comme centre ;
- **Prochains entretiens** : les rappels que vous avez demandés, une
  ligne par travail, du plus proche au plus lointain. En notant un
  entretien, activez **Me rappeler le prochain** : chaque travail choisi
  a ses propres **Tous les … mois** et **Tous les … km**, remplis avec une
  valeur courante quand il y en a une (huile moteur et filtre à huile :
  12 mois ou 15 000 km ; filtre à air : 24 mois ou 30 000 km ; vérifiez
  votre carnet d'entretien), vides sinon (plaquettes avant, liquide de
  frein). Laissez les deux vides pour ne pas avoir de rappel pour ce
  travail. Huile moteur le 2 mars 2026 à 84 200 km : « Vidange : Huile
  moteur, avant le 2 mars 2027 ou 99 200 km », au premier des deux ; le
  kilométrage devient une date selon les kilomètres par an de la voiture.
  En orange 1 mois ou 1 000 km avant, en rouge en retard. Touchez-en un
  pour changer la fréquence, ou le **Supprimer**. En notant à nouveau ce
  travail, son rappel est reproposé avec les mêmes valeurs, et l'ancien
  s'arrête ; les rappels des autres travaux restent ;
- **Kilométrage** : un graphique du kilométrage à chaque entretien, sur
  **1 an**, **3 ans** ou **Tout**. Touchez un point pour lire sa date et
  son kilométrage. Avec plusieurs relevés le même jour, il montre le plus
  élevé. Il faut des entretiens à deux dates différentes dans la
  période ;
- l'**Historique**, rangé par année ;
- **Coûts**, dès qu'un entretien ou un contrôle technique a un coût : le
  total depuis la première année avec un coût (« Total : 668,90 €,
  depuis 2025 »), puis chaque année, la plus récente en premier, avec son
  **Entretien** et ses **Contrôles techniques** (contre-visites
  comprises). Un coût de 0 compte. Seuls les coûts saisis sont comptés :
  le travail fait vous-même compte pour les pièces payées, pas pour votre
  temps. Une ligne dit combien d'entretiens n'ont pas de coût (« 1
  entretien sans coût n'est pas compté ») ;
- **Pièces**, avec le nombre de références, qui ouvre les pièces de la
  voiture ;
- **Détails** : énergie, première immatriculation et VIN. Un appui long
  sur le VIN le copie. **Pneus** affiche la dimension des derniers pneus
  posés : « 205/55 R16 91V », ou « Avant 225/40 R18 92Y, arrière 255/35
  R18 94Y » quand ils diffèrent ; sans pneu posé, la dernière référence
  de pneu ajoutée. **Voir en ligne** ouvre, dans votre navigateur :
  - **HistoVec**, le service de l'État où le propriétaire obtient
    l'historique de la voiture et ses contrôles techniques, avec la carte
    grise ;
  - **L'argus** : la fiche technique (motorisations, caractéristiques) ou
    la cote de la marque et du modèle de la voiture. L'argus ne couvre que
    les voitures de 15 ans au plus : pour une voiture plus ancienne, une
    ligne le dit à la place.

  Ces sites ne reçoivent que la marque et le modèle, jamais votre plaque,
  et Revizo ne gagne rien.

Le kilométrage de la voiture est celui de son dernier entretien, ou celui
saisi dans ses détails. **Modifier** change ses détails.

**La voiture favorite.** L'étoile, sur la page d'une voiture ou sur sa
carte dans le garage, en fait la favorite : Revizo s'ouvre sur elle, et
Retour mène au garage, où elle vient en premier. Une seule voiture est
favorite ; touchez à nouveau son étoile pour n'en avoir aucune. La
première voiture ajoutée est la favorite ; après la mise à jour depuis
la 0.1.0, c'est votre première voiture.

**L'historique en PDF.** **Exporter en PDF**, dans le menu de la voiture
(⋮), crée un PDF à donner à un acheteur ou à imprimer : la voiture, ses
entretiens du plus récent au plus ancien avec les pièces posées, ses
contrôles techniques avec leurs contre-visites, et ses autres références
de pièces. Les coûts n'y sont pas, sauf si vous activez **Inclure les
coûts** (désactivé à chaque fois) : chaque entretien et contrôle montre
alors son coût, et le PDF se termine par les coûts par année. Vous choisissez où l'enregistrer, comme
une sauvegarde : par exemple `revizo-ab123cd-2026-12-20.pdf`. Les notes des
entretiens et des contrôles n'y sont pas.

**Supprimer**, dans le menu, supprime la
voiture **avec ses entretiens et ses références de pièces**, après
confirmation.

## Noter un entretien

Sur la page d'une voiture, touchez **+ Entretien**. L'éditeur commence
par la **Date** (aujourd'hui par défaut) et le **Kilométrage** (celui de
la voiture par défaut), côte à côte, puis **Ce qui a été fait** et
**Ajouter une opération**. **Enregistrer** reste grisé tant qu'aucune
opération n'est ajoutée.

- **Ajouter une opération** ouvre une seule feuille, presque de la
  hauteur de l'écran, avec les parties de la voiture pas encore choisies
  en grille d'icônes : vidange, freins, pneus, distribution,
  refroidissement, climatisation, allumage, batterie, éclairage,
  essuie-glaces, suspension, embrayage, boîte et transmission,
  échappement, et autre. Rien ne s'ouvre par-dessus jusqu'à **Valider**.
- En choisir une affiche ses travaux courants à cocher, dans la même
  feuille, sous « Ajouter une opération › Freins » ; la flèche retour
  revient à la grille et l'abandonne. Freins : plaquettes avant,
  plaquettes arrière, disques avant, disques arrière, tambours arrière,
  mâchoires arrière, liquide de frein, étriers, flexibles de frein, câble
  de frein à main. Vidange : huile moteur, filtre à huile, filtre à air,
  filtre à carburant, filtre d'habitacle, remise à zéro de l'indicateur
  d'entretien. Éclairage : chaque ampoule, gauche et droite à part.
  **Autre** ouvre un champ de texte pour ce qui n'est pas dans la liste ;
  l'opération **Autre** n'a que le champ de texte. **Valider** demande au
  moins un travail ou un texte : « Choisissez ce qui a été fait » sinon.
  Fermer la feuille autrement abandonne l'opération.
- Sous chaque travail coché qui est une pièce (filtre à huile,
  plaquettes avant, pneus avant…), les références de la voiture pour ce
  travail s'affichent en puces, la dernière posée en premier. Elle est
  déjà cochée : c'est souvent le même filtre à chaque fois. Touchez une
  autre puce pour poser celle-là ; une référence par travail. Touchez la
  puce cochée pour n'en poser aucune.
- **+** au bout des puces ajoute une nouvelle référence, sur place : la
  **Marque**, dans une liste avec une recherche (la pièce d'origine du
  constructeur, les marques qui font cette pièce, et **Autre** pour celle
  que vous avez écrite), et ce qui la distingue : la dimension et le
  modèle d'un pneu (la dimension part de celle de la voiture), le produit
  et la viscosité d'une huile, le type d'ampoule, la longueur d'un balai,
  la capacité d'une batterie, la référence de toute autre pièce. Pendant
  la saisie, **Annuler** et **Ajouter la référence** remplacent
  **Valider** en bas : **Ajouter la référence** l'enregistre et la coche.
  La flèche revient en arrière une étape à la fois ; revenir en arrière ou
  fermer la feuille demande « Abandonner cette référence ? » si vous avez
  saisi quelque chose. Ses autres détails (indice, saison, notes…) se
  complètent ensuite depuis la fiche de la pièce.
- Chaque opération s'affiche ensuite en carte : son icône, son nom, ce
  qui a été fait (« Plaquettes avant, disques avant »), et chaque pièce
  posée sur sa ligne (« Plaquettes avant · Bosch · 0 986 494 096 »).
  Touchez la carte pour changer ce qui a été fait : la feuille s'ouvre
  sur ses travaux ; la croix la retire, avec ce qui était coché dessous.
  Une fois les 15 choisies, **Ajouter une opération** disparaît.

Une fois une opération ajoutée, le reste du formulaire apparaît :

- **Coût**, en euros, facultatif : `89` ou `89,90`. Un seul coût pour
  tout l'entretien.
- **Fait par** : **Garage**, avec son nom si vous voulez, ou **Moi-même**.
  Le nom ouvre une liste : les garages déjà utilisés, du plus récent au
  plus ancien, puis les chaînes nationales (Feu Vert, Midas, Norauto…).
  Tapez `nor` dans sa recherche pour trouver Norauto. **Autre** permet de
  saisir n'importe quel nom, comme « Garage Martin » ou « Norauto
  Cesson ».
- **Me rappeler le prochain** : activé, une ligne le résume (« Huile
  moteur, filtre à huile : 12 mois ou 15 000 km ») ; touchez-la pour
  changer les mois et les kilomètres de chaque travail (voir Prochain
  entretien plus haut).
- **Notes**.

Exemple : la Clio est à 80 000 km. Vous notez une **Vidange** (huile
moteur, filtre à huile, avec le Purflux LS 973 sous Filtre à huile) et
des **Freins** (plaquettes avant) le 2 mars 2026, à 84 200 km, au Garage
Martin, pour 189 €. L'historique affiche
« Vidange : huile moteur, filtre à huile · Freins : plaquettes avant »,
et la Clio affiche maintenant 84 200 km.

**La règle du kilométrage.** Enregistrer un entretien augmente le
kilométrage de la voiture quand celui de l'entretien est plus élevé. Il
ne le baisse jamais. Vous pouvez noter une vieille facture (14 mai 2024,
61 000 km, Distribution : courroie de distribution, 650 €) : Revizo signale que le
kilométrage est inférieur à celui de la voiture, et l'enregistre ; la Clio
reste à 84 200 km. Modifier ou supprimer un entretien ne change pas non
plus le kilométrage de la voiture : corrigez-le dans **Modifier** si
besoin.

L'historique est rangé par année, le plus récent en premier. Chaque ligne
montre la date, le kilométrage, les opérations avec leurs icônes et ce
qui a été fait, le coût et qui l'a fait. Touchez-en une pour tout voir,
une ligne par opération avec ses travaux, les pièces posées lors de cet
entretien et **Modifier** pour les changer. **Supprimer** garde les
références de pièces : elles ne sont plus posées lors de cet entretien.

**Notés avant la v0.6.0.** Les entretiens notés avec une version
précédente ne sont pas convertis. Ils gardent leurs opérations, leur
texte et leur rappel. Une ancienne opération qui est devenue un travail
s'affiche sous son opération : le filtre à huile en « Vidange : filtre à
huile », les bougies sous Allumage, la courroie de distribution sous
Distribution ; les plaquettes et les disques de frein s'affichent en
Freins, les amortisseurs en Suspension, sans travail. En modifier un
demande ce qui a été fait pour chaque opération, comme pour un nouveau.

## Références de pièces et Acheter

La page **Pièces** d'une voiture liste les références qui vont dessus, rangées
par type : filtre à huile, plaquettes avant, pneus avant… **Ajouter une
pièce** demande :

- le **type** : un travail, rangé sous son opération (Freins ›
  Plaquettes avant). Les travaux qui ne sont pas des pièces, comme la
  géométrie ou la recharge de gaz, ne sont pas dans la liste. Une
  référence ajoutée avant la v0.6.0 garde son type : un filtre à huile
  reste un filtre à huile ; plaquettes, pneus, essuie-glaces, ampoules,
  batterie et embrayage s'affichent comme leur opération, et la modifier
  demande un travail ;
- puis les champs de ce genre de pièce :
  - **pneus** : la **Dimension** (`205/55 R16`, obligatoire ; `205/55r16`
    ou `205 55 16` se lisent pareil), l'**Indice de charge et de
    vitesse** (`91V`), la **Marque**, le **Modèle** (`CrossClimate 2`) et
    la **Saison** (Été, Hiver, Toutes saisons). Pas de référence ;
  - **huile moteur** : la **Marque**, le **Produit** (`Quartz Ineo ECS`),
    la **Viscosité** (obligatoire, de 0W-16 à 15W-40, ou **Autre**), la
    **Norme** (`ACEA C3`) et la **Référence** ;
  - **ampoules** : le **Type d'ampoule** (obligatoire : H7, H4, W5W,
    LED… ou **Autre**), la **Marque** et la **Référence** ;
  - **balais d'essuie-glace** : la **Longueur** en mm (obligatoire), et
    à l'avant la **Longueur côté passager** (`600` et `400`), la
    **Marque** et la **Référence** ;
  - **batterie** : la **Capacité** en Ah (obligatoire, `70`), le
    **Courant de démarrage** en A (`640`), la **Marque** et la
    **Référence** ;
  - toute autre pièce : la **Référence** (« LS 973 », obligatoire) et la
    **Marque** (« Purflux »), telles qu'écrites sur la boîte ou la
    facture ;
- la marque se choisit dans une liste. Pour une pièce dont les
  fabricants sont listés (pneus, filtres, plaquettes, huile…), la liste
  ne contient qu'eux (« Renault (pièce d'origine) » d'abord, puis
  Michelin, Continental… pour les pneus), puis les marques que vous avez
  déjà saisies pour ce genre de pièce. Pour les autres, les fabricants de
  la pièce viennent d'abord, puis celles déjà saisies, puis toutes les
  autres. **Autre**, en bas, permet de saisir une marque absente de la
  liste ;
- des **notes** : « à partir de 03/2019 », la plage de VIN, avant ou
  arrière.

Une pièce se lit comme sur l'étagère : « Michelin CrossClimate 2 ·
205/55 R16 91V · Toutes saisons », « Total Quartz Ineo ECS · 5W-30 »,
« Philips H7 », « Bosch · 600 + 400 mm », « Varta · 70 Ah, 640 A »,
« Purflux · LS 973 ». Une référence ajoutée avant la v0.7.0 se lit comme
avant ; la modifier affiche les champs de son genre, vides, avec son
ancienne référence gardée dans **Référence**.

Les entretiens lors desquels une pièce a été posée se choisissent dans
l'éditeur d'entretien, sous chaque travail. La page de la pièce les liste
sous **Posée lors de**, du plus récent au plus ancien (« 2 mars 2026 ·
84 200 km · Vidange »), chacun ouvrant cet entretien, ou « Pas posée lors
d'un entretien noté ». Modifier une référence la change dans tous les
entretiens où elle a été posée : une pièce vraiment différente est une
nouvelle référence. Supprimer une référence posée lors d'entretiens dit
de combien elle est retirée.

Sur une pièce, **Acheter chez Oscaro** ouvre la recherche d'Oscaro dans
votre navigateur : pour un filtre à huile, sa marque et sa référence
(`Purflux LS 973`, `https://www.oscaro.com/search?q=Purflux+LS+973`) ; pour les pneus, l'huile et
les ampoules, la marque, puis le modèle ou le produit, puis la
dimension, la viscosité ou le type d'ampoule (`Michelin CrossClimate 2
205/55 R16 91V`, `Total Quartz Ineo ECS 5W-30`, `Philips H7`) ; pour les
balais et les batteries, la marque et la référence. Le menu à côté
cherche plutôt sur Autodoc, Mister Auto, Piecesauto24 ou Carter-Cash, ou
**copie la référence** (le même texte). Revizo ne gagne rien sur ces
liens, et ils ne contiennent que ce texte. Choisissez la boutique du
bouton dans **Réglages → Boutique préférée**.

## Réglages

La roue dentée du garage ouvre les Réglages :

- **Apparence** : Système, Clair ou Sombre.
- **Langue** : Système, English ou Français.
- **Boutique préférée** : celle du bouton **Acheter**. Oscaro par défaut.
- **Rappels** : des notifications, désactivées au départ. Les activer
  demande l'autorisation à Android ; si vous refusez, la page le dit, avec
  un bouton vers les réglages du téléphone. **Contrôle technique** :
  quand être prévenu avant le contrôle des voitures qui l'ont demandé
  (**Me rappeler le contrôle technique**, dans la fiche de la voiture ou
  en notant un contrôle) : 3 mois, 1 mois et 1 semaine avant par défaut,
  de 6 mois avant au jour même. Un rappel d'entretien arrive 1 semaine
  avant et le jour même. **Rappels en place** les liste tous : touchez un
  entretien pour le changer ou le supprimer, ou désactivez un rappel de
  contrôle. Une notification arrive à 9 h, « Clio : Vidange, Avant le
  2 mars 2027 ou 99 200 km », et ouvre la voiture. Votre téléphone les
  prévoit : pas de serveur, rien n'est envoyé.
- **Données et sauvegarde** : [les sauvegardes](#sauvegarder-et-restaurer)
  et [Tout effacer](#tout-recommencer).
- **Mises à jour** : [voir plus bas](#mises-à-jour).
- **À propos** : la version, la licence (GPL-3.0-only), le code source,
  **Signaler un bug**, et ce que Revizo fait de vos données.

## Sauvegarder et restaurer

Vos données ne sont que sur votre téléphone, sauf si vous activez la
sauvegarde automatique. Sauvegardez-les avant de changer de téléphone ou de
le réinitialiser.

- **Réglages → Données et sauvegarde → Sauvegarder** enregistre un
  fichier, par exemple `revizo-backup-2026-12-17.json`, où vous voulez :
  le téléphone, un espace en ligne, une clé USB. Le fichier contient vos
  plaques et VIN en clair : gardez-le en lieu sûr.
- **Sauvegarde automatique** le fait pour vous, dans un dossier de votre
  choix, à chaque changement : dans Google Drive, par exemple. Elle est
  désactivée tant que vous n'avez pas choisi de dossier. Un dossier qui
  reste sur le téléphone ne protège pas si vous le perdez. La section montre
  la dernière sauvegarde ; quand des changements en attendent une depuis
  7 jours, votre garage le dit. [Comment l'activer](AUTOMATIC_BACKUP.fr.md), la vérifier et
  restaurer sur un nouveau téléphone.
- **Restaurer** lit un tel fichier. Revizo le vérifie d'abord, puis montre
  ce qu'il contient (« 2 voitures, 14 entretiens, 9 références de
  pièces ») et demande de **remplacer toutes les voitures de ce
  téléphone**. La restauration ne fusionne pas : ce qui était sur le
  téléphone est remplacé.

Si le fichier n'est pas une sauvegarde Revizo, vient d'une version plus
récente de Revizo (mettez d'abord l'app à jour) ou est endommagé, Revizo
le dit et ne change rien.

Le thème, la langue, la boutique et les mises à jour sont des réglages du
téléphone : ils ne sont pas dans la sauvegarde.

## Mises à jour

Si vous les avez activées, Revizo demande à GitHub une fois par jour, au
démarrage, si une nouvelle version est sortie. Dans **Réglages → Mises à
jour** :

- **Vérifier automatiquement** active ou coupe la recherche quotidienne.
- **Vérifier** cherche une fois, tout de suite, même interrupteur coupé.
- Quand une version est disponible, **Nouveautés** montre ses notes dans
  votre langue, et **Mettre à jour** télécharge l'APK de votre téléphone,
  le vérifie et le confie à Android, qui vous demande de confirmer. Vos
  voitures restent.

Vous pouvez aussi télécharger vous-même un nouvel APK sur GitHub Releases
et l'installer par-dessus l'ancien.

## Tout recommencer

**Réglages → Données et sauvegarde → Tout effacer** efface, sur ce
téléphone : toutes les voitures, leurs entretiens et leurs pièces, et les
réglages (thème, langue, boutique, votre réponse sur les mises à jour,
rappels), et annule les rappels. La sauvegarde automatique est désactivée.
Sauvegardez d'abord si vous pourriez vouloir retrouver vos données : c'est
définitif. Les fichiers de sauvegarde ne sont pas touchés, ceux de la
sauvegarde automatique compris.
Revizo redémarre ensuite comme au premier jour, avec les diapositives.

## Vie privée

- Pas de compte, pas de pub, pas de statistiques, pas de rapports de
  plantage.
- Vos données restent sur votre téléphone, dans le stockage privé de
  l'app, et dans le dossier de sauvegarde si vous en choisissez un : l'app à
  qui appartient ce dossier peut envoyer les fichiers en ligne.
- La sauvegarde Google du téléphone ne contient pas vos voitures. Quand vous
  configurez un nouveau téléphone, le transfert direct depuis l'ancien les
  apporte (à partir d'Android 9) ; vérifiez qu'elles y sont avant d'effacer
  l'ancien.
- Le seul appel réseau de Revizo est la recherche de mises à jour, si vous
  l'avez activée, ou quand vous touchez **Vérifier**. Il n'envoie rien
  d'autre.
- Les rappels sont prévus et affichés par votre téléphone : rien ne passe
  par un serveur, et sur un téléphone verrouillé qui masque le contenu,
  seul « Revizo » s'affiche.
- **Acheter** ouvre votre navigateur sur le site de la boutique, avec le
  texte de la pièce seulement (marque, référence, dimension) : à partir de là, c'est le site de la boutique, avec
  ses propres règles.

## Signaler un bug

Ouvrez un ticket sur [GitHub](https://github.com/FlorianRuen/Revizo/issues/new/choose),
avec le formulaire **Bug report** : ce qui s'est passé, les étapes, et
votre version (dans **Réglages → À propos** ; **Signaler un bug** la
remplit pour vous). Les idées vont dans **Feature request**, et vos
impressions après avoir essayé Revizo dans **Feedback from a tester**.
Vous pouvez écrire en français ou en anglais. Les tickets sont publics :
n'y écrivez jamais votre plaque ni votre VIN.
