# Kastideo pour iPhone et iPad — journal des versions

Versions envoyées à TestFlight avec les tags `vX.Y.Z-iosN` (le numéro X.Y.Z est celui de la version de référence).

## [1.19.24-ios57] - 2027-01-02

- **Recherche** : résultats rangés par type (Films, Séries, Direct, Mes vidéos) avec nombre et **Voir tout** ; sous chaque titre, type, année, qualité (4K, FHD, HDR…), langue (MULTI, VOSTFR, VF…) et catégorie du fournisseur, titre complet qui défile sur TV ; bouton **Rechercher** sur les écrans Direct, Films, Séries et Mes vidéos des TV (Android TV : ▲ depuis les catégories ou la première rangée) ; sur ordinateur, la recherche dans une catégorie porte sur tout l'écran.

## [1.19.23-ios56] - 2027-01-01

- **Chaînes du monde — Mes pays** : choisir les pays affichés (Réglages > Sources > Chaînes du monde > Mes pays, ou appui long / clic droit sur un pays ; appui long sur OK sur TV) ; mes pays en tête de la colonne par nombre de chaînes, les autres masqués, aussi dans les listes par catégorie et par langue ; bouton **Tous les pays** pour les revoir le temps d'une visite.

## [1.19.22-ios55] - 2026-12-14

- **Guide TV** : nouveau réglage **Chaînes à l'ouverture du guide** (Toutes les chaînes par défaut, Favoris ou Récents) ; sur iPhone/iPad le guide ne s'ouvre plus d'office sur les Favoris (souvent vides de programmes) ; bouton **Afficher toutes les chaînes** quand la sélection est vide.

## [1.19.21-ios54] - 2026-12-13

- **Réglages** : titres de rubriques mis en valeur partout (couleur d'accent, gras) et plus grands, désormais aussi sur iPhone, iPad et Apple TV (y compris la fiche d'une source et l'ajout de source) ; taille augmentée sur Mac, Windows, Linux et Android.

## [1.19.20-ios53] - 2026-12-13

- **Guide TV** : sans chaîne de direct dans l'abonnement (ou avec les seules Chaînes du monde comme source), « Toutes les chaînes » affiche les chaînes du monde ayant un programme, au lieu de « Aucune chaîne » ; sur Apple TV, le guide s'ouvre sur la rubrique 🌍 Chaînes du monde.

## [1.19.19-ios52] - 2026-12-13

- **Guide TV** :
  - Nouvelle section **Réglages > Guides TV**, aussi sur iPhone, iPad et Apple TV : état du guide de chaque source (programmes reçus, erreur, **Recharger**), **Fusionner avec un guide complémentaire** (xmltvfr.fr **France** par défaut, ou Complet, TNT, adresse personnelle).
  - Champ XMLTV des sources : menu **Choisir** (guide du fournisseur automatique, guides xmltvfr.fr, adresses personnelles mémorisées).
  - En cas d'échec, le dernier guide reçu est conservé (dans la limite des 14 jours du replay) et un bandeau du Guide TV indique la cause, avec **Réessayer**.
- **Chaînes du monde** (France, Belgique, Suisse, Luxembourg, Monaco) : programme TV via xmltvfr.fr (mêmes identifiants qu'iptv-org) ou via la même chaîne de l'abonnement ; **En ce moment / À suivre** dans la liste, **fiche du programme**, rubrique **🌍 Chaînes du monde** dans la grille du Guide TV.

## [1.19.18-ios51] - 2026-12-13

- YouTube : **Retirer de « Reprendre »** (appui long ou clic droit sur une vignette entamée) et bouton **Tout retirer** sur la rangée Reprendre ; les vidéos restent dans l'historique.

## [1.19.17-ios50] - 2026-12-12

- **YouTube « Pour vous », jalon 2** :
  - **Parce que vous avez regardé…** : jusqu'à 4 rangées de suggestions tirées des favoris et des vidéos vues à 70 % au moins (une par chaîne), une recherche par rangée et par jour, **uniquement avec votre propre clé d'API**.
  - **Chaînes à découvrir** : chaînes qui reviennent dans les tendances, thèmes et suggestions sans être suivies, avec bouton **Suivre**.
  - Gestes sur les vignettes du fil (appui long ou clic droit) : **Pas intéressé** et **Ne plus proposer cette chaîne** ; liste **Chaînes à ne plus proposer** avec **Réautoriser** dans Réglages > YouTube.

## [1.19.16-ios49] - 2026-12-12

- **YouTube : fil « Pour vous »**, nouvelle page d'ouverture de la section YouTube : **Reprendre** (vidéos entamées), **Nouveautés de mes chaînes** (3 dernières semaines, chaînes les plus regardées en tête, 3 vidéos au plus par chaîne), **Tendances** du pays et **rangées par thème** (Musique, Jeux vidéo, Actualité, Sport…) qui s'ordonnent selon vos habitudes ; menu pour masquer une rangée. Tout est calculé sur l'appareil, sans compte Google.
- Clé API : la vôtre si elle est saisie, sinon une clé partagée de Kastideo (secret GitHub `YOUTUBE_API_KEY`, facultatif) ; tendances et thèmes en cache 3 h (1 unité de quota par rangée). Réglage **Réinitialiser le fil « Pour vous »**.
- Sur téléphone, présentation de l'appli YouTube : grandes vignettes pleine largeur, titre sur deux lignes, chaîne et date dessous, zones tactiles d'au moins 44 points, onglets en pastilles défilantes, tirer pour actualiser.

## [1.19.15-ios48] - 2026-12-09

- Correction de la compilation (relais HLS : verrouillage compatible avec les tâches asynchrones).

## [1.19.14-ios47] - 2026-12-08

- **Pause et différé sur les directs HLS** (chaînes du monde et flux .m3u8 des abonnements) sur Mac, iPhone / iPad et Apple TV : le relais de flux sert désormais aussi les listes HLS en flux continu (meilleure qualité), que VLC peut mettre en pause et reprendre en différé (jusqu'à la durée réglée ; 1,5 Go au plus sur iPhone et Apple TV). Les flux en fragments MP4 ou chiffrés restent lus en direct, sans pause.
- Correction de la compilation iOS (accès au réglage Chaînes du monde depuis le choix de l'onglet au lancement).

## [1.19.13-ios46] - 2026-12-08

- **Écran au lancement** : Accueil, Direct, Films, Séries, Guide TV, **Mes vidéos**, **Chaînes du monde** ou YouTube (l'iPhone ne proposait pas Mes vidéos ni Monde ; Mac, Apple TV, Android et ordinateur n'avaient pas ce réglage).
- **Replay** : le guide XMLTV est complété par l'**archive du fournisseur** (Xtream get_simple_data_table) chaîne par chaîne, jusqu'à 14 jours ; nouvelle **page Replay** (chaîne → jour → programme) depuis l'accueil ; jours passés du guide complétés automatiquement ; pastille replay dans les listes iPhone.
- **Code PIN facultatif** des contenus adultes sur Mac, iPhone / iPad et Apple TV (même format qu'Android), demandé seulement pour activer l'affichage ; **Face ID / Touch ID** en option (iPhone, iPad, Mac).
- **YouTube** : bouton **Ajouter une chaîne (@nom ou lien)** ; sur iPhone, **Récupérer mes abonnements YouTube** avec le pas-à-pas Google Takeout (sans compte, aucun effet sur la publicité).
- **Accueil** : Mes vidéos et Chaînes du monde en tuiles larges moins hautes (icône et nom sur une ligne, infos dessous) sur iPhone et petits écrans Android.

## [1.19.12-ios45] - 2026-12-08

- **Chaînes du monde indépendantes des abonnements** : la chaîne se lit dans le **lecteur propre à l'écran Chaînes du monde** (plus de passage par le Direct de l'abonnement) ; le zapping reste dans la liste du Monde ; un enregistrement en cours sur l'abonnement ne bloque plus une chaîne du monde. Le Journal indique l'adresse réellement lue.
- **MultiVue** : les Chaînes du monde y sont proposées comme une source à part (jusqu'à 4 écrans), à côté de la chaîne de l'abonnement. Image dans l'image comme pour les autres chaînes.
- **Sans abonnement** (aucune source ou toutes désactivées) : l'écran de bienvenue propose **Chaînes du monde**.
- **Activer / désactiver une source d'un clic** sur toutes les versions : interrupteur dans la liste des sources ; une source désactivée est grisée avec l'étiquette « Désactivée », n'est plus actualisée, et ses favoris et récents sont masqués jusqu'à sa réactivation.

## [1.19.11-ios44] - 2026-12-08

- **Chaînes du monde (iptv-org)** : à activer dans Réglages > Contenu ; tuile à l'accueil. iPhone : liste des pays (drapeaux), catégories ou langues, puis chaînes ; iPad : deux colonnes. Test en ligne (nuit + appareil), hors ligne masquées, favoris du Direct.

## [1.19.9-ios42] - 2026-12-05

- Réglage **Forcer IPv4 pour joindre les fournisseurs** (Réglages > Application > Lecture).
- Chaîne refusée : 3 essais espacés (2, 5, 9 s). Message précis pour une erreur 520/5xx du fournisseur.
- Changement de réseau (Wi-Fi vers 4G/5G) qui coupe le direct : la chaîne est rouverte automatiquement.

## [1.19.6-ios41] - 2026-11-24

- **Fermeture de l'application** : le flux est fermé à l'arrêt de Kastideo (déjà le cas) et maintenant aussi dès qu'on quitte l'application avec une **chaîne en pause**, pour que le fournisseur libère la connexion même si l'application est ensuite fermée depuis le sélecteur d'apps (iOS n'exécute alors plus aucun code).

## [1.19.6-ios40] - 2026-11-24

- Correction : **revenir à l'Accueil arrête maintenant la lecture**. Auparavant, le son du dernier flux continuait derrière l'accueil (mini-lecteur) et la connexion restait ouverte chez le fournisseur, ce qui pouvait faire refuser les autres appareils (abonnement à une seule connexion). Un enregistrement en cours n'est pas interrompu.

## [1.19.6-ios39] - 2026-11-23

- Nouvelle section **Historiques** dans les Réglages : vider les récents, les vus et la reprise de lecture et l'historique YouTube, un par un ou tout d'un coup.

## [1.19.4-ios38] - 2026-11-20

- Correction de l'envoi à TestFlight : un avertissement d'Apple (« 1 warning ») ne fait plus échouer l'étape ; seul l'absence de « UPLOAD SUCCEEDED » est une erreur.

## [1.19.4-ios37] - 2026-11-18

- **Préparation de l'App Store** : bouton **Essayer la démo** à l'accueil (playlist de vidéos libres de droits, pour essayer sans abonnement et pour la revue Apple) ; liens de don (Ko-fi) retirés de l'application et de son aide ; nouveau workflow de captures d'écran Apple TV ; documents de soumission dans `docs/store/`.

## [1.19.4-ios36] - 2026-11-17

- Correction **YouTube** : la recherche (texte, tri, résultats, page) et l'onglet choisi sont conservés quand on revient de la lecture ; plus besoin de refaire la recherche.

## [1.19.3-ios35] - 2026-11-17

- Correction **YouTube** : en quittant une vidéo (bouton « Navigateur YouTube », changement de section ou fermeture), le son s'arrête réellement. Avant, la page pouvait continuer en arrière-plan et enchaîner la vidéo suivante en même temps que la nouvelle lecture.

## [1.19.2-ios34] - 2026-11-17

- **Bandeau « Mise à jour du catalogue »** : pendant la vérification ou le téléchargement des chaînes, films et séries d'un abonnement, et pendant le recalcul des listes après un changement de catégories ou l'affichage des contenus adultes, un bandeau s'affiche au premier plan pour indiquer que l'application n'est pas plantée. Le recalcul est décalé de 300 ms et regroupé quand les changements sont rapprochés.

## [1.19.0-ios33] - 2026-11-15

- **Aide traduite** en espagnol, allemand, italien et portugais (une seule version portugaise pour le Portugal et le Brésil), avec les images de l'aide dans chaque langue. L'aide suit la langue de l'interface ; anglais si elle n'est pas gérée.
- Correction : quelques liens de l'aide pointaient vers la mauvaise page.
- Page d'aide « Langue » mise à jour pour les six langues.

## [1.18.0-ios32] - 2026-11-15

- **Nouvelles langues** : espagnol, allemand, italien et portugais (Portugal et Brésil), en plus du français et de l'anglais. La langue suit celle de l'appareil (ou le réglage par app d'iOS) ; anglais si elle n'est pas gérée.
- Avertissement légal traduit dans toutes les langues. L'aide reste en français ou en anglais ; les noms de genres TMDB restent en anglais.

## [1.17.0-ios31] - 2026-11-14

- **Guide TV** : nouveau réglage « À l'ouverture du guide » (Réglages > Replay) : Maintenant, En haut de la liste ou Dernière position (catégorie et heure mémorisées).
- **Vu / non vu** : pastille sur les affiches des films et séries vus ; « Marquer comme vu / non vu » sur un film (fiche), un épisode (appui long) et pour toute une saison.
- **Envoyer vers l'Apple TV** (Réglages > Sauvegarde) : sources, favoris, catégories et réglages envoyés à l'Apple TV par le réseau local, avec le code affiché par le téléviseur.

## [1.17.0-ios30] - 2026-11-13

- **MultiVue en portrait** (iPad, iPhone) : quand la zone est plus haute que large, les écrans sont **empilés** (un au-dessus de l'autre, pleine largeur) au lieu d'être côte à côte ou en grille ; ils reprennent leur disposition en paysage. La disposition « Une grande + vignettes » ne change pas.

## [1.17.0-ios29] - 2026-11-13

- **TestFlight : « Quoi tester » automatique** — chaque build reçoit le texte de son entrée de ce journal (français et anglais), sans saisie dans App Store Connect.
- **Mode démonstration** (argument de lancement, invisible en usage normal) pour les captures d'écran automatiques iPhone 6,9" et iPad 13".

## [1.17.0-ios28] - 2026-11-13

- **Affichage Cinéma, bandeau « à la une »** : correction de la cause probable de son absence (iPhone et iPad) — le bandeau était attaché à une vue vide et ne se construisait jamais.

## [1.17.0-ios27] - 2026-11-13

- **Guide TV (iPad)** : à l'ouverture, la grille arrive **tout en haut** de la liste des chaînes (elle se centrait verticalement en allant à l'heure actuelle).

## [1.17.0-ios26] - 2026-11-13

*(ios25 n'a pas compilé : corrigé ici.)*

- **Affichage Cinéma, ordre des rangées** : la catégorie choisie comme **page de départ** (Films, Séries, Direct) passe en **première rangée** sous le bandeau.
- **Bandeau « à la une »** : il s'affiche maintenant dès que les derniers ajouts et la sélection de catégorie sont prêts, sans attendre les tendances TMDB (réseau), qui s'y ajoutent ensuite ; si le filtre de pays ne laisse rien, un bandeau générique est proposé.

## [1.17.0-ios24] - 2026-11-13

- **Direct, Films, Séries : changer de catégorie** — une **barre de catégories** (Toutes, Favoris, Récents, puis chaque catégorie) s'affiche en haut des listes, avec un bouton ▦ qui ouvre la **liste complète des catégories** (recherche, nombre de contenus). Le menu en haut à droite reste disponible.

## [1.17.0-ios23] - 2026-11-13

- **Lecteur, gestes** : double appui à gauche −10 s, à droite +30 s, au centre pause ; glisser verticalement à droite = volume, à gauche = luminosité ; glisser horizontalement = avancer / reculer (aperçu du temps) dans un film, **changer de chaîne** en direct.
- **Lecteur, direct** : **programme en cours** avec barre de progression et programme suivant sous le nom de la chaîne ; boutons **chaîne précédente / suivante** (dans la catégorie) ; « Dernière chaîne ».
- **Lecteur, menu ⋯** : **vitesse de lecture** (0,5× à 2×), **format de l'image** (ajuster, remplir l'écran, 16:9, 4:3), liste des **épisodes** d'une série.
- **Séries** : bouton **Suivant** et **enchaînement automatique** des épisodes (Réglages > Application > Lecture).

## [1.17.0-ios22] - 2026-11-13

- **Guide TV en grille, correction** : la grille défile de nouveau dans les deux sens (iPhone et iPad) ; la colonne des chaînes, la ligne des heures et le coin du jour restent visibles (suivi du défilement par l'API d'iOS 18, mesure de secours avant). Le titre de la page est compacté : plus d'espace vide entre « Guide TV » et la ligne des jours.

## [1.17.0-ios21] - 2026-11-13

- Essai raté de colonne fixe (grille immobile). Remplacé par ios22.

## [1.17.0-ios20] - 2026-11-12

- **Guide TV en grille**, comme sur Mac : la journée en ligne du temps horizontale, une ligne par chaîne, **colonne des chaînes** et **heures toujours visibles**, repère « maintenant », programme en cours en orange. **Pincement pour zoomer** l'échelle du temps (ou Menu > Échelle du temps), choix du jour et saut à l'heure, filtres **favoris / récents / thème / catégorie**, appui long sur un programme (regarder, revoir, me prévenir, favori). La vue **Créneaux** reste disponible (Menu > Présentation).
- **Mes vidéos** : **regroupement multi-critères** (Regrouper par : source, catégorie / dossier / album, type, année ou mois d'ajout, plusieurs à la fois) avec sections repliables ; le tri (récentes, taille, durée, nom…) s'applique dans chaque section.

## [1.17.0-ios19] - 2026-11-12

- **Catégories** : boutons **Tout désélectionner** et **Tout sélectionner** en tête de la liste (Réglages > Contenu > Catégories) pour ne garder que quelques catégories.
- **Lecteur** : bouton **haut-parleur** (coupure / rétablissement du son) avec **curseur de volume** dans la barre du bas ; pastille **infos du flux** en haut (couleur de réception, HD / 4K) qui ouvre résolution, débit, images par seconde, images perdues, coupures ; pour un film ou un épisode, **temps restant** et **heure de fin**.
- **Mes vidéos** : bouton **tri / filtres** — tri par nom (A→Z, Z→A), date, taille ou durée ; filtres par type, visionnage (non vues, en cours, vues, favoris) et source ; la date, la taille ou la durée s'affiche sous chaque vidéo selon le tri. Choix mémorisés. Aide mise à jour.

## [1.17.0-ios18] - 2026-11-12

- **Nouvel accueil**, dans l'esprit de la version de bureau : fond dégradé violet / magenta avec le gros logo flouté et transparent, titre et logo en haut, recherche, puis les grandes tuiles **Direct, Films, Séries, YouTube** et **Mes vidéos** (seulement si vous avez une galerie, un dossier ou un serveur) avec le nombre de contenus, et en dessous les petits boutons **Reprendre, Récents, Favoris, Guide TV, Enregistrements** (avec pastilles).
- **Reprendre, Récents, Favoris** : chacun ouvre une page en grille ; retrait par appui long ou **Sélectionner**, **Tout vider**, et **Annuler** juste après (le retrait d'un élément était impossible depuis l'accueil).
- **Barre du bas simplifiée** : plus de Direct / Films / Séries / YouTube (tout passe par l'accueil) ; **Accueil**, **Contenu** (sources, galerie, catégories, TMDB, YouTube, iCloud, sauvegarde), **Application** (lecture, MultiVue, enregistrements, replay, Cinéma, apparence, à propos) et **Aide**. Le bouton « Autre » disparaît.
- **Aide** intégrée : pages iPhone / iPad (dont iCloud) en tête, puis le guide complet, avec recherche. Les images du guide n'y sont pas encore affichées.

## [1.17.0-ios17] - 2026-11-12

- Correction de compilation de la synchronisation iCloud. Même contenu que 1.17.0-ios16.

## [1.17.0-ios16] - 2026-11-12

- **Synchronisation iCloud revue** : elle passe maintenant par un **dossier de votre iCloud Drive** (Réglages > iCloud > Dossier de synchronisation), le même que sur le Mac, au lieu du Trousseau iCloud. Les iPhone, iPad et Mac se synchronisent entre eux (sources, favoris, historique, catégories, réglages, reprise de lecture, fiches). Les **mots de passe** et la clé TMDB sont **chiffrés** par une phrase secrète (la même sur chaque appareil). Réglages d'affichage propres à chaque plateforme gardés séparément.
- Le moteur est partagé avec le Mac (`App/Sources/CloudSync.swift`).

## [1.17.0-ios15] - 2026-11-12

- **Synchronisation iCloud** (Réglages > iCloud, désactivée par défaut) : retrouvez sur tous vos iPhone et iPad vos **sources** (Xtream, M3U par adresse, Jellyfin, Emby, Plex), **favoris**, **historique**, **catégories** (ordre, masquages, renommages) et **réglages d'affichage**, la **reprise de lecture** (positions et contenus vus), les **fiches corrigées** et la **clé TMDB**, et — au choix — les **mots de passe des sources**.
- Passe par le Trousseau iCloud (chiffré de bout en bout, sans capacité iCloud à activer) : il doit être activé sur chaque appareil. La modification la plus récente l'emporte ; première synchronisation : les listes sont réunies. Choix des éléments, « Synchroniser maintenant », date de dernière synchronisation, effacement des données iCloud.
- Dossiers, fichiers M3U et galerie restent propres à chaque appareil. Synchro automatique toutes les 30 secondes, au retour dans l'app et à sa mise en arrière-plan. Le Mac suivra dans une prochaine version.

## [1.17.0-ios14] - 2026-11-12

- Correction de compilation (accessibilité de `SourceKind.isLocalFiles`). Même contenu que 1.17.0-ios13.

## [1.17.0-ios13] - 2026-11-12

- **Vidéos locales** : nouvelle source « Galerie de l'iPhone » (Réglages > Ajouter les vidéos de la galerie, ou Ajouter une source). Toutes les vidéos ou certains albums ; elles apparaissent dans Films sous « Mes vidéos » avec leur miniature, triées par date de prise de vue. Un film nommé correctement (titre exact) reçoit une fiche TMDB, les vidéos de la caméra n'en cherchent pas.
- **Accès limité** respecté (seules les photos et vidéos autorisées apparaissent, bouton « Choisir d'autres vidéos… »), accès refusé expliqué avec raccourci vers les réglages de l'iPhone. Vidéos iCloud téléchargées avant la lecture ; ralentis convertis pour la lecture. Réglage « Actualiser à l'ouverture de l'app ».
- Les fiches TMDB des dossiers de vidéos fonctionnent maintenant aussi sur iPhone / iPad.
- Core : nouveau type de source `gallery` (Mac et Windows/Linux ne le proposent pas).

## [1.17.0-ios12] - 2026-11-12

- **Fiches TMDB** (comme sur Mac) : la fiche d'un film ou d'une série affiche l'affiche HD, le titre traduit, le résumé, les genres, la note, la durée, les réalisateurs, la **distribution avec photos** et la bande-annonce. Réglages > Fiches des films et séries : clé TMDB (facultative, vérifiée à l'enregistrement).
- **Corriger la fiche…** (fiche d'un film ou d'une série) : numéro ou adresse TMDB, recherche par titre, ou titre / année / affiche / résumé saisis à la main ; retirer la correction ; liste des fiches corrigées dans Réglages (elles voyagent dans la sauvegarde et se relisent à l'importation).
- **Tendances de la semaine (TMDB)** dans le bandeau « à la une » de Films et Séries : les titres en tendance qui sont dans votre catalogue (réglable dans Affichage Cinéma).
- La logique des fiches est partagée avec le Mac (`App/Sources/MediaInfo.swift` ; les vues Mac sont dans `Views/MediaInfoViews.swift`).

## [1.17.0-ios11] - 2026-11-12

- **Modifier une source** : Réglages > Sources, toucher une source (ou balayer > Modifier) — nom, adresse, identifiants (mot de passe ou jeton vide = conservé), guide TV, dossiers ; test de connexion Xtream ; tous les types (Xtream, M3U, Jellyfin, Emby, Plex, dossiers, fichier M3U).

## [1.17.0-ios10] - 2026-11-12

- **MultiVue** (iPhone et iPad) : 2 à 4 chaînes en même temps, une source réservée par écran, dispositions côte à côte / empilé / grille / une grande + vignettes déplaçables (accrochées aux coins, taille réglable), son sur l'écran actif, choix de chaîne par favoris, récents et catégories de la source. Boutons dans Direct et dans le lecteur ; Réglages > MultiVue : connexions de chaque abonnement.
- La logique de la MultiVue est partagée avec le Mac (`App/Sources/MultiViewModel.swift`, déplacée hors de `MultiView.swift`).

## [1.17.0-ios9] - 2026-11-11

- **Téléchargements en file d'attente** : un seul téléchargement à la fois (une série ou une saison s'enchaîne épisode après épisode), au lieu de tous en même temps qui coupaient la connexion unique de l'abonnement. Les suivants affichent « En attente ».

## [1.17.0-ios8] - 2026-11-11

- **YouTube** : onglet (et tuile de l'Accueil) avec chaînes suivies (liens, @pseudo, flux RSS), recherche avec votre clé API Google, liens de vidéos et de playlists, « À regarder plus tard », favoris, historique, reprise de lecture, import Google Takeout. Lecteur officiel de YouTube (mode confidentialité avancée) en plein écran. Réglages > YouTube : clé API, enchaînement, répétition, sans le son.
- Le code YouTube est maintenant partagé avec le Mac (`App/Sources/YouTube.swift`).

## [1.17.0-ios7] - 2026-11-11

- Correction de compilation (nom des enregistrements). Même contenu que 1.17.0-ios6.

## [1.17.0-ios6] - 2026-11-11

- **Enregistrer le direct** : bouton rond rouge du lecteur (arrêt automatique réglable) ; fichiers .ts dans Fichiers > Kastideo > Enregistrements (lecture, partage, suppression).
- **Téléchargements** de films et d'épisodes (fiche, « Télécharger la saison », appui long sur un épisode) : continuent application fermée, pause / reprise, notification à la fin ; dossier Fichiers > Kastideo > Téléchargements.
- **Direct en différé** : pause du direct, −10 s / +30 s, ligne de temps, vitesse de rattrapage, « Retour au direct » ; réglages de durée et de vitesse.
- **Alertes de programmes** : mot-clé, thème sur les chaînes favorites, « Me prévenir au début » ; notifications locales programmées à l'avance (48 h), reçues application fermée ; un toucher ouvre la chaîne.
- **Mes vidéos** : ajout de serveurs Jellyfin, Emby, Plex et de dossiers (iPhone, iCloud Drive, clé USB, NAS) ; sélecteur Tout / IPTV / Mes vidéos dans Films et Séries.
- Le dossier de l'application est visible dans l'app Fichiers.

## [1.17.0-ios5] - 2026-11-11

- **Gérer les catégories** (Réglages) : ordre par glisser-déposer, masquer, renommer, masquer par mot-clé, tri A→Z, réinitialiser ; **Pays et langues** pour l'affichage Cinéma.
- **Ordre des chaînes** d'une catégorie : Direct en liste > catégorie > « Réordonner les chaînes… » (glisser, A→Z, par numéro).
- **Modifier une chaîne** (appui long) : nom, numéro, logo (adresse ou photo), thème, chaîne du guide TV.
- **Apparence** : couleur d'accent, taille des affiches, densité des listes, affichage par défaut de Direct, Films et Séries.
- **Départ** : onglet au lancement, page de départ de Direct, Films et Séries.
- **Abonnements** : choix de la source affichée, fusion des doublons entre comptes, diagnostic d'une source.

## [1.17.0-ios4] - 2026-11-11

- **Direct** : le bouton en haut à gauche change l'affichage — Liste, **Cinéma** (bandeau « à la une », rangées « en ce moment » par thème, « À revoir », récents, favoris, rangées par catégorie), **Thèmes** (en ce moment, ce soir, toutes les chaînes, disciplines du sport) et **Guide TV** (jour et heure au choix, programme en cours et suivant, fiche du programme).
- **Replay** des chaînes à archive (↺) : « Revoir » depuis la fiche d'un programme ou par appui long, « Retour au direct » dans le lecteur, retour automatique à la fin. Réglages > Replay : jours passés, correction de l'heure.
- **Films et Séries** : affichage Cinéma (bandeau qui défile, reprise, récents, favoris, rangées par catégorie, filtre par pays) ou Grille. Réglages > Affichage Cinéma.
- Appui long sur une chaîne : favori, thème de la chaîne, version (qualité), replay.

## [1.17.0-ios3] - 2026-11-10

- Envoi à TestFlight : compilation avec Xcode 26 (SDK iOS 26), désormais exigé par Apple. Même contenu que 1.17.0-ios1.

## [1.17.0-ios2] - 2026-11-10

- Correction de compilation (document de configuration). Même contenu que 1.17.0-ios1.

## [1.17.0-ios1] - 2026-11-09

- **Première version iPhone et iPad (iOS 17 ou plus récent), via TestFlight.** Application native SwiftUI avec le même moteur de lecture VLC que le Mac : accueil (reprendre la lecture, favoris, récents), direct avec programme en cours, films et séries avec fiches, saisons et épisodes, lecteur plein écran (pistes audio, sous-titres, déplacement), mini-lecteur, son en arrière-plan, AirPlay, import et export de la configuration (même fichier que sur les autres versions), avertissement légal, journal de lecture partageable.
- Pas encore : enregistrement, guide en grille, thèmes, MultiVue, image dans l'image, YouTube, Cast. Apple TV viendra ensuite.
