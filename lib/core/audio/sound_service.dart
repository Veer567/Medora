import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final soundServiceProvider = Provider<SoundService>((Ref ref) {
  final SoundService service = SoundService();
  ref.onDispose(service.dispose);
  return service;
});

/// Plays the short lid-close "clack" SFX (assets/sounds/clack.wav).
///
/// Audio policy (MEDIREM_SPEC.md §2 + Phase 4 constraints):
/// - **Never ducks** other audio: Android uses a dedicated `SoundPool` with
///   `USAGE_MEDIA` + `CONTENT_TYPE_SONIFICATION` (no audio focus request);
///   iOS uses `AVAudioSessionCategory.ambient` with `mixWithOthers`.
/// - The in-app "Lid sound" toggle (`UserSettings.soundEnabled`) is checked by
///   the caller before invoking [playClack].
/// - **Preloaded** once in [init] so playback lines up with the 550 ms lid
///   animation.
/// - Adds **no** Android/iOS permissions.
class SoundService {
  static const MethodChannel _platformChannel = MethodChannel(
    'com.vir.medirem/platform_info',
  );

  AudioPlayer? _player;
  bool _ready = false;

  static bool get _useAndroidNative =>
      !kIsWeb &&
      defaultTargetPlatform == TargetPlatform.android &&
      !_isFlutterTest();

  static bool _isFlutterTest() {
    try {
      return Platform.environment.containsKey('FLUTTER_TEST');
    } catch (_) {
      return false;
    }
  }

  static final AudioContext _context = AudioContext(
    android: const AudioContextAndroid(
      isSpeakerphoneOn: false,
      stayAwake: false,
      contentType: AndroidContentType.sonification,
      usageType: AndroidUsageType.media,
      // Do not take audio focus -> never pauses or ducks music/podcasts.
      audioFocus: AndroidAudioFocus.none,
    ),
    iOS: AudioContextIOS(
      // ambient: respects the silent switch AND mixes with other audio.
      category: AVAudioSessionCategory.ambient,
      options: const <AVAudioSessionOptions>{
        AVAudioSessionOptions.mixWithOthers,
      },
    ),
  );

  Future<void> init() async {
    if (_ready) {
      return;
    }
    if (_useAndroidNative) {
      try {
        final bool? ok = await _platformChannel.invokeMethod<bool>(
          'initLidSound',
        );
        if (ok == true) {
          _ready = true;
          return;
        }
      } catch (_) {
        // Fall through to AudioPlayer fallback if platform channel failed.
      }
    }
    try {
      await AudioPlayer.global.setAudioContext(_context);
      final AudioPlayer player = AudioPlayer();
      await player.setReleaseMode(ReleaseMode.stop);
      await player.setAudioContext(_context);
      await player.setSource(AssetSource('sounds/clack.wav')); // preload
      _player = player;
      _ready = true;
    } catch (_) {
      // Audio is non-essential; never let it break the UI.
    }
  }

  Future<void> playClack() async {
    if (_useAndroidNative) {
      try {
        final bool? played = await _platformChannel.invokeMethod<bool>(
          'playLidClack',
        );
        if (played == true) {
          return;
        }
      } catch (_) {
        // Fall through to AudioPlayer fallback if native channel failed.
      }
    }
    if (!_ready || _player == null) {
      await init();
    }
    final AudioPlayer? player = _player;
    if (player == null) {
      return;
    }
    try {
      await player.stop();
      await player.play(AssetSource('sounds/clack.wav'), volume: 1.0);
    } catch (_) {
      // Ignore playback errors.
    }
  }

  Future<void> dispose() async {
    await _player?.dispose();
  }
}
