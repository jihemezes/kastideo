# Kastideo pour Windows et Linux — journal des versions

Préversions publiées sur GitHub avec les tags `vX.Y.Z-desktopN` (le numéro X.Y.Z est celui de la version Mac de référence).

## [1.19.30-desktop30 / android70] - 2027-01-02

- **Android TV** : « Reprendre la lecture » (accueil et écrans Films / Séries) — appui long sur OK ou touche Menu sur un contenu : Reprendre, Retirer de la rangée, Vider la rangée, sans marquer comme vu.

## [1.19.29-desktop29 / android69] - 2027-01-02

- **Clavier Kastideo (TV)** : bouton « Clavier Kastideo » dans la fenêtre de saisie Android pour les boîtiers dont le clavier ne s'affiche pas — clavier à l'écran parcouru aux flèches, majuscules, accents, chiffres et symboles, raccourcis 4K / FHD / HD / HDR / VF / VOSTFR / MULTI / VO dans les recherches, résultats mis à jour à chaque lettre, Menu efface une lettre ; disposition ABC ou AZERTY dans Réglages > Style d'affichage. Partout sur TV : recherches, Films, Séries, réglages (adresses, identifiants, clé TMDB).

## [1.19.28-desktop28 / android68] - 2027-01-02

- **Android TV** : la saisie (recherche de l'accueil, de Films, Séries, Direct, Mes vidéos et champs des réglages) s'ouvre dans une fenêtre Android native avec le clavier virtuel du boîtier — le clavier ne s'ouvrait toujours pas sur certains boîtiers avec la ligne de saisie de Kastideo.

## [1.19.27-desktop27 / android67] - 2027-01-02

- **Android TV** : le clavier virtuel s'ouvre maintenant vraiment dans la recherche et les autres champs de saisie (ouverture forcée côté Android : la télécommande était prise pour un clavier physique) ; OK dans la ligne active le rouvre.
- **Téléphone Android** : bandeau « nouvelle version » plus étroit, message sur plusieurs lignes et boutons Plus tard / Voir en dessous (il débordait de l'écran) ; boutons Favoris, Récents, Guide TV… de l'accueil plus opaques et plus lisibles ; l'appui long sur un film de « Reprendre la lecture » ouvre bien le menu (Retirer, Vider) — l'infobulle captait l'appui long.

## [1.19.25-desktop26 / android66] - 2027-01-02

- **Android TV** : OK sur la ligne de recherche ouvre enfin le clavier virtuel (aussi dans les autres champs de saisie TV) ; bouton **micro** à droite de la ligne pour la dictée sur les boîtiers qui en ont une (masqué sinon) ; touche Recherche / micro de la télécommande prise en charge quand le boîtier la laisse à l'appli ; **recherches récentes** sous la ligne (OK relance, Menu retire, Effacer l'historique).

## [1.19.24-desktop25 / android65] - 2027-01-02

- **Recherche** : résultats rangés par type (Films, Séries, Direct, Mes vidéos) avec nombre et **Voir tout** ; sous chaque titre, type, année, qualité (4K, FHD, HDR…), langue (MULTI, VOSTFR, VF…) et catégorie du fournisseur, titre complet qui défile sur TV ; bouton **Rechercher** sur les écrans Direct, Films, Séries et Mes vidéos des TV (Android TV : ▲ depuis les catégories ou la première rangée) ; sur ordinateur, la recherche dans une catégorie porte sur tout l'écran.

## [1.19.23-desktop24 / android64] - 2027-01-02

- **Séries sans clé TMDB** : une série restée sans épisodes (premier chargement échoué ou trop tôt, au survol dans le Cinéma) est rechargée à l'ouverture de ses épisodes, au lieu de rester vide jusqu'au redémarrage ; sur Android TV, OK relance le chargement. Une fiche mal formée n'empêche plus la liste des épisodes. Le Journal indique si le fournisseur n'a renvoyé aucun épisode ou pas d'identifiant de série.

## [1.19.23-desktop23 / android63] - 2027-01-01

- **Envoyer ma configuration à une TV** (Réglages > Sauvegarde, téléphone et ordinateur) : sources avec mots de passe et réglages envoyés à l'écran « Ajouter une source avec mon téléphone » d'une Android TV (adresse + code) ; la télévision fusionne sans rien effacer (favoris, catégories et présentation inchangés).
- Aide de connexion Android TV : même bande Wi-Fi (2,4 ou 5 GHz).

## [1.19.23-desktop22 / android62] - 2027-01-01

- **Chaînes du monde — Mes pays** : choisir les pays affichés (Réglages > Sources > Chaînes du monde > Mes pays, ou appui long / clic droit sur un pays ; appui long sur OK sur TV) ; mes pays en tête de la colonne par nombre de chaînes, les autres masqués, aussi dans les listes par catégorie et par langue ; bouton **Tous les pays** pour les revoir le temps d'une visite.

## [1.19.22-android61] - 2027-01-01

- **Android TV — ajout d'une source avec le téléphone** : choix de l'adresse de la télévision plus fiable (Wi-Fi et Ethernet d'abord ; VPN, données mobiles, interfaces virtuelles écartés), toutes les adresses possibles avec ◀ ▶ (QR code mis à jour), aide de connexion (même Wi-Fi, données mobiles et VPN coupés, réseau invité, isolation Wi-Fi) avec ▼ ou seule au bout de 40 s sans visite, adresses et interfaces notées dans le Journal.

## [1.19.22-desktop21 / android60] - 2026-12-14

- **Guide TV** : nouveau réglage **Chaînes à l'ouverture du guide** (Toutes les chaînes par défaut, Favoris ou Récents) ; sur iPhone/iPad le guide ne s'ouvre plus d'office sur les Favoris (souvent vides de programmes) ; bouton **Afficher toutes les chaînes** quand la sélection est vide.

## [1.19.21-desktop20 / android59] - 2026-12-13

- **Réglages** : titres de rubriques mis en valeur partout (couleur d'accent, gras) et plus grands, désormais aussi sur iPhone, iPad et Apple TV (y compris la fiche d'une source et l'ajout de source) ; taille augmentée sur Mac, Windows, Linux et Android.

## [1.19.20-desktop19 / android58] - 2026-12-13

- **Guide TV** : sans chaîne de direct dans l'abonnement (ou avec les seules Chaînes du monde comme source), « Toutes les chaînes » affiche les chaînes du monde ayant un programme, au lieu de « Aucune chaîne » ; sur Apple TV, le guide s'ouvre sur la rubrique 🌍 Chaînes du monde.

## [1.19.19-desktop18 / android57] - 2026-12-13

- **Guide TV** :
  - Nouvelle section **Réglages > Guides TV**, aussi sur iPhone, iPad et Apple TV : état du guide de chaque source (programmes reçus, erreur, **Recharger**), **Fusionner avec un guide complémentaire** (xmltvfr.fr **France** par défaut, ou Complet, TNT, adresse personnelle).
  - Champ XMLTV des sources : menu **Choisir** (guide du fournisseur automatique, guides xmltvfr.fr, adresses personnelles mémorisées).
  - En cas d'échec, le dernier guide reçu est conservé (dans la limite des 14 jours du replay) et un bandeau du Guide TV indique la cause, avec **Réessayer**.
- **Chaînes du monde** (France, Belgique, Suisse, Luxembourg, Monaco) : programme TV via xmltvfr.fr (mêmes identifiants qu'iptv-org) ou via la même chaîne de l'abonnement ; **En ce moment / À suivre** dans la liste, **fiche du programme**, rubrique **🌍 Chaînes du monde** dans la grille du Guide TV.

## [1.19.18-android56] - 2026-12-13

- Compilation Android : le miroir de Maven Central ne remplace plus le Gradle Plugin Portal implicite (plugin kotlin-dsl introuvable dans android55) et n'est ajouté qu'aux listes de dépôts déjà renseignées. Contenu identique à android53.

## [1.19.18-android55] - 2026-12-13

- Compilation Android : le miroir de Maven Central respecte les builds qui imposent leurs dépôts dans les settings (erreur « prefer settings repositories » d'android54). Contenu identique à android53.

## [1.19.18-android54] - 2026-12-13

- Compilation Android : Gradle passe d'abord par le miroir Google de Maven Central (script .github/gradle/maven-mirror.gradle) et garde son cache entre deux builds, pour éviter les erreurs « 429 Too Many Requests ». Contenu identique à android53.

## [1.19.18-desktop17 / android53] - 2026-12-13

- YouTube : **Retirer de « Reprendre »** (appui long ou clic droit sur une vignette entamée) et bouton **Tout retirer** sur la rangée Reprendre ; les vidéos restent dans l'historique.

## [1.19.17-desktop16 / android52] - 2026-12-12

- **YouTube « Pour vous », jalon 2** :
  - **Parce que vous avez regardé…** : jusqu'à 4 rangées de suggestions tirées des favoris et des vidéos vues à 70 % au moins (une par chaîne), une recherche par rangée et par jour, **uniquement avec votre propre clé d'API**.
  - **Chaînes à découvrir** : chaînes qui reviennent dans les tendances, thèmes et suggestions sans être suivies, avec bouton **Suivre**.
  - Gestes sur les vignettes du fil (appui long ou clic droit) : **Pas intéressé** et **Ne plus proposer cette chaîne** ; liste **Chaînes à ne plus proposer** avec **Réautoriser** dans Réglages > YouTube.

## [1.19.16-desktop15] - 2026-12-12

- Compilation Windows : installation d'unzip sur le runner GitHub (absent de la nouvelle image windows-latest). Contenu identique à desktop14.

## [1.19.16-desktop14 / android51] - 2026-12-12

- **YouTube : fil « Pour vous »**, nouvelle page d'ouverture de la section YouTube : **Reprendre** (vidéos entamées), **Nouveautés de mes chaînes** (3 dernières semaines, chaînes les plus regardées en tête, 3 vidéos au plus par chaîne), **Tendances** du pays et **rangées par thème** (Musique, Jeux vidéo, Actualité, Sport…) qui s'ordonnent selon vos habitudes ; menu pour masquer une rangée. Tout est calculé sur l'appareil, sans compte Google.
- Clé API : la vôtre si elle est saisie, sinon une clé partagée de Kastideo (secret GitHub `YOUTUBE_API_KEY`, facultatif) ; tendances et thèmes en cache 3 h (1 unité de quota par rangée). Réglage **Réinitialiser le fil « Pour vous »**.
- Sur téléphone, présentation de l'appli YouTube : grandes vignettes pleine largeur, titre sur deux lignes, chaîne et date dessous, zones tactiles d'au moins 44 points, onglets en pastilles défilantes, tirer pour actualiser.

## [1.19.15-desktop13 / android50] - 2026-12-09

- **Plein écran / mode cinéma dans Chaînes du monde** : les boutons du lecteur (et double-clic, F11) agrandissent maintenant le lecteur du Monde à tout l'écran ; Échap revient à la liste.
- **Sortie du plein écran** (Linux, Windows) : Échap, le bouton du mode cinéma ou la fermeture du lecteur font aussi quitter le plein écran de la fenêtre, qui retrouve sa taille.
- Entrée **Chaînes du monde** dans la barre latérale (quand la source est activée).

## [1.19.13-android49 / desktop12] - 2026-12-08

- **Écran au lancement** : Accueil, Direct, Films, Séries, Guide TV, **Mes vidéos**, **Chaînes du monde** ou YouTube (l'iPhone ne proposait pas Mes vidéos ni Monde ; Mac, Apple TV, Android et ordinateur n'avaient pas ce réglage).
- **Replay** : le guide XMLTV est complété par l'**archive du fournisseur** (Xtream get_simple_data_table) chaîne par chaîne, jusqu'à 14 jours ; nouvelle **page Replay** (chaîne → jour → programme) depuis l'accueil ; jours passés du guide complétés automatiquement ; pastille replay dans les listes iPhone.
- **Code PIN facultatif** des contenus adultes sur Mac, iPhone / iPad et Apple TV (même format qu'Android), demandé seulement pour activer l'affichage ; **Face ID / Touch ID** en option (iPhone, iPad, Mac).
- **YouTube** : bouton **Ajouter une chaîne (@nom ou lien)** ; sur iPhone, **Récupérer mes abonnements YouTube** avec le pas-à-pas Google Takeout (sans compte, aucun effet sur la publicité).
- **Accueil** : Mes vidéos et Chaînes du monde en tuiles larges moins hautes (icône et nom sur une ligne, infos dessous) sur iPhone et petits écrans Android.

## [1.19.12-android48 / desktop11] - 2026-12-08

- **Chaînes du monde indépendantes des abonnements** : la chaîne se lit dans le **lecteur propre à l'écran Chaînes du monde** (plus de passage par le Direct de l'abonnement) ; le zapping reste dans la liste du Monde ; un enregistrement en cours sur l'abonnement ne bloque plus une chaîne du monde. Le Journal indique l'adresse réellement lue.
- **MultiVue** : les Chaînes du monde y sont proposées comme une source à part (jusqu'à 4 écrans), à côté de la chaîne de l'abonnement. Image dans l'image comme pour les autres chaînes.
- **Sans abonnement** (aucune source ou toutes désactivées) : l'écran de bienvenue propose **Chaînes du monde**.
- **Activer / désactiver une source d'un clic** sur toutes les versions : interrupteur dans la liste des sources ; une source désactivée est grisée avec l'étiquette « Désactivée », n'est plus actualisée, et ses favoris et récents sont masqués jusqu'à sa réactivation.

## [1.19.11-android47 / desktop10] - 2026-12-07

**Chaînes du monde (iptv-org)** — Windows, Linux, Android téléphone et Android TV :

- Nouvelle source à activer dans **Réglages > Sources** : des milliers de chaînes gratuites du monde entier tirées de la base libre iptv-org (même liste que TV Garden). Quand elle est activée, la tuile **Chaînes du monde** apparaît sur l'accueil (téléphone : aussi dans l'onglet Plus ; TV : 5e tuile).
- Écran façon TV Garden : pays avec drapeaux (France par défaut), catégories traduites, langues, favoris, recherche dans tous les pays, pastilles de catégorie par pays. Écran dédié à la télécommande sur Android TV (appui long sur OK : favori).
- **En ligne / hors ligne** : liste testée chaque nuit par GitHub Actions (nouveau workflow `world-data.yml`, branche `world-data`), plus test des chaînes affichées depuis l'appareil (gardé 24 h) ; hors ligne masquées par défaut (« Hors ligne aussi » pour les voir), pastille verte / grise / orange.
- Étoile : la chaîne rejoint les **favoris du Direct**. Logos iptv-org. Contenus adultes selon le réglage existant.
- Secours : si la liste préparée est injoignable, elle est construite directement depuis l'API iptv-org (sans état en ligne). Cache 24 h.
- Aide (6 langues) : nouvelle page « Chaînes du monde ».

## [1.19.10-android46] - 2026-12-06

Correctifs smartphone (captures de l'utilisateur) :

- **Bandeau « Nouvelle version »** : posé au-dessus de la barre d'onglets, à la largeur de l'écran, texte sur deux lignes au besoin (il était coupé à gauche).
- **Petite vidéo (portrait)** : barre du direct différé compacte (curseur, heure, vitesse, bouton « retour au direct » en icône) au lieu de « Rattraper » et « Retour au direct » qui débordaient ; barre de contrôles réduite (lecture, chaîne précédente/suivante, enregistrer, son, options, Cast, plein écran). Arrêt, image dans l'image et MultiVue restent dans la barre en paysage et le mini-lecteur.
- **Accueil** : « Offrir un café » et le numéro de version ne recouvrent plus « Favoris / Récents » ; ils sont en bas de la page.

## [1.19.10-android45] - 2026-12-06

Correctifs de la **version smartphone Android** :

- **Fenêtre de mise à jour** (et les autres boîtes de dialogue : Nouveautés, légendes, sources, planification, enregistrements…) : largeur limitée à l'écran, plus de contenu coupé sur téléphone.
- **Barre de contrôles du lecteur** adaptée au smartphone : gros boutons sur deux lignes (lecture/pause, chaîne ou épisode suivant, ±10/30 s, enregistrer, arrêt ; son, options, Cast, image dans l'image, MultiVue) et un **bouton plein écran orange bien visible** ; auparavant la barre de bureau débordait et le bouton était hors de l'écran.

## [1.19.10-android44] - 2026-12-06

Jalon 3 de la **version smartphone Android** : finitions des écrans étroits.

- **Réglages** : Guide TV (boutons « Journal » et « Recharger » qui passent à la ligne), Cast (les trois listes s'empilent sous leur titre, pleine largeur), Sources (boutons de chaque source sous son nom, « Ajouter une source » / « Ajouter les vidéos de la galerie » qui passent à la ligne), À propos (liens).
- **Accueil** : titre « Kastideo » qui ne se coupe plus (boutons Aide / Journal / Réglages au-dessus), carte « En cours de lecture » et carte « Aucune source » avec boutons sous le texte.
- **Fiches** (films, séries) : marges réduites, affiche et titre plus petits, barre des épisodes qui passe à la ligne, vignettes d'épisodes réduites.
- **Guide TV** : commandes sur plusieurs lignes ; la grille horaire défile horizontalement (chaînes figées par leur logo en tête de ligne) au lieu de déborder.

## [1.19.10-android43] - 2026-12-06

Jalon 2 de la **version smartphone Android** :

- **Lecture en arrière-plan** (téléphone et tablette) : service Android au premier plan avec **notification** (pause/lecture, arrêter) ; la chaîne ou le film continue quand l'écran s'éteint ou qu'on change d'application. Réglage « Continuer la lecture en arrière-plan » (activé par défaut) ; désactivé, la lecture se met en pause en quittant l'application.
- **Image dans l'image** : quitter l'application pendant une lecture ouvre une petite fenêtre vidéo flottante ; bouton ⧉ dans la barre du lecteur pour l'ouvrir à la main ; réglage « Image dans l'image ».
- **Mini-lecteur** (smartphone) au-dessus de la barre d'onglets quand une lecture est en cours et que son lecteur n'est pas à l'écran : appui = rouvrir, boutons pause et arrêt.
- Suite prévue : finitions du design inspirées de l'appli iPhone, autres écrans étroits (catalogue, fiches, guide).

## [1.19.10-android42] - 2026-12-06

Premier jalon de la **version smartphone Android** (l'affichage Android TV/tablette ne convenait pas sur un petit écran) :

- **Barre d'onglets en bas** sur smartphone (écran de moins de 600 points) : Accueil, Direct, Films, Séries, Plus (Favoris, Récents, Guide TV, MultiVue, YouTube, Enregistrements, Mes vidéos, Réglages, Aide). Masquée en plein écran du lecteur.
- **Réglages en pleine page** sur écran étroit ; les lignes « libellé + contrôle » s'empilent (fini le texte écrit lettre par lettre), sélecteurs réduits à la largeur de l'écran, catégories (recherche, tout sélectionner) adaptées.
- **Plein écran du lecteur** sur téléphone : le bouton passe l'écran en paysage sans barres du système ; second appui = portrait ; le retour du lecteur rétablit tout.
- **« Aucune source / Ajouter une source » au démarrage** : n'apparaît plus tant que la liste des sources n'est pas lue (toutes versions Flutter ; sur Android TV, le curseur n'est plus placé trop tôt sur Réglages).
- Suite prévue : mini-lecteur et lecture en arrière-plan, image dans l'image, finitions du design inspirées de l'appli iPhone.

## [1.19.9-desktop9 / android41] - 2026-12-05

- Réglage **Forcer IPv4 pour joindre les fournisseurs** (Réglages > Lecture, et menu Réglages d'Android TV) : listes, relais, téléchargements, enregistrements et guide se connectent uniquement en IPv4 (erreur 520 en IPv6, réseau mobile). La lecture directe d'un film sans relais n'est pas concernée.

## [1.19.8-desktop8] - 2026-11-25

- **Réglages** (Windows, Linux, Android, Mac compatible) : les titres de rubriques (Langue, Lecture, Thème, Taille des éléments, Page de départ, Replay…) s'affichent en **couleur d'accent** et en gras.

## [1.19.7-android39] - 2026-11-24

- **Android TV, titres trop longs** : quand le nom d'un bouton ou d'une ligne ne tient pas (accueil, Cinéma, panneaux et Réglages, guide TV, fiches, épisodes), le texte **défile** dans le bouton dès qu'il est sélectionné, au lieu d'être coupé. La taille des boutons ne change pas ; hors sélection le texte reste tronqué (…).

## [1.19.7-android38] - 2026-11-24

- **Bandeau « Mise à jour du catalogue »** (Android TV et tous les appareils) : il apparaissait après la fin du chargement et pouvait ne pas disparaître. À la fin d'une actualisation, le recalcul des listes est maintenant annoncé avant que « chargement » ne soit retiré : le bandeau reste affiché pendant le calcul sans trou, puis disparaît dès qu'il est terminé, même si le calcul échoue. Plusieurs actualisations rapprochées partagent un seul recalcul.

## [1.19.6-android37] - 2026-11-23

- **Android TV, « Ajouter une source avec mon téléphone »** : le code à saisir sortait de l'écran sur une vraie télévision (QR code trop grand, texte coupé, aide de bas d'écran superposée). Le QR code s'adapte à la hauteur disponible et le texte à droite se réduit pour rester entièrement visible, code compris.

## [1.19.6-android36] - 2026-11-23

- **Android TV, mode Cinéma : « Voir tout »**. Chaque rangée (Reprendre la lecture, Favoris, Récents, catégories) commence et finit par une vignette **Voir tout (N)** : OK ouvre tous les contenus de la rangée en grille défilante, avec un **tri** (ordre du fournisseur, A à Z, ajout récent, année ; ▲ depuis la première ligne). Retour revient à la rangée, et à la grille depuis une fiche ou un lecteur. Au-delà de 25 catégories, une dernière rangée **Toutes les catégories** permet d'ouvrir les autres.
- **Android TV, Historiques** : la ligne « Historique YouTube » n'apparaît plus (pas de lecteur YouTube sur TV).

## [1.19.6-android35] - 2026-11-22

- **Historiques** : nouvelle section dans les Réglages (sur Android TV : Réglages > **Historiques**) pour vider, après confirmation, les **Récents**, les **Vus et la reprise de lecture** (marques « vu » et positions) et l'**historique YouTube**, un par un ou avec **Tout effacer**. Les favoris, les sources et les réglages ne sont pas touchés. Remplace le bouton « Effacer les récents » de Windows / Linux / Android. Version de référence 1.19.6.

## [1.19.5-android34] - 2026-11-22

- **Android TV, listes des Réglages** : la liste commence maintenant à défiler dès que la sélection atteint le milieu de l'écran, y compris pour les dernières lignes (une marge basse égale à la moitié de la liste les laisse venir au milieu). La dernière ligne n'est plus masquée par le bandeau d'aide en bas de l'écran. Même principe pour les menus à une colonne (Catégories de MultiVue, etc.) et pour la liste des épisodes d'une série. Hauteur de ligne fixe, défilement plus régulier.

## [1.19.5-android33] - 2026-11-22

- **Android TV, Catégories** : afficher ou masquer une catégorie (ou tout afficher / tout masquer, monter, descendre) ne déclenche plus le recalcul immédiat des listes, très long sur un gros catalogue. Les choix sont enregistrés tout de suite et le recalcul n'a lieu qu'une fois, à la sortie du menu Catégories, comme sur Apple TV. Un rappel s'affiche en bas du menu.

## [1.19.5-android32] - 2026-11-22

- **Android TV** : l'élément sélectionné (épisodes, en-tête de saison, lignes des réglages) grossissait trop et ses extrémités gauche et droite sortaient de l'affichage. L'agrandissement est maintenant proportionné à la largeur de l'élément, qui reste entièrement visible.

## [1.19.5-android31] - 2026-11-22

- **Android TV, Séries** : la liste des épisodes défile désormais avec la sélection (elle sortait de l'écran en bas), les boutons sont moins larges. Nouveau **téléchargement** : icône sur chaque épisode (▶ puis OK) et bouton **Télécharger la saison** dans l'en-tête (▲ depuis le premier épisode ; ◀ ▶ y changent de saison). Contient android29 et android30.

## [1.19.5-android30] - 2026-11-22

- **Android TV** : les réglages en panneaux s'affichaient mal à partir du 3e niveau (par exemple Sources > une source > Connexions simultanées, ou les choix de Lecture) : les panneaux se superposaient et leur texte sortait de l'écran à gauche. Le panneau actif occupe maintenant toujours les 3/5 de droite, son parent reste visible en partie derrière lui, et les niveaux plus anciens sont rangés hors de l'écran. Contient aussi les correctifs de android29.

## [1.19.5-android29] - 2026-11-22

- **Android** : correction de « Application non installée » en installant un APK à la main. Les APK 64 bits avaient un numéro de version interne plus élevé que les APK 32 bits : installer un v7a par-dessus un arm64 (ou l'inverse après un retour en arrière) était refusé comme une rétrogradation. Tous les APK partagent désormais le même numéro (plus élevé que tous les anciens), et s'installent donc les uns par-dessus les autres.
- La mise à jour intégrée choisit l'APK de l'architecture du processus réellement lancé (un boîtier 64 bits qui fait tourner l'APK 32 bits reçoit désormais le v7a, plus l'arm64).
- Vérifié : les 4 APK de android28 (v7a, arm64, x86_64, universel) ont la même signature, le même paquet et une archive intacte.

## [1.19.5-android28] - 2026-11-22

- **Android TV** : la **mise à jour** s'ouvre en page à part, atteignable à la télécommande (Installer et relancer / Plus tard / Ignorer), au lieu d'un bandeau en arrière-plan de l'accueil.
- **Sous-titres désactivés au démarrage** par défaut (Réglages > Lecture > Sous-titres > Au démarrage : Aucun, langue de l'interface, Automatique). Indication « OK : options » au début d'un film, et nouveau bouton **Télécharger** dans la barre OK et les Options du lecteur ; les téléchargements se suivent dans Enregistrements.
- **Halo** autour de l'élément sélectionné supprimé partout.
- Mode **Cinéma** : plus de grand bandeau gris ; logo Kastideo en filigrane derrière les affiches. Logo **arrondi** (comme l'icône) pour les filigranes et l'en-tête de l'accueil.

## [1.19.5-android27] - 2026-11-22

- **Android TV** : pas de son ? Nouveau **Diagnostic audio** (Réglages > Lecture) : volume, piste, codec, format du flux et format envoyé à l'écran, également inscrits dans le journal. Nouveau réglage **Sortie audio** (Stéréo par défaut, Automatique multicanal, Passthrough Dolby / DTS) et **Volume du lecteur**. Le son n'est plus jamais « coupé » au démarrage sur téléviseur.

## [1.19.5-android26] - 2026-11-22

- **Android TV** : fiche film / série — la rangée de boutons défile avec la sélection (tous les boutons atteignables) ; fiche enrichie (image de fond, accroche, durée, note, pays, réalisateur, distribution) et message quand la clé TMDB manque ou qu'aucune fiche n'est trouvée.

## [1.19.4-desktop5] - 2026-11-18

- **Mise à niveau sur l'iPhone/iPad** (Windows, Linux, Android) :
  - Lecteur : menu **⋯** avec **pistes audio**, **sous-titres**, **format de l'image** (ajuster, remplir, 16:9, 4:3) et **vitesse** des films et épisodes.
  - Séries : boutons **Épisode suivant** et **Épisodes…** dans le lecteur, **enchaînement automatique** de l'épisode suivant (réglable).
  - Direct : boutons **chaîne précédente / suivante**, **programme en cours** avec barre de progression et programme suivant.
  - Guide TV : réglage **À l'ouverture du guide** (Maintenant ou Dernière position).
  - Vu / non vu : sur la fiche d'une série, marquer une saison ou toute la série ; « Marquer comme vu » aussi pour les contenus IPTV.
  - Mes vidéos : **sens du tri** et **Regrouper par** (source, catégorie / dossier / album, type, année, mois d'ajout ; plusieurs critères).

## [1.19.4-desktop4] - 2026-11-17

- Correction **YouTube** : la recherche (texte, tri, résultats, page) et l'onglet choisi sont conservés quand on revient de la lecture ; plus besoin de refaire la recherche.

## [1.19.2-desktop3] - 2026-11-17

- **Bandeau « Mise à jour du catalogue »** : pendant la vérification ou le téléchargement des chaînes, films et séries d'un abonnement, et pendant le recalcul des listes après un changement de catégories ou l'affichage des contenus adultes, un bandeau s'affiche au premier plan pour indiquer que l'application n'est pas plantée. Le recalcul est décalé de 300 ms et regroupé quand les changements sont rapprochés.

## [1.19.0-desktop2] - 2026-11-15

- **Aide traduite** en espagnol, allemand, italien et portugais (une seule version portugaise pour le Portugal et le Brésil), avec les images de l'aide dans chaque langue. L'aide suit la langue de l'interface ; anglais si elle n'est pas gérée.
- Correction : quelques liens de l'aide pointaient vers la mauvaise page.
- Page d'aide « Langue » mise à jour pour les six langues.

## [1.19.5-android25] - 2026-11-22

- **Android TV, enregistrement** : choix du support de stockage (mémoire interne, clé USB, carte SD), durée par défaut, format, suppression automatique des anciens (âge ou espace maximal), écran **Enregistrements** (lire, supprimer, annuler une programmation) et « Enregistrer cette chaîne » dans les options du lecteur ; programmation depuis le Guide TV.
- **Android TV, lecteur** : **OK** pendant la lecture ouvre une barre d'options en bas (pause, ±, audio, sous-titres, réglage des sous-titres, vitesse, format, épisode suivant, enregistrer, MultiVue). Sous-titres : taille, couleur, position, décalage ; en rendu vidéo direct, choisir un sous-titre propose de passer au rendu classique.
- **Android TV, MultiVue** : écran dédié à la télécommande (bouton d'accueil, ou Menu pendant un direct) ; nombre de connexions simultanées réglable par source.
- **Vu / non vu** : touche Menu sur un épisode (épisode, saison, série) et bouton sur les fiches.
- **Qualité maximale** des chaînes proposées en plusieurs versions (Réglages > Lecture), sans jamais l'imposer par défaut.

## [1.19.5-android24] - 2026-11-22

- **Android TV** : le code PIN se saisit aussi avec le pavé numérique de la télécommande (validation automatique au 4e chiffre).

## [1.19.5-android23] - 2026-11-22

- **Android TV** : correction des réglages (les menus n'ouvraient pas leurs sous-menus).
- **Contenus adultes** : nouvelle entrée dans les réglages Android TV (afficher / masquer) et **code PIN facultatif à 4 chiffres** protégeant ce réglage, sur toutes les versions Android, Windows et Linux ; le code (haché) est inclus dans l'export de configuration.

## [1.19.5-android22] - 2026-11-22

Retours de test sur Android TV :
- **Dossiers / Mes vidéos** : chemins **SMB** (`smb://NAS/Vidéos`) avec identifiant et mot de passe (accès invité possible), aussi dans la configuration par téléphone. SMB 2.1 ou plus ancien.
- **Accueil** : logo à gauche du nom et en filigrane en arrière-plan.
- **Direct / Films / Séries** : la catégorie de départ respecte désormais le réglage « Page de départ » (nouvelle entrée dans les réglages TV).
- **Réglages** : nouvelle présentation en panneaux (menu sur 2/5 à gauche, contenu sur 3/5 à droite, sous-niveaux glissant vers la gauche et recouvrant en partie le parent).

## [1.19.5-android21] - 2026-11-22

Retours de test sur Android TV :
- **Listes** : boutons moins larges et plus bas (plus de débordement à droite et à gauche), et défilement dès le milieu de l'écran : l'élément choisi reste centré dans les listes, grilles, rangées Cinéma et Guide TV.
- **Guide TV** : nouveau bouton **Replay** dans l'en-tête (saute à hier, ou explique pourquoi le replay n'est pas disponible : désactivé, aucune chaîne avec archive).
- **Configuration par téléphone** : ajout de la **clé TMDB**, et de **Mes vidéos** (serveurs Jellyfin, Emby, Plex et dossiers/partages lisibles par la télévision).
- **Styles par défaut** : Direct = Classique, Films et Séries = Cinéma.
- **Catégories** : « Tout afficher » retire aussi les mots-clés et annonce le nombre de catégories affichées ; ajout de « Tout masquer » ; une catégorie masquée par mot-clé est signalée.

## [1.19.5-android20] - 2026-11-22

- **Android TV : styles d'affichage Classique / Cinéma / TV** (Réglages > **Style d'affichage**), au choix pour **Direct** (TV par défaut, Classique = grille des chaînes, Cinéma = bannière et rangées), **Films** et **Séries** (Classique par défaut, Cinéma = bannière et rangées Reprendre la lecture, Favoris, Récents, catégories), comme sur l'Apple TV.
- Les chaînes se lancent directement depuis la grille ou les rangées, avec le zapping de l'interface TV.
- Libellé « Revenir » traduit dans la barre d'aide de la télécommande.

## [1.19.5-android19] - 2026-11-21

- **Android TV : réglages complets à la télécommande** : **Sources** (activer, désactiver, actualiser, monter, descendre, retirer), **Catégories** de Direct, Films et Séries (afficher, masquer, monter, descendre, trier A→Z, ordre du fournisseur), **Langue**, **Lecture** (épisode suivant, rendu direct, replay, décodage logiciel, relais, mise à jour automatique), **Guide TV** (ouverture, guide de secours, recharger), **Clé TMDB** (clavier de la télévision), **Aide**, **Journal**.
- Les listes de la télévision défilent maintenant pour garder l'élément sélectionné visible.
- Les styles Classique / Cinéma / TV de l'Android TV viennent avec android20.

## [1.19.5-android18] - 2026-11-21

- **Android TV : accueil complet, comme sur Apple TV** : pavés Direct, Films, Séries (et Mes vidéos), rail **Reprendre la lecture** (affiches, barre de progression, **OK** ouvre la fiche), et boutons **Recherche**, **Favoris**, **Récents**, **Guide TV**, **Aide**, **Réglages**, **Journal**.
- **Recherche** à la télécommande (clavier de la télévision) dans les chaînes, films, séries et vidéos personnelles ; **Favoris** et **Récents** en grille d'affiches ; **Aide** lisible à la télécommande.
- Mes vidéos : catalogue en grille avec la même ergonomie.

## [1.19.5-android17] - 2026-11-21

- **Android TV : Guide TV en grille à la télécommande** (bouton **Guide TV** de l'accueil) : grille chaînes × heures (2 h), **◀ ▶** de programme en programme, **▲ ▼** de chaîne en chaîne, **OK** regarde le programme en cours ; **Menu** = options du programme (Regarder, **Revoir** en replay, Enregistrer, M'alerter, Programmer l'enregistrement, Enregistrer ce replay). **▲** depuis la première chaîne atteint **Maintenant**, le **jour** (jours à revoir compris) et le **filtre** (favoris, récents, thèmes, catégories). Résumé du programme sous la grille ; réglage « À l'ouverture du guide » respecté.
- Inclut les options du lecteur et la suppression de la barre du Direct d'android16.

## [1.19.5-android16] - 2026-11-21

- **Android TV, Direct : la barre de lecture inutilisable est supprimée** (elle ne disparaissait jamais et ↓ changeait de chaîne). Une icône pause s'affiche quand la lecture est en pause.
- **Android TV : options du lecteur à la télécommande** (étape 1 pour retrouver les fonctions de l'Apple TV) : la touche **Menu** pendant la lecture ouvre pistes **audio**, **sous-titres** (indisponibles en rendu direct), **vitesse**, **format de l'image**, **épisode suivant**, **liste des épisodes**, **enchaînement automatique** ; en Direct, aussi **favori** et **chaîne précédente**.

## [1.19.5-android15] - 2026-11-21

- **Android TV : rendu vidéo direct activé par défaut** — essayé sur le téléviseur (lecture fluide même en 4K). Réglage « Rendu vidéo direct (recommandé) » pour le désactiver ; sans sous-titres dans ce mode.
- Journal : l'avertissement « Input packet is missing PTS » (un par paquet en direct) n'est plus affiché.
- Aide mise à jour (6 langues).

## [1.19.5-android14] - 2026-11-21

- **Android TV : image saccadée même en SD** — le journal montrait un décodeur sans perte mais des images perdues à l'affichage et un écart son/image croissant : le rendu était trop lourd pour le processeur graphique du téléviseur. Rendu mpv allégé (mode simplifié, filtres bilinéaires, sans débanding/dither/interpolation, tampon audio plus large, 2 fils de décodage).
- **Réglages TV › Rendu vidéo direct (expérimental)** : MediaCodec écrit directement sur la surface, sans recopie dans Flutter (pris en compte au prochain lancement). À essayer si la saccade persiste ; sous-titres non affichés dans ce mode.

## [1.19.5-android13] - 2026-11-21

- **Android TV, direct : panneau à deux colonnes** (catégories à gauche, chaînes à droite) : ↑/↓ dans la colonne des catégories changent de catégorie et la liste suit immédiatement ; → ou OK passent aux chaînes ; ◀ revient aux catégories ; OK sur une chaîne la lance.
- Journal : « Mesures » 6, 15 et 30 s après le début de la lecture sur Android (images/s, images perdues, écart son-image, débit réseau, tampon) pour diagnostiquer les saccades.

## [1.19.5-android12] - 2026-11-21

- **Android : image saccadée** — le journal d'un téléviseur montrait « h264_mediacodec : Both surface and native_window are NULL » puis « Audio/Video desynchronisation » : le décodage matériel direct échouait et mpv retombait sur le décodage logiciel. Android utilise maintenant MediaCodec avec copie des images (`mediacodec-copy`).
- **Cache** : « Failed to create file cache » (pas de dossier temporaire utilisable) → cache en mémoire, réduit (64 Mo sur téléviseur au lieu de 512 Mo) ; différé du direct limité à 1 min sur téléviseur.

## [1.19.5-android11] - 2026-11-21

- **Android TV, direct** : dans la liste des chaînes, ↑/↓ ne changent plus la chaîne à l'écran (elles surlignent seulement) ; **OK** lance la chaîne surlignée. En haut de la liste, **←/→** choisissent la catégorie (Toutes, Favoris, Récents, puis chaque catégorie). Lignes agrandies, contour orange, pas de champ de recherche (le clavier s'ouvrait). Menu = favori.
- **Fluidité** : décodage matériel MediaCodec sur Android (la lecture pouvait être logicielle, donc saccadée) ; plus de flou d'arrière-plan sur téléviseur. Le journal indique désormais le décodeur utilisé (« Décodeur : mediacodec… »).
- **Ajout d'une source avec le téléphone** : la source est enregistrée tout de suite, le téléphone n'attend plus ; la télévision affiche un suivi (chargement, totaux chaînes/films/séries ou erreur).

## [1.19.5-android10] - 2026-11-21

- Même contenu que android9 (interface Android TV à la télécommande) ; correction d'un avertissement d'analyse qui bloquait la CI.

## [1.19.5-android9] - 2026-11-21

- **Android TV : interface dédiée à la télécommande** (ui/tv_shell.dart). Les flèches ne déplaçaient rien dans l'accueil et les écrans à boutons : ils sont remplacés, sur téléviseur, par des écrans à sélection gérée par l'application. L'élément sélectionné est entouré d'orange, agrandi et lumineux (comme sur Apple TV).
  - Accueil (Direct, Films, Séries, Réglages, Journal), Films et Séries (catégories, affiches, fiche, saisons et épisodes, lecteur plein cadre), Retour revient d'un cran.
  - **Ajouter une source avec mon téléphone** : QR code + code à 4 chiffres, le téléphone ouvre une page de saisie servie sur le réseau local (Xtream ou M3U) ; **Retirer une source**.
  - **Journal de lecture** lisible à la télécommande, ouvert par le bouton Journal ou les touches Menu, Info ou rouge depuis n'importe quel écran.
  - Un appareil sans écran tactile est désormais considéré comme un téléviseur.
- Aide Android TV mise à jour (6 langues).

## [1.19.5-android8] - 2026-11-20

- **Android TV : télécommande** — les flèches ne déplaçaient rien (le focus restait sur la fenêtre entière) et aucun contour n'indiquait la sélection. Le premier appui sur une flèche ou OK sélectionne maintenant le premier élément, le contour de focus est toujours visible sur téléviseur, et les boutons ont un contour orange épais quand ils sont sélectionnés.

## [1.19.5-android7] - 2026-11-18

- Correction **mise à jour Android** : l'installation passe maintenant par l'installateur de paquets d'Android (plus de fournisseur de fichiers ni d'application tierce), avec un repli sur l'ouverture classique de l'APK. En cas d'échec, le motif exact est affiché sous le message et ajouté au Journal. Après l'installation, rouvrez Kastideo (Android ferme l'application pendant la mise à jour).

## [1.19.4-android6] - 2026-11-18

- **Mise à niveau sur l'iPhone/iPad** (Windows, Linux, Android) :
  - Lecteur : menu **⋯** avec **pistes audio**, **sous-titres**, **format de l'image** (ajuster, remplir, 16:9, 4:3) et **vitesse** des films et épisodes.
  - Séries : boutons **Épisode suivant** et **Épisodes…** dans le lecteur, **enchaînement automatique** de l'épisode suivant (réglable).
  - Direct : boutons **chaîne précédente / suivante**, **programme en cours** avec barre de progression et programme suivant.
  - Guide TV : réglage **À l'ouverture du guide** (Maintenant ou Dernière position).
  - Vu / non vu : sur la fiche d'une série, marquer une saison ou toute la série ; « Marquer comme vu » aussi pour les contenus IPTV.
  - Mes vidéos : **sens du tri** et **Regrouper par** (source, catégorie / dossier / album, type, année, mois d'ajout ; plusieurs critères).

## [1.19.4-android5] - 2026-11-17

- Correction **YouTube** : la recherche (texte, tri, résultats, page) et l'onglet choisi sont conservés quand on revient de la lecture ; plus besoin de refaire la recherche.

## [1.19.2-android4] - 2026-11-17

- **Bandeau « Mise à jour du catalogue »** affiché pendant le chargement des abonnements et le recalcul des listes.

## [1.19.0-android3] - 2026-11-15

- **Aide traduite** en espagnol, allemand, italien et portugais (une seule version portugaise pour le Portugal et le Brésil), avec les images de l'aide dans chaque langue. L'aide suit la langue de l'interface ; anglais si elle n'est pas gérée.
- Correction : quelques liens de l'aide pointaient vers la mauvaise page.
- Page d'aide « Langue » mise à jour pour les six langues.

## [1.18.0-desktop1] - 2026-11-15

- **Nouvelles langues** : espagnol, allemand, italien et portugais (Portugal et Brésil), en plus du français et de l'anglais. Choix dans Réglages > Général > Langue (système par défaut, anglais si non gérée), appliqué au prochain lancement.
- Avertissement légal traduit dans toutes les langues. L'aide reste en français ou en anglais ; les noms de genres TMDB restent en anglais.

## [1.18.0-android2] - 2026-11-15

- Mêmes nouveautés que la version Windows et Linux 1.18.0-desktop1 : espagnol, allemand, italien et portugais (Portugal, Brésil).

## [1.17.0-android1] - 2026-11-12

- **Vidéos locales (Android)** : nouvelle source **Galerie** (Réglages > Sources > Ajouter les vidéos de la galerie, ou Ajouter une source > Galerie pour choisir des albums). Les vidéos du téléphone apparaissent dans **Mes vidéos** avec leur miniature, triées par date de prise de vue ; un film nommé correctement (titre exact) reçoit une fiche TMDB, les vidéos de la caméra n'en cherchent pas. Accès partiel d'Android 14 respecté (« Choisir d'autres vidéos… »), refus expliqué. Examen à chaque lancement et toutes les 20 minutes.

## [1.16.2-desktop1] - 2026-11-09

- **Kastideo Compat : version pour Mac plus ancien (macOS 12 Monterey et 13 Ventura)**, processeur Intel ou Apple Silicon. C'est la version Windows / Linux recompilée pour Mac (`Kastideo-Compat-…-macos.dmg`, signée Developer ID et notariée), qui peut s'installer à côté de la version Mac native (macOS 14 minimum). Raccourcis avec la touche Commande (⌘), enregistrements dans Films/Kastideo, pas de mise à jour automatique, Cast avec ffmpeg installé (Homebrew). Nouvelle page d'aide « Kastideo Compat ».

## [1.16.1-android1] - 2026-11-08

- Durée des enregistrements : le bandeau de choix ne se ferme plus pendant le réglage de l'arrêt (menu ou sélecteur d'heure ouverts) et reste affiché 45 s ; le sélecteur d'heure précise s'ouvre de nouveau correctement.

## [1.16.1-desktop1] - 2026-11-08

- Durée des enregistrements : le bandeau de choix ne se ferme plus pendant le réglage de l'arrêt (menu ou sélecteur d'heure ouverts) et reste affiché 45 s ; le sélecteur d'heure précise s'ouvre de nouveau correctement.

## [1.16.0-android1] - 2026-11-07

- **Durée des enregistrements** : l'enregistrement démarre immédiatement ; un bandeau permet ensuite de choisir l'arrêt automatique (15 min à 4 h, heure précise, sans limite). Sans choix, il s'arrête à la fin du programme (guide) ou après la **durée par défaut** (Réglages > Enregistrement du direct, 2 h au départ). Le bouton **Durée** de l'enregistrement en cours change l'arrêt à tout moment, avec le temps restant.

## [1.16.0-desktop1] - 2026-11-07

- **Durée des enregistrements** : l'enregistrement démarre immédiatement ; un bandeau permet ensuite de choisir l'arrêt automatique (15 min à 4 h, heure précise, sans limite). Sans choix, il s'arrête à la fin du programme (guide) ou après la **durée par défaut** (Réglages > Enregistrement du direct, 2 h au départ). Le bouton **Durée** de l'enregistrement en cours change l'arrêt à tout moment, avec le temps restant.

## [1.15.0-android1] - 2026-11-07

- **Retirer un contenu de « Reprendre la lecture »** : clic droit (appui long) sur une vignette > Retirer ou Vider. La position reste mémorisée, le contenu réapparaît dès qu'on le regarde de nouveau, avec une action **Annuler**.

## [1.15.0-desktop1] - 2026-11-07

- **Retirer un contenu de « Reprendre la lecture »** : clic droit sur une vignette > Retirer ou Vider. La position reste mémorisée, le contenu réapparaît dès qu'on le regarde de nouveau, avec une action **Annuler**.

## [1.14.1-android1] - 2026-11-07

- Enregistrements : **Sélectionner** et **Vider la liste…** sont désormais des boutons texte dans l'en-tête de la section Fichiers.

## [1.14.1-desktop1] - 2026-11-07

- Enregistrements : **Sélectionner** et **Vider la liste…** sont désormais des boutons texte dans l'en-tête de la section Fichiers.

## [1.14.0-android1] - 2026-11-06

- **Nettoyer la liste des enregistrements** : bouton corbeille au survol d'une ligne, menu clic droit, mode **Sélectionner** et **Vider la liste…**. La boîte de dialogue propose de supprimer aussi les fichiers (par défaut : seule la liste est nettoyée), affiche l'espace libéré, mémorise le choix et permet d'annuler le retrait. Avertissements en notification, ou en liste s'il y en a plusieurs.

## [1.14.0-desktop1] - 2026-11-06

- **Nettoyer la liste des enregistrements** : bouton corbeille au survol d'une ligne, menu clic droit, mode **Sélectionner** et **Vider la liste…**. La boîte de dialogue propose de supprimer aussi les fichiers (par défaut : seule la liste est nettoyée), affiche l'espace libéré, mémorise le choix et permet d'annuler le retrait. Avertissements en notification, ou en liste s'il y en a plusieurs.

## [1.13.2-android1] - 2026-11-03

- **Sélecteur de chaînes de la MultiVue** : Favoris, Récents et catégories de la source de l'écran (ordre, masquage, noms et arrangement respectés), programme en cours, clic = zapping sans fermer, double-clic = valider, chaînes déjà affichées grisées.

## [1.13.2-desktop1] - 2026-11-03

- **Sélecteur de chaînes de la MultiVue** : Favoris, Récents et catégories de la source de l'écran (ordre, masquage, noms et arrangement respectés), programme en cours, clic = zapping sans fermer, double-clic = valider, chaînes déjà affichées grisées.

## [1.13.1-android1] - 2026-11-03

- **Vrai PIP** dans la MultiVue (disposition « une grande ») : vignettes 16:9 flottantes, déplaçables et accrochées aux coins, double-clic pour échanger avec la grande, taille réglable.
- Bouton MultiVue dans la barre de lecture des chaînes en direct (ouvre la MultiVue avec la chaîne regardée).

## [1.13.1-desktop1] - 2026-11-03

- **Vrai PIP** dans la MultiVue (disposition « une grande ») : vignettes 16:9 flottantes, déplaçables et accrochées aux coins, double-clic pour échanger avec la grande, taille réglable.
- Bouton MultiVue dans la barre de lecture des chaînes en direct (ouvre la MultiVue avec la chaîne regardée).

## [1.13.0-android1] - 2026-11-03

- **MultiVue multi-abonnements** : une ligne de connexions par abonnement (Détecter pour les comptes Xtream), choix du nombre d'écrans (±), disposition (grille, une grande, côte à côte, empilé) et source réservée à chaque écran.

## [1.13.0-desktop1] - 2026-11-03

- Mêmes nouveautés qu'en 1.13.0-android1 (Windows et Linux).

## [1.12.1-desktop1] - 2026-11-03

- **Windows / Linux** : la fenêtre pouvait s'ouvrir à moitié hors écran, barre de titre inaccessible, surtout avec plusieurs écrans après une mise à jour. Kastideo mémorise maintenant la position de la fenêtre, vérifie au démarrage que sa barre de titre est visible sur un écran (écran débranché, mise à l'échelle changée…), sinon la recentre sur l'écran principal, et revérifie juste après l'affichage.

## [1.12.0-android1] - 2026-11-03

- **Mes vidéos** : filtre **Source** et pastille de la source sur les affiches, filtres **Pays**, **Langue**, **Qualité** (4K/HD) et **État** (Non vus, En cours, Vus, Favoris), tri par **note TMDB** et par **durée** ; filtres et tri mémorisés.
- **MultiVue multi-sources** : un nombre de connexions par source (abonnement ou liste publique), mélange de plusieurs sources, 4 flux au plus ; fonctionne aussi avec deux abonnements.
- **Image dans l'image** : seconde chaîne en miniature dans le lecteur (direct), échangeable en un clic.

## [1.12.0-desktop1] - 2026-11-03

- Mêmes nouveautés qu'en 1.12.0-android1 (Windows et Linux).

## [1.11.1-android1] - 2026-11-03

- **Réglages** : dans plusieurs sections (connexions simultanées, page de départ, Replay, YouTube), une valeur choisie dans une liste déroulante ou un interrupteur ne s'affichait qu'après avoir fermé puis rouvert la fenêtre. L'affichage suit maintenant le choix immédiatement (Windows, Linux, Android).

## [1.11.1-desktop1] - 2026-11-03

- Mêmes corrections qu'en 1.11.1-android1.
- **Linux** : « Ouvrir les fichiers .m3u et .m3u8 avec Kastideo » ne pouvait pas être activé (les outils du système échouaient dans l'AppImage). L'association est maintenant écrite directement dans `~/.config/mimeapps.list`, puis vérifiée ; un message indique la cause en cas d'échec. L'interrupteur répond aussitôt.

## [1.11.0-android1] - 2026-11-03

- **Corriger la fiche par code TMDB** (Windows, Linux, Android) : numéro ou adresse themoviedb.org, aperçu, puis « Utiliser cette fiche » ; recherche par titre avec le numéro TMDB affiché ; fiche personnalisée (titre, année, affiche, résumé) ; « Retirer la correction ». Disponible aussi pour les films et séries de l'abonnement IPTV.
- Liste des fiches corrigées dans Réglages, corrections incluses dans l'export/import de la configuration (format commun avec le Mac).
- Aide : nouvelle page « Corriger la fiche d'un film ou d'une série ».

## [1.11.0-desktop1] - 2026-11-03

- Mêmes nouveautés que 1.11.0-android1 pour Windows et Linux.

## [1.10.0-android1] - 2026-11-02

- **Menu Source** dans la barre latérale (Windows, Linux, Android) : choisir un compte IPTV sans désactiver les autres, avec les compteurs chaînes · films · séries ; choix retenu ; filtre Direct, Films, Séries, recherche et guide. Option « Fusionner les doublons » pour « Toutes les sources ».
- **Diagnostic de la source** (Réglages > Sources) : statut du compte, contenus renvoyés par le fournisseur et affichés, masqués ou fusionnés ; bouton Copier.
- **Vidéos personnelles** : affiches et résumés TMDB par titre exact (noms collés « TearsOfSteel » gérés), réglage « Chercher aussi les vidéos personnelles ».
- Aide : deux nouvelles pages.

## [1.10.0-desktop1] - 2026-11-02

- Mêmes nouveautés que 1.10.0-android1 pour Windows et Linux.

## [1.9.1-android2] - 2026-11-01

- **Android** : le coin inférieur droit de l'accueil affichait « Aperçu Windows / Linux ». Il indique maintenant « Android » (ou « Android TV »). Même correction dans Réglages > Mises à jour (texte propre à Android) et dans les réglages Cast (plus de mention d'ffmpeg, absent sur Android).

## [1.9.1-android1] - 2026-11-01

- **Aide** : la page « L'écran d'accueil » est réécrite pour correspondre à l'écran livré (en-tête avec Aide, Journal et Réglages, pavés dont Mes vidéos, accès rapides dont MultiVue et YouTube, bandeau de lecture, accueil à deux colonnes sur téléphone) avec un nouveau schéma ; la page « Bienvenue » est alignée.

## [1.9.1-desktop1] - 2026-11-01

- **Aide** : la page « L'écran d'accueil » est réécrite pour correspondre à l'écran livré (en-tête avec Aide, Journal et Réglages, pavés dont Mes vidéos, accès rapides dont MultiVue et YouTube, bandeau de lecture, accueil à deux colonnes sur téléphone) avec un nouveau schéma ; la page « Bienvenue » est alignée.

## [1.9.0-android3] - 2026-11-01

- **Mode Arranger** (Android, Windows, Linux) : dans une catégorie, le bouton ↑↓ à droite du titre permet de changer l'ordre des chaînes, films ou séries avec une grande poignée ⋮⋮ (la liste défile librement ailleurs, au doigt comme à la souris). Menu ⋮ : tout en haut / tout en bas, **déplacer vers une autre catégorie ou une liste personnelle**, remettre dans la catégorie d'origine. Tri A → Z, par numéro, retour à l'ordre du fournisseur.
- **Catégories** : poignée de déplacement agrandie dans Réglages > Catégories (glisser-déposer impossible au doigt jusqu'ici). « Rétablir » remet aussi à zéro les ordres de chaînes et les déplacements.
- L'ordre, les listes personnelles et les déplacements sont inclus dans l'export / import de configuration.
- Aide : nouvelle page « Arranger l'ordre des chaînes et des catégories ».

## [1.9.0-android2] - 2026-11-01

- **Android, Windows et Linux** : Réglages > Général > Page de départ : le choix d'une catégorie n'avait aucun effet au toucher sur tablette. Le menu déroulant est remplacé par une fenêtre de choix avec recherche et lignes à toucher.

## [1.9.0-android1] - 2026-10-31

**Première version pour Android et Android TV** (téléphones, tablettes, Google TV, Chromecast avec Google TV, Nvidia Shield…). Un seul APK par processeur, mêmes fonctions que la version Windows / Linux : Direct, Films, Séries, Guide TV, Replay, Thèmes, MultiVue, enregistrements, téléchargements, YouTube, Mes vidéos et serveurs (Jellyfin, Emby, Plex), aide intégrée.

- **Téléphone et tablette** : barre latérale en tiroir (menu ☰), liste et lecteur sur une colonne, chaîne en plein écran en paysage, appui long = menu contextuel, gestes dans le lecteur (double appui ±10 / +30 s ou pause, glisser pour le volume, la luminosité et la position), touche Retour d'Android.
- **Android TV** : sélection à la télécommande avec liseré visible, interface TV du direct par défaut (↑/↓ et Chaîne +/− pour zapper, chiffres, liste, bandeau), interface Cinéma pour les films et séries, touche Menu = menu contextuel, touches Lecture/Pause et Avance/Retour rapide, bannière sur l'écran d'accueil de la TV.
- **Cast** en mode direct (l'adresse du flux est envoyée au téléviseur, le direct passe en HLS) : pas de conversion ffmpeg sur Android.
- **Mises à jour intégrées** : l'APK de la nouvelle version est téléchargé puis ouvert par l'installateur d'Android.
- **Signature** : APK signés avec une clé unique, ce qui permet les mises à jour sans désinstaller. Guide : docs/ANDROID.md.
- Enregistrements et téléchargements dans le dossier de l'application (Android/data/fr.jmezes.kastideo/files/Movies). Pas de lancement à l'ouverture de session ni d'association des fichiers .m3u.
- Nouvelle page d'aide « Kastideo sur Android et Android TV ».

## [1.9.0-desktop1] - 2026-10-31

**Navigation au clavier et au doigt** (code partagé avec la version Android).

- Les éléments cliquables prennent le focus avec Tab et les flèches, avec un liseré visible ; Entrée ou Espace les active ; la touche Menu ouvre le menu contextuel.
- Mises en page qui s'adaptent aux fenêtres étroites (barre latérale en tiroir sous 900 px).
- Nouvelle page d'aide « Kastideo sur Android et Android TV ».

## [1.8.1-desktop1] - 2026-10-31

**Repli en décodage logiciel pour les chaînes qui se figent** (comme Kastideo 1.8.1 pour Mac).

- Réglages > Général > Lecture : repli automatique (activé par défaut), « Toujours décoder en logiciel », et bouton pour oublier les chaînes mémorisées.
- Clic droit sur un contenu : « Décodage logiciel (image figée) ». Le Journal de lecture explique chaque bascule.
- Détection fondée sur le compteur d'images de mpv et sur ses erreurs de décodeur matériel : non vérifiée sur du matériel réel, à confirmer à l'usage. Nouvelle page d'aide.

## [1.8.0-desktop1] - 2026-10-31

**Page de départ de Direct, Films et Séries** (comme Kastideo 1.8.0 pour Mac).

- Réglages > Général > Page de départ : pour Direct, Films et Séries, choisissez la liste complète, les Favoris, les Récents, la dernière catégorie consultée ou une catégorie précise. Elle s'applique à chaque ouverture de la section depuis une autre (accueil, guide TV…), y compris au lancement.
- Clic droit sur une catégorie de la barre latérale : « Définir comme catégorie de départ ». Nouvelle page d'aide.

## [1.7.10-desktop1] - 2026-10-31

**Texte sur la gratuité** (comme Kastideo 1.7.10 pour Mac) : la promesse qu'il « le restera » est retirée partout (Réglages > À propos, info-bulle du bouton Ko-fi, aide).

## [1.7.9-desktop1] - 2026-10-31

**Avertissement légal** (comme Kastideo 1.7.9 pour Mac).

- Au premier lancement et après chaque mise à jour, un avertissement en français ou en anglais s'affiche : « J'ai compris et j'accepte » ou « Quitter ». Il se relit dans Réglages > À propos > Avertissement légal et dans l'aide.

## [1.7.8-desktop1] - 2026-10-31

**Bouton Arrêt dans la barre de lecture** (comme Kastideo 1.7.8 pour Mac).

- Un bouton ■ à côté de lecture / pause (et **Ctrl+.**) arrête le flux sans quitter l'écran. La zone vidéo affiche « Aucune lecture » avec un bouton **Relancer** (et **Retour** dans le lecteur plein cadre).
- La position d'un film ou d'un épisode est mémorisée pour la reprise ; pendant une diffusion, l'arrêt ferme la diffusion et le téléviseur reprend son programme ; si la chaîne est en cours d'enregistrement, Kastideo demande confirmation.

## [1.7.0-desktop1] - 2026-10-30

**Diffuser sur un téléviseur (Cast)** (comme Kastideo 1.7.0 pour Mac).

- **Bouton Diffuser dans la barre de lecture** : chaîne en direct, film, série ou vidéo locale vers un **Chromecast, Google TV ou TV Android** du réseau (protocole Chromecast écrit pour Kastideo, recherche automatique ou par adresse IP). Reprise à la position atteinte ; pause, avance / recul, position, volume et sourdine de la barre agissent sur le téléviseur ; « Reprendre sur l'ordinateur » ramène la lecture.
- **ffmpeg** convertit la vidéo pour le téléviseur : fourni avec la version Windows et l'AppImage Linux (le .deb dépend du paquet ffmpeg). Réglages > Général > Cast : préparation (automatique ou toujours convertir), définition maximale, chemin de ffmpeg, téléviseurs ajoutés par adresse IP.
- **YouTube sur le téléviseur** : clic droit sur une vidéo > « Lire sur un téléviseur » (application YouTube du téléviseur par DIAL) ou ouverture dans le navigateur, au choix.
- Nouvelle page d'aide « Diffuser sur un téléviseur ». Testé contre un faux récepteur Chromecast, pas encore avec un vrai téléviseur.

## [1.6.1-desktop1] - 2026-10-30

**Correctif de la 1.6.0-desktop1** : fichiers d'aide renommés (aide-fr.md, aide-en.md) pour éviter une collision de noms sur les systèmes de fichiers qui ignorent la casse.

## [1.6.0-desktop1] - 2026-10-30

**Une aide refaite de A à Z** (comme Kastideo 1.6.0 pour Mac). Même contenu que sur Mac, partagé : sommaire par rubriques, **recherche** dans toutes les pages (extraits, mots surlignés), liens entre pages, pages précédente / suivante, schémas. **F1** ouvre l'aide à la page de l'écran affiché. Nouveaux pas-à-pas : **importer ses abonnements YouTube** (Google Takeout, avec un lien « Comment obtenir mon fichier ? » dans l'écran d'import), clé API Google, publicités et confidentialité, questions fréquentes.

## [1.5.1-desktop1] - 2026-10-30

**YouTube : plus pratique** (comme Kastideo 1.5.1 pour Mac). **À regarder plus tard** avec reprise là où vous vous êtes arrêté (barre d'avancement, retrait automatique une fois la vidéo vue) et **import des abonnements** d'un export Google Takeout (CSV/JSON) ou d'une liste de liens.

## [1.5.0-desktop1] - 2026-10-30

**YouTube dans Kastideo** (comme Kastideo 1.5.0 pour Mac). Section **YouTube** (barre latérale, accueil, Ctrl+9) : navigateur (chaînes suivies par flux RSS, recherche avec votre clé API Google gratuite, liens collés, favoris, historique), puis lecture avec le lecteur officiel en « mode confidentialité avancée » (youtube-nocookie.com) dans sa propre fenêtre (Edge/Chrome/Chromium en mode application, à défaut le navigateur par défaut) via une page locale. Ce n'est pas un bloqueur de publicités.

## [1.4.2-desktop1] - 2026-10-29

**Soutenir Kastideo (facultatif).** L'application est gratuite ; un bouton discret **Offrir un café** (Ko-fi) apparaît sur l'accueil et dans la fenêtre Nouveautés, avec un onglet **Réglages > À propos**. Une option permet de masquer les boutons de l'accueil et des Nouveautés.

## [1.4.0-desktop1] - 2026-10-29

**Replay : revoir un programme déjà diffusé** (comme Kastideo 1.4.0 pour Mac).

- Chaînes à replay détectées (icône ↺), programmes passés gardés dans le guide, jours précédents dans le menu de la date, **Revoir**, **Revoir depuis le début**, **Enregistrer ce replay**, clic droit > **Revoir (replay)…**, rangée **À revoir** en Cinéma, retour au direct à la fin.
- Heure du serveur lue automatiquement (fuseau, heure d'été européenne) et décalage manuel dans Réglages > Général > Replay.
- Tests : adresse d'archive, horloge du serveur, conservation du passé dans le guide.

## [1.3.4-desktop1] - 2026-10-28

**Guide TV : chiffres plus justes** (comme Kastideo 1.3.4 pour Mac).

- **Séparateurs de catégories ignorés** (« ♣♦♣----|FR| FRANCE FHD |FR|---♣♦♣ »…) : plus comptés « sans programme », plus proposés dans les listes par thème.
- Une version 4K / FHD / UHD sans programme propre reprend celui de l'autre version de la chaîne (déjà le cas à l'affichage, désormais aussi dans le comptage).
- **« Programme non disponible »** sous les chaînes sans programme dans les listes.
- **Journal « Guide TV »** : chaînes françaises comptées à part, avec exemples de chaînes françaises sans programme.

## [1.3.3-desktop1] - 2026-10-28

**Diagnostic** (comme Kastideo 1.3.3 pour Mac).

- **Journal par sujets** (Ctrl+Alt+L) : Guide TV, Lecture et relais, Sources et catalogues, Enregistrements, Fiches TMDB, Mises à jour, Affichage et divers. Filtre par sujet, recherche, erreurs et alertes seulement, **Copier l'affichage**.
- **Niveau de détail par sujet** (Normal, Détaillé, Débogage) et **journal conservé sur disque** (session en cours et précédente).
- **Guide TV détaillé** : adresse, réponse du fournisseur (code HTTP, taille, durée), programmes dans le document / dans les 48 h / gardés pour vos chaînes, exemples d'identifiants des deux côtés quand rien ne correspond, période couverte, couverture de vos chaînes (fournisseur, secours, aucune). Un refus HTTP ou une page d'erreur du fournisseur n'est plus silencieux.
- Réglages > Guide TV : boutons **Journal du guide** et **Recharger le guide**.

## [1.3.1-desktop1] - 2026-10-27

**Corrections des premiers essais avec un NAS et Emby** (comme Kastideo 1.3.1 pour Mac).

- **Tuile « Mes vidéos »** sur l'accueil (Ctrl+8), visible dès qu'une source Dossiers, Jellyfin, Emby ou Plex existe : à la une (reprendre, ajouts récents, films à voir), grilles Films / Séries / Vidéos avec filtres genre, année, non vus et tri, navigation par dossiers, choix de la source.
- **Films et Séries** : sélecteur **Tout / IPTV / Mes vidéos** au-dessus des catégories (IPTV seul par défaut) ; les catégories de vos vidéos ne sont pas masquées par le réglage des pays.
- **Mot de passe facultatif** (Jellyfin, Emby) et **jeton facultatif** (Plex).
- **Emby** : connexion corrigée (erreur HTTP 400), adresse copiée depuis le navigateur acceptée.
- **Diagnostic** : réponse exacte du serveur affichée en cas d'échec.
- Correction : le cache des sources n'était pas relu au démarrage (listes rechargées à chaque lancement).

## [1.3.0-desktop1] - 2026-10-26

**Nouvelles sources : vos vidéos et les serveurs de la maison** (comme Kastideo 1.3.0 pour Mac).

- **Dossiers (disque, clé USB, NAS)** : Réglages > Sources > **Ajouter une source** > **Dossiers**, puis **Ajouter un dossier…** ou un **chemin réseau** (`\\NAS\Vidéos` sous Windows, partage monté sous Linux). Films (« Titre (2020).mkv », « Titre.2020.1080p… »), séries (« Série S01E02 », « 1x02 », dossiers « Saison 1 ») regroupées par saison, et autres vidéos dans **Vidéos · nom du dossier**. Examen à chaque lancement puis toutes les 20 minutes ; un sous-dossier illisible (« System Volume Information » d'une clé USB) est ignoré.
- **Fiches TMDB automatiques** des films et séries des dossiers (avec une clé TMDB), et clic droit > **Corriger la fiche…**.
- **Sous-titres placés à côté** des vidéos chargés à la lecture.
- **Jellyfin et Emby** (identifiant et mot de passe ou clé d'API, bouton **Tester**) et **Plex** (**Se connecter avec Plex** ou jeton) : bibliothèques dans Films et Séries (« Films · nom du serveur »), fiches, saisons et épisodes du serveur, lecture directe.
- **Rechercher sur le réseau** : trouve les serveurs Jellyfin, Emby et Plex de la maison et remplit le formulaire.
- **Reprise et « vu » partagés dans les deux sens** avec les serveurs ; clic droit > **Marquer comme vu / non vu**, pastille **Vu** sur les affiches.
- Les boutons de téléchargement sont masqués pour les fichiers déjà sur l'ordinateur.
- Affiches de secours lisibles en thème clair.

## [1.2.2-desktop1] - 2026-10-25

**Corrections des retours de test (suite).**

- **Programmer un enregistrement depuis le direct** : clic droit sur une chaîne > **Programmer un enregistrement…**, ou bouton **Programmer…** de l'écran Enregistrements. Choix parmi les **prochains programmes du guide**, ou **plage horaire** manuelle (jour, début, fin, titre) pour une chaîne sans guide. **Répétition** : tous les jours, du lundi au vendredi ou chaque semaine (la prochaine occurrence est ajoutée seule ; bouton pour arrêter la répétition).
- **Récents** : mode **Modifier** comme sur Mac (cases à cocher, Tout sélectionner, Retirer la sélection, Tout effacer), et clic droit > **Retirer des récents**.
- **Gérer les catégories** : case **Tout sélectionner / désélectionner** et **recherche** ; la case ne concerne que les catégories trouvées (masquer tout un pays en deux clics). Même case sur Mac (1.2.2).
- Calendrier et sélecteur d'heure en français (éléments standard traduits).
- Correction : le jour du changement d'heure, « Ce soir » et les plages horaires après minuit étaient décalés d'une heure.

## [1.2.1-desktop1] - 2026-10-25

**Corrections des retours de test.**

- **Enregistrement (Windows)** : l'enregistrement restait vide (« le fournisseur n'a rien envoyé »). Il ne passe plus par le moteur vidéo : les octets du flux sont recopiés tels quels dans un fichier .ts — pour la chaîne regardée, depuis le relais (aucune seconde connexion au fournisseur) ; pour une autre chaîne, par un téléchargement direct qui se reconnecte si le flux est coupé. À la fin, le .ts est converti sans perte en MKV (format par défaut) ; en cas d'échec, le .ts est gardé. Le journal indique la réponse exacte du fournisseur.
- **Différé du direct** : passer la souris sur l'image affichait un différé qui grandissait alors que la chaîne était en direct. L'écart naturel du cache du moteur n'est plus compté comme du retard : le différé ne commence qu'avec une pause ou un retour en arrière.
- **Modifier une source** (Réglages > Sources, bouton crayon) : nom, serveur, identifiant, mot de passe, adresse de la playlist et guide TV. Les favoris, récents et corrections de chaînes sont gardés.
- **Bouton « œil »** pour afficher ou masquer le mot de passe d'une source et la clé TMDB.
- **Fiches en portugais** : avec une clé TMDB, les informations de TMDB (dans votre langue) passent toujours en premier. Un résumé du fournisseur dans une autre langue est replié (« Afficher le résumé (portugais) »), et masqué dans le bandeau et la liste des épisodes.
- **Pays et langues (interface Cinéma)** (Réglages > Apparence) : choisissez les pays repérés dans les noms de vos catégories (« FR| », « |PT| », « FRANCE »…) ; les derniers ajouts, les tendances, le bandeau « à la une » et les rangées par catégorie ne montrent plus que ceux-ci. Même réglage sur Mac (1.2.1), repris par la sauvegarde de la configuration.
- Le journal de lecture reste lisible en thème clair.

## [1.2.0-desktop8] - 2026-10-25

**Aperçu 7 — installateur Windows et mises à jour intégrées.**

- **Installateur Windows** (Kastideo-…-windows-x64-setup.exe) : installation pour vous seul sans droits administrateur (ou pour tous les utilisateurs), menu Démarrer, icône sur le bureau en option, désinstallation depuis les Paramètres de Windows. Options facultatives : ouvrir les fichiers .m3u / .m3u8 avec Kastideo, lancer Kastideo à l'ouverture de session. L'archive portable (zip) reste disponible.
- **Mises à jour intégrées** : Kastideo recherche les nouvelles pré-versions Windows / Linux sur GitHub au lancement puis toutes les 12 heures, et les propose en dehors du visionnage (bandeau en haut à droite). La fenêtre de mise à jour affiche les nouveautés ; **Installer et relancer** télécharge le bon fichier et l'installe selon votre installation : installateur silencieux (Windows), remplacement des fichiers (version portable), nouvelle AppImage, ou paquet .deb installé par apt (mot de passe demandé). « Ignorer cette version » et « Plus tard » sont possibles. Réglages > Général > **Mises à jour** : rechercher maintenant, recherche automatique, version installée.
- **Nouveautés** affichées au premier lancement après une mise à jour (journal des versions), et à tout moment depuis Réglages > Général > Mises à jour.
- **Lancer Kastideo à l'ouverture de session**, réduit dans la barre des tâches si vous le souhaitez (Windows et Linux) : utile pour les enregistrements programmés et les alertes.
- **Fichiers .m3u / .m3u8** (facultatif) : un double-clic sur une playlist propose de l'ajouter comme source ; si Kastideo est déjà ouvert, la fenêtre existante la reçoit.

## [1.2.0-desktop7] - 2026-10-25

**Aperçu 6 — MultiVue et personnalisation.**

- **MultiVue** : jusqu'à 4 chaînes en direct sur un même écran, le son suit la vignette active (bordure orange, touches 1 à 4). Dispositions au choix (automatique, grille 2 × 2, une grande et les autres en petit, côte à côte), double-clic pour passer une vignette en grand, **groupes mémorisés** (ex. « Multiplex foot ») rouverts en un clic, changer ou retirer une chaîne au survol, nouvel essai automatique si le flux coupe, plein écran. Ouverture depuis l'accueil, la barre latérale du direct, Ctrl+Alt+M ou clic droit > Ajouter à la MultiVue.
- **Connexions simultanées** (Réglages > Général > Lecture) : active la MultiVue (2 à 4), avec **Détecter** qui interroge les sources Xtream.
- **Apparence** : thème **sombre, clair ou comme le système**, **couleur d'accent** (8 choix), **densité des listes** (Classique) et **taille des vignettes** (Cinéma), appliqués tout de suite. Le lecteur, l'interface TV, la MultiVue, l'accueil, les fiches et le bandeau restent sombres, comme sur Mac.
- **Catégories** : clic droit dans la barre latérale pour renommer, placer en haut ou en bas, monter, descendre.
- **Notifications du système** (Windows et Linux) : alertes de programme, début et fin d'enregistrement, téléchargement terminé ou impossible ; un clic ramène Kastideo (désactivables dans Réglages > Général).
- **Aide complète** : sommaire, recherche avec surlignage, toutes les fonctions décrites.
- La sauvegarde de la configuration inclut l'apparence et le nombre de connexions.
- Linux : dépendance libnotify ajoutée (paquet .deb ; incluse dans l'AppImage).

## [1.2.0-desktop6] - 2026-10-25

**Aperçu 5 — différé, enregistrement, téléchargements, alertes, correction des chaînes.**

- **Différé du direct** : pause gardée sur le disque (cache de mpv, jusqu'à 1 h par défaut), barre de différé (retard, retour en arrière, rattrapage accéléré jusqu'au point choisi, vitesse ×1 à ×2, Rattraper, Retour au direct), −10 s / +30 s dans le différé, reprise automatique quand la durée maximale est atteinte.
- **Enregistrement du direct** : immédiat (bouton du lecteur, touche R, clic droit) ou programmé depuis le guide TV et les thèmes ; flux recopié sans perte en MKV (repli en TS) dans Vidéos/Kastideo ; la chaîne regardée est enregistrée par le lecteur, une autre par un second lecteur sans image ; marges avant / après ; conflits de connexion demandés avant de couper un enregistrement.
- **Téléchargements** des films et épisodes (saison entière) : file d'attente, reprise après coupure, « cette nuit », pause pendant la lecture, progression et temps restant en bas de la barre latérale.
- **Écran Enregistrements** (accueil, barre latérale) : en cours, téléchargements, programmés, fichiers du dossier lus dans le lecteur intégré.
- **Alertes de programme** : « M'alerter au début » et mots-clés (favoris ou toutes les chaînes, avance réglable), bannière avec Regarder.
- **Modifier la chaîne…** : nom, numéro, logo (adresse ou fichier) et chaîne du guide TV, par version de chaîne.
- **Réglages > Enregistrements** : dossier, format, marges, téléchargements, différé, alertes.
- Corrections : une actualisation qui renvoie une section vide (serveur qui hoquette) ne l'efface plus ; la barre de progression des films se met à jour en continu.

## [1.2.0-desktop5] - 2026-10-25

**Correctif — langue des fiches des films et séries.**

- Les fiches (résumés, genres, épisodes) s'affichaient en espagnol ou dans une autre langue : Kastideo n'indiquait pas sa langue au fournisseur, qui répondait alors dans sa langue par défaut. Les requêtes envoient maintenant la langue de l'interface (en-tête Accept-Language), comme la version Mac.
- Avec une clé TMDB : titres et résumés des **épisodes** en français (saisons TMDB) ; recherche TMDB aussi par le titre original quand le titre affiché n'est pas trouvé.
- Si un résumé reste dans une autre langue, la fiche le signale et indique comment l'obtenir en français.

## [1.2.0-desktop4] - 2026-10-25

**Aperçu 4 — interface TV et guide TV en grille.**

- **Correction (Windows)** : à la fermeture, des fenêtres Kastideo s'ouvraient en série. Le moteur vidéo mpv continuait de tourner après la fermeture de la fenêtre et ouvrait ses propres fenêtres. Désormais la fermeture arrête la lecture, libère mpv puis quitte le processus. Kastideo ne s'ouvre plus qu'une fois : une seconde ouverture ramène la fenêtre existante.
- **Guide TV en grille** (accueil, barre latérale du direct, Ctrl+7) : chaînes en lignes, heures en colonnes, trait de l'heure actuelle, navigation ‹ Maintenant ›, choix du jour, 2 h / 3 h / 6 h, filtre (toutes, favoris, récents, thèmes, catégories), recherche, fiche des programmes avec Regarder / Aller sur la chaîne.
- **Interface TV du direct** (Réglages > Apparence) : chaîne en plein cadre, zapping ↑ / ↓, numéro de chaîne au clavier, panneau des chaînes (← ou bord gauche, filtres et recherche, fermeture automatique), bandeau d'information (→ ou I), chaîne précédente (B), favori (F), guide (G), accueil (H), barre du haut qui se cache seule.

## [1.2.0-desktop3] - 2026-10-25

**Aperçu 3 — Direct en interface Cinéma, guide TV et thèmes.**

- **Guide TV** : guide du fournisseur (xmltv.php, url-tvg de la playlist ou adresse saisie) téléchargé en arrière-plan, analysé en flux (gzip reconnu), gardé sur le disque et rechargé quand il se termine bientôt ; **guide de secours** xmltvfr.fr pour les chaînes sans programme, rapprochées par leur nom (« |FR| TF1 FHD » → TF1). Réglages > Général > Guide TV ; état par source dans Réglages > Sources.
- **Direct en interface Cinéma** : bandeau « à la une » (programme en cours de vos favoris et récents, ou des grandes chaînes d'info, de sport et généralistes), rangées « en ce moment » par thème, Regardées récemment, Favoris, rangées **« Ce soir »** par thème, catégories ; vignettes 16/9 avec programme et avancement ; lecteur plein cadre avec **Retour** (ou Échap) qui arrête la chaîne.
- **Thèmes** : vue En ce moment / Ce soir / Chaînes, filtres par thème et par discipline sportive, chaînes regroupées par versions (FHD, HD, SD), fiche des programmes à venir, **thème de la chaîne** modifiable (clic droit).
- **Interface Classique du direct** : programme en cours sous chaque chaîne, entrée **Thèmes** dans la barre latérale.
- **Lecteur** : programme en cours dans la barre de contrôles (résumé en info-bulle).
- **Bandeau « à la une »** (films et séries) : réglages comme sur Mac — hauteur, rythme, **tendances de la semaine TMDB**, derniers ajouts, catégorie choisie.
- **Contenus adultes** masqués par défaut (Réglages > Général), comme sur Mac.
- Sauvegarde : guide TV des sources, contenus adultes et réglages du bandeau inclus.
- Rangées horizontales : défilement en faisant glisser à la souris.

## [1.2.0-desktop2] - 2026-10-25

**Aperçu 2 — Films et Séries.** (La construction 1.2.0-desktop1 a échoué sous Linux : d'anciens fichiers de la maquette restaient dans le dépôt.)

- **Films et Séries** en interface **Classique** (catégories, liste avec affiches, fiche à droite) ou **Cinéma** (bandeau « à la une » en carrousel, rangées Reprendre / Derniers ajouts / Récents / Favoris puis une par catégorie, grilles d'affiches, fiche en page entière) — au choix dans Réglages > Apparence.
- **Fiches** des films et séries : affiche, fond, résumé, année, durée, genres, note, réalisation, distribution, bande-annonce ; informations du fournisseur complétées par **TMDB** si une clé est saisie (Réglages > Général).
- **Séries** : saisons et épisodes (vignette, résumé, progression), lecture d'un clic.
- **Lecteur** pour les films et épisodes : mini-timeline avec l'heure visée, −10 s / +30 s (flèches ← →), durée ; **reprise de lecture** (« Reprise à 12:34 », Reprendre au début) ; bouton **Retour à la fiche**.
- **Réglages** complets (Ctrl+,) : Général (langue, reprise, relais, actualisation, TMDB), Apparence (interface par type), Sources, **Catégories** (ordre par glisser-déposer, masquage, renommage, mots-clés, tri A→Z), **Sauvegarde** (exporter / importer la configuration, compatible avec la version Mac 1.2.0).
- Accueil : rangée « Reprendre la lecture » ; raccourcis Ctrl+1 / Ctrl+2 / Ctrl+3 pour Direct / Films / Séries.
- Mots de passe : repli sur les préférences locales si le système n'a pas de coffre (certains Raspberry Pi).

## [1.1.7-desktop1] - 2026-10-24

**Aperçu 1 — maquette.** Première version de Kastideo pour Windows et Linux (Flutter, moteur de lecture mpv), pour valider la fidélité visuelle avec la version Mac.

- Écran d'accueil identique à la version Mac : dégradés, grand logo en filigrane, recherche globale, pavés Direct / Films / Séries, accès rapides, numéro de version.
- Direct en interface Classique : barre latérale (toutes les chaînes, favoris, récents, catégories), liste avec recherche, clic droit (favoris).
- Lecteur mpv : barre de contrôles compacte qui se cache seule, pastille de santé du flux et définition, volume, mode cinéma, plein écran, badge « Prête en x s », écran d'erreur avec Réessayer et Journal de lecture.
- Relais de flux local (une seule connexion au fournisseur, comme la version Mac 1.1.3) ; chaînes refusées par le fournisseur (HTTP 403/404) expliquées sans nouvel essai.
- Sources Xtream Codes et M3U (URL ou fichier ; les URL get.php deviennent des sources Xtream), mot de passe dans le coffre du système, cache local pour un démarrage rapide.
- Français et anglais (selon la langue du système), aide intégrée, journal de lecture (Ctrl+Alt+L).
- Paquets : Windows x64 (archive portable), .deb pour Ubuntu 22.04 / Zorin OS 17 et Ubuntu 24.04 / Zorin OS 18, AppImage x64 et ARM64 (Raspberry Pi).
