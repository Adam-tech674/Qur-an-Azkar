import 'package:equatable/equatable.dart';

enum QfRepeatMode { none, one, all }

class AudioStateEntity extends Equatable {
  const AudioStateEntity({
    required this.surahNumber,
    required this.ayahNumber,
    required this.reciterId,
    required this.isPlaying,
    required this.isLoading,
    required this.position,
    required this.duration,
    required this.speed,
    required this.repeatMode,
    this.sleepTimerRemaining,
    this.isOffline = false,
  });

  final int surahNumber;
  final int ayahNumber;
  final String reciterId;
  final bool isPlaying;
  final bool isLoading;
  final Duration position;
  final Duration duration;
  final double speed;
  final QfRepeatMode repeatMode;
  final Duration? sleepTimerRemaining;
  final bool isOffline;

  static AudioStateEntity get empty => const AudioStateEntity(
        surahNumber: 0,
        ayahNumber: 0,
        reciterId: '',
        isPlaying: false,
        isLoading: false,
        position: Duration.zero,
        duration: Duration.zero,
        speed: 1.0,
        repeatMode: QfRepeatMode.none,
        isOffline: false,
      );

  bool get hasActiveSession => surahNumber > 0;

  AudioStateEntity copyWith({
    int? surahNumber,
    int? ayahNumber,
    String? reciterId,
    bool? isPlaying,
    bool? isLoading,
    Duration? position,
    Duration? duration,
    double? speed,
    QfRepeatMode? repeatMode,
    Duration? sleepTimerRemaining,
    bool? isOffline,
  }) =>
      AudioStateEntity(
        surahNumber: surahNumber ?? this.surahNumber,
        ayahNumber: ayahNumber ?? this.ayahNumber,
        reciterId: reciterId ?? this.reciterId,
        isPlaying: isPlaying ?? this.isPlaying,
        isLoading: isLoading ?? this.isLoading,
        position: position ?? this.position,
        duration: duration ?? this.duration,
        speed: speed ?? this.speed,
        repeatMode: repeatMode ?? this.repeatMode,
        sleepTimerRemaining: sleepTimerRemaining ?? this.sleepTimerRemaining,
        isOffline: isOffline ?? this.isOffline,
      );

  @override
  List<Object?> get props => [
        surahNumber,
        ayahNumber,
        reciterId,
        isPlaying,
        isLoading,
        position,
        duration,
        speed,
        repeatMode,
        sleepTimerRemaining,
        isOffline,
      ];
}
