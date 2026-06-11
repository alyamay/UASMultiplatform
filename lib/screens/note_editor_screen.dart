import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/note.dart';
import '../helpers/file_helper.dart';

class NoteEditorScreen extends StatefulWidget {
  final Note? note;

  const NoteEditorScreen({super.key, this.note});

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  final FileHelper _fileHelper = FileHelper();

  final TextEditingController _titleController = TextEditingController();

  final TextEditingController _contentController = TextEditingController();

  bool _isSaving = false;

  List<File> _images = [];

  bool get _isEditMode => widget.note != null;

  String get _noteId => widget.note?.id ?? _fileHelper.generateNoteId();

  late final String _resolvedNoteId;

  @override
  void initState() {
    super.initState();

    _resolvedNoteId = _noteId;

    if (_isEditMode) {
      _titleController.text = widget.note!.title;

      _contentController.text = widget.note!.content;

      _loadExistingImages();
    }
  }

  Future<void> _loadExistingImages() async {
    final images = await _fileHelper.getAllNoteImages(_resolvedNoteId);

    if (!mounted) return;

    setState(() {
      _images = images;
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    if (_images.length >= 3) {
      return;
    }

    final picker = ImagePicker();

    final xFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 100,
    );

    if (xFile == null) return;

    setState(() {
      _images.add(File(xFile.path));
    });
  }

  Future<void> _removeImage(int index) async {
    setState(() {
      _images.removeAt(index);
    });
  }

  Future<void> _saveNote() async {
    if (_titleController.text.trim().isEmpty &&
        _contentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Judul atau isi catatan tidak boleh kosong.'),
        ),
      );

      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      await _fileHelper.saveNote(
        _resolvedNoteId,
        _titleController.text.trim(),
        _contentController.text.trim(),
      );

      for (int i = 0; i < _images.length; i++) {
        await _fileHelper.saveNoteImage(
          _resolvedNoteId,
          i + 1,
          _images[i].path,
        );
      }

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal menyimpan catatan: $e')));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Edit Catatan' : 'Catatan Baru'),
        actions: [
          _isSaving
              ? const Padding(
                  padding: EdgeInsets.all(16),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : IconButton(
                  icon: const Icon(Icons.save),
                  tooltip: 'Simpan',
                  onPressed: _saveNote,
                ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,

          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                hintText: 'Judul catatan',
                border: InputBorder.none,
              ),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const Divider(),

            TextField(
              controller: _contentController,
              decoration: const InputDecoration(
                hintText: 'Tulis catatanmu di sini...',
                border: InputBorder.none,
              ),
              maxLines: null,
              minLines: 8,
              style: const TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 16),

            SizedBox(
              height: 140,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _images.length + 1,

                itemBuilder: (context, index) {
                  if (index == _images.length) {
                    if (_images.length >= 3) {
                      return const SizedBox();
                    }

                    return Padding(
                      padding: const EdgeInsets.all(8),
                      child: OutlinedButton(
                        onPressed: _pickImage,
                        child: const Icon(Icons.add_a_photo),
                      ),
                    );
                  }

                  return Stack(
                    children: [
                      Container(
                        margin: const EdgeInsets.all(8),

                        width: 120,

                        child: Image.file(_images[index], fit: BoxFit.cover),
                      ),

                      Positioned(
                        right: 0,
                        top: 0,

                        child: IconButton(
                          icon: const Icon(Icons.close, color: Colors.red),
                          onPressed: () => _removeImage(index),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
