import 'package:flutter/widgets.dart';

import 'device.dart';
import 'playback.dart';
import 'settings.dart';

/// Smartphone et tablette Android : lecture en arrière-plan (service avec notification pause / arrêt) et image dans
/// l'image quand on quitte l'application pendant une lecture.
class PhoneMedia with WidgetsBindingObserver {
  PhoneMedia(this.playback, this.settings);
  final PlaybackController playback;
  final AppSettings settings;

  String? _title;
  bool? _playing;
  bool _serviceOn = false;
  bool? _armed;

  void start() {
    if (!Device.isTouch) return;
    WidgetsBinding.instance.addObserver(this);
    Device.onPlaybackAction = (action) {
      if (action == 'toggle') playback.togglePause();
      if (action == 'stop') playback.stopByUser();
    };
    playback.addListener(_sync);
    settings.addListener(_sync);
    _sync();
  }

  void _sync() {
    final item = playback.current;
    final active = item != null && settings.phoneBackground;
    if (active) {
      final title = item.displayName;
      if (!_serviceOn || title != _title || playback.isPlaying != _playing) {
        _serviceOn = true;
        _title = title;
        _playing = playback.isPlaying;
        Device.playbackService(start: true, title: title, playing: playback.isPlaying);
      }
    } else if (_serviceOn) {
      _serviceOn = false;
      _title = null;
      _playing = null;
      Device.playbackService(start: false);
    }
    // Image dans l'image : armée seulement pendant une lecture vidéo.
    final armed = item != null && playback.isPlaying && settings.phonePip;
    if (armed != _armed) {
      _armed = armed;
      Device.armPip(armed);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Arrière-plan désactivé dans les Réglages : la lecture se met en pause quand on quitte l'application
    // (sauf en image dans l'image).
    if (state == AppLifecycleState.paused && !settings.phoneBackground && !Device.inPip.value && playback.isPlaying) {
      playback.togglePause();
    }
  }
}

