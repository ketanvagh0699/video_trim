import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter/services.dart';
import 'package:video_trim/video_trim.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final List<MethodCall> log = <MethodCall>[];
  late Directory tempDir;
  late File mockFile;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('video_trim_test_');
    mockFile = File('${tempDir.path}/test_video.mp4')..createSync();

    // Setup mock handler for the MethodChannel
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('video_trim'),
      (MethodCall methodCall) async {
        log.add(methodCall);
        switch (methodCall.method) {
          case 'trimVideo':
            return '/path/to/trimmed_video.mp4';
          case 'getPlatformVersion':
            return 'Android 15';
          default:
            return null;
        }
      },
    );

    log.clear();
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('video_trim'),
      null,
    );
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  test('trimVideo passes correct parameters to platform', () async {
    // Arrange
    final trimmer = Trimmer();
    const int startMs = 1000;
    const int endMs = 5000;

    // Act
    final File result = await trimmer.saveTrimmedVideo(
      file: mockFile,
      startMs: startMs,
      endMs: endMs,
    );

    // Assert
    expect(log, hasLength(1));
    expect(log.first.method, 'trimVideo');
    expect(log.first.arguments['path'], mockFile.path);
    expect(log.first.arguments['startMs'], startMs);
    expect(log.first.arguments['endMs'], endMs);
    expect(result.path, '/path/to/trimmed_video.mp4');
  });

  test('getPlatformVersion returns platform version from channel', () async {
    final trimmer = Trimmer();
    expect(await trimmer.getPlatformVersion(), 'Android 15');
  });

  test('trimVideo throws exception for negative start time', () async {
    // Arrange
    final trimmer = Trimmer();
    const int startMs = -100;
    const int endMs = 5000;

    // Act & Assert
    expect(
      () => trimmer.saveTrimmedVideo(
        file: mockFile,
        startMs: startMs,
        endMs: endMs,
      ),
      throwsArgumentError,
    );
  });

  test('trimVideo throws exception when end time <= start time', () async {
    // Arrange
    final trimmer = Trimmer();
    const int startMs = 5000;
    const int endMs = 5000;

    // Act & Assert
    expect(
      () => trimmer.saveTrimmedVideo(
        file: mockFile,
        startMs: startMs,
        endMs: endMs,
      ),
      throwsArgumentError,
    );
  });

  test('FileUtils.isVideoFile correctly identifies video files', () {
    // Arrange & Act & Assert
    expect(FileUtils.isVideoFile(File('video.mp4')), isTrue);
    expect(FileUtils.isVideoFile(File('video.mov')), isTrue);
    expect(FileUtils.isVideoFile(File('video.avi')), isTrue);
    expect(FileUtils.isVideoFile(File('video.mkv')), isTrue);
    expect(FileUtils.isVideoFile(File('image.jpg')), isFalse);
    expect(FileUtils.isVideoFile(File('document.pdf')), isFalse);
  });

  testWidgets('TrimViewer disposes cleanly even when Trimmer.dispose() runs first', (WidgetTester tester) async {
    final trimmer = Trimmer();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TrimViewer(
            trimmer: trimmer,
            type: ViewerType.scrollable,
          ),
        ),
      ),
    );

    // Simulate parent State.dispose() disposing Trimmer before child unmount.
    trimmer.dispose();
    await tester.pumpWidget(const SizedBox.shrink());
    expect(tester.takeException(), isNull);
  });
}
