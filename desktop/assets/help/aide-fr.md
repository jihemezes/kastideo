# Démarrer

## Bienvenue {#bienvenue}

Kastideo réunit en une seule interface vos **chaînes en direct, films et séries IPTV**, vos **vidéos personnelles** (disque, clé USB, NAS, Jellyfin, Emby, Plex) et **YouTube**. Kastideo ne fournit **aucun contenu** : vous ajoutez vos propres sources.

<!--mac-->
![L'écran d'accueil](img:home)

1. Retour à l'accueil, de n'importe où.
2. Recherche unique dans les chaînes, films et séries.
3. Bouton **?** : l'aide, ouverte à la page de l'écran où vous êtes.
<!--/mac-->
<!--pc-->
![L'écran d'accueil](img:homepc)

1. Bouton **?** : l'aide, ouverte à la page de l'écran où vous êtes.
2. **Journal de lecture** : l'outil de diagnostic.
3. **Réglages** : sources, apparence, enregistrements…
4. Recherche unique dans les chaînes, films et séries, puis les pavés et accès rapides ([détail de l'accueil](help:accueil)).
<!--/pc-->

### Démarrage rapide

<!--mac-->
1. Au premier lancement, cliquez sur **Ajouter une source** (ou **Réglages ⌘,** > **Sources** > **Ajouter**).
<!--/mac-->
<!--pc-->
1. Ouvrez les **Réglages** (roue dentée de l'accueil, ou **Ctrl+,**) > **Sources** > **Ajouter une source**.
<!--/pc-->
2. Choisissez le type de source : [Xtream Codes](help:xtream), [Playlist M3U](help:m3u), [Dossiers](help:dossiers), ou un serveur [Jellyfin, Emby ou Plex](help:serveurs).
3. Renseignez les informations demandées puis cliquez sur **Ajouter** : Kastideo charge les chaînes, films, séries et le [guide TV](help:guide).
4. Revenez à l'**accueil** et ouvrez **Direct**, **Films** ou **Séries**.

### Trouver de l'aide

<!--mac-->
- Le bouton **?** de la barre d'outils ouvre l'aide à la page qui correspond à l'écran affiché.
- Menu **Aide > Aide de Kastideo** ou **⌘?**.
<!--/mac-->
<!--pc-->
- Le bouton **?** de l'accueil et des écrans principaux ouvre l'aide.
<!--/pc-->
- Le champ **Rechercher** en haut de l'aide cherche dans toutes les pages.
- Un problème ? Voyez les [questions fréquentes](help:faq) puis le [dépannage](help:depannage).

> Vous voulez regarder YouTube ? Voir [YouTube](help:youtube). Importer vos abonnements : [pas à pas](help:youtube-import).

## Questions fréquentes {#faq}

### Où trouver les chaînes à ajouter ?
Kastideo ne fournit ni chaînes ni abonnement. Votre fournisseur IPTV vous donne soit un serveur, un identifiant et un mot de passe ([Xtream Codes](help:xtream)), soit l'adresse d'une playlist ([M3U](help:m3u)). Vous pouvez aussi lire vos propres fichiers ([Dossiers](help:dossiers)).

### Une chaîne ne démarre pas ou saccade
<!--mac-->Voir [Si une chaîne ne démarre pas](help:chaine-ne-demarre-pas) et le [dépannage](help:depannage).<!--/mac--><!--pc-->Voir le [dépannage](help:depannage).<!--/pc--> Très souvent, la cause est une **seconde connexion** simultanée sur le même abonnement : voir [Une seule connexion à la fois](help:connexion-unique).

### Le guide TV est vide ou incomplet
Réglages > Sources > **Recharger le guide TV**, puis consultez [Guide TV](help:guide) et le [guide de secours](help:guide-secours).

### Comment regarder YouTube sans publicité ?
Kastideo lit les vidéos avec le lecteur officiel en **mode confidentialité avancée** : pas de cookie de suivi, donc le plus souvent aucune publicité personnalisée. Ce n'est **pas** un bloqueur de publicités : voir [Publicités, compte et confidentialité](help:youtube-confidentialite).

### Comment importer mes abonnements YouTube ?
YouTube ne permet pas de connecter un compte à une application tierce : on passe par un fichier que Google génère pour vous. Suivez le [guide pas à pas](help:youtube-import).

### La recherche YouTube demande une clé
La recherche utilise **votre** clé API Google, gratuite. Le [guide pas à pas](help:youtube-cle) l'explique en quelques minutes. Sans clé, vous pouvez quand même suivre des chaînes et lire des liens collés.

### Comment enregistrer une émission ?
Voir [Enregistrer le direct](help:enregistrer) et [Programmer un enregistrement](help:programmer).

### Comment revoir un programme déjà diffusé ?
Si votre fournisseur propose une archive : voir [Replay](help:replay).

### Comment changer la langue de Kastideo ?
Kastideo existe en **français, anglais, espagnol, allemand, italien et portugais** (Portugal et Brésil). Par défaut, il suit la langue de votre appareil ; si elle n'est pas gérée, l'interface passe en anglais. Pour en changer : **Réglages > Général > Langue** (sur iPhone, iPad et Apple TV, Kastideo suit la langue du système : réglez-la dans les Réglages de l'appareil). Le changement s'applique au prochain lancement.

### Comment retrouver mes réglages sur un autre ordinateur ?
Voir [Sauvegarde et transfert](help:sauvegarde).

# Les sources

## Xtream Codes {#xtream}

<!--mac-->
C'est le format le plus courant chez les fournisseurs IPTV. Il faut trois informations : l'adresse du **serveur** (par exemple `http://exemple.com:8080`), votre **identifiant** et votre **mot de passe**.

- Le bouton **Tester la connexion** vérifie vos identifiants et affiche l'état du compte, sa date d'expiration et le nombre de connexions simultanées autorisées.
- Le mot de passe est enregistré dans le **trousseau macOS**, jamais en clair sur le disque.
- Le guide TV du serveur est utilisé automatiquement.
- Les séries s'ouvrent sur une fiche avec leurs saisons et leurs épisodes.
<!--/mac-->

<!--pc-->
Adresse du serveur (ex. http://exemple.com:8080), identifiant et mot de passe. Le mot de passe est rangé dans le coffre du système : Gestionnaire d'identification sous Windows, trousseau GNOME ou KWallet sous Linux.
<!--/pc-->

## Playlist M3U / M3U8 {#m3u}

<!--mac-->
- **Par URL** : collez l'adresse de la playlist fournie par votre fournisseur.
- Si l'adresse est de la forme `get.php?username=…&password=…` (le cas le plus courant chez les fournisseurs par abonnement), Kastideo la reconnaît et l'enregistre en **Xtream Codes** : le chargement est beaucoup plus rapide, le guide TV est inclus et le mot de passe est rangé dans le trousseau. Les sources de ce type déjà enregistrées sont converties automatiquement.
- **Par fichier** : choisissez un fichier `.m3u` ou `.m3u8` sur votre Mac. Kastideo garde l'autorisation d'y accéder pour pouvoir l'actualiser.
- Les catégories proviennent de l'attribut `group-title`, les logos de `tvg-logo` et l'association au guide TV de `tvg-id`.
- Kastideo classe automatiquement les entrées en Direct, Films ou Séries d'après leur adresse.
<!--/mac-->

<!--pc-->
Adresse de la playlist ou fichier sur le disque (**Choisir un fichier…**). Une adresse « get.php?username=…&password=… » est reconnue et transformée en source Xtream, bien plus rapide et plus complète (fiches, épisodes, derniers ajouts).
<!--/pc-->

## Dossiers (disque, clé USB, NAS) {#dossiers}

<!--mac-->
Pour regarder les vidéos rangées sur le Mac, un disque externe, une clé USB ou un NAS :

1. Réglages > Sources > **Ajouter** > type **Dossiers (disque, USB, NAS)**.
2. **Ajouter un dossier…** : choisissez un ou plusieurs dossiers (par exemple « Films » et « Séries »). Pour un **NAS**, montez d'abord le partage dans le Finder (**Aller > Se connecter au serveur…**, par exemple `smb://nas.local/Vidéos`), puis choisissez-le dans la liste des volumes.
3. **Ajouter** : Kastideo examine les dossiers et leurs sous-dossiers.

Les vidéos sont reconnues d'après leur nom :

- **Films** : « Inception (2010).mkv », « The.Matrix.1999.1080p.BluRay.mkv », ou un dossier « Le Fabuleux Destin (2001) » qui contient le film. Ils apparaissent dans **Films**, rubrique « Films · nom du dossier ».
- **Séries** : « Breaking.Bad.S01E02.mkv », « Friends 1x05.mp4 », ou un dossier « Kaamelott/Saison 3/12 - Le Tourment.avi ». Les épisodes sont regroupés en une série, avec ses saisons, dans **Séries**.
- **Autres vidéos** (vacances, caméra…) : rubrique **Vidéos · nom du dossier**, dans Films.

Les dossiers sont examinés à chaque lancement puis toutes les 20 minutes : une vidéo ajoutée apparaît toute seule. Si le disque est débranché ou le partage déconnecté, un message l'indique sous la source et la liste précédente est gardée. Les **sous-titres** placés à côté d'une vidéo (« Inception (2010).srt », « Inception (2010).fr.srt ») sont chargés à la lecture.

Avec une **clé TMDB** (Réglages > Général), les films et séries reçoivent automatiquement **affiche et résumé**. Si le nom du fichier trompe la recherche, clic droit sur l'affiche (ou lien en bas de la fiche) > **Corriger la fiche…** : cherchez le bon titre et choisissez-le ; le choix est retenu.
<!--/mac-->

<!--pc-->
Réglages > Sources > **Ajouter une source** > **Dossiers**, puis **Ajouter un dossier…** (disque interne, disque ou clé USB) ou saisissez un **chemin réseau** et cliquez sur **+** : `\\NAS\Vidéos` ou un lecteur réseau (`Z:\`) sous Windows, un partage monté (`/mnt/nas/videos`, `/media/…`) sous Linux. Plusieurs dossiers peuvent former une même source. Sur **Android TV** (et Android), un chemin **SMB** est aussi accepté : `smb://NAS/Vidéos` (ou `\\NAS\Vidéos`) ; renseignez l'identifiant et le mot de passe du partage, ou laissez vide pour un accès invité. SMB 2.1 ou plus ancien uniquement.

- **Films** reconnus par leur nom : « Inception (2010).mkv », « The.Matrix.1999.1080p.BluRay.mkv », dossier « Le Fabuleux Destin (2001) ». Rubrique « Films · nom du dossier ».
- **Séries** : « Breaking.Bad.S01E02.mkv », « Friends 1x05.mp4 », dossiers « Série/Saison 1/… ». Les épisodes sont regroupés par série et par saison dans **Séries**.
- **Autres vidéos** : rubrique **Vidéos · nom du dossier** dans Films.
- Examen à chaque lancement puis toutes les 20 minutes. Disque débranché : un message l'indique et la liste précédente est gardée. Les sous-dossiers illisibles (« System Volume Information »…) sont ignorés.
- **Sous-titres** placés à côté (« Film.srt », « Film.fr.srt ») chargés à la lecture.
- Avec une **clé TMDB**, **affiches et résumés** sont ajoutés automatiquement ; clic droit > **Corriger la fiche…** pour choisir le bon titre quand le nom du fichier trompe la recherche.
<!--/pc-->

## Jellyfin, Emby et Plex {#serveurs}

<!--mac-->
### Jellyfin et Emby

1. Réglages > Sources > **Ajouter** > **Jellyfin** ou **Emby**.
2. **Rechercher sur le réseau** trouve les serveurs de la maison ; cliquez sur le vôtre pour remplir l'adresse. Sinon saisissez-la (par exemple `192.168.1.10` : le port 8096 est ajouté).
3. Votre **identifiant** et votre **mot de passe** Jellyfin / Emby — **facultatif** : laissez-le vide si le compte n'en a pas (une **clé d'API** du tableau de bord peut aussi le remplacer). **Tester la connexion** vérifie l'adresse. Une adresse copiée depuis le navigateur (« …:8096/web/index.html#!/home ») est ramenée à celle du serveur.
4. **Ajouter** : l'identifiant est vérifié, puis les bibliothèques de films, séries et vidéos apparaissent dans **Films** et **Séries** (rubriques « nom de la bibliothèque · nom du serveur »), avec les affiches et les fiches du serveur.

La lecture est **directe**, sans conversion par le serveur. Le mot de passe et la session sont rangés dans le trousseau.

### Plex

1. Réglages > Sources > **Ajouter** > **Plex**.
2. **Se connecter avec Plex** ouvre plex.tv dans le navigateur : connectez-vous et autorisez Kastideo. De retour dans Kastideo, choisissez le serveur de votre compte.
3. Vous pouvez aussi saisir l'adresse du serveur (port 32400) et son **jeton** (X-Plex-Token). Le jeton est **facultatif** si le serveur autorise le réseau local sans authentification (Plex > Réglages > Réseau > « Liste des adresses IP et réseaux autorisés sans authentification »).
4. **Ajouter** : les bibliothèques de films et de séries apparaissent dans **Films** et **Séries**.
<!--/mac-->

<!--pc-->
Réglages > Sources > **Ajouter une source** > **Jellyfin**, **Emby** ou **Plex**. **Rechercher sur le réseau** trouve les serveurs de la maison : cliquez sur le vôtre pour remplir le formulaire (sinon saisissez l'adresse ; sans port, 8096 ou 32400 est ajouté).

- **Jellyfin / Emby** : identifiant et mot de passe — **facultatif** si le compte n'en a pas (ou une **clé d'API** du tableau de bord). **Tester** vérifie l'adresse ; en cas d'échec, la réponse exacte du serveur s'affiche.
- **Plex** : **Se connecter avec Plex** ouvre plex.tv dans le navigateur ; autorisez Kastideo, puis choisissez le serveur de votre compte. Ou saisissez l'adresse et le **jeton** (X-Plex-Token), facultatif si le serveur autorise le réseau local sans authentification.
- Les bibliothèques apparaissent dans **Films** et **Séries** (« nom de la bibliothèque · nom du serveur »), avec les affiches, fiches, saisons et épisodes du serveur. Lecture directe, sans conversion.
- **Reprise et « vu » partagés dans les deux sens** : la position est transmise au serveur pendant la lecture et celle de vos autres appareils est reprise. Clic droit > **Marquer comme vu / non vu** ; pastille **Vu** sur les affiches.

> Pare-feu Windows : à la première recherche, autorisez Kastideo sur les réseaux privés pour que les serveurs puissent répondre.
<!--/pc-->

## Reprise et « vu » partagés avec les serveurs {#reprise-serveurs}

<!--mac-->
Avec Jellyfin, Emby et Plex, la position de lecture est transmise au serveur pendant la lecture : un film commencé dans Kastideo se reprend sur la télévision, et inversement. Un film vu jusqu'au bout est marqué **vu** sur le serveur. Clic droit sur un film ou un épisode > **Marquer comme vu / non vu** (aussi pour les fichiers des dossiers). Une pastille **Vu** s'affiche sur les affiches, une coche dans la liste des épisodes.

> Recherche sur le réseau : au premier usage, macOS demande l'autorisation d'accéder au **réseau local** ; acceptez-la (Réglages Système > Confidentialité et sécurité > Réseau local, sinon).
<!--/mac-->

## Guide TV (XMLTV) {#guide}

<!--mac-->
Chaque source peut avoir une adresse de guide TV au format XMLTV (`.xml` ou `.xml.gz`). Si vous la laissez vide, Kastideo utilise celle du serveur Xtream ou celle annoncée dans la playlist (`url-tvg`). Le guide est conservé de 6 h en arrière à 48 h en avant. Il est rechargé quand il arrive à moins de 12 h de sa fin (vérification toutes les heures si Kastideo reste ouvert). Si le fournisseur envoie un guide vide ou illisible, les programmes déjà connus sont conservés et un message l'indique sous la source (Réglages > Sources).

**Savoir d'où vient le guide.** Sous chaque source, Réglages > Sources indique combien de programmes le fournisseur a envoyés. Le bouton **Recharger le guide TV** (icône calendrier) relance le téléchargement du guide du fournisseur et du guide de secours. Les lignes du fournisseur qui ne sont que des **séparateurs de catégories** (« ♣♦♣---|FR| FRANCE FHD |FR|---♣♦♣ ») sont ignorées ; une version 4K ou FHD sans programme propre reprend celui de la version HD de la même chaîne ; les chaînes sans programme affichent « Programme non disponible ». Le **Journal**, sujet **Guide TV**, détaille chaque tentative : adresse demandée, réponse du serveur (code, taille, durée), nombre de chaînes et de programmes reçus, période couverte, nombre de vos chaînes reliées au guide du fournisseur, au guide de secours ou à aucun, et — si le guide ne contient rien d'exploitable — le début de la réponse du serveur.
<!--/mac-->

<!--pc-->
Le guide indiqué par le fournisseur est chargé en arrière-plan et gardé sur le disque. Le champ facultatif **Guide TV (XMLTV)** d'une source permet d'utiliser un autre guide (.xml ou .xml.gz).
<!--/pc-->

## Guide TV de secours (xmltvfr.fr) {#guide-secours}

**Nouveau : Réglages > Guides TV** (Mac, iPhone, iPad, Apple TV, Windows, Linux, Android) rassemble tout :

- **l'état du guide de chaque source** : nombre de programmes reçus du fournisseur, erreur éventuelle, bouton **Recharger** ;
- **Fusionner avec un guide complémentaire** : xmltvfr.fr **France (~400 chaînes)** par défaut, ou Complet, TNT, ou votre propre adresse XMLTV. Le fournisseur reste prioritaire, le guide complémentaire ne remplit que les trous ;
- **en cas d'échec**, le dernier guide reçu est conservé (programmes à venir et 14 jours passés pour le replay) et un bandeau en haut du Guide TV indique la cause, avec **Réessayer**.

Dans la fiche d'une source, le champ du guide XMLTV peut rester vide (**guide du fournisseur, automatique**) ; le menu **Choisir** propose aussi les guides xmltvfr.fr et vos adresses personnelles déjà utilisées, pour **remplacer** le guide du fournisseur.

<!--mac-->
Le guide de votre fournisseur peut être incomplet ou momentanément vide. Kastideo le complète avec un **guide de secours** gratuit, celui de **xmltvfr.fr** (guide « Complet » par défaut : environ 785 chaînes françaises et étrangères, 5 jours, mis à jour chaque jour) :

- seules les chaînes **sans programme** chez votre fournisseur sont complétées ; le guide du fournisseur reste prioritaire ;
- les chaînes sont reliées **par leur nom** : « |FR| TF1 FHD » → TF1, « |FR| FRANCE 2 UHD » → France 2, « |FR| TF1 4K » → TF1 4K ;
- le guide de secours est rechargé toutes les 12 heures.

Réglages > Général > **Guide TV de secours** : activer ou désactiver, choisir un autre guide xmltvfr.fr (France ~400 chaînes, TNT) ou saisir n'importe quelle adresse XMLTV, **Actualiser maintenant**, et voir combien de chaînes ont été reliées aux vôtres.
<!--/mac-->

<!--pc-->
Réglages > Général > **Guide TV** : un guide de secours complète les chaînes sans programme dans le guide du fournisseur, en les rapprochant par leur nom. Choisissez un guide xmltvfr.fr ou saisissez une adresse ; **Recharger le guide** relance tous les téléchargements. Le bouton **Journal du guide** ouvre le Journal sur le sujet *Guide TV* : adresse demandée, réponse du fournisseur (code, taille, durée), chaînes et programmes reçus, période couverte, nombre de vos chaînes reliées au fournisseur, au secours ou à aucun guide, et — si le guide est inutilisable — le début de la réponse du serveur. Les programmes du fournisseur sont filtrés sur les identifiants de vos chaînes : si le guide contient des programmes mais aucun pour vos chaînes, le journal montre les identifiants des deux côtés.
<!--/pc-->

## Gérer les sources {#gerer-sources}

<!--mac-->
Ouvrez **Kastideo > Réglages… (⌘,)**, onglet **Sources**, ou cliquez sur le bouton **Sources** de la barre d'outils.

- L'interrupteur active ou désactive une source sans la supprimer.
- Les boutons permettent d'actualiser, de modifier ou de supprimer une source.
- En cas d'erreur, le message s'affiche en rouge sous la source et un triangle orange apparaît dans la barre latérale.
<!--/mac-->

<!--pc-->
Réglages > **Sources** : **modifier** une source (bouton crayon : nom, serveur, identifiant, mot de passe, adresse de la playlist, guide TV — favoris, récents et corrections de chaînes sont gardés), l'actualiser, la supprimer, voir l'état de son guide TV. Le bouton **œil** affiche le mot de passe (ou la clé TMDB) pour le vérifier. Les sources sont actualisées au démarrage si leur dernière mise à jour date de plus de 6 heures (réglable). Si une actualisation renvoie une section vide, la précédente est gardée.
<!--/pc-->

Pendant la vérification ou le téléchargement des chaînes, films et séries d'un abonnement (et quand les listes sont recalculées après un changement de catégories), un bandeau **Mise à jour du catalogue** s'affiche en haut de l'écran. L'application peut sembler figée quelques secondes, voire une minute sur un gros catalogue : c'est normal, le bandeau disparaît tout seul.

# Naviguer

## L'écran d'accueil {#accueil}

**Résultats de la recherche** : une rangée par type (Films, Séries, Direct, Mes vidéos) avec le nombre de résultats et **Voir tout**. Sous chaque titre : type, année, qualité (4K, FHD, HDR…), langue (MULTI, VOSTFR, VF…) et catégorie du fournisseur, pour distinguer les versions d'un même film ; sur TV, le titre complet défile quand la vignette est choisie. Sur TV, chaque écran Direct, Films, Séries et Mes vidéos a aussi un bouton **Rechercher** (▲ depuis les catégories sur Android TV) qui cherche dans tout l'écran ; sur ordinateur, la recherche d'une catégorie porte elle aussi sur tout l'écran.

**Saisie et dictée sur TV** : OK sur la ligne de saisie ouvre une fenêtre de saisie avec le clavier virtuel du boîtier ; validez pour lancer la recherche. Si le clavier du boîtier ne s'affiche pas, choisissez **Clavier Kastideo** dans cette fenêtre : un clavier à l'écran, parcouru aux flèches, avec majuscules, accents (àéç), chiffres et symboles (&@#), et dans les recherches des raccourcis 4K, FHD, HD, HDR, VF, VOSTFR, MULTI, VO ; les résultats se mettent à jour à chaque lettre, Menu efface une lettre, Retour ferme le clavier. Disposition ABC ou AZERTY dans Réglages > Style d'affichage > Clavier Kastideo. Sur les boîtiers Android TV qui ont une dictée (NVIDIA Shield, Mi TV Stick, Google TV, box d'opérateurs avec Google Assistant…), un bouton **micro** à droite de la ligne (▶ puis OK) lance la dictée ; la touche Recherche ou micro de la télécommande fait de même quand le boîtier la laisse à Kastideo (sinon, elle ouvre l'assistant du boîtier). Sans dictée disponible (souvent les Fire TV), le bouton est masqué : le micro du clavier du boîtier reste utilisable. Sur Apple TV, maintenez le bouton micro de la télécommande Siri dans le clavier. **Recherches récentes** : vos dernières recherches s'affichent sous la ligne de saisie ; OK les relance, Menu en retire une, « Effacer l'historique » les supprime toutes.

**Reprendre la lecture sur TV** : sur un contenu de la rangée, **appui long sur OK** (ou touche Menu) pour le retirer de la rangée ou vider toute la rangée, sans le marquer comme vu.

<!--mac-->
![L'écran d'accueil](img:home)

Kastideo s'ouvre sur l'**accueil**, de haut en bas :

- le **champ de recherche**, qui cherche d'un coup dans les chaînes, les films et les séries ; un clic sur un résultat l'ouvre ;
- les grands pavés **Direct**, **Films** et **Séries**, et **Mes vidéos** dès qu'une source [Dossiers, Jellyfin, Emby ou Plex](help:mes-videos) existe ; chaque pavé indique le nombre de chaînes, films, séries ou vidéos ;
- les boutons **Favoris**, **Récents**, **Guide TV**, **YouTube** et **Enregistrements** (un badge indique le nombre d'éléments, ou les enregistrements et téléchargements en attente) ;
- la rangée **À la télé maintenant** : pastilles par thème (Sport, Info, Films…) et **Ce soir**, qui ouvrent le [direct par thème](help:direct-theme) ;
- la rangée **Reprendre la lecture** : films et épisodes entamés, un clic reprend là où vous vous étiez arrêté ;
- si une lecture est en cours, un bandeau **En cours de lecture** permet d'y **retourner** ou de l'**arrêter**.

Pour revenir à l'accueil à tout moment : bouton **Accueil** (maison) en haut à gauche de la barre d'outils, **⌘0**, ligne **Accueil** de la barre latérale, ou touche **H** en interface TV.

Le **numéro de version** est affiché discrètement en bas à droite, avec le bouton **?** et le bouton **Offrir un café** ; un clic sur la version ouvre les nouveautés.
<!--/mac-->
<!--pc-->
![L'écran d'accueil](img:homepc)

Kastideo s'ouvre sur l'**accueil**, de haut en bas :

- l'**en-tête** : logo, nom et, à droite, trois boutons : **Aide** (**F1**), **Journal de lecture** et **Réglages** (**Ctrl+,**) ; un petit cercle tourne pendant l'actualisation des sources ;
- le **champ de recherche**, qui cherche d'un coup dans les chaînes, les films et les séries ; un clic sur un résultat l'ouvre ;
- les grands pavés **Direct**, **Films** et **Séries**, et **Mes vidéos** dès qu'une source [Dossiers, Jellyfin, Emby ou Plex](help:mes-videos) existe ; chaque pavé indique le nombre de chaînes, films, séries ou vidéos ;
- les boutons **Favoris**, **Récents**, **Guide TV**, **MultiVue**, **YouTube** et **Enregistrements** (un badge indique le nombre d'éléments, de chaînes dans la MultiVue, ou d'enregistrements et téléchargements en attente) ;
- la rangée **Reprendre la lecture** : films et épisodes entamés, un clic reprend là où vous vous étiez arrêté ;
- si une lecture est en cours, un bandeau **En cours de lecture** permet d'y **retourner** ou de l'**arrêter** ;
- si aucune source n'est ajoutée, une carte **Aucune source** propose **Ajouter une source**.

En bas à droite : le bouton **Offrir un café** (masquable dans Réglages > À propos) et le numéro de version.

Pour revenir à l'accueil à tout moment : ligne **Accueil** de la barre latérale, **Ctrl+0**, ou touche **H** en interface TV.

**Sur téléphone et tablette Android**, l'accueil s'adapte à la largeur de l'écran : en dessous d'environ 720 px (téléphone, ou tablette en portrait), les quatre pavés passent sur **deux colonnes** et l'en-tête se réduit. **Sur Android TV**, les boutons se choisissent à la télécommande (liseré visible) et **OK** ouvre.
<!--/pc-->

## Mes vidéos {#mes-videos}

<!--mac-->
Dès qu'une source **Dossiers**, **Jellyfin**, **Emby** ou **Plex** existe, une tuile **Mes vidéos** apparaît sur l'accueil (et une ligne dans la barre latérale, **⌘8**). Elle réunit vos vidéos, à part de l'IPTV :

- **À la une** : **Reprendre la lecture** (films et épisodes entamés), **Ajouts récents**, **Films à voir**, puis une rangée Films, Séries et Vidéos ;
- **Films**, **Séries**, **Vidéos** : grilles avec recherche, filtres (**genre**, **année**, **non vus**) et tri (titre, ajout récent, année) ;
- **Dossiers** : parcourez vos dossiers et sous-dossiers comme dans le Finder (fil d'Ariane pour remonter), et les bibliothèques des serveurs ;
- **Sources** : toutes, ou une seule (NAS, Emby, Plex…). Un triangle orange signale une erreur : clic droit > **Détails de l'erreur…** affiche la requête et la **réponse exacte du serveur** (bouton **Copier**), puis **Réessayer**.

Dans **Films** et **Séries**, le sélecteur **Tout / IPTV / Mes vidéos** (barre latérale, au-dessus des catégories) choisit ce qui est affiché : l'IPTV seul (par défaut), vos vidéos seules, ou les deux mélangés. Les catégories de vos vidéos ne sont jamais masquées par le réglage des pays.
<!--/mac-->

<!--pc-->
Dès qu'une source **Dossiers**, **Jellyfin**, **Emby** ou **Plex** existe, une tuile **Mes vidéos** apparaît sur l'accueil (raccourci **Ctrl+8**). Elle réunit vos vidéos, à part de l'IPTV :

- **À la une** : **Reprendre la lecture** (films et épisodes entamés), **Ajouts récents**, **Films à voir**, puis une rangée Films, Séries et Vidéos ;
- **Films**, **Séries**, **Vidéos** : grilles avec recherche, filtres (**genre**, **année**, **non vus**) et tri (titre, ajout récent, année) ;
- **Dossiers** : parcourez vos dossiers et sous-dossiers comme dans l'explorateur de fichiers (fil d'Ariane pour remonter), et les bibliothèques des serveurs ;
- **Sources** : toutes, ou une seule (NAS, Emby, Plex…). Un triangle orange signale une erreur : clic droit > **Détails de l'erreur…** (ou bouton **Détails**) affiche la requête et la **réponse exacte du serveur**, puis **Réessayer**.

Dans **Films** et **Séries**, le sélecteur **Tout / IPTV / Mes vidéos** (barre latérale, au-dessus des catégories) choisit ce qui est affiché : l'IPTV seul (par défaut), vos vidéos seules, ou les deux mélangés. Les catégories de vos vidéos ne sont jamais masquées par le réglage des pays.
<!--/pc-->

## Retirer un contenu de « Reprendre la lecture » {#retirer-reprise}

<!--mac-->
Un clic droit sur une vignette de **Reprendre la lecture** (accueil, interface Cinéma, Mes vidéos ; appui long sur Android) propose :

- **Retirer de « Reprendre la lecture »** : la vignette disparaît de la rangée, mais la **position reste mémorisée** : en relançant le film plus tard, la lecture reprend où elle en était.
- **Vider « Reprendre la lecture »** : retire toutes les vignettes de la rangée.

Un bandeau **Annuler** reste affiché quelques secondes. Un contenu retiré **réapparaît** dans la rangée dès que vous le regardez de nouveau ; en attendant, il figure dans « Regardés récemment ».
<!--/mac-->

## Trier et filtrer Mes vidéos {#filtres-videos}

<!--pc-->
Sur **Windows, Linux et Android**, le bouton **flèche** inverse le sens du tri et **Regrouper par** range les affiches en **sections** (source, catégorie / dossier / album, type, année, mois d'ajout ; plusieurs critères à la fois). Le tout est mémorisé.
<!--/pc-->

Dans **Mes vidéos**, les vues **Films**, **Séries** et **Vidéos** ont une barre de filtres. Vos choix sont **mémorisés** : ils sont retrouvés au prochain lancement. Le bouton **Réinitialiser** remet tous les filtres à zéro (le tri est conservé).

- **Source** : quand plusieurs sources sont ajoutées (dossier local, Emby, Jellyfin, Plex…), choisissez de n'afficher que l'une d'elles. Dans la vue « toutes les sources », une **pastille** sur chaque affiche indique d'où vient le film.
- **Genre**, **Année**.
- **Pays** et **Langue** : d'après la fiche TMDB (ou celle du serveur Emby, Jellyfin, Plex).
- **Qualité** : **4K** (2160p, UHD), **HD** (1080p, 720p, Blu-ray, WEB-DL…) ou autre, d'après le nom du fichier.
- **État** : **Non vus**, **En cours**, **Vus** ou **Favoris**.
- **Tri** : titre, ajout récent, année, **note TMDB** ou **durée**.

Les notes, durées, pays et langues des fichiers de vos dossiers viennent de TMDB (une [clé TMDB](help:tmdb) est nécessaire) : elles apparaissent au fil de la recherche des fiches, qui se complète en quelques minutes la première fois. Un film sans note est placé en dernier pour le tri par note.

## Colonnes et barre latérale {#colonnes}

![Colonnes et barre latérale](img:layout)

<!--mac-->
En interface Classique, la fenêtre comporte trois colonnes :

- **Barre latérale** : Accueil, Direct, Films, Séries, Favoris, Récents, Guide TV, puis les catégories de la section choisie et l'état de vos sources.
- **Liste** : les éléments de la section ou de la catégorie, avec le programme en cours pour les chaînes. Le champ **Rechercher** filtre la liste sans tenir compte des majuscules ni des accents.
- **Lecteur** : la vidéo, avec en dessous le programme en cours, sa progression et les programmes suivants.

Un clic droit sur un élément permet de l'ajouter aux favoris ou de copier l'adresse du flux.
<!--/mac-->

<!--pc-->
Sélecteur Direct / Films / Séries, puis : toutes les chaînes ou tous les films, **Favoris**, **Récents**, et pour le direct **Thèmes**, **Guide TV** et **MultiVue** ; **Enregistrements** ; les **catégories**. En bas : enregistrement et téléchargement en cours (progression, temps restant) et **Réglages**.
<!--/pc-->

## Trois interfaces au choix {#interfaces}

<!--mac-->
Kastideo propose trois présentations, que vous choisissez **séparément pour le direct, les films, les séries, et les favoris / récents** :

- **Classique** : les trois colonnes décrites dans [Colonnes et barre latérale](help:colonnes).
- **TV** (direct uniquement) : voir [L'interface TV](help:interface-tv).
- **Cinéma** : un grand **bandeau « à la une »** qui défile (voir [Le bandeau « à la une »](help:bandeau)), puis des **rangées horizontales** : reprise, favoris et une rangée par catégorie. Les films et séries s'affichent en affiches, les chaînes en vignettes avec le programme en cours. Un clic sur une chaîne ouvre le lecteur en plein cadre. Un clic sur l'affiche d'un **film** ou d'une **série** ouvre d'abord sa **fiche** : grande image de fond, affiche, année, durée, genres, note, résumé, réalisateur, distribution (avec photos), bouton **Retour à Films** (ou Séries) en haut à gauche, boutons **Lire** / **Reprendre**, **Voir les épisodes**, **Bande-annonce**, **Télécharger** et favori. Les informations viennent de votre fournisseur IPTV ; ajoutez une clé **TMDB** gratuite (Réglages > Général > Fiches des films et séries) pour des fiches plus complètes. **Retour** (ou Échap) revient au catalogue. En haut de la fenêtre, les onglets **Direct / Films / Séries / Guide TV / Favoris / Récents / Enregistrements** remplacent la barre latérale ; la recherche fonctionne comme en Classique. « Tout voir » ouvre une catégorie complète en grille.

Pour changer d'interface :

- le bouton **Interface** de la barre d'outils (il s'applique au type de contenu affiché),
- menu **Présentation** : **⌥⌘1** Classique, **⌥⌘2** Cinéma, **⌥⌘3** TV (direct),
- ou **Réglages > Apparence**.

Par exemple : TV pour le direct et Cinéma pour les films et séries. La section **Enregistrements** s'affiche toujours en interface Classique. Le choix par défaut est Classique partout.
<!--/mac-->

<!--pc-->
Réglages > Apparence > **Interface par type de contenu** :

- **Classique** : trois colonnes (barre latérale, liste avec le programme en cours, lecteur ou fiche à droite).
- **Cinéma** : bandeau « à la une », affiches ou vignettes en rangées horizontales, fiche en page entière. Pour le direct : rangées « Sport en ce moment », « Info en direct », « Ce soir » par thème, favoris, récents, catégories ; un clic ouvre la chaîne en plein cadre, **Retour** (ou Échap) l'arrête.
- **TV** (direct seulement) : la chaîne en plein cadre, comme sur un téléviseur (voir [L'interface TV](help:interface-tv)).
<!--/pc-->

## Le bandeau « à la une » (Cinéma) {#bandeau}

<!--mac-->
En haut des sections Films et Séries, un **carrousel plein cadre** fait défiler une sélection : grande image de fond, affiche, titre, année, durée, genres, note, résumé et boutons **Lire** (ou **Reprendre** / **Voir les épisodes**), **Plus d'infos** (la fiche) et **Bande-annonce**. Il mélange :

- les **tendances de la semaine** sur TMDB que l'on retrouve dans votre catalogue (clé TMDB nécessaire) ;
- les **derniers ajouts** de votre fournisseur ;
- une **sélection d'une catégorie** de votre choix (par exemple « Nouveautés » ou « Netflix »), ou de tout le catalogue au hasard.

Le défilement s'arrête quand la souris survole le bandeau ; les flèches et les points permettent de naviguer. En **Direct**, le bandeau montre le **programme en cours** de vos chaînes favorites et récentes, avec sa progression, le programme suivant et **Regarder**.

Réglages > Apparence > **Bandeau « à la une »** : afficher ou masquer, hauteur (compact, normal, grand), vitesse de défilement, sources du carrousel et catégories des films et des séries.
<!--/mac-->

<!--pc-->
Il fait défiler des films ou séries (tendances de la semaine sur TMDB disponibles chez vous, derniers ajouts, sélection d'une catégorie) ou, pour le direct, le programme en cours de vos chaînes. Flèches au survol, arrêt quand la souris le survole. Réglages > Apparence > **Bandeau « à la une »** : afficher ou masquer, hauteur, vitesse, sources.
<!--/pc-->

## Pays et langues (Cinéma) {#pays}

<!--mac-->
Votre fournisseur mélange souvent plusieurs pays (catégories « FR| … », « |PT| … », « ITALIA »…). Réglages > Apparence > **Pays et langues (interface Cinéma)** liste les pays repérés dans les noms de vos catégories, avec le nombre de contenus : cochez ceux que vous voulez voir. Les **derniers ajouts**, les **tendances**, le **bandeau « à la une »** et les **rangées par catégorie** de l'interface Cinéma ne montrent alors que ces pays. **Garder les catégories sans pays indiqué** conserve les catégories comme « Action » ou « Nouveautés ». **Tous les pays** revient à l'affichage complet. Les listes de l'interface Classique et la recherche restent complètes.
<!--/mac-->

<!--pc-->
Votre fournisseur mélange souvent plusieurs pays (catégories « FR| … », « |PT| … », « ITALIA »…). Réglages > Apparence > **Pays et langues (interface Cinéma)** liste les pays repérés dans les noms de vos catégories, avec le nombre de contenus : choisissez ceux à montrer. Les **derniers ajouts**, les **tendances**, le **bandeau « à la une »** et les **rangées par catégorie** de l'interface Cinéma ne montrent alors que ces pays. **Garder les catégories sans pays indiqué** conserve les catégories comme « Action » ou « Nouveautés ». **Tous** revient à l'affichage complet. Les listes et la recherche restent complètes.
<!--/pc-->

## L'interface TV (direct) {#interface-tv}

<!--mac-->
La chaîne occupe tout le cadre, comme sur une télévision. Au premier affichage, Kastideo reprend la dernière chaîne regardée.

- **Panneau de chaînes** : touche **←**, **Entrée**, ou approchez la souris du bord gauche. Il liste les chaînes avec numéro, logo, programme en cours et progression. Le menu en haut filtre par **Toutes / Favoris / Récents / catégorie**, et le champ **Rechercher** filtre par nom. Il se referme seul après quelques secondes (touche **→** ou **Échap** pour le fermer tout de suite).
- **Zapping** : **↑ / ↓** chaîne précédente / suivante de la liste affichée, **B** retour à la chaîne précédente.
- **Numéro de chaîne** : tapez les chiffres (par exemple **1** puis **2**) ; la chaîne s'ouvre après 1,6 s ou avec **Entrée**. Si votre fournisseur ne numérote pas ses chaînes, le numéro désigne la position dans la liste affichée.
- **Bandeau d'information** : s'affiche cinq secondes à chaque changement de chaîne (logo, numéro, programme en cours, horaires, programme suivant, heure). **I** ou **→** l'affiche ou le masque.
- Autres touches : **F** favori, **M** muet, **Espace** pause (direct en différé).
- Double-clic sur l'image ou **⌘↩** : plein écran ; la barre d'outils se masque.
- Les touches du clavier ne fonctionnent pas pendant la saisie dans le champ de recherche. Les onglets en haut de la fenêtre permettent de passer aux Films, aux Séries, etc.
<!--/mac-->

<!--pc-->
- **↑ / ↓** : chaîne précédente / suivante ; **tapez un numéro** (jusqu'à 4 chiffres).
- **←** ou bord gauche : **panneau des chaînes** (filtre, recherche, programme en cours).
- **→** ou **I** : **bandeau d'information** (programme en cours et suivant).
- **B** : chaîne précédente — **F** : favori — **M** : son — **Espace** : pause — **G** : guide TV — **H** : accueil.
<!--/pc-->

## Le Guide TV en grille {#guide-grille}

**Chaînes à l'ouverture du guide** (Réglages, rubrique Replay) : **Toutes les chaînes** (par défaut), **Favoris** ou **Récents**. Si la sélection est vide, le bouton **Afficher toutes les chaînes** la remplace d'un geste ; le menu de filtre en haut du guide permet aussi d'en changer à tout moment.

<!--pc-->
Réglages > Général > Page de départ > **À l'ouverture du guide** : **Maintenant** (heure actuelle) ou **Dernière position** (l'heure et la catégorie de votre dernière visite). Sur la fiche d'une série, **Vu / non vu** marque une saison ou toute la série.
<!--/pc-->

<!--mac-->
Section **Guide TV** (barre latérale, onglet **Guide TV** des interfaces Cinéma et TV, **⌘7**, ou touche **G** en interface TV). Les chaînes sont en lignes, les heures en colonnes ; le trait rouge marque l'heure actuelle.

- **‹ ›** décalent la grille, **Maintenant** revient à l'heure actuelle, le menu de la date saute à un autre jour (19 h pour les jours suivants).
- Choisissez la durée affichée (**2 h / 3 h / 6 h**), filtrez par **favoris**, **récents** ou **catégorie**, ou recherchez une chaîne.
- Cliquez sur un programme : description, bouton **Regarder**, **Enregistrer** (programme en cours) ou **Programmer l'enregistrement** (programme à venir). Un point rouge signale un enregistrement programmé.
- Les jours passés (menu de la date, section **Revoir**) et les programmes marqués ↺ permettent le **replay** (voir [Replay](help:replay)).
- Cliquez sur le nom d'une chaîne pour la regarder. Seules les chaînes ayant des programmes sont listées : si la grille est vide, vérifiez l'adresse du guide dans les réglages de la source.
<!--/mac-->

<!--pc-->
Accueil, barre latérale du direct, **Ctrl+7** ou touche G en interface TV. Chaînes en lignes, heures en colonnes, trait rouge sur l'heure actuelle ; **‹ Maintenant ›**, choix du jour, durée affichée 2 h / 3 h / 6 h, filtre (toutes, favoris, récents, thème, catégorie) et recherche. Un clic sur un programme ouvre sa fiche : **Regarder**, **Enregistrer**, **Programmer l'enregistrement** (point rouge dans la grille) ou **M'alerter au début** (cloche). Sur un programme passé d'une chaîne à replay (↺) : **Revoir** ou **Enregistrer ce replay** ; les jours passés sont dans le menu de la date.
<!--/pc-->

## Le Direct par thème {#direct-theme}

<!--mac-->
La section **Thèmes** de la barre latérale (sous Direct) classe le direct par **thème** — Sport, Auto-Moto (sports mécaniques), Films, Séries, Info, Documentaires, Nature / Chasse & Pêche, Jeunesse, Divertissement, Cuisine & Maison, Musique, Généralistes, Régional (France 3 régions, télévisions locales), International (chaînes étrangères), Religion, Radio — sans les catégories que vous avez masquées. Trois modes :

- **En ce moment** : ce qui est diffusé maintenant, classé d'après le **genre du programme** dans le guide TV (un film sur une chaîne généraliste apparaît dans « Films »), avec la progression. Les chaînes **sans programme au guide** sont quand même proposées si leur **nom suffit à les classer** (beIN Sports → Sport…) : elles s'affichent avec leur nom, sans progression.
- **Ce soir** : les programmes qui commencent entre **20 h et 23 h**. Clic droit sur un programme à venir > **M'alerter au début du programme**.
- **Chaînes** : les chaînes classées par spécialité. Le thème est déduit automatiquement du nom de la chaîne (beIN, Eurosport → Sport ; BFM, LCI → Info…) puis de ses programmes habituels ; clic droit > **Thème de la chaîne** pour le corriger.

Chaque chaîne n'apparaît **qu'une fois**, même si votre fournisseur la propose en plusieurs versions (4K, FHD, HD, SD) : Kastideo choisit la version adaptée à **votre connexion** (réglage **Automatique**, dans Réglages > Général > Lecture > Version des chaînes) — il descend d'un cran après une lecture instable et remonte après trois lectures fluides. Clic droit > **Version** pour en choisir une autre.

Les thèmes sont aussi proposés ailleurs : rangées « Sport en ce moment », « Films en cours »… en tête du Direct en interface **Cinéma**, filtre **Thèmes** du panneau de chaînes de l'interface **TV** et du **Guide TV**, et pastilles « À la télé maintenant » (et « Ce soir ») sur l'**accueil**.

Dans **Sport**, une seconde rangée filtre par **discipline** : Football, Rugby, Tennis, Basket, Sports de combat, Golf, Cyclisme, Handball, Sports mécaniques, Sports d'hiver, Hippisme, Athlétisme & natation (d'après le titre, le genre et la description des programmes).

**Contenus adultes** : les chaînes et contenus dont le nom contient « |XX| » (ou rangés dans une catégorie adulte) sont **masqués partout** par défaut. Pour les afficher, et faire apparaître le thème **Adulte** : Réglages > Général > Lecture > **Afficher les contenus adultes**. Un **code PIN** à 4 chiffres, facultatif, protège ce réglage : une fois défini (Réglages > Contenus adultes > Code PIN, sur toutes les versions Android, Windows et Linux), il est demandé pour afficher ou masquer les contenus adultes, et pour le modifier ou le supprimer. Il est inclus dans l'export de configuration. Sur Android TV, le code se saisit avec le **pavé numérique** de la télécommande, ou avec ▲ ▼ ◀ ▶. Sur Mac, iPhone, iPad et Apple TV, le code (facultatif) se règle sous l'interrupteur **Afficher les contenus adultes** : il est demandé pour l'activer ; Face ID / Touch ID peut le remplacer sur iPhone, iPad et Mac.

**Alertes de programme** (bouton 🔔 de la vue Thèmes) : Kastideo vous prévient deux minutes avant le début d'un programme dont le titre contient un mot choisi (« PSG », « Formule 1 »…), d'un thème sur vos chaînes favorites, ou d'un programme précis. Une notification et un bandeau **Regarder** apparaissent.
<!--/mac-->

<!--pc-->
Barre latérale > **Thèmes** : **En ce moment**, **Ce soir** (20 h – 23 h) ou **Chaînes**, filtrés par thème (Sport, Info, Films, Jeunesse, Documentaires…) et, pour le sport, par discipline. Une seule version par chaîne (FHD, HD ou SD selon la connexion). Clic droit : version de la chaîne, **thème de la chaîne** (pour corriger le classement), favoris, modifier la chaîne.
<!--/pc-->

## Chaînes du monde (iptv-org) {#chaines-du-monde}

**Mes pays** : Réglages > Sources > Chaînes du monde > **Mes pays**, ou appui long sur un pays de la colonne (clic droit sur ordinateur ; appui long sur OK à la télécommande, ★ = dans mes pays). Seuls les pays cochés restent dans la colonne, en tête et par nombre de chaînes, et dans les listes par catégorie ou par langue ; **Tous les pays**, en bas de la colonne, les montre tous le temps d'une visite. Aucun pays coché : tous sont affichés.

**Programme TV** : les chaînes françaises, belges, suisses, luxembourgeoises et monégasques reçoivent leur programme (guide xmltvfr.fr, mêmes identifiants qu'iptv-org, ou à défaut le programme de la même chaîne dans votre abonnement). Chaque chaîne affiche **En ce moment** avec une barre de progression et **À suivre** ; touchez la ligne du programme pour ouvrir sa **fiche** (sur Apple TV : appui long > **Programme en cours**). Dans le **Guide TV**, la rubrique **🌍 Chaînes du monde** les place dans la grille.

Sans abonnement (ou sans chaîne de direct dans l'abonnement), **Toutes les chaînes** du Guide TV affiche directement ces chaînes du monde.

Kastideo peut afficher des milliers de chaînes gratuites du monde entier, tirées de la base libre **iptv-org** (projet open source qui recense les flux diffusés publiquement par les chaînes elles-mêmes). Kastideo ne fournit ni n'héberge aucun flux.

### Activer la source

1. Ouvrez **Réglages > Sources** (iPhone et iPad : **Réglages > Contenu** ; Apple TV : **Réglages**, section Chaînes du monde).
2. Activez **Chaînes du monde (iptv-org)**.
3. La tuile **Chaînes du monde** apparaît sur l'accueil (sur téléphone : aussi dans l'onglet **Plus**). Désactivez la source pour la retirer.

### Parcourir

- **Pays** : liste des pays avec leur drapeau et le nombre de chaînes ; la France s'ouvre par défaut. Des pastilles filtrent par catégorie (Info, Sport, Jeunesse…).
- **Catégories** et **Langues** : toutes les chaînes d'une catégorie ou d'une langue, quel que soit le pays.
- **Favoris** : vos chaînes du monde favorites.
- La recherche du haut cherche une chaîne dans tous les pays.

Cliquez sur une chaîne pour la regarder dans le lecteur du Direct.

### Lecture, MultiVue et image dans l'image

- Une chaîne du monde se lit **dans l'écran Chaînes du monde** (lecteur en haut ; plein écran sur Apple TV et Android TV), jamais par le Direct de votre abonnement : son flux public ne prend **aucune connexion** de l'abonnement.
- Chaîne précédente / suivante : on zappe dans la liste du Monde affichée.
- **MultiVue** : les Chaînes du monde y apparaissent comme une source à part (jusqu'à 4 écrans), à côté d'une chaîne de votre abonnement.
- Plein écran / mode cinéma : bouton du lecteur, double-clic ou F11 ; Échap revient à la liste (et rend à la fenêtre sa taille).
- **Pause** : sur Mac, iPhone, iPad et Apple TV, les chaînes du monde (flux HLS) passent par le relais de flux de Kastideo, qui permet la pause et le différé comme pour un abonnement. Quelques flux (fragments MP4, chiffrés) restent sans pause.
- L'image dans l'image fonctionne comme pour les autres chaînes.
- Les Chaînes du monde fonctionnent **sans aucun abonnement** : l'écran de bienvenue propose un bouton **Chaînes du monde**.
- Le Journal indique l'adresse réellement lue (« lue depuis … »). Certaines chaînes françaises passent par les mêmes serveurs de diffusion que des abonnements IPTV : c'est normal, la connexion de l'abonnement n'est pas utilisée.

### En ligne ou hors ligne

Chaque nuit, la liste est testée : les chaînes qui ne répondent pas sont masquées. Kastideo teste aussi, depuis votre appareil, les chaînes affichées (résultat gardé 24 heures) : pastille **verte** en ligne, **grise** hors ligne, **orange** test en cours, contour vide non testée. Les chaînes en ligne passent en tête.

- **Hors ligne aussi** affiche les chaînes masquées.
- Le bouton **Retester** relance le test des chaînes affichées.
- Certaines chaînes ne sont visibles que depuis leur pays (géo-restriction) : elles peuvent être en ligne la nuit et hors ligne chez vous, ou l'inverse.

### Favoris

L'étoile (ou un appui long ; sur la télévision, un appui long sur OK) ajoute la chaîne aux **favoris du Direct** : vous la retrouvez avec vos autres chaînes favorites.

### Bon à savoir

- Les contenus adultes suivent le réglage **Afficher les contenus adultes**.
- La liste est gardée 24 heures ; **Réglages > Sources > Actualiser la liste** la recharge.
- Pas de guide TV pour ces chaînes pour le moment.

# Lecture

## L'essentiel {#lecture}

<!--pc-->
Sur **Windows, Linux et Android**, le menu **⋯** de la barre du lecteur donne la **vitesse** (films, épisodes), les **pistes audio**, les **sous-titres** et le **format de l'image** (ajuster, remplir l'écran, 16:9, 4:3). En direct, **◀◀ / ▶▶** passent à la chaîne précédente ou suivante de la catégorie, et la barre affiche le **programme en cours** avec sa progression et le programme suivant. Pour un épisode, **Suivant** et **Épisodes…** apparaissent, et l'épisode suivant démarre tout seul à la fin (désactivable dans Réglages > Général > Lecture).
<!--/pc-->

<!--mac-->
Kastideo lit tous les contenus avec le moteur **VLC** : direct au format MPEG-TS (.ts), HLS (.m3u8), MP4, MKV, AVI…

- La lecture démarre dès que vous sélectionnez une chaîne, un film ou un épisode.
- Pendant l'ouverture, le logo et le nom de la chaîne s'affichent. Le badge **« Prête en x s »** indique ensuite le temps de démarrage (désactivable dans les réglages).
- Les contrôles apparaissent au survol de la vidéo : lecture / pause, recul de 10 s et avance de 30 s pour les films et épisodes, barre de progression, volume (jusqu'à 200 %) et mode cinéma.
- Un clic sur la vidéo met en pause ; un **double-clic** active le **mode cinéma** : la fenêtre passe en plein écran et seule la **vidéo** reste affichée (ni colonnes ni barre d'outils ; le bouton vert de la fenêtre et **⌃⌘F** ont le même effet pendant une lecture). **Échap** ou **⌘↩** pour en sortir.
- **Reprise de la lecture** : pour les films et épisodes, Kastideo mémorise votre position. À la réouverture, la lecture reprend là où vous vous étiez arrêté, avec un message proposant de **recommencer au début**. Des barres de progression apparaissent dans les listes, les affiches et les épisodes. Désactivable, ou positions effaçables, dans les réglages.
- Pour les sources Xtream, le direct est lu au format MPEG-TS (.ts), comme le lecteur de référence Xtream ; si le flux échoue, Kastideo essaie automatiquement la variante .m3u8 (et inversement).
<!--/mac-->

<!--pc-->
Le lecteur (moteur mpv) a une barre de contrôles qui se cache seule, une pastille de santé du flux, le volume, le mode cinéma (double-clic ou Ctrl+Entrée) et le plein écran (F11). Pour les films et épisodes : mini-timeline, −10 s / +30 s, **reprise de lecture** là où vous vous étiez arrêté, **Retour à la fiche**.
<!--/pc-->

## Barre de contrôle, timeline et panneau d'informations {#barre-controle}

<!--mac-->
- **Barre rétractable** : elle apparaît au moindre mouvement de souris et disparaît, avec le pointeur, après 3 secondes d'inactivité (elle reste visible tant que la souris est dessus, pendant la pause ou quand le panneau est ouvert).
- **Arrêt** (bouton ■ à côté de lecture / pause, ou **⌘.**) : arrête le flux. La zone vidéo affiche « Aucune lecture » avec un bouton **Relancer** ; la position d'un film ou d'un épisode est mémorisée pour la reprise. Pendant une diffusion, l'arrêt ferme aussi la diffusion et le téléviseur reprend son programme. Si la chaîne est en cours d'enregistrement, Kastideo demande confirmation (l'enregistrement s'arrête avec la lecture).
- **Mini-timeline** (films et épisodes) : un trait fin au-dessus des boutons, qui s'épaissit au survol en affichant l'heure visée ; cliquez ou glissez pour vous déplacer.
- **Santé du flux** : une pastille **verte** (Excellent), **orange** (Correct) ou **rouge** (Instable) indique la qualité de réception, avec la définition (SD, HD, 4K). Au survol : définition exacte, débit, images par seconde, images perdues et coupures de la dernière minute.
- **Panneau « Informations »** (bouton ⓘ ou **⌘I**, Échap pour fermer) : il glisse depuis la droite par-dessus la vidéo et montre la chaîne et son programme en cours et à venir, ou le résumé et la distribution d'un film ; le choix de la **piste audio** (langue, audiodescription…) et des **sous-titres** ; la qualité de réception détaillée.
<!--/mac-->

## MultiVue (plusieurs chaînes à la fois) {#multivue}

<!--mac-->
La **MultiVue** affiche jusqu'à **4 chaînes en direct** dans une même fenêtre (1 en plein cadre, 2 côte à côte, 3 ou 4 en grille). Le **son suit la vignette active** (bordure orange) : cliquez sur une vignette ou utilisez les touches **1 à 4**.

- Ouverture : menu **Lecture > MultiVue…** (**⌥⌘M**), ou clic droit sur une chaîne > **Ajouter à la MultiVue**.
- Dans la fenêtre : **+** ajoute une chaîne (favoris, récents ou recherche) ; au survol d'une vignette, ⟳ change la chaîne et ✕ la retire ; **Tout arrêter** coupe tous les flux. Fermer la fenêtre arrête la MultiVue.
- Chaque flux utilise **une connexion** à votre fournisseur. La MultiVue est donc **désactivée par défaut** : indiquez le nombre de connexions simultanées de votre abonnement dans **Réglages > Général > Lecture** (2 à 4) pour l'activer. Le bouton **Tester la connexion** d'une source Xtream affiche ce nombre. À l'ouverture, la lecture principale s'arrête pour libérer sa connexion (sauf enregistrement en cours) ; un enregistrement ou un téléchargement occupe aussi une connexion.
<!--/mac-->

<!--pc-->
La **MultiVue** affiche jusqu'à **4 chaînes en direct** sur un même écran. Le **son suit la vignette active** (bordure orange).

- **Activation** : chaque chaîne utilise une connexion à votre fournisseur. La MultiVue est donc désactivée tant que vous n'avez pas indiqué le nombre de **connexions simultanées** de votre abonnement : Réglages > Général > Lecture (2 à 4). **Détecter** le demande à vos sources Xtream.
- **Ouverture** : accueil > **MultiVue**, barre latérale du direct > **MultiVue**, **Ctrl+Alt+M**, ou clic droit sur une chaîne > **Ajouter à la MultiVue**. La chaîne que vous regardiez devient la première vignette ; si elle est en cours d'enregistrement, elle continue en arrière-plan sans le son.
- **Ajouter** : bouton **+** (ou touche **A**) : favoris, récents, toutes les chaînes ou recherche. Une case vide de la grille propose aussi « Ajouter une chaîne ».
- **Dispositions** (en haut à droite) : **Automatique** (1 en plein cadre, 2 côte à côte, 3 ou 4 en grille), **Grille 2 × 2**, **Une grande** et les autres en petit, **Côte à côte**. La disposition est mémorisée.
- **Grande image ↔ vignette** : **double-clic** sur une vignette (ou touche **G**) pour la passer en grand avec le son ; double-clic de nouveau sur la grande image pour revenir à la grille.
- **Au survol d'une vignette** : en grand, changer de chaîne, retirer. Le nom de la chaîne et le programme en cours s'affichent en bas.
- **Groupes mémorisés** (icône signet) : **Mémoriser ce groupe…** enregistre les chaînes et la disposition sous un nom (ex. « Multiplex foot ») ; un clic sur un groupe le rouvre, la croix le supprime.
- **Clavier** : **1 à 4** son sur la vignette, **G** en grand, **A** ajouter, **M** couper le son, **Suppr** retirer la vignette active, **F** ou **F11** plein écran, **Échap** quitter le plein écran puis la MultiVue.
- **Tout arrêter** (ou Retour) coupe tous les flux et revient à l'écran précédent.

> Un enregistrement ou un téléchargement occupe aussi une connexion : une icône ⓘ le rappelle dans la barre de la MultiVue. Si une vignette affiche « La chaîne ne répond pas », le fournisseur refuse sans doute une connexion de plus : retirez une chaîne ou baissez le nombre de connexions.
<!--/pc-->

## Plusieurs sources de direct : MultiVue et image dans l'image {#multivue-sources}

Si vous avez **plusieurs sources de direct** (deux abonnements IPTV, ou un abonnement et une liste de chaînes publiques), la [MultiVue](help:multivue) les **mélange**. Il y a trois étapes.

**1. Connexions de chaque abonnement.** Dans **Réglages > Général > Lecture**, une ligne par abonnement (nom + identifiant du compte, pour distinguer deux comptes d'un même fournisseur) indique le nombre de flux simultanés qu'il autorise : 1 pour la plupart des abonnements, 4 pour une liste publique. Sur Windows, Linux et Android, **Détecter** interroge les comptes Xtream.

**2. Nombre d'écrans.** Dans la fenêtre MultiVue, réglez le nombre d'**écrans** (de 1 à 4, au plus la somme des connexions de vos sources).

**3. Source de chaque écran.** Chaque écran est **réservé à une source** : la pastille en haut de l'écran permet d'en changer. Le sélecteur de chaînes de cet écran ne propose que les chaînes de sa source, et une source ne peut pas réserver plus d'écrans qu'elle n'a de connexions.

**Disposition** : côte à côte, empilé, grille, ou **une grande + vignettes (PIP)** (menu de disposition de la MultiVue). Dans cette dernière, une chaîne occupe tout le cadre et les autres flottent en **petites vignettes 16:9** : **glissez** une vignette pour la déplacer (elle s'accroche au coin le plus proche), **double-cliquez** dessus pour l'échanger avec la grande (le son suit), et réglez leur **taille** (petites, moyennes, grandes) dans la barre de la MultiVue. Un simple clic donne le son à une vignette.

**Choisir une chaîne.** Le sélecteur reprend l'interface Classique : à gauche **Favoris**, **Récents** et les **catégories de la source de l'écran** (dans l'ordre, avec les catégories masquées ou renommées dans « Gérer les catégories »), à droite les chaînes avec leur programme en cours. Un **clic** lance la chaîne sur l'écran et laisse le sélecteur ouvert pour zapper ; un **double-clic** la lance et ferme. Une chaîne déjà affichée sur un autre écran est grisée. La recherche porte sur toutes les catégories de la source.

**Où trouver la MultiVue ?** Sur Mac : entrée **MultiVue** de la barre latérale, bouton de la barre d'outils, bouton **MultiVue** de l'accueil (à côté de Favoris et Enregistrements), bouton de la barre de lecture (ouvre la MultiVue avec la chaîne regardée), menu Lecture et ⌥⌘M. Sur Windows, Linux et Android : accueil, barre latérale du Direct, bouton de la barre de lecture et Ctrl+Alt+M.

**Image dans l'image (PIP).** Pendant la lecture d'une chaîne en direct, le bouton **image dans l'image** (en haut à droite du lecteur) ouvre une **seconde chaîne en miniature** dans un coin, sans le son. **Cliquez sur la miniature** pour l'échanger avec la chaîne principale, ou sur la croix pour la fermer. La seconde chaîne doit venir d'une source qui a une connexion libre : avec un seul abonnement limité à une connexion, choisissez une chaîne de la liste publique (ou d'un second abonnement). La miniature se ferme quand vous quittez le lecteur.

## Si une chaîne ne démarre pas {#chaine-ne-demarre-pas}

<!--mac-->
Si aucune image n'arrive au bout de **20 secondes**, Kastideo essaie automatiquement l'autre format du flux (.ts ou .m3u8), puis affiche un message d'erreur avec le détail renvoyé par le moteur VLC.

Le **Journal** (menu **Lecture > Journal de lecture…**, **⌥⌘L**, ou bouton dans le message d'erreur) est l'outil de diagnostic de Kastideo. Les identifiants et mots de passe y sont **masqués** : vous pouvez le copier pour le partager en cas de problème.

- **Sujets** : les messages sont classés en *Guide TV*, *Lecture et relais*, *Sources et catalogues*, *Enregistrements*, *Fiches TMDB*, *Mises à jour* et *Affichage et divers*. Cliquez sur un ou plusieurs sujets pour ne voir que ceux-là (le nombre de lignes de chaque sujet est indiqué).
- **Rechercher** un mot dans le journal, ou n'afficher que les **erreurs et alertes**.
- **Copier l'affichage** copie uniquement ce qui est affiché (sujets, recherche), avec la mention du filtre en tête.
- **Niveau de détail** (par sujet) : *Normal* (l'essentiel), *Détaillé* (par défaut pour le Guide TV) ou *Débogage* (tout). Le réglage s'applique aux lignes écrites à partir de ce moment ; les erreurs et alertes sont toujours gardées.
- **Session en cours / Session précédente** : le journal est conservé sur disque, ce qui permet de relire ce qui s'est passé au démarrage de la session précédente. **Afficher le dossier du journal** ouvre le fichier dans le Finder.
<!--/mac-->

## Direct en différé {#differe}

<!--mac-->
Mettez une chaîne en direct en **pause** : le moteur VLC continue de recevoir le flux et le garde en réserve. À la reprise, vous regardez en **différé** (indicateur jaune « DIFFÉRÉ −2:34 » dans les contrôles). Si un flux ne permet pas la pause, le bouton est grisé.

En différé, les contrôles proposent :

- une **timeline** : à gauche le moment de la pause, à droite le **direct**. **Glissez le curseur vers la droite** pour avancer : Kastideo accélère la lecture jusqu'au point choisi (repère jaune), puis revient à la vitesse normale ;
- **+30 s** (ou ⌘]) : avancer de 30 secondes de la même façon ;
- la **vitesse** (×1, ×1,25, ×1,5, ×2) : accélérez pour grignoter le retard ; la lecture revient d'elle-même à ×1 en rattrapant le direct ;
- **Rattraper** : accélère jusqu'au direct, sans rien sauter ;
- **Retour au direct** : revient immédiatement au direct. Le moteur VLC ne sachant pas, sur la plupart des flux, sauter dans le différé, le flux est alors rouvert et le différé effacé. Si le flux permet le déplacement, le différé est conservé et les boutons −10 s / +30 s sautent directement.

**Où est stocké le différé ?** Dans le dossier temporaire de Kastideo (`~/Library/Containers/fr.jmezes.kastideo/Data/tmp/`, fichiers `vlc-timeshift-…`), effacé au changement de chaîne ; comptez 1 à 4 Go par heure selon la qualité. Réglages > Général > Lecture : **Durée maximale du différé** (30 min à 3 h, ou sans limite ; une fois atteinte, la lecture reprend toute seule), **Vitesse pour rattraper le direct**, et bouton **Afficher** pour ouvrir le dossier.
<!--/mac-->

<!--pc-->
Mettez une chaîne en pause (ou revenez en arrière avec ← ou la barre) : elle continue d'être gardée (jusqu'à 1 h par défaut, réglable). Sans action de votre part, la chaîne reste « EN DIRECT ». La barre du différé affiche le retard, un curseur pour revenir en arrière ou rattraper en accéléré, la vitesse, **Rattraper** et **Retour au direct**. ← / → : −10 s / +30 s.
<!--/pc-->

## Replay : revoir un programme déjà diffusé {#replay}

**Page Replay** : bouton **Replay** de l'accueil. Choisissez une chaîne, puis le jour (jusqu'à 14 jours en arrière selon votre fournisseur), puis le programme. Kastideo complète le guide XMLTV avec l'**archive de votre fournisseur** (Xtream Codes), chaîne par chaîne : les jours passés apparaissent même si le guide n'en garde qu'un ou deux. Les chaînes avec replay portent une petite pastille ↺ dans les listes.

<!--mac-->
Certains abonnements IPTV conservent les chaînes jusqu'à **14 jours** (selon le fournisseur et la chaîne). Kastideo le détecte tout seul : les chaînes concernées portent une icône **↺** dans les listes et dans le Guide TV.

- **Dans le Guide TV** : cliquez sur un programme **passé** (marqué ↺) puis **Revoir**. Sur le programme **en cours**, **Revoir depuis le début** le relit depuis son commencement. **Enregistrer ce replay** télécharge le programme depuis l'archive du fournisseur (dossier des enregistrements).
- **Jours précédents** : le menu de la date du Guide TV propose **Revoir (replay)** avec les jours passés.
- **Depuis une chaîne** : clic droit sur la chaîne > **Revoir (replay)** (programmes récents de cette chaîne). L'interface Cinéma propose aussi la rangée **À revoir** (vos chaînes préférées avec replay).
- **Pendant le replay**, la barre du lecteur permet la pause et le déplacement dans le programme. À la fin, Kastideo **revient au direct** de la chaîne (désactivable).
- **Réglages > Général > Replay** : activer ou non le replay, nombre de **jours de programmes passés gardés dans le guide** (plus de jours = plus de mémoire), **décalage de l'heure** (si le programme revu est décalé de quelques minutes ou d'une heure, corrigez-le ici ; le fuseau du serveur est lu automatiquement), retour au direct.
- Le replay compte comme **une connexion** : il ferme la chaîne en cours, comme un changement de chaîne.
- Si un replay ne démarre pas, ouvrez le **Journal** (sujet « Lecture et relais ») : l'adresse d'archive composée et le décalage utilisé y sont indiqués. Le guide du fournisseur doit contenir les programmes passés : rechargez-le après avoir augmenté le nombre de jours conservés.
<!--/mac-->

<!--pc-->
Certains abonnements IPTV conservent les chaînes jusqu'à **14 jours** (selon le fournisseur et la chaîne). Kastideo le détecte tout seul : les chaînes concernées portent une icône **↺** dans les listes et dans le Guide TV.

- **Dans le Guide TV** : cliquez sur un programme **passé** (marqué ↺) puis **Revoir**. Sur le programme **en cours**, **Revoir depuis le début** le relit depuis son commencement. **Enregistrer ce replay** télécharge le programme depuis l'archive du fournisseur (dossier des enregistrements).
- **Jours précédents** : le menu de la date du Guide TV propose **Revoir (replay)** avec les jours passés.
- **Depuis une chaîne** : clic droit sur la chaîne > **Revoir (replay)…** (programmes récents de cette chaîne). L'interface Cinéma propose aussi la rangée **À revoir** (vos chaînes préférées avec replay).
- **Pendant le replay**, la barre du lecteur permet la pause et le déplacement dans le programme. À la fin, Kastideo **revient au direct** de la chaîne (désactivable).
- **Réglages > Général > Replay** : activer ou non le replay, nombre de **jours de programmes passés gardés dans le guide** (plus de jours = plus de mémoire), **décalage de l'heure** (si le programme revu est décalé de quelques minutes ou d'une heure, corrigez-le ici ; le fuseau du serveur est lu automatiquement), retour au direct.
- Le replay compte comme **une connexion** : il ferme la chaîne en cours, comme un changement de chaîne.
- Si un replay ne démarre pas, ouvrez le **Journal** (bouton Journal, sujet « Lecture et relais ») : l'adresse d'archive composée et le décalage utilisé y sont indiqués. Le guide du fournisseur doit contenir les programmes passés : rechargez-le après avoir augmenté le nombre de jours conservés.
<!--/pc-->

## Une seule connexion à la fois {#connexion-unique}

<!--mac-->
La plupart des abonnements IPTV n'autorisent qu'**un flux simultané**. Kastideo ferme toujours le flux en cours avant d'ouvrir le suivant : vous pouvez zapper sans risque de dépasser votre limite. Si la lecture échoue, vérifiez qu'aucun autre appareil (TV, téléphone, Piboard…) ne regarde avec le même abonnement.
<!--/mac-->

<!--pc-->
La plupart des abonnements n'autorisent qu'une connexion. Kastideo ferme la chaîne précédente avant d'ouvrir la suivante (**relais de flux**, Réglages > Général > Lecture) et vous demande avant d'interrompre un enregistrement.
<!--/pc-->

## Diffuser sur un téléviseur {#cast}

Envoyez ce que vous regardez — **chaîne en direct, film, série, vidéo locale ou YouTube** — vers un téléviseur du même réseau, sans quitter Kastideo. La barre de lecture reste votre télécommande.

### Ce qui est possible

- **Chromecast, Google TV, TV Android** (et beaucoup de téléviseurs avec Chromecast intégré) : la lecture entière part sur le téléviseur.
- **Apple TV (AirPlay)** : Kastideo ne peut pas envoyer la vidéo directement. Utilisez la **recopie d'écran** de macOS (voir plus bas).
- **YouTube** : la vidéo s'ouvre dans l'application YouTube du téléviseur, ou dans le navigateur (au choix dans les réglages).

### Diffuser un contenu

1. Lancez une chaîne, un film, une série ou une vidéo.
2. Dans la barre de lecture, cliquez sur le bouton **téléviseur**.
3. Choisissez l'appareil dans la liste. Si rien n'apparaît, **Chercher à nouveau** : le téléviseur doit être allumé et sur le même réseau.
4. L'image part sur le téléviseur. Sur l'ordinateur, un écran indique « Diffusion sur… ».

La lecture **reprend là où vous en étiez**. Pause, lecture, avance et recul de 10 / 30 s, position, volume et sourdine de la barre agissent sur le téléviseur. Lancer un autre contenu pendant la diffusion l'envoie aussi au téléviseur.

Pour revenir, choisissez **Arrêter la diffusion** (ou **Reprendre sur l'ordinateur**) : la lecture reprend sur l'ordinateur à la même position.

<!--pc-->
### ffmpeg : la conversion de la vidéo

Sous Windows et Linux, Kastideo prépare la vidéo avec **ffmpeg** avant de l'envoyer au téléviseur. Il est fourni avec la version Windows et l'AppImage Linux. Avec le paquet .deb, installez-le : `sudo apt install ffmpeg`. Si Kastideo ne le trouve pas, indiquez son chemin dans **Réglages > Général > Cast**.

- **Préparation de la vidéo** : *Automatique* copie la vidéo quand elle est déjà en H.264 (léger pour l'ordinateur) et la convertit sinon ; *Toujours convertir* est le plus compatible.
- **Définition maximale** : 720p ou 1080p.
- **Ajouter un téléviseur par son adresse IP** : utile si la recherche automatique ne le voit pas (réseau Wi-Fi invité, VLAN…).

Le pare-feu de Windows peut demander d'autoriser Kastideo : acceptez sur les réseaux **privés**, sinon le téléviseur ne peut pas lire le flux.
<!--/pc-->
<!--mac-->
### Apple TV et AirPlay

VLC, le moteur de lecture de Kastideo, n'envoie pas la vidéo en AirPlay. Pour une Apple TV : menu **Centre de contrôle > Recopie de l'écran** (ou **Réglages Système > Moniteurs**), choisissez l'Apple TV, puis lisez Kastideo en plein écran. Le bouton téléviseur de la barre propose un raccourci vers les réglages d'écran.

### Autorisation réseau

Au premier usage, macOS demande si Kastideo peut **trouver des appareils sur le réseau local** : acceptez, sinon aucun téléviseur n'apparaît (Réglages Système > Confidentialité et sécurité > Réseau local > Kastideo). Le menu du bouton téléviseur propose un raccourci vers ce réglage. Si l'autorisation est déjà donnée, choisissez **Chercher à nouveau** et vérifiez que le Mac et le téléviseur sont sur le même réseau (pas de Wi-Fi invité ni de VPN).
<!--/mac-->

### YouTube sur le téléviseur

Dans **Réglages > Général > Cast**, choisissez :

- **Application YouTube du téléviseur** : Kastideo demande au téléviseur d'ouvrir YouTube sur la vidéo choisie (clic droit sur une vidéo > **Lire sur un téléviseur**). Il faut que l'application YouTube soit installée sur le téléviseur.
- **Navigateur (bouton Diffuser de Chrome)** : la vidéo s'ouvre dans votre navigateur ; utilisez le bouton **Diffuser** de Chrome pour l'envoyer sur le téléviseur.

### Limites à connaître

- Une seule connexion à votre fournisseur : pendant la diffusion, l'ordinateur ne lit plus la chaîne (voir [Une seule connexion à la fois](help:connexion-unique)).
- Le **direct** ne permet pas de se déplacer dans le temps pendant la diffusion ; le **différé** de l'ordinateur est coupé.
- L'**enregistrement** d'une chaîne et le **MultiVue** ne se combinent pas avec la diffusion.
- Il y a quelques secondes de décalage, plus qu'avec une lecture locale.
- Un téléviseur qui ne répond pas à la recherche : vérifiez qu'il est allumé et sur le même réseau Wi-Fi ou Ethernet que l'ordinateur.

## Image figée : décodage logiciel {#image-figee}

Certaines chaînes affichent une image puis restent **figées**, alors que le flux continue d'arriver. La cause habituelle est le **décodeur matériel** de l'ordinateur (carte graphique ou puce vidéo) qui n'arrive pas à lire ce flux. Le **décodage logiciel** passe par le processeur : plus lourd, mais plus tolérant.

### Repli automatique

Par défaut, quand l'image reste figée plus de 6 secondes (ou que le décodeur matériel signale des erreurs répétées), Kastideo **rouvre la chaîne en décodage logiciel** et s'en souvient : les lectures suivantes de cette chaîne utiliseront directement le logiciel. Une ligne explicative est ajoutée au **Journal de lecture** (« Décodage : image figée… réouverture en décodage logiciel »).

<!--pc-->
Sur Windows et Linux, la détection repose sur le nombre d'images affichées par le moteur et sur ses messages d'erreur du décodeur matériel. Si une chaîne se fige sans être détectée, activez le décodage logiciel à la main (ci-dessous) et signalez-le.
<!--/pc-->

### À la main

- **Pour une chaîne** : clic droit sur la chaîne > **Décodage logiciel (image figée)**. La chaîne est rouverte tout de suite ; refaites le geste pour revenir au décodeur matériel.
- **Pour tout** : <!--mac-->**Réglages (⌘,) > Général > Lecture**<!--/mac--><!--pc-->**Réglages (Ctrl+,) > Général > Lecture**<!--/pc--> > **Toujours décoder en logiciel**. Plus gourmand en énergie et en processeur, surtout en 4K.
- **Désactiver le repli automatique** : même endroit, **Décodage logiciel automatique quand l'image se fige**.
- **Tout oublier** : le bouton « Réinitialiser » (Mac) ou « Oublier les chaînes en décodage logiciel » (Windows/Linux) efface la liste des chaînes mémorisées.

### Si cela ne suffit pas

Une chaîne qui reste figée même en logiciel a en général un flux défectueux chez le fournisseur : consultez le **Journal de lecture** et essayez une autre version de la chaîne (HD, SD…).

## Mémoire tampon {#tampon}

<!--mac-->
Dans **Réglages > Général > Lecture**, choisissez le compromis entre rapidité et stabilité :

- **Rapide** (par défaut) : 0,4 s de réserve, le zapping le plus court.
- **Équilibré** : 1 s.
- **Stable** : 3 s, pour les connexions ou les serveurs irréguliers (moins de coupures, démarrage plus lent).
<!--/mac-->

## Le Journal (diagnostic) {#journal}

<!--pc-->
Le **Journal** (**Ctrl+Alt+L**, ou bouton dans l'accueil et dans les messages d'erreur) est l'outil de diagnostic de Kastideo. Les identifiants et mots de passe y sont **masqués** : vous pouvez le copier pour le partager.

- **Sujets** : *Guide TV*, *Lecture et relais*, *Sources et catalogues*, *Enregistrements*, *Fiches TMDB*, *Mises à jour*, *Affichage et divers*. Cliquez sur un ou plusieurs sujets pour ne voir que ceux-là (le nombre de lignes de chaque sujet est indiqué).
- **Rechercher** un mot, ou n'afficher que les **erreurs et alertes**.
- **Copier l'affichage** copie uniquement ce qui est affiché, avec le filtre en tête.
- **Niveau de détail** (par sujet) : *Normal*, *Détaillé* (par défaut pour le Guide TV) ou *Débogage* (tout). Le réglage s'applique aux lignes écrites ensuite ; les erreurs et alertes sont toujours gardées.
- **Session en cours / Session précédente** : le journal est conservé sur disque (le chemin du dossier est indiqué en bas de la fenêtre), pour relire ce qui s'est passé au démarrage de la session précédente.
<!--/pc-->

# Enregistrements et téléchargements

## Vue d'ensemble {#enregistrements}

<!--mac-->
Tout se retrouve dans la section **Enregistrements** de la barre latérale (**⌘6**) : enregistrement en cours, conversions, téléchargements, programmations et fichiers enregistrés (un clic pour les regarder, clic droit pour les afficher dans le Finder ou les supprimer).

Les fichiers sont rangés dans **~/Movies/Kastideo** (modifiable dans **Réglages > Enregistrements**) et nommés automatiquement, par exemple « TF1 – Le goût du détail – 2026-10-18 20h50 ».

**Durée de l'enregistrement.** L'enregistrement **démarre tout de suite**, sans question. Un bandeau « Enregistrement démarré » propose ensuite de choisir l'arrêt : dans 15 min, 30 min, 1 h, 2 h…, **à une heure précise**, ou **sans limite**. Si vous ne choisissez rien, l'enregistrement s'arrête à la **fin du programme** (guide TV, marge incluse) ou, quand le guide ne la connaît pas, après la **durée par défaut** réglée dans **Réglages > Enregistrements** (2 h au départ ; « Sans limite » possible). Vous pouvez changer l'arrêt à tout moment avec le bouton **Durée** de la ligne « Enregistrement en cours », qui indique aussi le temps restant.
<!--/mac-->

## Enregistrer le direct {#enregistrer}

<!--mac-->
- Pendant la lecture d'une chaîne, cliquez sur **●** dans les contrôles, sur **Enregistrer** sous la vidéo, ou utilisez **⇧⌘R**. La pastille **REC** indique la durée.
- L'enregistrement s'arrête automatiquement à la fin du programme en cours (d'après le guide TV, plus la marge après), ou quand vous cliquez sur **■**.
- Il utilise **la même connexion** que la lecture : rien de plus n'est consommé sur votre abonnement.
- Clic droit sur une chaîne > **Enregistrer maintenant** : si vous regardez une autre chaîne, Kastideo vous demande s'il faut arrêter la lecture, puis enregistre en arrière-plan.
- Un **bandeau** en bas de la fenêtre confirme le début et la fin de l'enregistrement et indique **le dossier** où se trouve le fichier (bouton **Afficher**). Si le dossier choisi dans les réglages n'est plus accessible, le fichier est placé dans ~/Movies/Kastideo et le bandeau le signale. Les étapes détaillées sont dans le **Journal de lecture**.
- **Pendant l'enregistrement**, le fichier est visible et grossit dans le sous-dossier **En cours** du dossier des enregistrements (un dossier au nom de l'émission). À l'arrêt, il est placé dans le dossier des enregistrements et le sous-dossier est supprimé. Si le moteur VLC ne crée pas le fichier sous 10 secondes, Kastideo réessaie automatiquement dans un dossier temporaire (le fichier n'apparaît alors qu'à l'arrêt) ; le message « Enregistrement impossible » ne s'affiche qu'après ces deux essais, et le Journal de lecture (⌥⌘L) en donne le détail. La durée n'est limitée que par l'espace disque : comptez environ 1 à 3 Go par heure selon la chaîne (un avertissement s'affiche sous 3 Go libres).
- À la fin, l'enregistrement est **converti en MP4** sans perte de qualité (lisible par QuickTime, l'iPhone, l'iPad). Le fichier .ts apparaît d'abord, puis est remplacé par le .mp4 quand la conversion est terminée (quelques minutes pour 2 h ; suivi dans la section Enregistrements). L'image est copiée sans perte ; le **son est converti en AAC** (certaines chaînes diffusent un son MP2 ou AC-3 que QuickTime lit sans son). Les sous-titres DVB et le télétexte, incompatibles avec le MP4, sont écartés ; si la conversion échoue, un second essai ne garde que l'image et le son principal, et en dernier recours le .ts est conservé. Désactivable dans les réglages.
<!--/mac-->

<!--pc-->
Bouton rond rouge de la barre du lecteur, touche **R**, ou clic droit sur une chaîne > **Enregistrer maintenant** : la chaîne est enregistrée jusqu'à la fin du programme en cours (plus la marge) ou jusqu'à l'arrêt, dans **Vidéos/Kastideo/Enregistrements**.

- Les octets du flux sont recopiés tels quels dans un fichier **.ts**, sans perte : la chaîne regardée est copiée depuis le relais (aucune seconde connexion au fournisseur) ; une autre chaîne est téléchargée directement, avec reconnexion si le flux est coupé.
- À la fin, le .ts est converti sans perte en **MKV** (format par défaut, Réglages > Enregistrements) ; si la conversion échoue, le .ts est gardé — il se lit partout.
- Les flux HLS (.m3u8) et la lecture sans relais passent encore par le moteur vidéo.
<!--/pc-->

## Programmer un enregistrement {#programmer}

<!--mac-->
- Dans le guide TV sous la vidéo, **double-cliquez** sur un programme à venir, ou faites un clic droit > **Programmer l'enregistrement**. Une pastille rouge marque les programmes programmés.
- Clic droit sur une chaîne > **Programmer un enregistrement…** (ou l'icône calendrier sous la vidéo) : choisissez un programme du guide ou des horaires libres.
- Des **marges** avant et après (2 et 5 minutes par défaut, réglables) évitent de rater le début ou la fin.
- À l'heure dite, l'enregistrement démarre en arrière-plan. Si vous regardez une autre chaîne, Kastideo vous demande s'il faut arrêter la lecture ; sans réponse, l'enregistrement démarre au bout de 60 secondes.
<!--/mac-->

<!--pc-->
- **Clic droit sur une chaîne du direct > Programmer un enregistrement…**, ou bouton **Programmer…** de l'écran Enregistrements (choisissez alors la chaîne : favoris, récents ou recherche).
  - **Programmes du guide** : les prochains programmes de la chaîne, avec **Programmer** (ou **Enregistrer** pour celui en cours). Une coche indique ceux déjà programmés.
  - **Plage horaire** : jour, heure de début et de fin, titre facultatif — pour une chaîne sans guide TV ou une émission précise. Une fin plus tôt que le début se termine le lendemain.
  - **Répétition** (liste en haut à droite) : **une seule fois**, **tous les jours**, **du lundi au vendredi** ou **chaque semaine**. La prochaine occurrence est ajoutée automatiquement ; le bouton ⟲ d'un enregistrement répété dans la liste arrête la répétition.
- Depuis la fiche d'un programme à venir (guide TV, thèmes) : **Programmer l'enregistrement**.
- Les marges avant et après (Réglages > Enregistrements) s'ajoutent. Kastideo doit être ouvert à l'heure prévue : activez au besoin **Lancer Kastideo à l'ouverture de session** (Réglages > Général).
<!--/pc-->

## Télécharger un film ou des épisodes sans les regarder {#telecharger}

<!--mac-->
- Clic droit sur un film ou un épisode > **Télécharger** ou **Télécharger cette nuit**, ou le bouton **Télécharger** sous la vidéo.
- Pour une série : bouton **Télécharger** de la fiche > la saison affichée ou toute la série.
- Les téléchargements passent **l'un après l'autre** (file d'attente). « Cette nuit » démarre à 2 h par défaut (réglable).
- Vous pouvez mettre en pause, reprendre ou annuler chaque téléchargement dans la section Enregistrements.
- **Indicateur permanent** : tant qu'un téléchargement est actif, un anneau d'avancement reste visible dans la barre d'outils. Un clic ouvre le détail : avancement du film ou de l'épisode en cours, « épisode X sur N », avancement de la série ou du lot, vitesse et **temps restant estimé** (affiné au fil du téléchargement).
<!--/mac-->

<!--pc-->
Bouton **Télécharger** de la fiche d'un film (maintenant ou **cette nuit**), **Télécharger la saison** ou icône de chaque épisode pour une série, clic droit > Télécharger. Un téléchargement à la fois, repris après une coupure, mis en pause pendant la lecture (réglable). Fichiers dans **Vidéos/Kastideo/Films** et **Séries/<série>**.
<!--/pc-->

## Connexion unique : qui a la priorité ? {#priorite}

<!--mac-->
Votre abonnement n'autorise qu'une connexion. Kastideo ne fait donc qu'une chose à la fois et **vous demande toujours** avant d'interrompre quelque chose :

- Vous changez de chaîne pendant un enregistrement : Kastideo demande s'il faut **arrêter l'enregistrement**.
- Vous lancez une lecture pendant un téléchargement : le téléchargement est **mis en pause** et reprend tout seul quand la lecture s'arrête.
- Les fichiers déjà enregistrés se regardent à tout moment, même pendant un enregistrement en arrière-plan.
<!--/mac-->

## L'écran Enregistrements {#ecran-enregistrements}

<!--pc-->
Enregistrement en cours (arrêt), téléchargements (pause, reprise, annulation), enregistrements programmés et historique, fichiers du dossier : un clic les lit, clic droit pour les afficher dans le dossier ou les supprimer.
<!--/pc-->

## Fiches dans votre langue {#fiches-langue}

<!--pc-->
Avec une **clé TMDB** (Réglages > Général), titres, résumés, genres et épisodes viennent de TMDB, dans la langue de l'interface. Quand le seul résumé disponible est celui du fournisseur dans une autre langue (portugais, espagnol…), il est replié : **Afficher le résumé (portugais)** l'affiche quand même. Il n'apparaît pas dans le bandeau ni dans la liste des épisodes.
<!--/pc-->

## Bon à savoir {#bon-a-savoir}

<!--mac-->
- Kastideo doit **rester ouvert** et le Mac **allumé** pour les enregistrements programmés et les téléchargements de nuit. Kastideo empêche la mise en veille automatique pendant l'activité et dans l'heure qui précède, mais pas l'extinction ni la mise en veille manuelle.
- Une **notification macOS** signale le début et la fin des enregistrements et des téléchargements (désactivable).
- **Nettoyage automatique** (facultatif) : les enregistrements plus anciens que le nombre de jours choisi sont placés dans la corbeille.
- Une alerte prévient quand l'espace disque devient faible.
- Les droits de copie dépendent des conditions de votre fournisseur : Kastideo enregistre pour votre usage privé ce que votre abonnement vous donne déjà.
<!--/mac-->

## Nettoyer la liste des enregistrements {#nettoyer-liste}

<!--mac-->
Dans la section **Enregistrements**, vous pouvez **retirer des enregistrements terminés de la liste** (les programmations, téléchargements et l'enregistrement en cours ne sont jamais touchés).

- **Un enregistrement** : bouton corbeille de la ligne, ou clic droit > **Retirer de la liste…**.
- **Plusieurs** : bouton **Sélectionner**, cochez les lignes (ou **Tout sélectionner**), puis **Retirer la sélection**.
- **Tout** : bouton **Vider la liste…**.

Une boîte de dialogue s'ouvre alors. Par défaut, **seule la liste est nettoyée** : le fichier reste dans le dossier des enregistrements et ne réapparaîtra plus dans la liste. Cochez **Supprimer aussi le(s) fichier(s) du stockage** pour l'effacer aussi (corbeille sur Mac) ; l'espace libéré est alors affiché. **Mémoriser ce choix** retient votre réponse pour les prochaines fois.

Après un simple retrait de la liste, un bandeau **Annuler** reste affiché une dizaine de secondes pour tout remettre.

Si un fichier n'existe plus dans le stockage, ou ne peut pas être supprimé, le retrait continue quand même : une notification vous prévient, et s'il y a plusieurs avertissements, une fenêtre les liste.
<!--/mac-->

# Organiser et personnaliser

## Corriger une chaîne {#corriger}

<!--mac-->
Certaines chaînes sont mal référencées par le fournisseur (nom erroné, mauvais programmes, logo absent). Clic droit sur la chaîne > **Modifier la chaîne…** :

- **Nom** et **numéro** (utilisé pour le zapping par numéro de l'interface TV) ;
- **Logo** : adresse d'une image, ou **Choisir un fichier…** (l'image est copiée dans Kastideo) ;
- **Programmes du guide TV** : si les programmes affichés sont faux ou absents, cherchez la bonne chaîne dans la liste (guide du fournisseur et guide de secours) ; le programme en cours aide à la reconnaître.

La correction ne concerne que **cette version** de la chaîne (FHD, HD, SD… se corrigent séparément) et survit aux actualisations de la source. **Rétablir l'original** l'annule.
<!--/mac-->

<!--pc-->
Clic droit sur une chaîne > **Modifier la chaîne…** : nom, numéro, logo (adresse d'une image ou fichier copié dans Kastideo) et chaîne du **guide TV** (recherche parmi les guides du fournisseur et de secours). La correction vaut pour cette version de la chaîne (HD, FHD…) et reste après chaque actualisation. **Rétablir** revient à l'original.
<!--/pc-->

## Organiser les catégories {#categories}

<!--mac-->
Vous n'êtes pas obligé de subir l'ordre et la liste des catégories du fournisseur. Ouvrez **Présentation > Gérer les catégories…** (**⌥⌘C**), le bouton à droite du titre « Catégories » de la barre latérale, ou faites un clic droit sur une catégorie. Choisissez la section (**Direct**, **Films** ou **Séries**), puis :

- **Réordonner** : glissez les catégories dans la liste, ou utilisez le menu **…** > **Placer en haut / en bas**. **Trier A → Z** classe tout par ordre alphabétique.
- **Tout sélectionner / désélectionner** : la case au-dessus de la liste coche ou décoche d'un coup toutes les catégories listées. Avec une recherche (par exemple « PT »), elle ne concerne que les catégories trouvées : idéal pour masquer en une fois tout un pays, puis réafficher seulement celles que vous voulez.
- **Masquer** : décochez une catégorie (ou clic droit > **Masquer cette catégorie** dans la barre latérale). Une catégorie masquée disparaît **partout** : barre latérale, listes « Direct / Films / Séries », recherche, Guide TV, interfaces Cinéma et TV, bandeau « à la une ». Vos favoris et récents restent accessibles.
- **Masquer par mot-clé** : saisissez par exemple « PAKISTAN » ou « ARABIC » : toutes les catégories dont le nom contient ce mot sont masquées, y compris celles que le fournisseur ajoutera plus tard. Cliquez sur la croix d'un mot-clé pour l'annuler.
- **Renommer** : le crayon permet de donner un nom plus lisible (« FRANCE FHD | OTT » → « France HD ») ; **Nom d'origine** l'annule.
- **Tout afficher** réaffiche les catégories masquées ; **Réinitialiser…** revient entièrement à la présentation du fournisseur.

Les nouvelles catégories ajoutées par le fournisseur apparaissent à côté de leur voisine d'origine.
<!--/mac-->

<!--pc-->
- **Clic droit sur une catégorie** de la barre latérale : **Renommer…**, **Placer en haut**, **Monter**, **Descendre**, **Placer en bas**, **Masquer cette catégorie**, **Gérer les catégories…**.
- **Réglages > Catégories** (ou l'icône à droite de « Catégories ») : pour le direct, les films ou les séries — glissez pour changer l'ordre, décochez pour masquer partout, double-clic pour renommer, **mots-clés** pour masquer d'un coup toutes les catégories qui les contiennent (ex. « PAKISTAN »), **Trier de A à Z**, **Rétablir**.
- **Tout sélectionner / désélectionner** : la case au-dessus de la liste coche ou décoche d'un coup toutes les catégories listées. Avec la **recherche** (par exemple « PT »), elle ne concerne que les catégories trouvées : masquez tout un pays en deux clics, puis recochez seulement celles que vous voulez.

Une catégorie masquée l'est partout : listes, recherche, accueil, rangées.
<!--/pc-->

## Corriger la fiche d'un film ou d'une série {#corriger-fiche}

Quand l'affiche, le titre ou le résumé d'un film ou d'une série ne sont pas les bons (deux films portent le même titre, par exemple), vous pouvez **le lier à la bonne fiche TMDB** ou **saisir les informations vous-même**. Cela fonctionne pour **Mes vidéos** (dossiers, Jellyfin, Emby, Plex) comme pour les films et séries de l'**abonnement IPTV**, sur Mac, Windows, Linux et Android.

### Ouvrir la fenêtre

Clic droit (ou appui long) sur le film ou la série, puis **Corriger la fiche…** ; ce lien existe aussi en bas de la fiche détaillée.

### Lier à un code TMDB

1. Sur **themoviedb.org**, cherchez le bon film. Le **numéro** est dans l'adresse de la page : `themoviedb.org/movie/12345-hero` → **12345** (pour une série : `…/tv/1399-…`).
2. Dans Kastideo, saisissez ce numéro, ou **collez l'adresse complète**, puis **Vérifier**.
3. Un aperçu (affiche, titre, année, résumé) s'affiche : si c'est bien le bon, **Utiliser cette fiche**.

Une [clé TMDB](help:tmdb) est nécessaire. Si l'adresse est celle d'une série alors que vous corrigez un film (ou l'inverse), Kastideo le signale.

### Chercher par titre

Sous le code, la recherche par titre et année propose une liste de fiches : touchez la bonne. Le numéro TMDB est indiqué à côté de chaque résultat.

### Personnaliser à la main

**Personnaliser la fiche à la main** permet de saisir un **titre**, une **année**, l'**adresse d'une affiche** (https://…) et un **résumé**. Ces champs remplacent ceux du fournisseur et de TMDB ; ceux que vous laissez vides ne changent rien. Ils se combinent avec un code TMDB.

### Retirer une correction

Dans la fenêtre, **Retirer la correction** revient à la recherche automatique. **Réglages > Général > Fiches des films et séries** liste aussi toutes les fiches corrigées (**Fiches corrigées à la main**) avec un bouton **Retirer** pour chacune.

### Sauvegarde

Les corrections font partie de la **sauvegarde de la configuration** (Réglages > Sauvegarde) : elles suivent vos exports et importations, d'un appareil à l'autre.

### À savoir

- Pour les films de l'abonnement IPTV, la correction s'applique à la **fiche détaillée** ; la vignette de la liste garde l'image du fournisseur.
- Pour Mes vidéos, l'affiche de la liste est aussi mise à jour.

## Arranger l'ordre des chaînes et des catégories {#arranger}

Le mode **Arranger** permet de remettre en ordre **les chaînes, films ou séries d'une catégorie**, et aussi **les catégories** elles-mêmes. Il est disponible sur **Windows, Linux et Android** (pas encore sur Mac). Il fonctionne au doigt comme à la souris : la liste défile normalement, et seule la **poignée ⋮⋮** à gauche déplace une ligne.

### Réorganiser les éléments d'une catégorie

1. Ouvrez une catégorie dans la barre latérale (par exemple « SPORT »).
2. Touchez le bouton **Arranger** (flèches ↑↓) à droite du titre de la liste.
3. **Maintenez la poignée ⋮⋮** d'une ligne puis **glissez-la** à sa nouvelle place. Pour faire défiler la liste, touchez ailleurs que sur la poignée.
4. Touchez **Terminé** quand l'ordre vous convient. Il est enregistré automatiquement.

Les trois points à droite d'une ligne proposent :

- **Tout en haut** et **Tout en bas** (pratique dans une longue liste) ;
- **Déplacer vers une autre catégorie…** : choisissez une catégorie ou tapez le nom d'une **nouvelle liste personnelle** (par exemple « Ma sélection ») pour y rassembler des chaînes venant de plusieurs catégories ;
- **Remettre dans sa catégorie d'origine**.

En haut du mode Arranger :

- **A → Z** trie par nom ; **Par numéro** trie les chaînes par numéro ;
- **Ordre du fournisseur** annule votre ordre pour cette catégorie.

L'arrangement n'est pas disponible pendant une recherche, ni dans Favoris et Récents (ils ont leur propre ordre).

### Réorganiser les catégories

Ouvrez **Réglages > Catégories** (ou le bouton à droite du titre « Catégories » de la barre latérale). Maintenez la grande poignée ⋮⋮ à gauche d'une catégorie et glissez-la. **Rétablir** remet aussi à zéro les ordres de chaînes et les déplacements.

### Sauvegarde

Votre ordre, vos listes personnelles et vos déplacements font partie de la **sauvegarde de configuration** (Réglages > Sauvegarde) : ils suivent vos exports et imports.

## Page de départ de Direct, Films et Séries {#page-depart}

**Écran au lancement** : Accueil, Direct, Films, Séries, Guide TV, Mes vidéos, Chaînes du monde ou YouTube (iPhone : Réglages > Apparence ; Apple TV : Réglages > Page de départ).

Par défaut, ouvrir **Direct**, **Films** ou **Séries** affiche toutes les chaînes ou tous les contenus, en commençant par la première catégorie du fournisseur. Vous pouvez choisir à la place ce qui s'affiche d'abord.

### Choisir la page de départ

<!--mac-->
1. Ouvrez **Réglages (⌘,) > Général > Page de départ**.
<!--/mac-->
<!--pc-->
1. Ouvrez **Réglages (Ctrl+,) > Général > Page de départ**.
<!--/pc-->
2. Pour **Direct**, **Films** et **Séries**, choisissez séparément :
   - **Toutes** : la liste complète (réglage par défaut) ;
   - **Favoris** ou **Récents** ;
   - **Dernière consultée** : la catégorie où vous étiez la dernière fois ;
   - ou **une catégorie précise** du fournisseur.

### Depuis la barre latérale

Faites un **clic droit** sur une catégorie, puis **Définir comme catégorie de départ**. Le même menu permet de **ne plus l'utiliser** comme catégorie de départ.

### Quand s'applique-t-elle ?

À chaque fois que vous ouvrez Direct, Films ou Séries depuis une autre section (l'accueil, le guide TV…), y compris au lancement. Une fois dans la section, vous naviguez librement : cliquer sur **Direct**, **Films** ou **Séries** dans la barre latérale quand vous y êtes déjà affiche la liste complète.

Si la catégorie choisie est masquée, renommée ou n'existe plus chez le fournisseur, Kastideo affiche la liste complète. Choisissez-la de nouveau dans les Réglages.

## Plusieurs comptes : source active, doublons et diagnostic {#sources-multiples}

Quand vous avez **deux comptes IPTV ou plus**, Kastideo propose de choisir celui qui est affiché, **sans désactiver** les autres dans les réglages.

### Choisir la source active

- Sur **Mac**, un menu **Source** apparaît dans la barre latérale. Sur **Windows, Linux et Android**, le menu **Source** est dans la barre latérale (sur téléphone : dans le tiroir du menu).
- Choisissez **Toutes les sources** ou un compte précis. À côté de chaque nom, trois nombres : **chaînes · films · séries** renvoyés par le fournisseur.
- Le choix filtre **Direct, Films, Séries, la recherche et le guide TV**, et il est **retenu** d'un lancement à l'autre.
- Les dossiers et serveurs [Mes vidéos](help:mes-videos) restent toujours visibles.

### Fusionner les doublons

Avec **Toutes les sources**, un film ou une série fourni par plusieurs comptes (même titre, même année) n'est listé qu'**une seule fois**. Décochez **Fusionner les doublons** pour tout voir. Les favoris et récents déjà enregistrés continuent de fonctionner.

### Pourquoi deux comptes du même niveau n'ont pas les mêmes films ?

Les **chaînes** sont souvent identiques, mais les **catalogues de films et séries** dépendent du compte : beaucoup de fournisseurs attribuent des bouquets de vidéo à la demande différents à chaque compte. Si les nombres diffèrent, c'est le plus souvent **côté fournisseur**.

### Le bouton Diagnostic

Dans **Réglages > Sources**, le bouton **Diagnostic** (stéthoscope) d'un compte affiche :

- l'état du compte (statut, expiration, connexions) ;
- pour les chaînes, films et séries : le nombre **renvoyé par le fournisseur**, le nombre de catégories, et le nombre **réellement affiché** ;
- ce que Kastideo **masque** : catégories masquées, contenus adultes, doublons fusionnés.

Si « renvoyés par le fournisseur » diffère entre vos deux comptes, la différence vient du fournisseur. Le bouton **Copier** permet de joindre le résultat à un message à votre fournisseur.

## Favoris et récents {#favoris}

<!--mac-->
- Ajoutez un favori avec l'étoile du panneau d'informations, le clic droit ou **⌘D**.
- La section **Récents** garde les 60 derniers contenus regardés.
- **Supprimer des récents** : clic droit sur un élément > **Retirer des récents** (ou touche **⌫** sur l'élément sélectionné en interface Classique). Pour plusieurs éléments, cliquez sur **Modifier**, cochez les éléments puis **Supprimer** ; **Tout sélectionner** coche toute la liste et **Tout effacer** vide l'historique.
- Après une suppression, un bandeau **Annuler** reste affiché quelques secondes pour tout restaurer.
- Les récents peuvent aussi être effacés dans les réglages, onglet **Général**.
<!--/mac-->

<!--pc-->
Étoile de la barre du lecteur, touche **F** ou clic droit > Ajouter aux favoris. Les récents gardent les 60 derniers contenus ouverts.

- **Modifier** (à droite du titre « Récents ») : cochez des éléments puis **Retirer la sélection**, ou la croix d'une ligne pour la retirer seule ; **Tout sélectionner** et **Tout effacer** (pour la section affichée). **Terminé** revient à la liste.
- Clic droit sur un contenu > **Retirer des récents**.
- Réglages > **Historiques** > **Récents** > **Effacer** les efface tous, toutes sections confondues.
<!--/pc-->

## Alertes et notifications {#alertes}

<!--pc-->
- **M'alerter au début** dans la fiche d'un programme à venir (cloche dans le guide).
- **Mots-clés** (Réglages > Enregistrements) : un programme dont le titre contient un mot-clé déclenche une alerte, sur vos chaînes favorites ou sur toutes.
- L'alerte s'affiche en haut à droite de Kastideo avec **Regarder**, et la fenêtre revient si elle était réduite.
- **Notifications du système** (Réglages > Général > Notifications, activées par défaut) : alertes, début et fin d'enregistrement, téléchargement terminé ou impossible apparaissent aussi dans le centre de notifications de Windows ou de Linux, même quand Kastideo est derrière une autre fenêtre. Un clic sur la notification ramène Kastideo.
<!--/pc-->

## Apparence {#apparence}

<!--pc-->
Réglages > **Apparence** :

- **Thème** : **Sombre** (par défaut), **Clair** ou **Comme le système** (suit le réglage de Windows ou de Linux). Le lecteur, l'interface TV, la MultiVue, l'accueil, les fiches et le bandeau « à la une » restent sombres, comme sur Mac.
- **Couleur d'accent** : par défaut (bleu de Kastideo), bleu, violet, rose, rouge, orange, vert ou turquoise — sélection dans les listes, boutons, interrupteurs.
- **Densité des listes** (interface Classique) : compacte, standard ou aérée.
- **Taille des vignettes** (interface Cinéma) : petites, moyennes ou grandes.
- **Interface** par type de contenu et **bandeau « à la une »** (voir [Trois interfaces](help:interfaces)).

Les changements s'appliquent tout de suite, sans redémarrer.
<!--/pc-->

# YouTube

## YouTube : naviguer et lire {#youtube}

La section **YouTube** (barre latérale, bouton de l'accueil,
<!--mac-->**⌘9**<!--/mac--><!--pc-->**Ctrl+9**<!--/pc-->) fonctionne en deux temps : un **navigateur** d'abord, puis le **lecteur** dès que vous choisissez une vidéo.

![Du navigateur au lecteur](img:youtube)

### Le navigateur

- **Pour vous** : la page d'ouverture, un fil de vidéos choisi d'après vos habitudes ([Le fil « Pour vous »](help:youtube-pour-vous)).
- **Mes chaînes** : collez le lien d'une chaîne ou son @pseudo dans le champ du haut pour la suivre. Ses dernières vidéos s'affichent en rangée, sans clé ni compte. Pour reprendre tous vos abonnements d'un coup : [Importer mes abonnements](help:youtube-import).
- **Recherche** : tapez votre recherche dans le même champ (résultats en vignettes, tri par pertinence, date ou vues, pages suivantes). Elle demande une **clé API Google gratuite** : [le guide pas à pas](help:youtube-cle).
- **Liens collés** : une vidéo se lit, une playlist devient la file de lecture, une chaîne est suivie.
- **Favoris et historique** : clic droit sur une vignette ; l'historique garde les 80 dernières vidéos (bouton pour l'effacer).
- **À regarder plus tard** : clic droit sur une vignette pour mettre une vidéo de côté. Une vidéo entamée **reprend là où vous l'avez laissée** (une barre rouge indique l'avancement) ; elle quitte la liste quand vous l'avez vue jusqu'au bout.

### Le lecteur

<!--mac-->
Un clic sur une vidéo remplace le navigateur par le lecteur ; la liste d'où vous venez devient la file. Boutons Précédente / Suivante, **Enchaîner**, **Boucle**, **Muet** et **Ouvrir sur YouTube** dans la barre qui se masque d'elle-même ; **Échap** ou **Navigateur YouTube** ramène à la liste.
<!--/mac-->
<!--pc-->
Un clic sur une vidéo ouvre le lecteur dans **sa propre fenêtre** (Edge ou Chrome sous Windows, Chrome ou Chromium sous Linux en mode « application » ; à défaut, votre navigateur par défaut) ; la liste d'où vous venez devient la file. Boutons Précédente / Suivante, **Enchaîner**, **Boucle**, **Muet** et **Ouvrir sur YouTube** dans la barre qui se masque d'elle-même. Un bandeau rappelle la vidéo en cours dans Kastideo, avec **Rouvrir la fenêtre**.
<!--/pc-->

La lecture IPTV s'arrête pendant que YouTube joue (sauf enregistrement en cours).

> À propos des publicités et de votre compte Google : voir [Publicités, compte et confidentialité](help:youtube-confidentialite).

## Le fil « Pour vous » {#youtube-pour-vous}

La section YouTube s'ouvre sur **Pour vous**, un fil composé sur votre appareil, sans compte Google :

- **Reprendre** : les vidéos commencées et pas terminées, la plus récente d'abord.
- **Nouveautés de mes chaînes** : les vidéos des trois dernières semaines de vos chaînes suivies, pas encore regardées. Les chaînes que vous regardez le plus passent devant ; trois vidéos au plus par chaîne pour garder de la variété. **Tout afficher** déroule la liste complète.
- **Tendances** : les vidéos populaires du moment dans votre pays (code affiché à côté du titre).
- **Rangées par thème** (Musique, Jeux vidéo, Actualité, Sport…) : les plus regardées remontent ; le menu **⋯** d'une rangée la masque, **Réafficher les rangées masquées** les rend toutes.

Sur téléphone, les vidéos s'affichent comme dans l'appli YouTube : grande vignette pleine largeur, titre sur deux lignes, chaîne et date dessous ; seules Reprendre et les thèmes défilent de côté. Tirez la page vers le bas pour l'actualiser.

- **Parce que vous avez regardé…** : jusqu'à 4 rangées de suggestions tirées de vos favoris et des vidéos vues aux trois quarts (une seule par chaîne). Chaque rangée lance une recherche YouTube, renouvelée une fois par jour : comme une recherche coûte 100 unités de quota, ces rangées n'apparaissent **qu'avec votre propre clé**.
- **Chaînes à découvrir** : les chaînes qui reviennent dans vos tendances, thèmes et suggestions sans que vous les suiviez ; bouton **Suivre**, ou ⋯ pour ne plus la voir.

Pour retirer une vidéo de **Reprendre** sans la terminer : appui long sur sa vignette (clic droit sur ordinateur) puis **Retirer de « Reprendre »** ; **Tout retirer**, à côté du titre de la rangée, la vide entièrement. Les vidéos restent dans l'historique.

**Affiner le fil** : appui long sur une vignette (clic droit sur ordinateur) puis **Pas intéressé** (la vidéo disparaît et ne sert plus de point de départ) ou **Ne plus proposer cette chaîne**. Les chaînes écartées se retrouvent dans Réglages > YouTube > **Chaînes à ne plus proposer**, avec **Réautoriser**. **Réinitialiser le fil « Pour vous »** efface les habitudes apprises, mais garde cette liste.

**Clé API** : les tendances et les thèmes utilisent votre clé si vous en avez saisi une ([le guide](help:youtube-cle)), sinon la clé partagée de Kastideo, dont le quota commun peut être épuisé en fin de journée : un message vous le signale alors. Chaque rangée coûte 1 unité de quota et reste en cache 3 heures ; les nouveautés de vos chaînes ne consomment aucun quota. Réglages > YouTube > **Réinitialiser le fil « Pour vous »** oublie l'ordre appris des thèmes.

Rien n'est envoyé à Google à part ces demandes de listes : votre historique reste dans Kastideo. La lecture garde le lecteur officiel en mode confidentialité avancée (moins de publicités, sans garantie).

## Importer mes abonnements YouTube {#youtube-import}

Sans compte : bouton **Ajouter une chaîne (@nom ou lien)** pour suivre une chaîne, ou **Récupérer mes abonnements YouTube** (iPhone) pour le pas-à-pas ci-dessous. Le lecteur reste en mode confidentialité avancée : importer ses abonnements ne change rien à la publicité.

YouTube ne permet pas à une application comme Kastideo de se connecter à votre compte. Google propose en revanche d'**exporter vos données** : on lui demande uniquement la liste de vos abonnements, un petit fichier `abonnements.csv` que Kastideo lit **sur votre ordinateur**.

![Les étapes de l'import](img:takeout)

### Étape 1 : demander l'export à Google

1. Ouvrez [Google Takeout](https://takeout.google.com/) en étant connecté au **compte Google** dont vous voulez les abonnements.
2. Cliquez sur **Tout désélectionner** (en haut de la liste).
3. Faites défiler jusqu'à **YouTube et YouTube Music** et cochez la case.
4. Cliquez sur **Toutes les données YouTube incluses**, cliquez sur **Tout désélectionner**, cochez seulement **abonnements**, puis **OK**.
5. Tout en bas, cliquez sur **Étape suivante**. Laissez **Envoyer le lien de téléchargement par e-mail**, **Exporter une fois** et le format **.zip**, puis cliquez sur **Créer l'exportation**.
6. Google prépare l'archive (quelques minutes, parfois plus) et vous envoie un e-mail. Cliquez sur **Télécharger vos fichiers** dans l'e-mail et enregistrez le `.zip`.

### Étape 2 : trouver le fichier

1. Ouvrez le `.zip` : <!--mac-->double-clic dans le Finder<!--/mac--><!--pc-->clic droit > **Extraire tout** (Windows) ou double-clic (Linux)<!--/pc-->.
2. Ouvrez les dossiers **Takeout** > **YouTube et YouTube Music** > **abonnements**.
3. Le fichier s'appelle **abonnements.csv** (ou **subscriptions.csv** si votre compte est en anglais).

### Étape 3 : l'importer dans Kastideo

1. Ouvrez **YouTube** > **Mes chaînes**.
2. Cliquez sur **Importer mes abonnements…** et choisissez le fichier.
3. Kastideo ajoute les chaînes et charge leurs dernières vidéos (avec beaucoup d'abonnements, la première actualisation peut prendre une minute).

> Les chaînes déjà suivies ne sont pas ajoutées deux fois. Le fichier n'est lu que par Kastideo, sur votre machine : rien n'est envoyé à Google ni ailleurs, et Kastideo n'accède jamais à votre compte.

### Si ça ne marche pas

- **« Aucune nouvelle chaîne trouvée dans ce fichier »** : ce n'est pas le bon fichier (par exemple l'historique de visionnage), ou les chaînes sont déjà suivies. Reprenez l'étape 2.
- **Pas d'e-mail de Google** : regardez les courriers indésirables, ou retournez sur [Google Takeout](https://takeout.google.com/) : la section « Gérer les exportations » permet de retélécharger l'archive.
- **Pas de dossier « abonnements »** : à l'étape 1.4, vérifiez que la case **abonnements** était cochée.
- Sans fichier, vous pouvez suivre une chaîne à la fois en collant son lien ou son @pseudo : voir [YouTube](help:youtube).

## Obtenir une clé API Google (recherche) {#youtube-cle}

La **recherche** YouTube utilise l'interface officielle de Google (« YouTube Data API v3 ») avec **votre propre clé**. Elle est **gratuite** et suffit pour environ **100 recherches par jour**. Sans clé, tout le reste fonctionne : suivre des chaînes, lire des liens collés, favoris, historique.

### Créer la clé (5 minutes, une seule fois)

1. Ouvrez la [console Google Cloud](https://console.cloud.google.com/) et connectez-vous avec un compte Google.
2. En haut, cliquez sur le sélecteur de projet > **Nouveau projet**. Donnez-lui un nom (par exemple « Kastideo ») puis **Créer**, et sélectionnez-le.
3. Ouvrez [la page de l'API YouTube Data v3](https://console.cloud.google.com/apis/library/youtube.googleapis.com) et cliquez sur **Activer**.
4. Menu **API et services > Identifiants** > **Créer des identifiants** > **Clé API**.
5. Copiez la clé affichée (une suite d'une quarantaine de caractères commençant par « AIza »).
6. Facultatif mais conseillé : **Modifier la clé** > **Restrictions relatives aux API** > **Limiter la clé** > cochez **YouTube Data API v3**.

### La donner à Kastideo

1. Ouvrez **Réglages > Général > YouTube**.
2. Collez la clé dans **Clé API Google** puis validez.
3. Retournez dans **YouTube** : la recherche fonctionne.

<!--mac-->
La clé est rangée dans le **trousseau macOS**, jamais en clair sur le disque, et n'est jamais publiée.
<!--/mac-->
<!--pc-->
La clé est rangée dans le **coffre du système** et n'est jamais publiée.
<!--/pc-->

> Quota : chaque recherche consomme 100 des 10 000 unités quotidiennes gratuites. Si vous atteignez la limite, Kastideo affiche « Erreur de l'API YouTube » ; la recherche revient le lendemain. Suivre des chaînes et lire des vidéos n'utilise pas ce quota.

### En cas d'erreur

- **« Clé API manquante »** : rien n'est enregistré dans les Réglages.
- **« API key not valid » / « Erreur de l'API YouTube »** : la clé est mal copiée, ou l'étape 3 (activer l'API) n'a pas été faite pour **ce** projet.
- **Erreur de restriction** : si vous avez limité la clé, vérifiez que **YouTube Data API v3** est bien cochée.

## Publicités, compte et confidentialité {#youtube-confidentialite}

### Publicités

Kastideo utilise le **lecteur officiel de YouTube en « mode confidentialité avancée »** (youtube-nocookie.com), celui que Google fournit aux sites pour intégrer des vidéos : il ne dépose pas de cookie de suivi et n'affiche donc pas de publicité personnalisée, le plus souvent aucune.

**Ce n'est pas un bloqueur de publicités** : rien n'est intercepté ni contourné, et YouTube reste libre d'y diffuser des annonces, qui financent les créateurs.
<!--pc-->
Si votre navigateur a lui-même un bloqueur de publicités, il s'applique dans la fenêtre du lecteur.
<!--/pc-->

### Pourquoi pas de connexion à mon compte ?

Le lecteur en mode confidentialité avancée ne reconnaît pas votre compte : pas de recommandations personnalisées, pas d'abonnements synchronisés automatiquement, pas de YouTube Premium (qui supprime les publicités sur youtube.com, pas dans un lecteur intégré). C'est le prix d'une lecture sans suivi. Pour retrouver vos abonnements, utilisez l'[import pas à pas](help:youtube-import).

### Ce que Kastideo garde

Vos chaînes suivies, favoris, historique (80 vidéos), liste « à regarder plus tard » et points de reprise sont enregistrés **sur votre ordinateur uniquement**. La clé API éventuelle reste dans le coffre du système. Rien n'est envoyé à Kastideo ou à un tiers autre que YouTube / Google lorsque vous cherchez ou lisez une vidéo.

# Réglages et maintenance

## Raccourcis clavier {#raccourcis}

<!--mac-->
- **⌘0** : accueil
- **⌘1 à ⌘7** : Direct, Films, Séries, Favoris, Récents, Enregistrements, Guide TV
- **⌥⌘1 / ⌥⌘2 / ⌥⌘3** : interface Classique / Cinéma / TV (pour le type de contenu affiché)
- Interface TV : **↑ ↓** zapping, **←** panneau de chaînes, chiffres = numéro de chaîne, **I** bandeau, **B** chaîne précédente, **G** guide TV, **H** accueil, **F** favori, **M** muet
- **⌘↑ / ⌘↓** : élément précédent / suivant (zapping)
- **⌘K** : lecture / pause
- **⌘[ / ⌘]** : reculer de 10 s / avancer de 30 s (films et épisodes)
- **⌘↩** ou double-clic sur la vidéo : mode cinéma (Échap pour sortir)
- **⌘.** : arrêter la lecture
- **⇧⌘R** : enregistrer la chaîne regardée / arrêter l'enregistrement
- **⌘6** : section Enregistrements
- **⌥⌘L** : journal
- **⌘D** : ajouter ou retirer des favoris
- **⌘R** : actualiser toutes les sources
- **⌘,** : réglages et sources
- **⌘?** : cette aide (ouverte à la page de l'écran affiché)
- **⌘8** : Mes vidéos, **⌘9** : YouTube
<!--/mac-->

<!--pc-->
- **Ctrl+0** : accueil — **Ctrl+1** : direct — **Ctrl+2** : films — **Ctrl+3** : séries — **Ctrl+7** : guide TV — **Ctrl+Alt+M** : MultiVue — **Ctrl+,** : réglages
- **Espace** : lecture / pause — **M** : son — **F** : favori — **R** : enregistrer / arrêter — **← / →** : −10 s / +30 s — **Ctrl+.** : arrêter la lecture
- **Ctrl+Entrée** ou double-clic sur l'image : mode cinéma — **F11** : plein écran — **Échap** : quitter le mode cinéma, revenir à la fiche ou aux rangées
- Interface TV : **↑ / ↓** zapping, **chiffres** numéro, **←** panneau, **→ / I** bandeau, **B** chaîne précédente, **G** guide, **H** accueil
- MultiVue : **1 à 4** son, **G** en grand, **A** ajouter, **Suppr** retirer, **F** plein écran, **Échap** quitter
- **Ctrl+Alt+L** : journal
- **Ctrl+8** : Mes vidéos, **Ctrl+9** : YouTube
- **F1** : cette aide (ouverte à la page de l'écran affiché)
<!--/pc-->

## Réglages généraux {#reglages}

<!--mac-->
- **Langue** (onglet **Général**) : Kastideo existe en **français, anglais, espagnol, allemand, italien et portugais**. La langue se choisit au premier lancement, puis peut être changée dans **Réglages > Général > Langue** (ou « Système » pour suivre la langue du Mac). Le changement s'applique après un redémarrage de l'application, que Kastideo propose de faire pour vous. L'aide et les menus suivent la langue choisie ; les notes de version restent en français.
- **Apparence** (onglet **Apparence**) : thème sombre (par défaut), clair ou comme le système ; **couleur d'accent** (Système, bleu, violet, rose, rouge, orange, vert, turquoise) ; **interface** Classique ou Cinéma pour chaque type de contenu ; **densité des listes** (compacte, standard, aérée) pour l'interface Classique ; **taille des vignettes** (petites, moyennes, grandes) pour l'interface Cinéma.
- **Fiches des films et séries** (onglet **Général**) : clé API **TMDB** facultative (gratuite sur themoviedb.org > Paramètres > API ; clé v3 ou jeton de lecture v4). Elle est conservée dans le trousseau. **Enregistrer et vérifier** contrôle la clé. Sans clé, les fiches utilisent les informations de votre fournisseur IPTV.
- **Actualiser au démarrage** : recharge les sources dont la dernière actualisation date de plus de 6 heures.
- **Cache** : Kastideo garde une copie locale des listes et du guide TV pour démarrer instantanément. **Vider et recharger** efface cette copie et relance le chargement.
<!--/mac-->

<!--pc-->
- **Général** : langue (au prochain lancement), reprise de lecture, relais de flux, actualisation au démarrage, effacer les récents, **connexions simultanées** (MultiVue), **notifications du système**, guide TV et guide de secours, contenus adultes (masqués par défaut), clé TMDB, **démarrage et fichiers .m3u**, **mises à jour**.
- **Apparence** : thème, couleur d'accent, densité des listes, taille des vignettes, interfaces, bandeau « à la une ».
- **Sources** : ajouter, actualiser, supprimer, état du guide.
- **Catégories** : ordre, masquage, noms, mots-clés.
- **Enregistrements** : dossier, format, marges, téléchargements, différé, alertes.
- **Sauvegarde** : exporter ou importer la configuration.
<!--/pc-->

## Obtenir une clé TMDB (gratuite) {#tmdb}

<!--mac-->
TMDB (The Movie Database) est une base de films et séries communautaire. Sa clé est **gratuite** pour un usage personnel ; elle permet à Kastideo d'afficher les photos des acteurs, les affiches et fonds en haute définition, la bande-annonce et un résumé traduit.

1. Créez un compte sur **themoviedb.org** (bouton « Rejoindre TMDB »), puis validez-le avec le lien reçu par e-mail.
2. Connecté, ouvrez **themoviedb.org/settings/api** (avatar > Paramètres > API), ou cliquez sur **Obtenir une clé gratuite** dans les réglages de Kastideo.
3. Cliquez sur **Créer**, choisissez **Developer** et acceptez les conditions d'utilisation.
4. Remplissez le formulaire : type d'usage **Personnel**, nom de l'application **Kastideo**, URL **https://github.com/jihemezes/kastideo**, un court résumé (« Lecteur IPTV personnel, affichage des fiches de films »), puis vos coordonnées.
5. Validez : la page affiche une **Clé d'API** (32 caractères) et un **Jeton d'accès en lecture** (long, commence par « eyJ »). Kastideo accepte l'un ou l'autre ; la clé d'API est la plus simple à copier.
6. Dans Kastideo : **Réglages (⌘,) > Général > Fiches des films et séries**, collez la clé puis cliquez sur **Enregistrer et vérifier**. « Clé valide ✓ » confirme la saisie.
7. Rouvrez une fiche (ou cliquez sur **Actualiser** en bas de la fiche) : elle est complétée par TMDB.

La clé est conservée dans le trousseau du Mac. **Retirer la clé** revient aux seules informations du fournisseur IPTV.
<!--/mac-->

<!--pc-->
Créez un compte sur themoviedb.org, puis **Paramètres > API** et demandez une clé (usage personnel). Copiez la « clé API » (v3) ou le « jeton d'accès en lecture » (v4) dans Réglages > Général, puis **Enregistrer**. Les fiches deviennent plus complètes (affiches, distribution, bandes-annonces, résumés et épisodes en français).
<!--/pc-->

## Affiches et résumés de vos vidéos personnelles {#tmdb-perso}

Pour les films et séries de vos **dossiers**, Kastideo peut chercher l'affiche et le résumé sur **TMDB** (une [clé TMDB](help:tmdb) est nécessaire).

Comme un nom de fichier n'a ni année ni étiquette, la recherche est **prudente** : la fiche n'est retenue que si son **titre (ou son titre original) est exactement celui du fichier**. Les noms collés en majuscules intérieures (**TearsOfSteel**) sont séparés (Tears Of Steel). Les noms entièrement en minuscules collées (« bigbuckbunny ») ne sont pas reconnus.

- Réglage : dans **Réglages**, section **Fiches des films et séries** : **Chercher aussi les vidéos personnelles**. Activé par défaut ; désactivez-le pour éviter toute recherche.
- Si une fiche manque ou est mauvaise (deux films portent le même titre, par exemple), utilisez [Corriger la fiche](help:corriger-fiche) : vous pouvez lier le film au bon **code TMDB**.

## Démarrage et fichiers .m3u {#demarrage}

<!--pc-->
Réglages > Général > **Démarrage et fichiers** :

- **Lancer Kastideo à l'ouverture de session** (Windows et Linux), et **Démarrer réduit** dans la barre des tâches : les enregistrements programmés et les alertes n'ont lieu que si Kastideo est ouvert.
- **Ouvrir les fichiers .m3u et .m3u8 avec Kastideo** (facultatif) : un double-clic sur une playlist propose de l'ajouter comme source (Réglages > Sources) ; si Kastideo est déjà ouvert, la fenêtre existante la reçoit. Si Windows continue d'ouvrir un autre programme, faites clic droit sur le fichier > Ouvrir avec > Choisir une autre application > Kastideo. Sous Linux, l'association est enregistrée dans votre profil (fichier `~/.config/mimeapps.list`) ; si un message d'erreur s'affiche sous l'interrupteur, il indique la cause.

Ces deux options sont aussi proposées par l'installateur Windows (décochées par défaut).
<!--/pc-->

## Sauvegarde et transfert {#sauvegarde}

<!--mac-->
Réglages > Général > **Sauvegarde et transfert** :

- **Exporter la configuration…** enregistre un fichier `Kastideo-configuration.json` : sources (Xtream et playlists M3U par adresse), favoris, récents, catégories personnalisées (ordre, masquage, noms, mots-clés), interfaces choisies et clé TMDB. Cochez **Inclure les mots de passe** pour ne rien avoir à ressaisir ; gardez alors le fichier en lieu sûr.
- **Importer une configuration…** ajoute le contenu d'un fichier : sur un nouveau Mac, ou depuis Kastideo pour Windows et Linux (même format). Les sources déjà présentes sont reconnues et rien n'est supprimé.

Les serveurs Jellyfin, Emby et Plex sont exportés (avec leur mot de passe ou leur jeton si vous cochez **Inclure les mots de passe**). Les playlists M3U ajoutées comme fichiers locaux et les dossiers ne sont pas importés sur un autre Mac (les fichiers n'y existent pas ou doivent être choisis à nouveau).
<!--/mac-->

<!--pc-->
Réglages > **Sauvegarde** : **Exporter la configuration…** (sources et leur guide, mots de passe si vous le souhaitez, favoris, récents, catégories, interfaces, apparence, nombre de connexions, contenus adultes, bandeau, clé TMDB) et **Importer une configuration…**. Le fichier est le même que celui de Kastideo pour Mac : vous pouvez passer d'un ordinateur à l'autre dans les deux sens. Rien n'est supprimé à l'importation. Les serveurs Jellyfin, Emby et Plex sont repris (mot de passe ou jeton compris si demandé) ; les dossiers aussi, avec leurs chemins (à corriger s'ils diffèrent sur cet ordinateur).
<!--/pc-->

## Mises à jour {#mises-a-jour}

<!--mac-->
Kastideo se met à jour tout seul grâce à **Sparkle**, l'outil de référence des applications Mac distribuées hors App Store.

- **Au démarrage** (quelques secondes après le lancement), puis une fois par jour si Kastideo reste ouvert, Kastideo vérifie discrètement si une nouvelle version est disponible sur GitHub.
- Si c'est le cas, un **bandeau** en haut de la fenêtre l'annonce — **jamais pendant un visionnage ni un enregistrement** (il attend la fin de la lecture). La mise à jour est **facultative** : **Mettre à jour…** ouvre la fenêtre des nouveautés puis **Installer la mise à jour** (Kastideo se ferme, s'installe et se relance) ; **Plus tard** masque le bandeau jusqu'au prochain lancement ; **Ignorer cette version** ne la propose plus (la suivante le sera).
- Vous pouvez vérifier à tout moment avec **Kastideo > Rechercher les mises à jour…**.
- Chaque mise à jour est signée : Kastideo refuse d'installer un fichier qui ne vient pas de son éditeur.

Dans **Réglages > Mises à jour** :

- **Rechercher les mises à jour au démarrage** : active ou désactive la vérification au lancement et quotidienne.
- **Recevoir les versions de test (bêta)** : propose aussi les versions bêta, qui apportent les nouveautés plus tôt mais peuvent être moins stables. Désactivez l'option pour revenir aux versions stables à la prochaine mise à jour.

> Les versions 0.1.0 et antérieures ne savent pas se mettre à jour : installez la 0.2.0 une fois à la main, les suivantes arriveront toutes seules.
<!--/mac-->

<!--pc-->
Kastideo recherche les nouvelles versions sur GitHub au lancement puis toutes les 12 heures (pré-versions Windows / Linux, tant que ces versions sont en aperçu).

- Une nouvelle version est annoncée par un **bandeau en bas à droite**, seulement quand vous ne regardez rien. **Voir** ouvre la fenêtre de mise à jour avec ses nouveautés ; la croix la remet à plus tard.
- **Installer et relancer** télécharge le fichier qui correspond à votre installation puis :
  - **Windows, installé** : lance le nouvel installateur en silencieux, puis relance Kastideo ;
  - **Windows, version portable** : remplace les fichiers du dossier après la fermeture, puis relance Kastideo ;
  - **AppImage** : enregistre la nouvelle AppImage à côté de l'ancienne, supprime l'ancienne et la lance ;
  - **Paquet .deb** : l'installe avec apt (votre mot de passe est demandé), puis relance Kastideo.
- Un enregistrement en cours est terminé proprement avant la fermeture.
- **Ignorer cette version** : elle ne sera plus proposée (une recherche manuelle la propose de nouveau).
- Réglages > Général > **Mises à jour** : version installée et type d'installation, **Rechercher maintenant**, recherche automatique, **Nouveautés des dernières versions**, page des versions sur GitHub.
- Au premier lancement après une mise à jour, la fenêtre **Nouveautés** résume ce qui a changé.
<!--/pc-->

## Installation {#installation}

<!--pc-->
- **Windows (recommandé)** : lancez **Kastideo-…-windows-x64-setup.exe**. Par défaut, Kastideo s'installe pour vous seul, sans droits administrateur (dans votre dossier AppData) ; l'installateur propose aussi de l'installer pour tous les utilisateurs, une icône sur le bureau, l'ouverture des fichiers .m3u et le lancement à l'ouverture de session. Désinstallation : Paramètres de Windows > Applications > Kastideo.
- **Windows, version portable** : décompressez l'archive « windows-x64.zip » où vous voulez et lancez **kastideo.exe** (rien n'est installé ; les mises à jour remplacent les fichiers du dossier).
- L'application n'est pas signée : si SmartScreen affiche « Windows a protégé votre ordinateur », cliquez sur **Informations complémentaires** puis **Exécuter quand même**.
- **Zorin OS 17 / Ubuntu 22.04** : paquet « ubuntu22.04_amd64.deb » (double-clic ou `sudo apt install ./kastideo_…deb`).
- **Zorin OS 18 / Ubuntu 24.04** : paquet « ubuntu24.04_amd64.deb ».
- **Toute distribution, et Raspberry Pi (64 bits)** : fichier AppImage ; rendez-le exécutable (clic droit > Propriétés > Autoriser l'exécution, ou `chmod +x`) puis lancez-le.
<!--/pc-->

## Kastideo sur Android et Android TV {#android}

Kastideo existe aussi pour les **téléphones et tablettes Android** et pour **Android TV** (Google TV, Chromecast avec Google TV, Nvidia Shield, TV Philips, Sony, TCL…). C'est la même application, avec les mêmes sources, catégories, favoris, guide, replay, enregistrements, MultiVue et YouTube, adaptée au doigt et à la télécommande. Un seul fichier **APK** fonctionne sur téléphone et sur TV.

### Choisir le bon fichier

Sur la page des versions GitHub, repérez les fichiers `Kastideo-…-android-….apk` :

- **arm64-v8a** : presque tous les téléphones, tablettes et boîtiers TV récents (c'est le bon choix dans le doute) ;
- **Bouton plein écran** : touchez la vidéo pour afficher la barre ; le bouton **orange** en bas à droite de la barre passe en paysage plein écran, un second appui revient au portrait.
- **armeabi-v7a** : anciens appareils et certains boîtiers TV 32 bits ;
- **x86_64** : émulateurs et quelques tablettes Intel ;
- **universal** : tous les processeurs, mais plus volumineux.

### Installer sans désactiver la sécurité

Android n'oblige **pas** à désactiver ses protections : il demande une autorisation **pour une seule application** (celle qui ouvre l'APK : navigateur, gestionnaire de fichiers ou Downloader).

1. Téléchargez l'APK, puis ouvrez-le.
2. Si Android affiche « Pour votre sécurité, l'installation d'applications inconnues est bloquée », touchez **Paramètres** et activez **Autoriser depuis cette source** pour l'application utilisée (par exemple Chrome). Les autres applications restent bloquées.
3. Revenez en arrière et touchez **Installer**.
4. Si **Play Protect** signale une application d'un développeur inconnu, touchez **Plus de détails** puis **Installer quand même** : Kastideo n'est pas publié sur Google Play, et il est signé par son développeur, pas par un éditeur référencé par Google.

Les APK de Kastideo sont tous signés avec la même clé : Android accepte donc les mises à jour par-dessus l'installation existante, sans rien perdre de vos réglages.

### Installer sur Android TV

Le navigateur et le gestionnaire de fichiers d'une TV sont souvent absents. Trois méthodes :

- **Downloader** (application gratuite de Google Play Store sur la TV) : saisissez l'adresse de téléchargement de l'APK GitHub, puis autorisez Downloader à installer des applications ;
- **Clé USB** : copiez l'APK sur la clé, branchez-la à la TV et ouvrez-le avec un gestionnaire de fichiers (Solid Explorer, File Commander…) ;
- **Depuis le téléphone** : transférez l'APK avec « Send Files to TV », ou installez-le avec `adb install` si le débogage réseau est activé sur la TV.

Kastideo apparaît ensuite dans la liste des applications de la TV, avec sa bannière.

### Utilisation au doigt (téléphone, tablette)

- **Smartphone** : une **barre d'onglets en bas** (Accueil, Direct, Films, Séries, Plus) ; « Plus » ouvre Favoris, Récents, Guide TV, MultiVue, YouTube, Enregistrements, Réglages et Aide. Les **Réglages** s'ouvrent en pleine page, avec chaque réglage sous son titre. Dans le lecteur, le bouton **plein écran** passe l'écran en paysage sans barres du système ; un second appui revient au portrait.
- **Arrière-plan et image dans l'image** (Réglages > Général) : la chaîne ou le film continue (son seul) quand l'écran s'éteint ou que vous changez d'application, avec une **notification** pour mettre en pause ou arrêter. Quand vous quittez l'application pendant une lecture, la vidéo reste dans une **petite fenêtre flottante** (bouton ⧉ du lecteur pour l'ouvrir à la main). Sur smartphone, un **mini-lecteur** au-dessus de la barre d'onglets permet de reprendre, mettre en pause ou arrêter la lecture quand son lecteur n'est pas à l'écran.
- **Écrans étroits** : sur smartphone, les fiches (affiche et titre réduits, épisodes), l'accueil et les Réglages s'adaptent à la largeur ; le **Guide TV** garde les logos des chaînes en tête de ligne et la grille horaire se fait **défiler horizontalement** du doigt.
- **Menu ☰** en haut à gauche : les sections (Direct, Films, Séries, Favoris, catégories…) s'ouvrent dans un tiroir.
- **Appui long** sur une chaîne, un film ou un épisode : le menu (favori, enregistrer, replay, décodage logiciel…), comme le clic droit sur ordinateur.
- **Dans le lecteur** : un appui affiche ou masque la barre ; **double appui** à gauche = −10 s, à droite = +30 s, au centre = pause ; **glisser verticalement** à droite = volume, à gauche = luminosité ; **glisser horizontalement** = avancer ou reculer dans un film.
- **Retour** (geste ou bouton d'Android) : referme le lecteur, puis revient à l'accueil.
- Tournez l'appareil en **paysage** : la chaîne en cours passe en plein écran.


Sur Android TV, les **Réglages** s'ouvrent en panneaux : le menu occupe les 2/5 de gauche et son contenu se déploie dans les 3/5 de droite ; un niveau de plus glisse vers la gauche en recouvrant en partie le menu parent (◀ pour revenir). Le réglage **Page de départ** choisit la catégorie affichée en entrant dans Direct, Films ou Séries. L'accueil affiche le logo à côté du nom et en filigrane.
### Utilisation à la télécommande (Android TV)

Sur Android TV, Kastideo affiche des écrans pensés pour la télécommande : l'élément sélectionné est **entouré d'orange, agrandi et lumineux**, comme sur Apple TV.
- **Titres trop longs** : quand le nom d'un bouton ou d'une ligne est trop long pour tenir, il est coupé (…) ; dès que l'élément est sélectionné, le texte **défile** dans le bouton pour se lire en entier.
- **Accueil** : pavés Direct, Films, Séries (et Mes vidéos), puis **Reprendre la lecture** (affiches des films et épisodes commencés, **OK** ouvre la fiche), puis les boutons Recherche, Favoris, Récents, Guide TV, Enregistrements, MultiVue (si vos sources autorisent deux connexions), Aide et Réglages.
- **Recherche, Favoris, Récents, Aide** : dans Recherche, **OK** sur le champ ouvre le clavier de la télévision ; validez, puis **▼** pour parcourir les résultats (chaînes, films, séries, mes vidéos). Favoris et Récents : grille d'affiches, **OK** ouvre l'élément. Aide : cette aide, lisible à la télécommande (**▲ ▼** font défiler).
- **Accueil** : Direct, Films, Séries, puis Guide TV, Réglages et Journal.
- **Films et séries** : catégories en haut (**←/→**), affiches en dessous. **OK** ouvre la fiche ; pour une série, **Épisodes** affiche les saisons (**←/→**) et les épisodes (**↑/↓**).
- **Direct** : **↑ / ↓** ou **Chaîne +/−** changent de chaîne, **chiffres** saisissent un numéro, **←** ouvre la liste des chaînes (catégories à gauche : **↑ / ↓** changent de catégorie ; chaînes à droite), **→** affiche le bandeau d'information. Dans la liste, **↑ / ↓** parcourent les chaînes **sans changer de chaîne** et **OK** lance la chaîne surlignée ; **←** passe à la colonne des **catégories** (**↑ / ↓** changent de catégorie), **→** ou **OK** reviennent aux chaînes ; **Menu** ajoute aux favoris.
- **Pendant la lecture** : **OK** = pause, **←/→** = −10 s / +30 s, **↑ / ↓** = volume ; les touches Lecture/Pause et Avance/Retour rapide sont prises en charge.
- **Ajouter une source sans clavier** : Réglages > **Ajouter une source avec mon téléphone**. La télévision affiche un **QR code** et un code à 4 chiffres ; sur le téléphone (même Wi-Fi), ouvrez l'adresse, saisissez le code puis les informations de la source (Xtream ou liste M3U). **Retirer une source** se trouve au même endroit.
  **Toute la configuration d'un téléphone Android** : dans Kastideo sur le téléphone, Réglages > Sauvegarde > **Envoyer ma configuration à une TV**, avec l'adresse et le code affichés par la télévision. Les sources (mots de passe compris) et les réglages s'ajoutent à ceux de la télévision sans rien effacer ; ses favoris, catégories et sa présentation ne changent pas. Pensez aussi à la **même bande Wi-Fi** (2,4 ou 5 GHz) : certaines box séparent les deux.
  Si le téléphone affiche « Ce site est inaccessible » (ERR_ADDRESS_UNREACHABLE), il ne voit pas la télévision sur le réseau : même Wi-Fi que la télévision (pas le réseau invité), données mobiles et VPN coupés, adresse IP du téléphone commençant comme celle de la télévision, sinon isolation Wi-Fi de la box à désactiver. La touche ▼ affiche cette aide (elle apparaît aussi seule au bout de 40 s) ; si la télévision a plusieurs adresses (Ethernet et Wi-Fi), ◀ ▶ les fait défiler avec leur QR code.
- **Configuration par téléphone** (même page que l'ajout de source) : en plus des abonnements **Xtream** et **M3U**, le téléphone envoie un serveur **Jellyfin**, **Emby** ou **Plex**, des **dossiers** lisibles par la télévision (disque USB, partage réseau déjà monté) et la **clé TMDB**. Ces ajouts se retrouvent dans **Mes vidéos**.
- **Journal** : bouton Journal de l'accueil, ou touche **Menu**, **Info** ou **rouge** de la télécommande, depuis n'importe quel écran. **↑ / ↓** font défiler, **OK** n'affiche que les erreurs.
- **Guide TV** (bouton de l'accueil) : grille chaînes × heures. **◀ ▶** passent de programme en programme, **▲ ▼** de chaîne en chaîne ; **OK** regarde le programme en cours (ou ouvre ses options s'il est passé ou à venir) ; **Menu** ouvre les options : **Regarder**, **Revoir** (replay), **Enregistrer**, **M'alerter**, **Programmer l'enregistrement**. **▲** depuis la première chaîne atteint **Maintenant**, le **jour** (y compris les jours à revoir) et le **filtre** (favoris, récents, thèmes, catégories). **Replay** : le bouton **Replay** de l'en-tête (▲ depuis la première chaîne) saute à hier ; les programmes passés d'une chaîne à archive portent l'icône ↺ (**OK** pour revoir).
- **Options du lecteur** : pendant la lecture, la touche **Menu** ouvre la liste des options : **audio**, **sous-titres**, **vitesse** (films et épisodes), **format de l'image**, **épisode suivant**, **liste des épisodes**, **enchaînement automatique**, et en Direct **favori** et **chaîne précédente**. **OK** applique le choix.
- **Rendu vidéo direct** : sur télévision, la vidéo est décodée directement vers l'écran (fluide même en 4K sur un vieux téléviseur). Réglages > **Rendu vidéo direct** le désactive (pris en compte au prochain lancement) ; dans ce mode, les sous-titres ne s'affichent pas.
- **Réglages** (bouton de l'accueil) : **Sources** (activer, désactiver, actualiser, monter, descendre, retirer), **Catégories** de Direct, Films et Séries (afficher, masquer, monter, descendre, trier de A à Z), **Langue**, **Lecture** (épisode suivant automatique, rendu direct, replay, décodage logiciel, relais), **Guide TV** (ouverture, guide de secours, recharger), **Clé TMDB** (saisie avec le clavier de la télévision), **Aide** et **Journal**.
- **Style d'affichage** (Réglages > **Style d'affichage**) : par type de contenu. **Direct** : *TV* (chaîne en plein écran), *Classique* (grille des chaînes par catégorie, par défaut) ou *Cinéma* (bannière et rangées de chaînes) ; **Films** et **Séries** : *Classique* (grille) ou *Cinéma* (par défaut ; bannière de l'élément sélectionné, puis rangées Reprendre la lecture, Favoris, Récents et catégories ; **◀ ▶** dans une rangée, **▲ ▼** de rangée en rangée, **OK** ouvre la fiche ou lance la chaîne).


**Fiche film / série sur Android TV** : la rangée de boutons défile maintenant avec la sélection (▶ atteint tous les boutons) et la fiche affiche l'image de fond, l'accroche, la durée, la note, le pays, le réalisateur et la distribution. Ces informations viennent de TMDB : sans clé (Réglages > Clé TMDB), la fiche reste limitée et un message le signale.

**« Application non installée » en installant un APK à la main** : Android refuse un APK dont le numéro de version est plus bas que celui déjà installé. Jusqu'à la version android28, les APK 64 bits (arm64-v8a) avaient un numéro plus élevé que les APK 32 bits (armeabi-v7a) : installer un v7a par-dessus un arm64 échouait. À partir de la version android29, tous les APK ont le même numéro et s'installent les uns par-dessus les autres. Si le message apparaît encore, désinstallez Kastideo (Réglages Android > Applications) puis installez l'APK ; l'application déjà installée se met à jour avec le bon fichier pour son architecture (32 ou 64 bits).

**Mise à jour, sous-titres et téléchargement sur Android TV** : une nouvelle version s'ouvre dans une page à part (Installer et relancer, Plus tard, Ignorer cette version) que la télécommande atteint directement. Pendant un film ou un épisode, **OK** ouvre la barre d'options : sous-titres (choix de la langue ou **Aucun**), audio, vitesse, format et **Télécharger** (le fichier arrive dans le dossier Films / Séries et se suit dans **Enregistrements**). Les sous-titres sont **désactivés au démarrage** par défaut ; Réglages > Lecture > Sous-titres > **Au démarrage** permet de choisir Aucun, la langue de l'interface ou Automatique. Le halo autour de l'élément sélectionné a été supprimé et le mode Cinéma n'a plus de bandeau : le logo Kastideo arrondi apparaît en filigrane derrière les affiches. **Séries** : la liste des épisodes défile maintenant sous la sélection (jamais hors de l'écran) ; ▲ depuis le premier épisode atteint l'en-tête (◀ ▶ changent de saison, OK télécharge la saison entière) ; ▶ sur un épisode atteint son icône de téléchargement, OK l'ajoute à la file.

**Catégories sur Android TV** : Réglages > Catégories permet d'afficher, masquer, monter ou descendre les catégories sans attendre : les choix sont enregistrés tout de suite, mais les listes ne sont recalculées qu'à la **sortie du menu Catégories** (◀ ou Retour), ce qui évite des minutes d'attente sur un gros catalogue.

**Historiques** : Réglages > **Historiques** (Android TV : Réglages > Historiques) vide, après confirmation, les **Récents**, les **Vus et la reprise de lecture** (marques « vu » et positions) et l'**historique YouTube**, un par un ou avec **Tout effacer**. Les favoris, les sources et les réglages ne sont pas touchés. Avec la synchronisation iCloud de la reprise de lecture ou un serveur Jellyfin / Emby / Plex, les positions peuvent revenir d'un autre appareil : videz-les aussi sur celui-ci.

**Cinéma sur Android TV : « Voir tout »** : chaque rangée du mode Cinéma (Reprendre la lecture, Favoris, Récents, catégories) commence et finit par une vignette **Voir tout (N)** ; **OK** ouvre tous les contenus de la rangée en grille. Dans cette grille, ▲ depuis la première ligne atteint le **Tri** (◀ ▶ : ordre du fournisseur, A à Z, ajout récent, année) ; **Retour** revient à la rangée. Au-delà de 25 catégories, la dernière rangée **Toutes les catégories** liste les autres. Le menu Historiques d'Android TV ne propose plus l'historique YouTube (pas de lecteur YouTube sur TV).

**Pas de son sur Android TV ?** Ouvrez Réglages > Lecture > **Diagnostic audio** (après avoir lancé une chaîne) : il affiche le volume, la piste audio, le codec, le format du flux et celui envoyé à l'écran. **Sortie audio** choisit Stéréo (par défaut, le plus sûr en HDMI), Automatique (multicanal) ou Passthrough Dolby / DTS (ampli ou barre de son). Si ces valeurs sont correctes mais que rien ne sort, vérifiez le câble HDMI, le volume du téléviseur (ses haut-parleurs sont parfois faibles) et la sortie audio de la box dans les paramètres Android.

**Enregistrement, sous-titres, MultiVue et vu / non vu sur Android TV**

- **OK pendant la lecture** (film, épisode, enregistrement, chaîne) ouvre la barre d'options en bas de l'écran : pause, −10 s / +30 s, audio, sous-titres, réglage des sous-titres (taille, couleur, position, décalage), vitesse, format de l'image, épisode suivant, enregistrer, MultiVue. ▲ ▼ ou Retour la referment.
- **Sous-titres** : le « Rendu vidéo direct » (fluide en 4K) ne les affiche pas ; choisir « Sous-titres » propose de passer en rendu classique (Kastideo se ferme : rouvrez-le).
- **Enregistrer** : Menu > Enregistrer cette chaîne, ou Guide TV > Programmer l'enregistrement (Kastideo doit être ouvert et la télévision allumée). Réglages > Enregistrements : support de stockage (mémoire interne, clé USB ou carte SD détectée : Kastideo y crée son dossier), durée par défaut, format, suppression automatique des anciens (par âge ou espace maximal). Accueil > Enregistrements : lire, supprimer, annuler une programmation.
- **MultiVue** : Accueil > MultiVue, ou Menu > MultiVue pendant un direct. Elle apparaît si vos sources autorisent au moins deux connexions en tout (Réglages > Sources > la source > Connexions simultanées). OK sur une vignette : écouter, changer de chaîne, mettre en grand, plein écran, retirer.
- **Vu / non vu** : touche Menu sur un épisode de la liste, ou bouton « Marquer comme vu » sur la fiche d'un film ou d'une série.
- **Qualité maximale** (Réglages > Lecture) : pour les chaînes proposées en plusieurs versions (SD, HD, Full HD, 4K), choisit la plus haute version qui ne dépasse pas la limite. « Aucune limite » garde le comportement habituel (Full HD).

### Différences avec l'ordinateur

- **Vidéos locales (galerie)** : Réglages > Sources > **Ajouter les vidéos de la galerie** (ou Ajouter une source > **Galerie** pour **choisir des albums** : Camera, Screenshots…). Les vidéos du téléphone apparaissent dans **Mes vidéos** avec leur miniature, triées par date ; un film nommé correctement (titre exact) reçoit son affiche et son résumé TMDB. Android demande l'accès aux vidéos : à partir d'Android 14, vous pouvez n'autoriser qu'une **sélection** (bouton « Choisir d'autres vidéos… »). Rien n'est copié ni envoyé ailleurs.
- **Cast** : sur Android, la diffusion vers un Chromecast ou une TV se fait en **mode direct** : l'adresse du flux est envoyée telle quelle au téléviseur (les chaînes passent en HLS « .m3u8 »). Les fichiers locaux (Mes vidéos) ne peuvent pas être diffusés. La conversion par ffmpeg, qui existe sur ordinateur, n'est pas disponible.
- **Enregistrements et téléchargements** : ils sont rangés dans le dossier de l'application (`Android/data/fr.jmezes.kastideo/files/Movies`, visible depuis le gestionnaire de fichiers). Android peut interrompre une application en arrière-plan : gardez Kastideo ouvert et l'appareil branché pendant un enregistrement. Un enregistrement programmé ne démarre que si Kastideo est lancé à l'heure prévue.
- **Pas de lancement à l'ouverture de session** ni d'association des fichiers .m3u : ajoutez vos playlists dans Réglages > Sources.
- **YouTube** s'ouvre dans le navigateur de l'appareil.

### Mises à jour

Kastideo cherche les nouvelles versions Android sur GitHub. Quand une version est proposée, **Installer** télécharge l'APK puis Android vous demande de confirmer. La première fois, Android demande aussi d'autoriser Kastideo à installer des applications (réglage qui s'ouvre tout seul). Une fois la mise à jour installée, **rouvrez Kastideo** : Android ferme l'application pendant l'installation.

### En cas de problème

- **« Application non installée »** : une autre copie de Kastideo signée avec une autre clé est déjà installée ; désinstallez-la d'abord.
- **« Analyse impossible » ou « Application non compatible »** : mauvais fichier pour votre processeur ; essayez l'APK **universal**.
- **Image figée** : voir la page « Image figée : décodage logiciel ».
- **Le Journal de lecture** (Réglages) garde les détails des erreurs de lecture.

## Kastideo Compat : Mac plus ancien (macOS 12 et 13) {#mac-compat}

La version **Mac** de Kastideo demande **macOS 14 Sonoma** ou plus récent. Pour les Mac plus anciens, **Kastideo Compat** est la version « Windows / Linux » recompilée pour Mac : **macOS 12 Monterey et suivants**, processeur Intel ou Apple Silicon.

**Installation.** Téléchargez `Kastideo-Compat-…-macos.dmg` sur la page [Releases](https://github.com/jihemezes/kastideo/releases) (pré-versions dont le numéro se termine par `-desktopN`), ouvrez-le et glissez **Kastideo Compat** dans **Applications**. L'application est signée et notariée par Apple. Elle peut s'installer **à côté** de la version native.

**Ce qui change par rapport à la version Mac native.**

- L'interface et les fonctions sont celles de la version Windows et Linux (moteur de lecture mpv) : direct, guide TV, thèmes, MultiVue, enregistrement, films et séries, YouTube…
- Les raccourcis utilisent la touche **Commande** (⌘) à la place de Ctrl : ⌘1, ⌘2, ⌘3… pour les sections, ⌘, pour les réglages, ⌘K pour pause.
- **Pas de mise à jour automatique** : le bandeau de nouvelle version ouvre la page de téléchargement.
- **Cast vers un téléviseur** : il demande **ffmpeg** (par exemple `brew install ffmpeg` avec Homebrew). Sans ffmpeg, les autres fonctions marchent normalement.
- Les enregistrements sont rangés dans **Films > Kastideo**.
- Le lancement à l'ouverture de session et l'association des fichiers .m3u ne sont pas proposés.

Les réglages et sources peuvent être transférés d'une version à l'autre avec **Sauvegarde et transfert**.

## Kastideo sur iPhone et iPad {#ios}

**Kastideo pour iPhone et iPad** (iOS 17 ou plus récent) est distribué par **TestFlight**, le service d'Apple pour tester les applications avant leur publication. Il n'y a pas de fichier à installer à la main : vous recevez une invitation, vous installez l'application **TestFlight** depuis l'App Store, puis **Kastideo** depuis TestFlight. Les mises à jour arrivent par TestFlight.

**Premier lancement.** Lisez et acceptez l'avertissement. Sur l'écran d'accueil, appuyez sur **Ajouter une source** (Xtream Codes ou liste M3U), ou allez dans **Réglages > Importer une configuration…** pour reprendre vos sources, favoris et catégories depuis le Mac, Windows, Linux ou Android (voir « Sauvegarde et transfert »). Astuce : enregistrez le fichier de configuration dans **iCloud Drive** pour le retrouver sur tous vos appareils. Pour essayer sans abonnement, touchez **Essayer la démo** : Kastideo ajoute quelques vidéos libres de droits.

**Ce que propose l'application.**

- **Accueil** : sur fond dégradé avec le logo, les grandes tuiles **Direct, Films, Séries, YouTube** et **Mes vidéos** (si vous avez une galerie, un dossier ou un serveur), avec leur nombre de contenus ; dessous, les boutons **Reprendre, Récents, Favoris, Guide TV** et **Enregistrements**, et une recherche en haut. **Reprendre / Récents / Favoris** ouvrent une page en grille : appui long sur une vignette ou **Sélectionner** pour retirer plusieurs éléments, **Tout vider** dans le menu ⋯, et **Annuler** juste après un retrait.
- **Barre du bas** : **Accueil** (revient à l'accueil depuis n'importe quel écran), **Contenu** (sources, galerie, catégories, fiches TMDB, YouTube, iCloud, sauvegarde), **Application** (lecture, MultiVue, enregistrements, replay, Cinéma, apparence, à propos) et **Aide**. Les « Réglages > … » de cette page se trouvent dans l'une de ces deux familles.
- **MultiVue en portrait** : quand l'écran est tenu droit, les écrans de la MultiVue sont **empilés** (un au-dessus de l'autre, pleine largeur) au lieu d'être côte à côte ; en paysage, la disposition choisie est respectée.
- **Apple TV** (en test) : reçoit votre configuration depuis l'iPhone (Réglages > Sauvegarde > Envoyer vers l'Apple TV), pastilles « vu » ; guide qui s'ouvre à la dernière position (réglage) ; la même application existe pour Apple TV (tvOS 17) — Affichages Classique, Cinéma et TV (Direct) au choix par type de contenu (bouton « Affichage » ou Réglages > Affichage) ; Accueil à tuiles (comme sur iPad), Mes vidéos (Emby, Jellyfin, Plex), Direct, Films, Séries, Guide TV en grille horaire (3 h, replay d'un programme) et lecteur à la télécommande (↑ / ↓ changent de chaîne ; appui central = pistes audio, sous-titres, vitesse, dernière chaîne, numéro de chaîne ; épisode suivant automatique). onglet Recherche, favoris (appui long), minuterie de veille. Réglages : sources modifiables, page de départ, catégories, zapping (avec confirmation ou direct). Les sources s'ajoutent depuis un téléphone (QR code + code à 4 chiffres, Réglages > Ajouter depuis un téléphone ; le formulaire s'adapte au type de source et accepte la clé TMDB) ou au clavier ; la synchronisation iCloud Drive n'est pas disponible sur Apple TV.
- **Vu / non vu et guide** : pastille sur les affiches vues, « Marquer comme vu » (fiche, épisode en appui long, saison) ; réglage « À l'ouverture du guide » (Réglages > Replay).
- **Catégories (Direct, Films, Séries)** : en vue Liste ou Grille, la **barre en haut** (Toutes, Favoris, Récents, puis chaque catégorie) permet de changer de catégorie d'un geste ; le bouton ▦ à gauche ouvre la **liste complète** avec recherche et nombre de contenus.
- **Direct** : le bouton en haut à gauche change l'affichage — **Liste** (chaînes avec programme en cours, recherche, catégories, favoris ; balayez une chaîne vers la gauche), **Cinéma** (bandeau « à la une », rangées « en ce moment » par thème, « À revoir », récents, favoris, une rangée par catégorie), **Thèmes** (Sport, Info, Films… : en ce moment, ce soir, toutes les chaînes ; appui long : changer le thème d'une chaîne) et **Guide TV**.
- **Guide TV** : une **grille** comme sur Mac — la journée en ligne du temps horizontale, une ligne par chaîne, **colonne des chaînes** et **heures toujours visibles**, repère rouge « maintenant », programme en cours en orange. Faites glisser dans les deux sens, **pincez pour zoomer** l'échelle du temps (ou Menu > Échelle du temps). Choisissez le jour (jusqu'à 14 jours passés selon Réglages > Replay, et 3 à venir) et touchez une heure pour y aller. Touchez un programme pour sa fiche (**Regarder en direct**, **Revoir**, **Me prévenir**, favori) ; appui long = les mêmes actions. Le menu filtre par **favoris, récents, thème ou catégorie**, et permet de revenir à la vue **Créneaux** (une ligne par chaîne à l'heure choisie).
- **Replay** : sur les chaînes marquées ↺, **Revoir** un programme depuis l'archive du fournisseur (fiche du programme, ou appui long sur la chaîne > Revoir). Dans le lecteur, **Retour au direct** ; à la fin d'un replay, retour automatique au direct (réglable). Réglages > Replay : jours passés, correction de l'heure si le replay démarre au mauvais moment.
- **Films** et **Séries** : affichage **Cinéma** (bandeau « à la une » qui défile, reprise, récents, favoris, une rangée par catégorie — la **catégorie de départ** (Réglages > Organisation) en premier —, filtre par pays comme sur Mac) ou **Grille** (tout le catalogue) ; recherche, fiche avec résumé, reprise là où vous vous êtes arrêté, saisons et épisodes. Réglages > Affichage Cinéma : contenu et durée du bandeau.
- **Lecteur** : un appui affiche les commandes. **Gestes** : double appui à gauche = −10 s, à droite = +30 s, au centre = pause ; **glisser verticalement** à droite = volume, à gauche = luminosité ; **glisser horizontalement** = avancer / reculer dans un film (aperçu du temps), ou **changer de chaîne** en direct. Le haut-parleur en bas règle le **volume** et **coupe / rétablit le son** ; la pastille en haut à droite (couleur de réception, HD / 4K) ouvre les **infos du flux** : résolution, débit, images par seconde, images perdues, coupures. Pour un film ou un épisode, la barre indique le temps écoulé, le **temps restant** et l'**heure de fin**. En direct, le **programme en cours** (barre de progression) et le suivant sont affichés sous le nom de la chaîne, et les boutons |◀ ▶| passent à la chaîne précédente / suivante de la catégorie. Le bouton ⋯ propose la **vitesse de lecture** (0,5× à 2×), le **format de l'image** (ajuster, remplir l'écran, 16:9, 4:3), la **dernière chaîne** regardée et, pour une série, la **liste des épisodes** ; le bouton **Suivant** lance l'épisode suivant, et les épisodes s'**enchaînent automatiquement** (Réglages > Application > Lecture).
- **Mes vidéos** : le bouton en haut à droite **trie** (nom A→Z / Z→A, date, taille, durée), **regroupe** (menu Regrouper par : source, catégorie / dossier / album, type, année ou mois d'ajout — **plusieurs critères à la fois**, par exemple Source puis Catégorie, avec des sections repliables ; le tri s'applique dans chaque section) et **filtre** (type, visionnage non vues / en cours / vues / favoris, source). Le tri par taille mesure les fichiers au premier usage ; les vidéos dont la taille est inconnue (serveurs) passent en dernier. Vos choix sont mémorisés.
- **Catégories** : Réglages > Gérer les catégories — **Tout désélectionner / Tout sélectionner** en tête de liste (utile pour ne garder que quelques catégories), ordre (glisser), masquer, renommer, masquer par mot-clé (ex. PAKISTAN), tri A→Z, réinitialiser ; Pays et langues pour l'affichage Cinéma. Pour réordonner les **chaînes** d'une catégorie : Direct en liste, choisissez la catégorie, menu en haut à droite > « Réordonner les chaînes… ».
- **Modifier une chaîne** (appui long) : nom, numéro, logo (adresse web ou photo), thème, chaîne du guide TV associée quand le guide est faux.
- **Apparence** : thème, couleur d'accent, taille des affiches, densité des listes, affichage par défaut de Direct, Films et Séries.
- **Départ** : onglet affiché au lancement, et page de départ de Direct, Films et Séries (toutes, favoris, récents, dernière consultée ou une catégorie).
- **Modifier une source** : Réglages > Sources, touchez une source (ou balayez-la > Modifier) pour changer son nom, son adresse, ses identifiants (mot de passe ou jeton vide = conservé), son guide TV ou ses dossiers, et tester la connexion d'un compte Xtream.
- **Vidéos locales (galerie)** : Réglages > **Ajouter les vidéos de la galerie** (ou Ajouter une source > Galerie de l'iPhone pour **choisir des albums** : Caméra, Captures d'écran…). Les vidéos apparaissent dans Films, sous **Mes vidéos**, avec leur miniature, triées par date de prise de vue ; un film nommé correctement (titre exact) reçoit son affiche et son résumé TMDB. iOS demande l'accès à vos photos : si vous n'autorisez qu'une **sélection**, seules ces vidéos apparaissent (Réglages > Vidéos locales > Choisir d'autres vidéos…). Une vidéo qui n'est que dans iCloud est téléchargée avant la lecture. Rien n'est copié ni envoyé ailleurs. Réglage : actualiser à l'ouverture de l'app.
- **Synchronisation iCloud** : Réglages > **iCloud**. Retrouvez sources, favoris, reprise de lecture… sur vos iPhone, iPad et Mac, via un dossier d'iCloud Drive. Voir la page [Synchroniser avec iCloud](#icloud).
- **Fiches TMDB** : avec une clé gratuite TMDB (Réglages > Fiches des films et séries), la fiche d'un film ou d'une série affiche l'affiche HD, le résumé traduit, les genres, la note, la distribution avec photos et la bande-annonce, et le bandeau « à la une » propose les **tendances de la semaine** présentes dans votre catalogue. Une fiche est fausse ? Dans la fiche, **Corriger la fiche…** : collez le numéro ou l'adresse de la page themoviedb.org, cherchez par titre ou saisissez titre, année, affiche et résumé à la main. **Retirer la correction** revient à la fiche automatique ; la liste des corrections est dans Réglages.
- **Plusieurs abonnements** : Réglages > Abonnements pour afficher une seule source sans désactiver l'autre, fusion des doublons entre comptes, et **Diagnostic** d'une source (balayez-la vers la gauche).
- **Enregistrer le direct** : pendant un direct, le bouton rond rouge du lecteur enregistre la chaîne (arrêt automatique réglable). Les fichiers .ts sont dans l'app **Fichiers > Sur mon iPhone > Kastideo > Enregistrements** ; lisez-les dans Kastideo ou VLC, partagez-les ou supprimez-les (balayez). Un enregistrement programmé n'est pas possible sur iPhone (l'application ne peut pas se réveiller seule) : utilisez les alertes ou le Mac.
- **Télécharger** un film ou un épisode : bouton ↓ de la fiche (ou « Télécharger la saison »). Le téléchargement continue application fermée ; pause, reprise et suppression dans **Enregistrements** (icône plateau en haut à droite, ou Réglages). Les fichiers vont dans Fichiers > Kastideo > Téléchargements. Les téléchargements se font **un à la fois** (une saison s'enchaîne épisode après épisode, les suivants sont « En attente »). Beaucoup de fournisseurs n'autorisent qu'une connexion : un téléchargement peut couper la lecture en cours.
- **Direct en différé** : mettez le direct en pause, il continue d'être mémorisé. Reculez de 10 s, avancez de 30 s, glissez la ligne de temps, accélérez (×1,25 à ×2) et touchez **Retour au direct**. Durée maximale et vitesse : Réglages > Direct en différé.
- **Alertes de programmes** (Réglages) : par mot-clé, par thème sur vos chaînes favorites, ou « Me prévenir au début » dans la fiche d'un programme. Ce sont des notifications de l'iPhone, reçues même application fermée ; touchez-en une pour ouvrir la chaîne. Autorisez les notifications quand iOS le demande.
- **Mes vidéos** : Réglages > Ajouter une source > **Jellyfin, Emby, Plex** ou **Dossiers de vidéos** (iPhone, iCloud Drive, clé USB, NAS ajouté dans Fichiers). Dans Films et Séries, le bouton en haut à droite choisit **Tout / IPTV / Mes vidéos**.
- **YouTube** (onglet YouTube, ou la tuile de l'Accueil) : suivez des chaînes (collez leur lien ou @pseudo dans le champ de recherche, sans clé ni compte), collez un lien de vidéo ou de playlist pour la lire, **cherchez** avec votre propre clé API Google gratuite (Réglages > YouTube, marche à suivre incluse), mettez des vidéos **de côté** (appui long), en favoris, retrouvez l'**historique** et la reprise de lecture (barre rouge sur la vignette). Importez vos abonnements depuis un export **Google Takeout** (abonnements.csv). La lecture utilise le lecteur officiel de YouTube en « mode confidentialité avancée » ; ce n'est pas un bloqueur de publicités. Lancer une vidéo arrête la lecture IPTV.
- **MultiVue** : plusieurs chaînes en même temps (2 à 4 écrans), comme sur Mac. Elle n'est proposée que si vos sources permettent au moins deux flux simultanés : indiquez le nombre de connexions de chaque abonnement dans **Réglages > MultiVue** (1 pour la plupart ; une liste publique en autorise 4). Ouvrez-la avec le bouton ▦ de **Direct** ou celui du lecteur (la chaîne en cours y est ajoutée). Chaque écran est réservé à une source ; choisissez les chaînes, la disposition (côte à côte, empilé, grille, **une grande + vignettes déplaçables**) et le nombre d'écrans depuis le menu du haut. Touchez un écran pour lui donner le son, double-touchez une vignette pour la mettre en grand, appui long pour changer de chaîne, de source ou retirer l'écran. Ouvrir la MultiVue arrête la lecture principale (sauf enregistrement en cours).
- **Lecteur plein écran** : appuyez sur l'image pour afficher les commandes, faites glisser la barre pour vous déplacer, choisissez la piste audio et les sous-titres. Fermez-le avec la flèche : la lecture continue, avec un **mini-lecteur** au-dessus de la barre d'onglets. Le son continue écran verrouillé. Revenir à l'**Accueil** (bouton Accueil de la barre d'onglets) **arrête la lecture** : plus de son en arrière-plan. Une chaîne **en pause** est aussi fermée quand vous quittez l'application, pour libérer la connexion chez le fournisseur.
- **AirPlay** : le bouton du lecteur envoie le son vers une Apple TV ou un HomePod ; pour la vidéo, utilisez la recopie d'écran d'iOS.
- Même moteur de lecture (VLC) et mêmes réglages de mise en mémoire que sur Mac ; relais de flux pour les fournisseurs qui refusent la connexion directe.

**Pas encore sur iPhone / iPad** : image dans l'image (non disponible avec le moteur de lecture actuel). Une version **Apple TV** est prévue plus tard.

En cas de problème de lecture : **Réglages > À propos > Partager le journal de lecture**.

## Synchroniser avec iCloud (iPhone, iPad, Mac) {#icloud}

Kastideo peut garder **vos appareils Apple à l'identique** : iPhone, iPad et Mac se partagent vos sources, favoris, historique, catégories, réglages d'affichage, la **reprise de lecture**, les fiches corrigées et — au choix — les **mots de passe**. La synchronisation passe par un **dossier de votre iCloud Drive** : Kastideo y dépose de petits fichiers.

**Mise en route (sur chaque appareil).**

1. Dans iCloud Drive, créez un dossier, par exemple **Kastideo** (une seule fois). Vérifiez que iCloud Drive est activé sur chaque appareil.
2. Ouvrez Kastideo > Réglages > **iCloud** et activez **Synchroniser avec iCloud Drive**.
3. Touchez **Dossier de synchronisation** et choisissez **le même dossier**.
4. Choisissez les éléments à synchroniser.
5. Si vous synchronisez les mots de passe ou la clé TMDB, saisissez la **phrase secrète** — la même sur tous les appareils — puis **Enregistrer la phrase secrète**.

**Bon à savoir.**

- La modification la plus récente l'emporte. À la première synchronisation, les listes (sources, favoris, historique) sont réunies.
- Les mots de passe sont **chiffrés** avec votre phrase secrète avant d'être déposés : sans elle, personne ne peut les lire. Notez-la : elle ne peut pas être retrouvée.
- Les dossiers de vidéos, fichiers M3U et la galerie restent propres à chaque appareil. Les réglages d'affichage propres au Mac et à l'iPhone sont gardés séparément.
- La synchronisation a lieu toutes les 30 secondes, au retour dans l'app et quand elle passe en arrière-plan ; **Synchroniser maintenant** la force. Sur Mac, une petite icône nuage en bas de la barre latérale indique l'état.
- « Effacer les fichiers de synchronisation » supprime les fichiers du dossier pour tous vos appareils (vos données locales sont conservées).
- Windows, Linux et Android ne sont pas concernés : utilisez l'export / l'import de configuration.

## Nouveautés {#nouveautes}

Après chaque mise à jour, la fenêtre **Nouveautés** résume les changements de la version installée.

<!--mac-->
Vous pouvez la rouvrir avec **Aide > Nouveautés de cette version** ou en cliquant sur le numéro de version en bas à droite de l'accueil, et y consulter les versions précédentes.
<!--/mac-->
<!--pc-->
Vous pouvez la rouvrir en cliquant sur le numéro de version en bas à droite de l'accueil, et y consulter les versions précédentes.
<!--/pc-->

L'historique complet est aussi publié sur la page [Releases de GitHub](https://github.com/jihemezes/kastideo/releases).

# Dépannage

## Dépannage {#depannage}

<!--mac-->
- **Une chaîne n'a pas de son** : Kastideo le détecte au bout de quelques secondes et répare seul : si l'horloge du flux est décalée (le son est jeté, « buffer too late » dans le journal), la chaîne est rouverte en se calant sur le son et l'image, et Kastideo s'en souvient ; sinon, relance de la piste son ou piste suivante. Si une icône 🔇 orange reste affichée près de la pastille de santé, le fournisseur envoie un flux sans son ou une piste illisible : essayez une autre version de la chaîne (HD, SD…) ou choisissez une autre piste son dans le panneau d'informations (⌘I). Le journal de lecture (lignes « Son : ») indique le format reçu.

- **« Le fournisseur refuse cette chaîne (HTTP 403) »** : le fournisseur lui-même bloque cette chaîne (hors service ou absente de votre abonnement). Kastideo n'insiste pas ; essayez une autre version (HD, SD…) ou plus tard.
- **Image figée, « Flux défectueux chez le fournisseur »** : l'horloge du flux est incohérente. Kastideo rouvre la chaîne une fois en se calant sur le son et l'image ; si cela ne suffit pas, il passe en **image seule** (sans le son) pour que l'image ne se fige plus, et s'en souvient. Clic droit sur la chaîne > **Image seule (sans le son)** pour l'activer ou la désactiver à la main. Réglages > Général > Lecture > **Réinitialiser** annule ces réparations mémorisées. **Le passage automatique en image seule ne vaut que pour la session en cours** : au prochain lancement, la chaîne est rouverte avec le son. Un bandeau **Réactiver le son** s'affiche sous la barre de lecture tant qu'une chaîne est sans son. Les réparations mémorisées (horloge, décodage logiciel, image seule choisie à la main) **expirent au bout de 7 jours**.
- **Relais de flux** (Réglages > Général > Lecture, activé par défaut) : Kastideo ouvre lui-même la connexion chez le fournisseur et la transmet au moteur VLC, comme Piboard, pour qu'il n'y en ait jamais deux à la fois. Le journal de lecture affiche alors les lignes « Relais : » avec la réponse exacte du fournisseur (ex. « HTTP 200 en 0,35 s »).
- **Forcer IPv4** (Réglages > Général > Lecture, désactivé par défaut) : à activer si des chaînes ou la liste échouent avec une erreur **520** alors que le même fournisseur fonctionne ailleurs (iPhone, autre réseau). Certains serveurs répondent mal en IPv6, que le Mac préfère. Kastideo se connecte alors uniquement en IPv4, sans modifier les réglages réseau du Mac. Prend effet aux prochaines connexions. Disponible aussi sur iPhone/iPad (Réglages > Application > Lecture), Apple TV, Windows, Linux et Android/Android TV (Réglages > Lecture). Si une chaîne est refusée, Kastideo réessaie jusqu'à 3 fois (2, 5 puis 9 s) ; sur iPhone et iPad, un changement de réseau (Wi-Fi vers 4G/5G) qui coupe le flux rouvre la chaîne automatiquement.
- **Changement de chaîne lent ou refusé (« HTTP 404 », « 403 », « 401 » ou « 520 » dans le journal de lecture)** : avec un abonnement à une connexion, le fournisseur met un instant à libérer la chaîne précédente. Kastideo attend 1,5 s avant d'ouvrir la nouvelle chaîne puis réessaie une fois si elle est refusée (« Attente… » et « nouvel essai » dans le journal). Si le refus persiste, patientez une minute puis réessayez.

Kastideo s'identifie auprès des serveurs comme le lecteur **VLC** : beaucoup de fournisseurs IPTV ne répondent qu'aux lecteurs qu'ils reconnaissent.

- **« Le serveur n'a pas répondu à temps »** : le serveur est surchargé ou indisponible. Réessayez plus tard ; si votre adresse est de type `get.php?username=…`, vérifiez qu'elle a bien été convertie en Xtream Codes (type affiché dans les réglages des sources).

- **« Identifiant ou mot de passe refusé »** : vérifiez vos identifiants avec **Tester la connexion**.
- **« Compte non actif »** : l'abonnement a expiré ou est suspendu chez votre fournisseur.
- **Aucun programme dans le guide** : la chaîne n'a pas d'identifiant de guide TV, ou le guide de votre source n'en contient pas pour elle.
- **« App Transport Security »** : ce message apparaissait en version 0.1.0 et 0.2.0 avec les sources en http://. Il est corrigé depuis la version 0.2.1.
- **Lecture impossible** : le serveur n'a pas fourni le flux. Vérifiez qu'aucun autre appareil n'utilise votre abonnement (une seule connexion autorisée), puis cliquez sur **Réessayer**. Essayez aussi la mémoire tampon **Stable**.
<!--/mac-->

<!--pc-->
- **Une chaîne ne démarre pas** : ouvrez le **Journal** (Ctrl+Alt+L, sujet *Lecture et relais*). Les lignes « Relais : » donnent la réponse exacte du fournisseur (par exemple « HTTP 200 en 0,35 s » ou « HTTP 403 »).
- **La mise à jour ne s'installe pas** : le journal de lecture (Ctrl+Alt+L) donne la raison. Paquet .deb : si la fenêtre de mot de passe n'apparaît pas, la commande à taper dans un terminal s'affiche dans la fenêtre de mise à jour. Vous pouvez toujours télécharger la nouvelle version sur la page des versions GitHub.
- **MultiVue : une vignette reste noire** : le fournisseur refuse une connexion de plus. Vérifiez le nombre de connexions de votre abonnement (Réglages > Général > Lecture > Détecter).
- **Pas de notification** : vérifiez Réglages > Général > Notifications, puis les réglages de notification de Windows (Paramètres > Système > Notifications) ou de votre bureau Linux. Sous Linux, le paquet libnotify est nécessaire (installé par le .deb, inclus dans l'AppImage).
- **Enregistrement vide** : le fournisseur n'a rien envoyé (chaîne refusée, connexion déjà utilisée par un autre appareil). Les lignes « Enregistrement » du journal donnent la réponse du fournisseur (par exemple « HTTP 403 ») et indiquent si aucune donnée n'est arrivée après 30 s.
- **Le différé ne remonte pas plus loin** : sa profondeur dépend de l'espace disque temporaire ; sans cache sur disque (certaines versions de libmpv sous Linux), il est limité à 512 Mo en mémoire.
- **Fiches dans une autre langue** : certains fournisseurs n'ont qu'une langue. Avec une **clé TMDB**, résumés, genres et épisodes sont repris de TMDB en français.
- **Une seule fenêtre** : relancé alors qu'il tourne déjà, Kastideo ramène simplement la fenêtre existante au premier plan.
- **Pas d'image sous Linux** : vérifiez que le paquet **libmpv** est installé (le .deb l'installe ; l'AppImage l'embarque).
- **VPN** : un VPN actif peut empêcher le fournisseur de servir les flux.
- **Pas de programme dans le guide** : Réglages > Sources indique l'état du guide de chaque source ; le guide de secours complète les chaînes françaises courantes.
- **Mots de passe sous Linux** : sans trousseau (GNOME Keyring ou KWallet), Kastideo garde les mots de passe dans ses préférences et le signale dans le journal.
<!--/pc-->

## La fenêtre est hors écran (Windows et Linux) {#fenetre-hors-ecran}

Avec plusieurs écrans, une fenêtre pouvait s'ouvrir à moitié hors écran, sans barre de titre accessible. Depuis la version 1.12.1, Kastideo **mémorise la position de sa fenêtre** et, au démarrage, vérifie que sa barre de titre est visible sur un écran. Si ce n'est pas le cas (écran débranché, résolution ou mise à l'échelle changée), la fenêtre est **recentrée sur l'écran principal**.

Si une fenêtre reste malgré tout hors de portée : sous Windows, **Alt + Espace** puis **D** (Déplacer), puis les flèches du clavier ; ou fermez Kastideo et relancez-le.

# À propos

## Avertissement légal {#avertissement}

Merci d'utiliser Kastideo. Kastideo est un lecteur multimédia : il lit les listes de lecture (M3U), les comptes IPTV (Xtream Codes), vos serveurs personnels (Jellyfin, Emby, Plex), les vidéos de vos disques et YouTube.

- **Aucun contenu fourni.** Kastideo ne fournit, n'héberge ni ne vend aucune chaîne, aucun film, aucune liste de lecture ni aucun abonnement.
- **Aucune affiliation.** Kastideo n'est affilié à aucun fournisseur de contenus ou d'abonnements IPTV, ni à YouTube, Google, TMDB, Plex, Jellyfin, Emby, Apple ou Microsoft. Les marques citées appartiennent à leurs propriétaires. Ce produit utilise l'API TMDB mais n'est ni approuvé ni certifié par TMDB.
- **Vos propres contenus.** Vous devez fournir vos propres sources et contenus. Vous êtes seul responsable de vérifier qu'ils sont légaux et que vous avez tous les droits nécessaires pour les regarder, les enregistrer, les télécharger et les diffuser.
- **Droit d'auteur.** Kastideo n'encourage pas la diffusion de contenus protégés par le droit d'auteur sans l'autorisation de leurs titulaires. Les enregistrements, les téléchargements et la diffusion vers un téléviseur (Cast) sont réservés à un usage privé, dans les limites de la loi de votre pays.
- **Responsabilité.** L'auteur de Kastideo n'est pas responsable de l'usage que vous faites du logiciel, ni du contenu, de la disponibilité ou de la légalité des services tiers auxquels vous le connectez. Kastideo est fourni gratuitement, « tel quel », sans garantie.
- **Vos données.** Vos identifiants sont conservés sur votre appareil et ne sont transmis qu'aux services que vous configurez.

En cliquant sur « J'ai compris et j'accepte », vous reconnaissez avoir lu ces conditions et vous les acceptez. Dans le cas contraire, quittez l'application.

Cet avertissement s'affiche au premier lancement et après chaque mise à jour. Vous pouvez le relire à tout moment dans <!--mac-->**Réglages (⌘,) > À propos**<!--/mac--><!--pc-->**Réglages (Ctrl+,) > À propos**<!--/pc-->.

## Soutenir Kastideo {#soutenir}

<!--mac-->
Kastideo est **gratuit**. Si l'application vous plaît, vous pouvez encourager son développement en m'offrant un café sur [Ko-fi](https://ko-fi.com/jihemezes) : c'est entièrement facultatif.

Le bouton **Offrir un café** apparaît discrètement sur l'accueil et dans la fenêtre Nouveautés, ainsi que dans **Réglages > À propos** et dans **Aide > Soutenir Kastideo (Ko-fi)**. Pour masquer les boutons de l'accueil et des Nouveautés, cochez **Masquer les boutons « Offrir un café »** dans **Réglages > À propos**.
<!--/mac-->

<!--pc-->
Kastideo est **gratuit**. Si l'application vous plaît, vous pouvez encourager son développement en m'offrant un café sur [Ko-fi](https://ko-fi.com/jihemezes) : c'est entièrement facultatif.

Le bouton **Offrir un café** apparaît discrètement sur l'accueil et dans la fenêtre Nouveautés, ainsi que dans **Réglages > À propos**. Pour masquer les boutons de l'accueil et des Nouveautés, cochez **Masquer les boutons « Offrir un café »** dans **Réglages > À propos**.
<!--/pc-->

## Confidentialité {#confidentialite}

<!--mac-->
Kastideo fonctionne dans le bac à sable de macOS. Il n'accède qu'au réseau et aux fichiers que vous choisissez. Vos mots de passe restent dans le trousseau. Aucune donnée n'est envoyée ailleurs qu'à vos propres sources.
<!--/mac-->

<!--pc-->
Kastideo ne collecte aucune donnée. Il contacte seulement vos fournisseurs IPTV, les guides TV que vous avez choisis, GitHub pour les mises à jour et, si vous avez saisi une clé, TMDB. Vos réglages, favoris et mots de passe restent sur votre ordinateur.
<!--/pc-->

## Licences {#licences}

<!--mac-->
Kastideo utilise **VLCKit** (moteur de VLC, © VideoLAN, licence LGPL 2.1 ou ultérieure, https://www.videolan.org/vlc/libvlc.html) et **Sparkle** (licence MIT, https://sparkle-project.org). VLCKit est intégré sous forme de bibliothèque dynamique non modifiée.
<!--/mac-->
