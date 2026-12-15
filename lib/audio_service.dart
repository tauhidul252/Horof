import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Abstraction for playing local bundled alphabet pronunciation assets.
abstract class HorofAudioPlayer {
  Stream<void> get onComplete;
  Future<void> playAsset(String assetPath);
  Future<void> stop();
  Future<void> dispose();
}

/// Single shared [AudioPlayer]-backed implementation for Horof.
///
/// Reuses one native player instance across all 30 letter cards to prevent
/// overlapping audio, frame drops on startup, and MediaPlayer exhaustion.
class SharedHorofAudioPlayer implements HorofAudioPlayer {
  AudioPlayer? _player;
  final StreamController<void> _completeController =
      StreamController<void>.broadcast();
  StreamSubscription<void>? _completeSub;
  bool _configured = false;

  AudioPlayer _ensurePlayer() {
    if (_player != null) return _player!;
    final player = AudioPlayer();
    _player = player;
    _completeSub = player.onPlayerComplete.listen((_) {
      if (!_completeController.isClosed) {
        _completeController.add(null);
      }
    });
    return player;
  }

  // Configure transient speech focus once so background audio ducks cleanly.
  Future<void> _configurePlayer(AudioPlayer player) async {
    if (_configured) return;
    _configured = true;
    try {
      await player.setReleaseMode(ReleaseMode.stop);
      await player.setAudioContext(
        AudioContext(
          android: const AudioContextAndroid(
            contentType: AndroidContentType.speech,
            usageType: AndroidUsageType.media,
            audioFocus: AndroidAudioFocus.gainTransientMayDuck,
          ),
        ),
      );
    } catch (e) {
      debugPrint('Audio configuration warning: $e');
    }
  }

  @override
  Stream<void> get onComplete => _completeController.stream;

  /// Stops any active playback and starts the given bundled MP3 asset.
  @override
  Future<void> playAsset(String assetPath) async {
    final player = _ensurePlayer();
    await _configurePlayer(player);
    await player.stop();
    await player.play(AssetSource(assetPath));
  }

  /// Halts currently playing audio immediately.
  @override
  Future<void> stop() async {
    await _player?.stop();
  }

  /// Releases native audio resources when the owning page is disposed.
  @override
  Future<void> dispose() async {
    await _completeSub?.cancel();
    _completeSub = null;
    await _player?.dispose();
    _player = null;
    await _completeController.close();
  }
}
