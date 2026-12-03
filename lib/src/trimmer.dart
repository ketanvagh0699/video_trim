import 'dart:async';
import 'dart:io';

import 'package:intl/intl.dart';
import 'package:video_player/video_player.dart';

import '../video_trim_platform_interface.dart';
import 'trimmer_platform_interface.dart';

enum TrimmerEvent { initialized }

class Trimmer {
  final TrimmerPlatform _platform = TrimmerPlatform();

  final StreamController<TrimmerEvent> _controller =
      StreamController<TrimmerEvent>.broadcast();

  VideoPlayerController? _videoPlayerController;

  VideoPlayerController? get videoPlayerController => _videoPlayerController;

  File? currentVideoFile;

  /// Listen to this stream to catch the events
  Stream<TrimmerEvent> get eventStream => _controller.stream;

  /// Load a video file into the trimmer
  Future<void> loadVideo({required File videoFile}) async {
    currentVideoFile = videoFile;
    if (videoFile.existsSync()) {
      await _videoPlayerController?.dispose();
      _videoPlayerController = VideoPlayerController.file(currentVideoFile!);
      await _videoPlayerController!.initialize();
      if (!_controller.isClosed) {
        _controller.add(TrimmerEvent.initialized);
      }
    }
  }

  /// Save a trimmed video from [startMs] to [endMs]
  Future<File> saveTrimmedVideo({
    required File file,
    required int startMs,
    required int endMs,
  }) async {
    if (!file.existsSync()) {
      throw ArgumentError('Input video file does not exist: ${file.path}');
    }

    if (startMs < 0) {
      throw ArgumentError('Start time cannot be negative: $startMs');
    }

    if (endMs <= startMs) {
      throw ArgumentError(
          'End time must be greater than start time: $endMs <= $startMs');
    }

    return _platform.trimVideo(file, startMs, endMs);
  }

  /// Generate a timestamp for unique file naming
  String getTimestamp() {
    return DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
  }

  /// Dispose the video controller and event stream
  void dispose() {
    _videoPlayerController?.dispose();
    _videoPlayerController = null;
    _controller.close();
  }

  /// Returns the current platform version.
  Future<String?> getPlatformVersion() {
    return VideoTrimPlatform.instance.getPlatformVersion();
  }

  Future<bool> videoPlaybackControl({
    required double startValue,
    required double endValue,
  }) async {
    final controller = _videoPlayerController;

    if (controller == null || !controller.value.isInitialized) {
      return false; // Controller is disposed or not ready
    }

    if (controller.value.isPlaying) {
      await controller.pause();
      return false;
    } else {
      if (controller.value.position.inMilliseconds >= endValue.toInt()) {
        await controller.seekTo(Duration(milliseconds: startValue.toInt()));
        await controller.play();
        return true;
      } else {
        await controller.play();
        return true;
      }
    }
  }
}
