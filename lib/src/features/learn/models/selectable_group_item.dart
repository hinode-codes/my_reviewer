class SelectablePageItem {
  const SelectablePageItem({
    required this.docId,
    required this.groupId,
    required this.name,
    required this.thumbnailAbsolutePath,
    required this.isTranscribed,
  });

  final String docId;
  final String groupId;
  final String name;
  final String thumbnailAbsolutePath;
  final bool isTranscribed;
}

class SelectableGroupItem {
  const SelectableGroupItem({
    required this.groupId,
    required this.name,
    required this.pages,
  });

  final String groupId;
  final String name;
  final List<SelectablePageItem> pages;

  int get pageCount => pages.length;
  int get transcribedCount => pages.where((p) => p.isTranscribed).length;
}
