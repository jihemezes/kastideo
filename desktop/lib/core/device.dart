import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Appareil sur lequel tourne Kastideo : ordinateur, téléphone/tablette Android ou téléviseur Android TV.
class Device {
  Device._();

  static const _channel = MethodChannel('fr.jmezes.kastideo/device');

  static bool get isAndroid => Platform.isAndroid;
  static bool get isMac => Platform.isMacOS;
  static bool get isDesktop => Platform.isWindows || Platform.isLinux || Platform.isMacOS;

  /// Téléviseur ou boîtier Android TV (commandé à la télécommande). Peut être forcé avec KASTIDEO_TV=1 pour les essais.
  static bool isTv = Platform.environment['KASTIDEO_TV'] == '1';

  /// Écran tactile (téléphone, tablette). Faux sur ordinateur et sur téléviseur.
  static bool get isTouch => isAndroid && !isTv;

  /// Smartphone Android : écran tactile dont le petit côté fait moins de 600 points (les tablettes gardent la mise en
  /// page tablette). Mesuré une fois au démarrage par [detectPhone].
  static bool isPhone = false;

  static void detectPhone(double shortestSide) => isPhone = isTouch && shortestSide < 600;

  /// Plein écran du lecteur sur téléphone : écran en paysage et barres du système masquées (ou retour au portrait).
  static Future<void> setPhoneFullscreen(bool full) async {
    if (!isTouch) return;
    try {
      if (full) {
        await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
        await SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
      } else {
        await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
        await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
        // Puis on rend la rotation automatique.
        Future.delayed(const Duration(milliseconds: 900), () => SystemChrome.setPreferredOrientations(const []));
      }
    } catch (_) {}
  }

  /// Largeur (en points) en dessous de laquelle la mise en page passe en « compacte » (téléphone).
  static const compactWidth = 720.0;

  /// Architecture du processeur (arm64-v8a, armeabi-v7a, x86_64) : choisit le bon APK pour les mises à jour.
  static String abiName = '';

  /// Dossier Films de l'application sur Android (enregistrements et téléchargements par défaut).
  static String? mediaDir;

  /// Dossier des bibliothèques natives de l'application.
  static String? nativeDir;

  /// Image dans l'image active (Android) : l'interface se réduit alors à la vidéo.
  static final ValueNotifier<bool> inPip = ValueNotifier(false);

  /// Action de la notification de lecture : « toggle » (pause / lecture) ou « stop ».
  static void Function(String action)? onPlaybackAction;

  /// Affiche le clavier virtuel du système : à la télécommande, donner le focus à une ligne de saisie ne suffit pas
  /// (sur téléphone, c'est le toucher qui l'ouvre).
  static void showKeyboard() {
    SystemChannels.textInput.invokeMethod<void>('TextInput.show').catchError((_) {});
    // Android TV : la télécommande compte comme un clavier physique, Android ignore alors la demande de Flutter ;
    // on force l'ouverture du clavier côté Android, un instant après que la ligne de saisie a pris le focus.
    if (isAndroid) _channel.invokeMethod<void>('showKeyboard').catchError((_) {});
  }

  /// Saisie de texte dans une fenêtre Android native (le clavier virtuel du boîtier s'y ouvre toujours).
  /// `ok` faux : fenêtre indisponible (ordinateur, erreur) ; sinon `text` est le texte saisi, ou null si annulé.
  static Future<({bool ok, String? text})> textInput(
      {required String title, String text = '', String hint = '', String okLabel = 'OK', String cancelLabel = 'Annuler', String keyboardLabel = ''}) async {
    if (!isAndroid) return (ok: false, text: null);
    try {
      final value = await _channel.invokeMethod<String>('textInput', {'title': title, 'text': text, 'hint': hint, 'ok': okLabel, 'cancel': cancelLabel, 'keyboard': keyboardLabel});
      return (ok: true, text: value);
    } catch (e) {
      debugPrint('Saisie : $e');
      return (ok: false, text: null);
    }
  }

  /// Dictée vocale disponible (service de reconnaissance de Google, d'un opérateur…). Faux sur ordinateur et sur les
  /// boîtiers qui n'en ont pas (souvent les Fire TV, où Alexa garde le micro).
  static Future<bool> voiceAvailable() async {
    if (!isAndroid) return false;
    try {
      return await _channel.invokeMethod<bool>('voiceAvailable') ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Ouvre la dictée du système et renvoie le texte reconnu (null si annulée ou indisponible).
  static Future<String?> dictate({String language = ''}) async {
    if (!isAndroid) return null;
    try {
      final text = await _channel.invokeMethod<String>('dictate', {'language': language});
      return (text == null || text.trim().isEmpty) ? null : text.trim();
    } catch (e) {
      debugPrint('Dictée : $e');
      return null;
    }
  }

  /// Touche Recherche / micro de la télécommande, quand le boîtier la laisse à l'application.
  static void Function()? onVoiceKey;

  /// Démarre, met à jour ou arrête le service de lecture en arrière-plan.
  static Future<void> playbackService({required bool start, String title = '', bool playing = true}) async {
    if (!isAndroid) return;
    try {
      await _channel.invokeMethod(start ? 'playbackStart' : 'playbackStop', {'title': title, 'playing': playing});
    } catch (e) {
      debugPrint('Service de lecture : $e');
    }
  }

  /// Arme (ou non) l'entrée automatique en image dans l'image quand on quitte l'application.
  static Future<void> armPip(bool armed) async {
    if (!isAndroid) return;
    try {
      await _channel.invokeMethod('pipArm', {'armed': armed});
    } catch (_) {}
  }

  /// Entre en image dans l'image tout de suite (bouton du lecteur).
  static Future<bool> enterPip() async {
    if (!isAndroid) return false;
    try {
      return (await _channel.invokeMethod<bool>('pipEnter')) ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> init() async {
    if (!isAndroid) return;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'playbackAction') onPlaybackAction?.call(call.arguments as String);
      if (call.method == 'pipChanged') inPip.value = call.arguments as bool;
      if (call.method == 'voiceKey') onVoiceKey?.call();
      return null;
    });
    try {
      isTv = (await _channel.invokeMethod<bool>('isTv')) ?? false;
      abiName = (await _channel.invokeMethod<String>('abi')) ?? '';
      mediaDir = await mediaFolder();
      nativeDir = await nativeLibraryDir();
    } catch (e) {
      debugPrint('Device.init : $e');
    }
  }

  /// Dossier de l'application visible dans l'explorateur de fichiers Android (enregistrements, téléchargements).
  static Future<String?> mediaFolder() async {
    if (!isAndroid) return null;
    try {
      return await _channel.invokeMethod<String>('mediaFolder');
    } catch (_) {
      return null;
    }
  }

  /// Dossier des bibliothèques natives (où se trouve ffmpeg, s'il est livré avec l'application).
  static Future<String?> nativeLibraryDir() async {
    if (!isAndroid) return null;
    try {
      return await _channel.invokeMethod<String>('nativeLibraryDir');
    } catch (_) {
      return null;
    }
  }

  /// Luminosité de la fenêtre (0 à 1) ; null : celle du système.
  static Future<void> setBrightness(double? level) async {
    if (!isAndroid) return;
    try {
      await _channel.invokeMethod('setBrightness', {'level': level ?? -1.0});
    } catch (_) {}
  }

  static Future<double> brightness() async {
    if (!isAndroid) return 0.5;
    try {
      return (await _channel.invokeMethod<double>('brightness')) ?? 0.5;
    } catch (_) {
      return 0.5;
    }
  }

  /// Vrai si Android autorise Kastideo à installer des applications (mises à jour).
  static Future<bool> canInstallPackages() async {
    if (!isAndroid) return false;
    try {
      return (await _channel.invokeMethod<bool>('canInstall')) ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Ouvre le réglage Android « Installer des applications inconnues » pour Kastideo.
  static Future<void> openInstallSettings() async {
    if (!isAndroid) return;
    try {
      await _channel.invokeMethod('openInstallSettings');
    } catch (_) {}
  }

  /// Lance l'installation d'un APK déjà téléchargé.
  static String installError = '';

  static Future<bool> installApk(String path) async {
    if (!isAndroid) return false;
    try {
      final result = await _channel.invokeMethod<Object>('installApk', {'path': path});
      installError = result is String ? result : '';
      return result == true || installError.isEmpty;
    } catch (e) {
      installError = '$e';
      return false;
    }
  }

  /// Notification du système (alertes de programmes, fin d'enregistrement).
  static Future<void> notify(String title, String body) async {
    if (!isAndroid) return;
    try {
      await _channel.invokeMethod('notify', {'title': title, 'body': body});
    } catch (_) {}
  }

  /// Demande l'autorisation d'afficher des notifications (Android 13 et plus).
  static Future<void> requestNotifications() async {
    if (!isAndroid) return;
    try {
      await _channel.invokeMethod('requestNotifications');
    } catch (_) {}
  }

  /// Ouvre une adresse dans une autre application (navigateur, YouTube).
  static Future<bool> openUrl(String url) async {
    if (!isAndroid) return false;
    try {
      return (await _channel.invokeMethod<bool>('openUrl', {'url': url})) ?? false;
    } catch (_) {
      return false;
    }
  }
}
