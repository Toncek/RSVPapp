import 'package:flutter/material.dart';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import '../domain/parser.dart';
import '../domain/library_service.dart';
import '../domain/history_service.dart';
import '../../reader/domain/virtual_timeline.dart';
import '../../reader/presentation/reader_screen.dart';
import 'package:image_picker/image_picker.dart';
import 'settings_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final LibraryService _libraryService = LibraryService();
  final HistoryService _historyService = HistoryService();

  List<String> _folders = [];
  List<LibraryBook> _books = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final folders = await _libraryService.getFolders();
    final books = await _libraryService.getBooks();
    if (mounted) {
      setState(() {
        _folders = folders;
        _books = books;
      });
    }
  }

  Future<void> _addFolder() async {
    String? dir = await FilePicker.getDirectoryPath();
    if (dir != null) {
      await _libraryService.addFolder(dir);
      await _loadData();
    }
  }

  Future<void> _refreshAllFolders() async {
    for (String folder in _folders) {
      await _libraryService.refreshFolder(folder);
    }
    await _loadData();
  }

  Future<void> _removeFolder(String folder) async {
    await _libraryService.removeFolder(folder);
    await _loadData();
  }

  Future<void> _openBook(LibraryBook book) async {
    await _libraryService.markBookAsOpened(book.path);
    await _loadData();

    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final file = File(book.path);
      final bytes = await file.readAsBytes();
      List<String> tokens;

      if (book.extension == 'epub') {
        tokens = await Parser.parseEpubInIsolate(bytes);
      } else {
        tokens = await Parser.parseDocumentInIsolate(bytes, book.extension);
      }

      if (mounted) {
        Navigator.pop(context); // Close loading dialog

        if (tokens.isNotEmpty) {
          final history = await _historyService.getHistory();
          int initialIndex = 0;
          int initialWpm = 300;

          try {
            final item = history.firstWhere((h) => h.path == book.path);
            initialIndex = item.currentIndex;
            initialWpm = item.wpm;
          } catch (e) {
            // Not found in history
          }

          final timeline = VirtualTimeline.compile(tokens, 300);
          if (!mounted) return;
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ReaderScreen(
                timeline: timeline,
                filePath: book.path,
                initialIndex: initialIndex,
                initialWpm: initialWpm,
              ),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No text found in file.')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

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
              MaterialPageRoute(
                builder: (context) => ReaderScreen(timeline: timeline),
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('No text found in image.')),
            );
          }
        }
      } catch (e) {
        if (context.mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error: $e')));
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
              MaterialPageRoute(
                builder: (context) => ReaderScreen(timeline: timeline),
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('No text found in file.')),
            );
          }
        }
      } catch (e) {
        if (context.mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error: $e')));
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
            icon: const Icon(Icons.create_new_folder),
            onPressed: _addFolder,
            tooltip: 'Add Directory',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshAllFolders,
            tooltip: 'Refresh Library',
          ),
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
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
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
          const Divider(),
          if (_folders.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Center(
                child: Text(
                  'No directories added yet. Tap the folder icon to add one.',
                ),
              ),
            ),
          ..._folders.map((folder) {
            final folderBooks = _books
                .where((b) => b.path.startsWith(folder))
                .toList();
            return ExpansionTile(
              initiallyExpanded: true,
              title: Text(
                folder.split(Platform.pathSeparator).last,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(folder, style: const TextStyle(fontSize: 12)),
              trailing: IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () => _removeFolder(folder),
              ),
              children: folderBooks.map((book) {
                return ListTile(
                  leading: const Icon(Icons.book),
                  title: Text(book.name),
                  subtitle: Text(book.extension.toUpperCase()),
                  trailing: book.isNew ? const Badge(label: Text('NEW')) : null,
                  onTap: () => _openBook(book),
                );
              }).toList(),
            );
          }),
        ],
      ),
    );
  }
}
