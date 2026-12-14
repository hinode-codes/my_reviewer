// ui/viewer/move_page_button.dart
import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/page_viewer_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/move_outcome.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/move_document_flow.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';

class MovePageButton extends StatelessWidget {
  const MovePageButton({super.key});

  @override
  Widget build(BuildContext context) {
    final docId = context.select<PageViewerController, String?>(
      (c) => c.currentDoc?.id,
    );

    return IconButton(
      icon: const Icon(Icons.drive_file_move_outlined),
      tooltip: t.docs.move.tooltips.page,
      onPressed: docId == null ? null : () => _move(context),
    );
  }

  Future<void> _move(BuildContext context) async {
    final viewer = context.read<PageViewerController>();
    final doc = viewer.currentDoc;

    if (doc == null) {
      return;
    }

    final navigator = Navigator.of(context);
    viewer.anchorBesideCurrent();

    final outcome = await MoveDocumentsFlow.run(
      context,
      fromGroupId: doc.groupId,
      documentIds: [doc.id],
    );

    switch (outcome) {
      case MoveOutcome.sourceEmptied:
        // The group is gone, so leave the viewer and the group screen
        // beneath it.
        for (var i = 0; i < 2 && navigator.canPop(); i++) {
          navigator.pop();
        }
        break;
      case MoveOutcome.sourceKept || null:
        break;
    }
  }
}
