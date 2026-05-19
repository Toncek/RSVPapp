import 'dart:isolate';
import 'dart:typed_data';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:epub_plus/epub_plus.dart';
import 'package:doc_text_extractor/doc_text_extractor.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class Parser {
  // EPUB Extraction
  static Future<List<String>> parseEpubInIsolate(Uint8List fileBytes) async {
    return await compute(_parseEpubTask, fileBytes);
  }

  static Future<List<String>> _parseEpubTask(Uint8List bytes) async {
    final epubBook = await EpubReader.readBook(bytes);
    final StringBuffer textBuffer = StringBuffer();

    if (epubBook.chapters != null) {
      for (var chapter in epubBook.chapters!) {
        textBuffer.writeln(chapter.htmlContent ?? '');
        if (chapter.subChapters != null) {
          for (var subChapter in chapter.subChapters!) {
            textBuffer.writeln(subChapter.htmlContent ?? '');
          }
        }
      }
    } else if (epubBook.content?.html != null) {
      for (var html in epubBook.content!.html!.values) {
        textBuffer.writeln(html.content ?? '');
      }
    }

    return sanitizeAndTokenize(textBuffer.toString());
  }

  // Generic Document Extraction (PDF, Word, Markdown)
  static Future<List<String>> parseDocumentInIsolate(Uint8List fileBytes, String extension) async {
    return await compute(_parseDocumentTask, {'bytes': fileBytes, 'extension': extension});
  }

  static Future<List<String>> _parseDocumentTask(Map<String, dynamic> args) async {
    final Uint8List bytes = args['bytes'];
    final String extension = args['extension'];

    String rawText = '';

    if (extension == 'pdf' || extension == 'docx') {
       // Create a temporary file
       final tempDir = Directory.systemTemp;
       final timestamp = DateTime.now().millisecondsSinceEpoch;
       final tempFile = File('${tempDir.path}/temp_doc_$timestamp.$extension');

       try {
           await tempFile.writeAsBytes(bytes);
           final extractor = TextExtractor();
           final result = await extractor.extractText(tempFile.path, isUrl: false);
           rawText = result.text;
       } finally {
           // Clean up
           if (await tempFile.exists()) {
               await tempFile.delete();
           }
       }
    } else {
       // fallback or plain text
       rawText = String.fromCharCodes(bytes);
    }

    return sanitizeAndTokenize(rawText);
  }

  // OCR Extraction
  static Future<List<String>> parseImageOcr(String imagePath) async {
    final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
    final inputImage = InputImage.fromFilePath(imagePath);
    final RecognizedText recognizedText = await textRecognizer.processImage(inputImage);
    await textRecognizer.close();

    // The text recognizer can be heavy, but it's asynchronous. We sanitize on another thread to be safe.
    return await compute(sanitizeAndTokenize, recognizedText.text);
  }

  static List<String> sanitizeAndTokenize(String rawText) {
    final htmlTagExp = RegExp(r'<[^>]*>', multiLine: true, caseSensitive: false);
    String text = rawText.replaceAll(htmlTagExp, ' ');

    final footnoteExp = RegExp(r'\[\d+\]');
    text = text.replaceAll(footnoteExp, '');

    final consecutiveDotsExp = RegExp(r'\.{2,}');
    text = text.replaceAll(consecutiveDotsExp, '…');

    final consecutiveHyphensExp = RegExp(r'-{2,}');
    text = text.replaceAll(consecutiveHyphensExp, '—');

    final tokenExp = RegExp(r'\S+');
    final tokens = tokenExp.allMatches(text).map((m) => m.group(0)!).toList();

    return tokens;
  }
}
