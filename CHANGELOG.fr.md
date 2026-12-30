# Nouveautés

Ce qui a changé dans chaque version de Revizo, pour celles et ceux qui
l'utilisent. Les notes de version et les « Nouveautés » de l'app sont
construites depuis ce fichier
([spec 0002](docs/specs/0002-release-notes-changelog.md)).

## Pas encore publié

## 0.10.0 (2026-12-30)

une sauvegarde automatique dans un dossier que vous choisissez, et Revizo s'ouvre de nouveau sur Android 8 à 10

- **Sauvegarde automatique**, dans Réglages, Données et sauvegarde : choisissez un dossier, par exemple dans Google Drive, et Revizo y enregistre vos voitures à chaque changement. Il garde les 5 derniers jours, ou seulement la dernière sauvegarde. Désactivée tant que vous n'avez pas choisi de dossier. Un dossier qui reste sur le téléphone ne protège pas si vous le perdez. Ni Google Drive ni Nextcloud n'ont encore été essayés sur un téléphone : vérifiez que les fichiers arrivent
- Vos voitures ne sont plus copiées dans **la sauvegarde Google du téléphone**, qui pouvait les contenir sans que Revizo le dise. Si vous comptiez dessus pour les retrouver, activez plutôt la sauvegarde automatique. Le transfert direct de votre ancien téléphone vers un nouveau apporte toujours vos voitures, à partir d'Android 9
- Correction : Revizo s'ouvre de nouveau sur Android 8, 9 et 10 ; la version 0.9.1 se fermait dès le démarrage. Installez cette version par-dessus, sans désinstaller : vos voitures sont toujours là

Vos voitures, leur historique et vos sauvegardes ne changent pas. La sauvegarde automatique est désactivée tant que vous n'avez pas choisi de dossier.

## 0.9.1 (2026-12-23)

plus de vide en bas de l'écran une fois le clavier fermé

- Correction : les pages reprennent tout l'écran une fois le clavier fermé ; le bas pouvait rester vide, sur la hauteur du clavier

Vos voitures, leur historique et vos sauvegardes ne changent pas.

## 0.9.0 (2026-12-22)

une nouvelle pièce ajoutée sans se tromper de bouton, des icônes dessinées pour Revizo, et un graphique du kilométrage avec un point par jour

- Ajouter une nouvelle pièce en notant un entretien : **Ajouter la référence** prend la place de **Valider** en bas de la feuille, au-dessus du clavier ; le bouton visible est toujours le bon. La marque se choisit dans une liste avec une recherche, et **Autre** accepte une marque qui n'y est pas. Revenir en arrière ou fermer la feuille demande avant d'abandonner la saisie
- Des icônes dessinées pour Revizo : chaque opération montre sa pièce, un disque de frein et son étrier, une courroie sur ses poulies, un thermomètre dans le liquide de refroidissement, et le contrôle technique une voiture avec une coche
- Le graphique du kilométrage montre un point par jour, le kilométrage le plus élevé, et pas de courbe quand tout est à la même date : 202 325, 202 500 et 245 000 km notés le même jour ne dessinent plus un carré

Vos voitures, leur historique et vos sauvegardes ne changent pas.

## 0.8.0 (2026-12-21)

une seule feuille pour noter un entretien, avec les pièces choisies sous chaque travail, et le contrôle des voitures sans permis

- Noter un entretien tient dans une seule feuille, sans rien qui s'ouvre par-dessus : choisissez l'opération dans une grille, cochez ce qui a été fait, et la pièce posée est une puce sous son travail, la dernière posée déjà cochée. **+** ajoute une nouvelle référence sur place, avec sa marque et ce qui la distingue (la dimension d'un pneu part de celle de la voiture) ; ses autres détails se complètent ensuite depuis la fiche de la pièce. Une référence par travail
- Les voitures sans permis ont leur règle de contrôle technique : **Voiture sans permis : 5 ans, puis tous les 3 ans**, choisie par défaut pour une Aixam, Chatenet, Ligier, Microcar ou Citroën Ami. Immatriculée le 2 mars 2023 : premier contrôle au plus tard le 1er mars 2028
- **Acheter chez…** pour un filtre, des plaquettes, des disques et les autres pièces sans champs propres cherche la marque et la référence : « Purflux LS 973 »

Les sauvegardes faites avec la 0.8.0 ne se restaurent pas dans une version plus ancienne : mettez à jour chaque téléphone où vous restaurez.

## 0.7.0 (2026-12-20)

un éditeur d'entretien compact, les pièces choisies parmi celles de la voiture, et les pneus par leur dimension

- Un éditeur d'entretien plus compact : la date et le kilométrage, puis une carte par opération avec ce qui a été fait et les pièces posées. **Ajouter une opération** ouvre une liste, puis une feuille pour cocher ce qui a été fait ; le coût, qui l'a fait, le rappel et les notes viennent une fois une opération choisie, et le rappel se lit sur une ligne (« Huile moteur, filtre à huile : 12 mois ou 15 000 km »)
- Les pièces posées se choisissent parmi les références de la voiture, sous chaque travail d'un entretien : **Choisir la pièce posée** propose la dernière posée en premier, ou une **Nouvelle référence**. Une même référence peut être posée lors de plusieurs entretiens, et sa page les liste tous
- Les pneus, l'huile moteur, les ampoules, les balais d'essuie-glace et les batteries ont leurs propres champs : un pneu a sa dimension, son indice, son modèle et sa saison (« Michelin CrossClimate 2 · 205/55 R16 91V · Toutes saisons »), une huile son produit et sa viscosité. **Acheter chez…** les recherche, la liste des marques ne montre que les fabricants de la pièce, et les détails de la voiture affichent la dimension de ses pneus

Vos entretiens et vos références ne changent pas : une pièce liée à un entretien le reste, et une référence ajoutée avant garde sa marque et sa référence. Une sauvegarde faite avec la 0.7.0 ne peut pas être restaurée par une version plus ancienne : mettez à jour chaque téléphone sur lequel vous restaurez.

## 0.6.0 (2026-12-20)

les opérations en deux niveaux, avec ce qui a été fait choisi dans une liste

- Les opérations en deux niveaux : choisissez la partie de la voiture (Vidange, Freins, Éclairage…), puis ce qui a été fait parmi ses travaux courants (huile moteur, filtre à huile ; plaquettes avant, liquide de frein ; feu de croisement gauche…), ou **Autre** pour l'écrire. L'historique affiche « Freins : plaquettes avant, liquide de frein », et les rappels et les références de pièces sont maintenant par travail

Les entretiens et références de pièces notés avant gardent leurs opérations, leur texte et leur rappel tels quels ; en modifier un demande ce qui a été fait. Une sauvegarde faite avec la 0.6.0 ne peut pas être restaurée par une version plus ancienne : mettez à jour chaque téléphone sur lequel vous restaurez.

## 0.5.0 (2026-12-20)

le contrôle technique à part, les coûts par année et l'historique en PDF

- Le contrôle technique a maintenant sa propre fiche, à part des entretiens : date, kilométrage, résultat, et en option centre de contrôle, lieu, coût et notes. Un contrôle défavorable propose **Enregistrer la contre-visite** et montre où elle en est. Les contrôles ne sont plus dans l'historique et n'ont plus de pièces posées ; ceux notés comme entretiens passent dans la section Contrôle technique
- La fiche d'une voiture dit maintenant quelle règle de contrôle technique s'applique : la règle française, tous les 5 ans pour un véhicule de collection, ou Ne pas afficher. Une voiture à l'ancienne plaque française (`123 ABC 75`) peut maintenant montrer son prochain contrôle : choisissez la règle française. Tant que vous ne choisissez pas, elle suit la plaque, comme avant
- Une section Coûts sur la page d'une voiture additionne les coûts saisis : le total, puis chaque année avec ses entretiens et ses contrôles techniques, et combien d'entretiens n'ont pas de coût
- L'historique d'une voiture en PDF, à donner à un acheteur ou à imprimer : **Exporter en PDF** dans le menu de la voiture, avec ses entretiens, les pièces posées, les contrôles techniques et les références de pièces ; les coûts seulement si vous activez **Inclure les coûts**
- Les voitures sans permis sont dans la liste des marques : Aixam, Chatenet, Ligier et Microcar, avec leurs modèles

Vos contrôles techniques notés comme entretiens passent tout seuls dans la section Contrôle technique ; un entretien qui comportait d'autres opérations reste dans l'historique, sans le contrôle. Une sauvegarde faite avec la 0.5.0 ne peut pas être restaurée par une version plus ancienne : mettez à jour chaque téléphone sur lequel vous restaurez.

## 0.4.1 (2026-12-19)

des rappels que vous demandez, par entretien et par voiture

- Les rappels sont maintenant ceux que vous demandez : activez Me rappeler le prochain en notant un entretien et dites tous les combien (prérempli avec la valeur courante), pour une notification 1 semaine avant et le jour même ; le rappel du contrôle technique s'active voiture par voiture, dans sa fiche ou en notant un contrôle ; Réglages → Rappels les liste tous. Les intervalles changés à la main en 0.4.0 deviennent des rappels ; les autres s'arrêtent
- Corrigé : dans les Réglages, la ligne Rappels fait maintenant partie de la carte Application, sous Boutique préférée, au lieu d'une carte à part collée à elle

Vos voitures, leur historique et leurs pièces ne changent pas. Le rappel du contrôle technique est désactivé pour toutes les voitures après la mise à jour : activez-le dans la fiche de la voiture si vous le voulez. Les rappels venant des intervalles par défaut de la 0.4.0 s'arrêtent.

## 0.4.0 (2026-12-19)

des rappels avant un entretien ou le contrôle technique, et une section pour vos contrôles

- Rappels : la page d'une voiture montre quand chaque entretien est de nouveau dû, par date ou kilométrage, avec des intervalles modifiables ; activez les notifications dans les Réglages pour être prévenu 3 mois, 1 mois et 1 semaine avant, ou quand vous voulez, et avant le contrôle technique
- Une section Contrôle technique sur la page d'une voiture liste vos contrôles et en enregistre un d'une touche, avec son résultat ; après un contrôle défavorable, la voiture donne la date de la contre-visite, et une alerte pour les défaillances critiques
- Voir en ligne ne propose plus L'argus pour une voiture de plus de 15 ans, que L'argus ne couvre pas, et dit pourquoi

Vos voitures, leur historique et leurs pièces ne changent pas. Les contrôles techniques notés avant n'ont pas de résultat et comptent comme favorables. Les rappels restent désactivés tant que vous ne les activez pas dans Réglages → Rappels.

## 0.3.1 (2026-12-18)

la motorisation de votre voiture, dans une liste

- Choisissez la motorisation de votre voiture dans une liste, pour les générations vendues à partir de 2012 (Clio IV, 208 I, Golf VII…) : « dCi 90 ch » remplit aussi l’énergie ; Autre permet de saisir n’importe quelle version

## 0.3.0 (2026-12-18)

le prochain contrôle technique, les générations des modèles, et une voiture vue en ligne

- La page d’une voiture montre la date limite de son prochain contrôle technique, d’après sa première immatriculation et les contrôles notés, en orange 2 mois avant et en rouge en retard
- Choisissez la génération de votre voiture, avec ses années, pour les modèles les plus courants : Corsa A à Corsa F, Clio I à Clio VI, Golf III à Golf VIII…
- Voir une voiture en ligne, depuis ses Détails : HistoVec pour son historique et ses contrôles techniques, L’argus pour sa fiche technique ou sa cote ; seules la marque et le modèle sont envoyés, jamais la plaque
- Le garage d’un entretien se choisit dans une liste, comme la marque et la marque de pièce : les garages déjà utilisés, puis les enseignes, et Autre pour n’importe quel nom ; sa recherche marche avec le clavier ouvert (corrigé)
- Les boutons de la page d’une voiture sont plus courts, + Entretien et + Pièce, et tiennent sur une ligne
- Corrigé : la fin de la page d’une voiture, et d’autres écrans, restait cachée sous la barre de navigation d’Android et ne pouvait pas être atteinte

Vos voitures, leur historique et leurs pièces ne changent pas. Un modèle choisi ou saisi avant garde son nom ; choisissez sa génération dans l’édition de la voiture si vous le souhaitez.

## 0.2.0 (2026-12-18)

une page par voiture avec son graphique du kilométrage, une voiture favorite, et des listes pour les marques, les pièces et les garages

- Mettez une étoile à votre voiture favorite : Revizo s’ouvre sur elle, et elle vient en premier dans le garage ; votre première voiture est la favorite pour commencer
- La page d’une voiture tient en un écran : son kilométrage, son dernier entretien, sa distance par an, un graphique du kilométrage sur 1 an, 3 ans ou tout, son historique, et deux boutons pour ajouter un entretien ou une pièce ; les pièces ont leur propre page
- Choisissez la marque d’une pièce dans une liste, avec d’abord les marques de ce type de pièce et la pièce d’origine du constructeur ; Autre permet de saisir n’importe quelle marque
- Choisissez la marque de votre voiture, puis son modèle, dans une liste d’environ 70 marques vendues en France et en Europe depuis 1990, avec une recherche qui ignore les accents
- Le nom du garage propose les garages déjà utilisés, puis les chaînes nationales (Feu Vert, Midas, Norauto…) ; tout autre nom peut toujours être saisi
- Acheter cherche uniquement chez des spécialistes de la pièce auto : Oscaro, Autodoc, Mister Auto (corrigé, il ouvrait une page d’erreur), Piecesauto24 et Carter-Cash ; Amazon et eBay disparaissent

Vos voitures, leur historique et leurs pièces ne changent pas. Les marques, modèles et marques de pièces saisis en 0.1.0 restent tels quels. Si vous aviez choisi Amazon ou eBay pour Acheter, il ouvre maintenant Oscaro ; choisissez une autre boutique dans les Réglages.

## 0.1.0 (2026-12-18)

un carnet d’entretien et les références de pièces de vos voitures

- Toutes les voitures du foyer dans un garage : les plaques françaises (AB-123-CD) sont vérifiées et mises en forme, les autres sont libres ; surnom, marque, modèle, version, énergie, première immatriculation, VIN et kilométrage.
- Notez chaque entretien : date, kilométrage, opérations parmi 19 (vidange, filtres, freins, pneus, courroie de distribution, contrôle technique…) ou vos propres mots, prix, garage ou fait vous-même, notes. L’historique est groupé par année avec son total, et un kilométrage plus élevé met celui de la voiture à jour.
- Gardez les références des pièces de votre voiture (marque, référence, notes, l’entretien où elles ont été posées) et touchez Acheter pour en chercher une chez Oscaro, ou Autodoc, Mister Auto, Amazon ou eBay, dans votre navigateur. Revizo ne gagne rien sur ces boutiques.
- Sauvegardez tout le garage dans un fichier et restaurez-le sur un autre téléphone.
- Thèmes clair et sombre, français et anglais, une courte présentation et un démarrage rapide pour ajouter votre première voiture.
- Si vous l’activez, Revizo cherche une nouvelle version sur GitHub une fois par jour et l’installe ; il ne contacte rien d’autre.
