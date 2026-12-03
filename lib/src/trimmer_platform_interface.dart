import 'dart:async';
import 'dart:io';

import '../video_trim_platform_interface.dart';

/// Platform interface for video trimming functionality
class TrimmerPlatform {
  /// Trims a video file between the specified start and end times
  ///
  /// [file] - The input video file to trim
  /// [startMs] - Start position in milliseconds
  /// [endMs] - End position in milliseconds
  ///
  /// Returns a [Future] that completes with the trimmed video [File]
  Future<File> trimVideo(File file, int startMs, int endMs) {
    return VideoTrimPlatform.instance.trimVideo(file, startMs, endMs);
  }
}
