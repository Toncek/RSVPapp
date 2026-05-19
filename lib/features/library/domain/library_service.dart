import 'dart:convert';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';

class LibraryBook {
  final String path;
  final String name;
  final String extension;
  bool isNew;

  LibraryBook({
    required this.path,
    required this.name,
    required this.extension,
    this.isNew = true,
  });

  Map<String, dynamic> toJson() => {
    'path': path,
    'name': name,
    'extension': extension,
    'isNew': isNew,
  };

  factory LibraryBook.fromJson(Map<String, dynamic> json) => LibraryBook(
    path: json['path'],
    name: json['name'],
    extension: json['extension'] ?? '',
    isNew: json['isNew'] ?? false,
  );
}

class LibraryService {
  static const String _foldersKey = 'library_folders';
  static const String _booksKey = 'library_books';
  final List<String> _allowedExtensions = [
    'epub',
    'pdf',
    'docx',
    'doc',
    'md',
    'txt',
  ];

  Future<List<String>> getFolders() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_foldersKey) ?? [];
  }

  Future<void> addFolder(String path) async {
    final prefs = await SharedPreferences.getInstance();
    final folders = await getFolders();
    if (!folders.contains(path)) {
      folders.add(path);
      await prefs.setStringList(_foldersKey, folders);
      await refreshFolder(path);
    }
  }

  Future<void> removeFolder(String path) async {
    final prefs = await SharedPreferences.getInstance();
    final folders = await getFolders();
    folders.remove(path);
    await prefs.setStringList(_foldersKey, folders);

    // Also remove books from this folder
    final books = await getBooks();
    final String pathPrefix =
        path +
        (path.endsWith(Platform.pathSeparator) ? '' : Platform.pathSeparator);
    books.removeWhere((b) => b.path.startsWith(pathPrefix));
    await _saveBooks(prefs, books);
  }

  Future<List<LibraryBook>> getBooks() async {
    final prefs = await SharedPreferences.getInstance();
    final String? booksJson = prefs.getString(_booksKey);
    if (booksJson == null) return [];

    final List<dynamic> decoded = jsonDecode(booksJson);
    return decoded.map((item) => LibraryBook.fromJson(item)).toList();
  }

  Future<void> _saveBooks(
    SharedPreferences prefs,
    List<LibraryBook> books,
  ) async {
    final String encoded = jsonEncode(books.map((b) => b.toJson()).toList());
    await prefs.setString(_booksKey, encoded);
  }

  Future<void> markBookAsOpened(String path) async {
    final prefs = await SharedPreferences.getInstance();
    final books = await getBooks();
    for (var book in books) {
      if (book.path == path) {
        book.isNew = false;
        break;
      }
    }
    await _saveBooks(prefs, books);
  }

  Future<void> refreshFolder(String folderPath) async {
    final prefs = await SharedPreferences.getInstance();
    final books = await getBooks();

    final dir = Directory(folderPath);
    if (!await dir.exists()) return;

    final String pathPrefix =
        folderPath +
        (folderPath.endsWith(Platform.pathSeparator)
            ? ''
            : Platform.pathSeparator);

    final existingPaths = books
        .where((b) => b.path.startsWith(pathPrefix))
        .map((b) => b.path)
        .toSet();
    final currentPaths = <String>{};

    await for (final entity in dir.list(recursive: true, followLinks: false)) {
      if (entity is File) {
        final path = entity.path;
        final extension = path.split('.').last.toLowerCase();
        if (_allowedExtensions.contains(extension)) {
          currentPaths.add(path);
          if (!existingPaths.contains(path)) {
            final name = path.split(Platform.pathSeparator).last;
            books.add(
              LibraryBook(
                path: path,
                name: name,
                extension: extension,
                isNew: true,
              ),
            );
          }
        }
      }
    }

    // Remove books that no longer exist in this folder
    books.removeWhere((b) {
      if (b.path.startsWith(pathPrefix)) {
        return !currentPaths.contains(b.path);
      }
      return false;
    });

    await _saveBooks(prefs, books);
  }
}
