import 'package:flutter/material.dart';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import '../domain/parser.dart';
import '../../reader/domain/virtual_timeline.dart';
import '../../reader/presentation/reader_screen.dart';
import 'package:image_picker/image_picker.dart';
import 'settings_screen.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  Future<void> _scanBook(BuildContext context) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.camera);

    if (image != null && context.mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      try {
        final tokens = await Parser.parseImageOcr(image.path);

        if (context.mounted) {
          Navigator.pop(context); // Close loading dialog
          if (tokens.isNotEmpty) {
             final timeline = VirtualTimeline.compile(tokens, 300);
             Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => ReaderScreen(timeline: timeline)),
             );
          } else {
             ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No text found in image.')));
          }
        }
      } catch (e) {
        if (context.mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
        }
      }
    }
  }

  Future<void> _loadFile(BuildContext context) async {
    FilePickerResult? result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['epub', 'pdf', 'docx', 'doc', 'md', 'txt'],
    );

    if (result != null && result.files.single.path != null && context.mounted) {
      final file = File(result.files.single.path!);
      final extension = result.files.single.extension?.toLowerCase() ?? '';

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      try {
        final bytes = await file.readAsBytes();
        List<String> tokens;

        if (extension == 'epub') {
          tokens = await Parser.parseEpubInIsolate(bytes);
        } else {
          tokens = await Parser.parseDocumentInIsolate(bytes, extension);
        }

        if (context.mounted) {
          Navigator.pop(context); // Close loading dialog
          if (tokens.isNotEmpty) {
             final timeline = VirtualTimeline.compile(tokens, 300);
             Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => ReaderScreen(timeline: timeline)),
             );
          } else {
             ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No text found in file.')));
          }
        }
      } catch (e) {
        if (context.mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Jules Library'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Welcome to Jules RSVP Reader'),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => _scanBook(context),
              icon: const Icon(Icons.camera_alt),
              label: const Text('Scan Book Page (OCR)'),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => _loadFile(context),
              icon: const Icon(Icons.file_upload),
              label: const Text('Load File'),
            ),
          ],
        ),
      ),
    );
  }
}
