import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/page_viewer_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/page_action/current_transcription.dart';
import 'package:my_reviewer/src/shared/controllers/full_screen_controller.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';

/// Title, page counter and reading mode. Everything else lives in the
/// bottom action bar.
class TranscriptionAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  const TranscriptionAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final isSucceeded = context.watchCurrentSucceededTranscription() != null;

    final (title, counter) = context
        .select<PageViewerController, (String, String)>((c) {
          final index = c.currentIndex;
          final doc = c.docAt(index);
          return (doc?.name ?? '', '${index + 1} / ${c.totalCount}');
        });

    return AppBar(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
          Text(
            counter,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      actions: [
        if (isSucceeded)
          IconButton(
            icon: const Icon(Icons.menu_book_outlined),
            tooltip: t.docs.transcription.actions.readingMode,
            onPressed: () {
              context.read<FullScreenController>().enter();
            },
          ),
      ],
    );
  }
}
