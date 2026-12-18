import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/page_viewer_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/move_outcome.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/move_document_flow.dart';
import 'package:my_reviewer/src/routes.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';

import 'page_action_button.dart';

/// Shared move flow used by both [MovePageAction] and [PageMoreMenuAction].
Future<void> moveCurrentPage(BuildContext context) async {
  final viewer = context.read<PageViewerController>();
  final doc = viewer.currentDoc;

  if (doc == null) {
    return;
  }

  final outcome = await MoveDocumentsFlow.run(
    context,
    fromGroupId: doc.groupId,
    documentIds: [doc.id],
  );

  if (!context.mounted) {
    return;
  }

  final router = GoRouter.of(context);
  viewer.anchorBesideCurrent();

  switch (outcome) {
    case MoveOutcome.sourceEmptied:
      router.go(const DocsRouteData().location);
    case MoveOutcome.sourceKept || null:
      break;
  }
}

/// Moves the page on screen to another group.
class MovePageAction extends StatelessWidget {
  const MovePageAction({super.key});

  @override
  Widget build(BuildContext context) {
    final docId = context.select<PageViewerController, String?>(
      (c) => c.currentDoc?.id,
    );

    return PageActionButton(
      icon: Icons.drive_file_move_outlined,
      label: t.docs.move.tooltips.page,
      // Disabled until the current page is loaded.
      onPressed: docId == null ? null : () => moveCurrentPage(context),
    );
  }
}
