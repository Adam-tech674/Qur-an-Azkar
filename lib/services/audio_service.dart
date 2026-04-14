import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../core/constants/app_constants.dart';
import '../core/constants/reciter_data.dart';
import '../core/constants/surah_data.dart';
import '../domain/entities/audio_state_entity.dart';
import '../data/repositories/progress_repository.dart';
import '../data/repositories/download_repository.dart';

// ── Providers ─────────────────────────────────────────────────────────────────
final audioPlayerServiceProvider = Provider<AudioPlayerService>((ref) {
  final service = AudioPlayerService(ref);
  ref.onDispose(service.dispose);
  return service;
});

final audioStateProvider = StreamProvider<AudioStateEntity>((ref) {
  return ref.watch(audioPlayerServiceProvider).stateStream;
});

// ── Service ───────────────────────────────────────────────────────────────────
class AudioPlayerService {
  AudioPlayerService(this._ref) {
    _init();
  }

  final Ref _ref;
  late final AudioPlayer _player;
  final _stateController = StreamController<AudioStateEntity>.broadcast();
  StreamSubscription<dynamic>? _downloadSub;

  AudioStateEntity _state = AudioStateEntity.empty;
  List<String> _playlist = [];
  Timer? _sleepTimer;
  Timer? _progressSaver;

  Stream<AudioStateEntity> get stateStream => _stateController.stream;
  AudioStateEntity get currentState => _state;

  void _init() {
    _player = AudioPlayer();

    // Position updates
    _player.positionStream.listen(
        (pos) => _emit(_state.copyWith(position: pos)));

    // Duration updates
    _player.durationStream.listen(
        (d) => _emit(_state.copyWith(duration: d ?? Duration.zero)));

    // Playing state
    _player.playingStream.listen(
        (playing) => _emit(_state.copyWith(isPlaying: playing)));

    // Loading state
    _player.processingStateStream.listen((ps) {
      _emit(_state.copyWith(
          isLoading: ps == ProcessingState.loading ||
              ps == ProcessingState.buffering));
    });

    // Auto-advance: update ayah index on track change
    _player.currentIndexStream.listen((index) {
      if (index != null && _state.surahNumber > 0) {
        _emit(_state.copyWith(ayahNumber: index + 1));
        _saveProgress(index + 1);
      }
    });

    // When playlist ends
    _player.processingStateStream.listen((ps) {
      if (ps == ProcessingState.completed) {
        if (_state.repeatMode == QfRepeatMode.all) {
          _player.seek(Duration.zero, index: 0);
          _player.play();
        } else {
          _emit(_state.copyWith(isPlaying: false));
        }
      }
    });

    // Watch download repository — if new local files appear, refresh playlist
    try {
      _downloadSub = _ref
          .read(downloadRepositoryProvider)
          .watchAll()
          .listen((_) => _refreshPlaylist());
    } catch (_) {
      // ignore: no-op if repository/watch not available
    }
  }

  Future<void> _refreshPlaylist() async {
    // Rebuild current playlist to prefer any newly downloaded local files.
    if (_state.surahNumber == 0) return;
    final surahNumber = _state.surahNumber;
    final reciterId = _state.reciterId;

    final reciter = ReciterData.findById(reciterId) ?? ReciterData.defaultReciter;
    final dlRepo = _ref.read(downloadRepositoryProvider);

    final currentIndex = _player.currentIndex ?? 0;
    final currentPosition = _player.position;

    final children = <AudioSource>[];
    bool allOffline = true;
    for (var i = 0; i < SurahData.bySurahNumber(surahNumber).ayahCount; i++) {
      final ayah = i + 1;
      final dl = dlRepo.find(surahNumber, ayah, reciterId);
      if (dl != null && dl.progress >= 1.0 && File(dl.localPath).existsSync()) {
        children.add(AudioSource.file(dl.localPath));
      } else {
        allOffline = false;
        final url = AppConstants.streamingUrl(
          everyayahPath: reciter.everyayahPath,
          cdnId: reciter.cdnId,
          surahNumber: surahNumber,
          ayahNumber: ayah,
        );
        children.add(AudioSource.uri(Uri.parse(url)));
      }
    }

    final newPlaylist = ConcatenatingAudioSource(children: children);

    try {
      await _player.setAudioSource(
        newPlaylist,
        initialIndex: currentIndex,
        initialPosition: currentPosition,
      );
      _emit(_state.copyWith(isOffline: allOffline));
    } catch (_) {
      // If refreshing fails, ignore and keep existing playback.
    }
  }

  // ── Public API ─────────────────────────────────────────────────────────────

  Future<void> playSurah({
    required int surahNumber,
    required String reciterId,
    int startAyah = 1,
  }) async {
    final surah = SurahData.bySurahNumber(surahNumber);
    final reciter = ReciterData.findById(reciterId) ?? ReciterData.defaultReciter;

    // Prefer local downloaded files when present; otherwise fall back to streaming URLs.
    final dlRepo = _ref.read(downloadRepositoryProvider);
    final children = <AudioSource>[];
    _playlist = [];
    bool allOffline = true;

    for (var i = 0; i < surah.ayahCount; i++) {
      final ayah = i + 1;
      final dl = dlRepo.find(surahNumber, ayah, reciterId);
      if (dl != null && dl.progress >= 1.0 && File(dl.localPath).existsSync()) {
        children.add(AudioSource.file(dl.localPath));
        _playlist.add(dl.localPath);
      } else {
        allOffline = false;
        final url = AppConstants.streamingUrl(
          everyayahPath: reciter.everyayahPath,
          cdnId: reciter.cdnId,
          surahNumber: surahNumber,
          ayahNumber: ayah,
        );
        children.add(AudioSource.uri(Uri.parse(url)));
        _playlist.add(url);
      }
    }

    final playlist = ConcatenatingAudioSource(children: children);

    _emit(_state.copyWith(
      surahNumber: surahNumber,
      ayahNumber: startAyah,
      reciterId: reciterId,
      isLoading: true,
      isOffline: allOffline,
    ));

    await _player.setAudioSource(
      playlist,
      initialIndex: startAyah - 1,
      initialPosition: Duration.zero,
    );

    await _player.setSpeed(_state.speed);
    await _player.play();
  }

  Future<void> playPause() async {
    if (_player.playing) {
      await _player.pause();
    } else {
      await _player.play();
    }
  }

  Future<void> seekTo(Duration position) => _player.seek(position);

  Future<void> seekToAyah(int ayahNumber) =>
      _player.seek(Duration.zero, index: ayahNumber - 1);

  Future<void> next() => _player.seekToNext();
  Future<void> previous() => _player.seekToPrevious();

  Future<void> setSpeed(double speed) async {
    await _player.setSpeed(speed);
    _emit(_state.copyWith(speed: speed));
  }

  void cycleRepeat() {
    final next = switch (_state.repeatMode) {
      QfRepeatMode.none => QfRepeatMode.one,
      QfRepeatMode.one => QfRepeatMode.all,
      QfRepeatMode.all => QfRepeatMode.none,
    };
    _player.setLoopMode(switch (next) {
      QfRepeatMode.one => LoopMode.one,
      QfRepeatMode.all => LoopMode.all,
      QfRepeatMode.none => LoopMode.off,
    });
    _emit(_state.copyWith(repeatMode: next));
  }

  void startSleepTimer(int minutes) {
    _sleepTimer?.cancel();
    final end = DateTime.now().add(Duration(minutes: minutes));
    _sleepTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      final remaining = end.difference(DateTime.now());
      if (remaining.isNegative) {
        _player.pause();
        _sleepTimer?.cancel();
        _emit(_state.copyWith(sleepTimerRemaining: Duration.zero));
      } else {
        _emit(_state.copyWith(sleepTimerRemaining: remaining));
      }
    });
  }

  void cancelSleepTimer() {
    _sleepTimer?.cancel();
    _emit(_state.copyWith(sleepTimerRemaining: null));
  }

  // ── Private ────────────────────────────────────────────────────────────────

  void _emit(AudioStateEntity state) {
    _state = state;
    _stateController.add(state);
  }

  void _saveProgress(int ayahNumber) {
    if (_state.surahNumber == 0) return;
    final surah = SurahData.bySurahNumber(_state.surahNumber);
    _ref.read(progressRepositoryProvider).updateProgress(
          surahNumber: _state.surahNumber,
          reciterId: _state.reciterId,
          lastAyahNumber: ayahNumber,
          totalAyahs: surah.ayahCount,
        );
  }

  Future<void> dispose() async {
    _sleepTimer?.cancel();
    _progressSaver?.cancel();
    await _downloadSub?.cancel();
    await _stateController.close();
    await _player.dispose();
  }
}
