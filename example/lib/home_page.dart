import 'dart:io';

import 'package:file_picker/file_picker.dart';

import 'package:flutter/material.dart';
import 'package:video_trim_example/trimmer_view.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Video Trimmer"),
      ),
      body: Center(
        child: ElevatedButton(
          child: const Text("LOAD VIDEO"),
          onPressed: () async {
            final navigator = Navigator.of(context);
            FilePickerResult? result = await FilePicker.platform.pickFiles(
              type: FileType.video,
              compressionQuality: 0,
            );
            if (result != null && result.files.single.path != null) {
              if (!context.mounted) return;
              File file = File(result.files.single.path!);

              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (_) => const Center(child: CircularProgressIndicator()),
              );

              await Future.delayed(const Duration(milliseconds: 300));

              if (!context.mounted) return;
              navigator.pop();
              navigator.pushReplacement(
                MaterialPageRoute(
                  builder: (context) => TrimmerView(file),
                ),
              );
            }
          },
        ),
      ),
    );
  }
}
