import 'package:flutter/material.dart';

import '../models/note.dart';
import '../helpers/file_helper.dart';
import 'note_editor_screen.dart';
import 'package:intl/intl.dart';

class NoteListScreen extends StatefulWidget {
  const NoteListScreen({super.key});

  @override
  State<NoteListScreen> createState() => _NoteListScreenState();
}

class _NoteListScreenState extends State<NoteListScreen> {
  final FileHelper _fileHelper = FileHelper();
  String formatDate(String isoDate) {
    try {
      final date = DateTime.parse(isoDate);

      return DateFormat('dd MMMM yyyy').format(date);
    } catch (_) {
      return '-';
    }
  }

  List<Note> _notes = [];

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  // Memuat seluruh catatan
  Future<void> _loadNotes() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
    });

    final notes = await _fileHelper.getAllNotes();

    if (!mounted) return;

    setState(() {
      _notes = notes;
      _isLoading = false;
    });
  }

  Future<void> _exportNote(String noteId) async {
    try {
      final path = await _fileHelper.exportNote(noteId);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('File ekspor berhasil dibuat\n$path')),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal ekspor: $e')));
    }
  }

  // Menghapus catatan
  Future<void> _deleteNote(String noteId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Catatan'),
        content: const Text(
          'Catatan beserta gambar pendampingnya akan dihapus secara permanen.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context, false);
            },
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context, true);
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _fileHelper.deleteNote(noteId);

      _loadNotes();
    }
  }

  // Buka editor
  Future<void> _navigateToEditor({Note? note}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => NoteEditorScreen(note: note)),
    );

    _loadNotes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Catatan')),

      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _notes.isEmpty
          ? const Center(
              child: Text(
                'Belum ada catatan.\nTekan + untuk membuat catatan baru.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            )
          : ListView.builder(
              itemCount: _notes.length,

              itemBuilder: (context, index) {
                final note = _notes[index];

                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),

                  child: ListTile(
                    leading: note.imageCount > 0
                        ? const Icon(Icons.collections, color: Colors.blue)
                        : const Icon(
                            Icons.article_outlined,
                            color: Colors.grey,
                          ),

                    title: Text(
                      note.title.isEmpty ? '(Tanpa judul)' : note.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),

                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Diubah: ${formatDate(note.lastModified)}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),

                        Text(
                          '${note.imageCount} gambar',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                        Text(
                          note.content.isEmpty
                              ? '(Tidak ada isi)'
                              : note.content,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),

                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.upload_file,
                            color: Colors.blue,
                          ),
                          onPressed: () => _exportNote(note.id),
                        ),

                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteNote(note.id),
                        ),
                      ],
                    ),

                    onTap: () => _navigateToEditor(note: note),
                  ),
                );
              },
            ),

      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToEditor(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
