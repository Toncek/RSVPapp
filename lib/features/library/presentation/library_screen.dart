import 'package:flutter/material.dart';
import '../domain/parser.dart';
import '../../reader/domain/virtual_timeline.dart';
import '../../reader/presentation/reader_screen.dart';
import 'package:image_picker/image_picker.dart';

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Jules Library')),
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
          ],
        ),
      ),
    );
  }
}
