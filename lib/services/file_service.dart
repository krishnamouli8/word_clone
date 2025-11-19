import 'dart:io';
import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_quill/flutter_quill.dart';

class FileService {
  
  // Logic equivalent to ipcMain.handle('open-file-dialog')
  // Returns a Map with path, name, and the Document object
  Future<Map<String, dynamic>?> openFileDialog() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json', 'txt'], // Using JSON for Quill Delta format fidelity
        dialogTitle: 'Open Document',
      );

      if (result != null && result.files.single.path != null) {
        final File file = File(result.files.single.path!);
        final String contents = await file.readAsString();
        final String name = result.files.single.name;
        
        Document doc;
        try {
          // Try parsing as Quill JSON Delta
          final json = jsonDecode(contents);
          doc = Document.fromJson(json);
        } catch (e) {
          // Fallback: Treat as plain text
          doc = Document()..insert(0, contents);
        }

        return {
          'path': file.path,
          'name': name,
          'document': doc,
        };
      }
    } catch (e) {
      print('Error opening file: $e');
    }
    return null;
  }

  // Logic equivalent to ipcMain.handle('read-file')
  Future<Map<String, dynamic>?> readFile(String path) async {
    try {
      final File file = File(path);
      if (!await file.exists()) return null;

      final String contents = await file.readAsString();
      final String name = path.split(Platform.pathSeparator).last;

      Document doc;
      try {
        final json = jsonDecode(contents);
        doc = Document.fromJson(json);
      } catch (e) {
        doc = Document()..insert(0, contents);
      }

      return {
        'path': path,
        'name': name,
        'document': doc,
      };
    } catch (e) {
      print('Error reading file: $e');
      return null;
    }
  }

  // Logic equivalent to ipcMain.handle('save-file-dialog') and 'write-file'
  Future<String?> saveFileDialog(Document doc) async {
    try {
      String? outputFile = await FilePicker.platform.saveFile(
        dialogTitle: 'Save Document',
        fileName: 'Untitled.json',
        type: FileType.custom,
        allowedExtensions: ['json'],
      );

      if (outputFile != null) {
        await saveFile(outputFile, doc);
        return outputFile;
      }
    } catch (e) {
      print('Error saving file dialog: $e');
    }
    return null;
  }

  Future<void> saveFile(String path, Document doc) async {
    final File file = File(path);
    // Saving as JSON Delta to preserve all formatting (Bold, Italic, Images, etc.)
    // This replaces the complex XML generation from the React app for stability.
    final String contents = jsonEncode(doc.toDelta().toJson());
    await file.writeAsString(contents);
  }
}