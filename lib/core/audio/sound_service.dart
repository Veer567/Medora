import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final soundServiceProvider = Provider<SoundService>((Ref ref) {
  final SoundService service = SoundService();
  ref.onDispose(service.dispose);
  return service;
});

/// Plays the short lid-close "clack" SFX (assets/sounds/clack.wav).
///
/// Audio policy (MEDIREM_SPEC.md §2 + Phase 4 constraints):
/// - **Never ducks** other audio: Android uses [AndroidAudioFocus.none]; iOS uses
///   the `ambient` category with `mixWithOthers`.
/// - iOS `ambient` also **respects the hardware silent switch**.
/// - The in-app "Lid sound" toggle (`UserSettings.soundEnabled`) is checked by the
///   caller before invoking [playClack].
/// - **Preloaded** once in [init] so playback lines up with the 550 ms lid animation.
/// - Adds **no** Android/iOS permissions.
class SoundService {
  AudioPlayer? _player;
  bool _ready = false;

  static final AudioContext _context = AudioContext(
    android: const AudioContextAndroid(
      isSpeakerphoneOn: false,
      stayAwake: false,
      contentType: AndroidContentType.sonification,
      usageType: AndroidUsageType.assistanceSonification,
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
    final AudioPlayer? player = _player;
    if (player == null) {
      return;
    }
    try {
      await player.seek(Duration.zero);
      await player.resume();
    } catch (_) {
      // Ignore playback errors.
    }
  }

  Future<void> dispose() async {
    await _player?.dispose();
  }
}
