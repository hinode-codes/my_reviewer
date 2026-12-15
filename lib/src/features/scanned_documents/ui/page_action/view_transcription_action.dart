import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/page_viewer_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/page_action/page_action_button.dart';
import 'package:my_reviewer/src/routes.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';

/// Image viewer -> transcription viewer. Replaces the old floating button.
class ViewTranscriptionAction extends StatelessWidget {
  const ViewTranscriptionAction({super.key});

  @override
  Widget build(BuildContext context) {
    final routeTarget = context.select<PageViewerController, (String, String)?>(
      (c) {
        final doc = c.docAt(c.currentIndex);
        return doc == null ? null : (doc.groupId, doc.id);
      },
    );

    return PageActionButton(
      icon: Icons.text_fields_outlined,
      label: t.docs.transcription.actions.view,
      // Disabled until the current page is loaded, since the route needs
      // its id.
      onPressed: routeTarget == null
          ? null
          : () {
              DocsPageViewerTranscriptionRouteData(
                groupId: routeTarget.$1,
                docId: routeTarget.$2,
                $extra: context
                    .read<PageViewerController>()
                    .loaded
                    .values
                    .toList(),
              ).go(context);
            },
    );
  }
}
