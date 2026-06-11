class Note {
  final String id;
  final String title;
  final String content;
  final String lastModified;
  final int imageCount;

  const Note({
    required this.id,
    required this.title,
    required this.content,
    required this.lastModified,
    this.imageCount = 0,
  });
}
