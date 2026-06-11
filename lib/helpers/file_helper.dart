import 'dart:io';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

import '../models/note.dart';

class FileHelper {
  static final FileHelper _instance = FileHelper._internal();

  FileHelper._internal();

  factory FileHelper() => _instance;

  // Mendapatkan folder notes
  Future<Directory> _getNotesDirectory() async {
    final docsDir = await getApplicationDocumentsDirectory();

    final notesDir = Directory(join(docsDir.path, 'notes'));

    if (!await notesDir.exists()) {
      await notesDir.create(recursive: true);
    }

    return notesDir;
  }

  // Generate ID unik
  String generateNoteId() {
    return 'note_${DateTime.now().millisecondsSinceEpoch}';
  }

  // Simpan catatan
  Future<void> saveNote(String noteId, String title, String content) async {
    final notesDir = await _getNotesDirectory();

    final noteDir = Directory(join(notesDir.path, noteId));

    if (!await noteDir.exists()) {
      await noteDir.create(recursive: true);
    }

    final file = File(join(noteDir.path, 'content.txt'));

    final lastModified = DateTime.now().toIso8601String();

    await file.writeAsString('$title\n$lastModified\n$content');
  }

  // Baca satu catatan
  Future<Note?> readNote(String noteId) async {
    final notesDir = await _getNotesDirectory();

    final file = File(join(notesDir.path, noteId, 'content.txt'));

    if (!await file.exists()) {
      return null;
    }

    final rawContent = await file.readAsString();

    final lines = rawContent.split('\n');

    final title = lines.isNotEmpty ? lines[0] : '';

    final lastModified = lines.length > 1 ? lines[1] : '';

    final content = lines.length > 2 ? lines.sublist(2).join('\n') : '';

    int imageCount = 0;

    for (int i = 1; i <= 3; i++) {
      final imageFile = File(join(notesDir.path, noteId, 'image_$i.jpg'));

      if (await imageFile.exists()) {
        imageCount++;
      }
    }

    return Note(
      id: noteId,
      title: title,
      content: content,
      lastModified: lastModified,
      imageCount: imageCount,
    );
  }

  // Ambil semua catatan
  Future<List<Note>> getAllNotes() async {
    final notesDir = await _getNotesDirectory();

    final List<String> noteIds = [];

    await for (final entity in notesDir.list()) {
      if (entity is Directory) {
        noteIds.add(entity.path.split(Platform.pathSeparator).last);
      }
    }

    noteIds.sort((a, b) => b.compareTo(a));

    final List<Note> notes = [];

    for (final id in noteIds) {
      final note = await readNote(id);

      if (note != null) {
        notes.add(note);
      }
    }

    return notes;
  }

  // Simpan gambar
  Future<void> saveNoteImage(
    String noteId,
    int index,
    String sourcePath,
  ) async {
    final notesDir = await _getNotesDirectory();

    final noteDir = Directory(join(notesDir.path, noteId));

    if (!await noteDir.exists()) {
      await noteDir.create(recursive: true);
    }

    final originalBytes = await File(sourcePath).readAsBytes();

    final compressedBytes = await FlutterImageCompress.compressWithList(
      originalBytes,
      quality: 70,
    );

    final imageFile = File(join(noteDir.path, 'image_$index.jpg'));

    await imageFile.writeAsBytes(compressedBytes);
  }

  // Ambil file gambar
  Future<File?> getNoteImageFile(String noteId) async {
    final notesDir = await _getNotesDirectory();

    final imageFile = File(join(notesDir.path, noteId, 'image.jpg'));

    if (!await imageFile.exists()) {
      return null;
    }

    return imageFile;
  }

  Future<List<File>> getAllNoteImages(String noteId) async {
    final notesDir = await _getNotesDirectory();

    List<File> images = [];

    for (int i = 1; i <= 3; i++) {
      final imageFile = File(join(notesDir.path, noteId, 'image_$i.jpg'));

      if (await imageFile.exists()) {
        images.add(imageFile);
      }
    }

    return images;
  }

  Future<String> exportNote(String noteId) async {
    final notesDir = await _getNotesDirectory();

    final sourceFile = File(join(notesDir.path, noteId, 'content.txt'));

    if (!await sourceFile.exists()) {
      throw Exception('Catatan tidak ditemukan');
    }

    final content = await sourceFile.readAsString();

    final docsDir = await getApplicationDocumentsDirectory();

    final exportFile = File(join(docsDir.path, 'export_$noteId.txt'));

    await exportFile.writeAsString(content);

    return exportFile.path;
  }

  Future<void> deleteNoteImage(String noteId, int index) async {
    final notesDir = await _getNotesDirectory();

    final imageFile = File(join(notesDir.path, noteId, 'image_$index.jpg'));

    if (await imageFile.exists()) {
      await imageFile.delete();
    }
  }

  // Hapus catatan
  Future<void> deleteNote(String noteId) async {
    final notesDir = await _getNotesDirectory();

    final noteDir = Directory(join(notesDir.path, noteId));

    if (await noteDir.exists()) {
      await noteDir.delete(recursive: true);
    }
  }
}
