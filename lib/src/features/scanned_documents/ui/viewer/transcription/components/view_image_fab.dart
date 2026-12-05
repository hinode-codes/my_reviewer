import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/page_viewer_controller.dart';
import 'package:my_reviewer/src/routes.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';

class ViewImageFab extends StatelessWidget {
  const ViewImageFab({super.key});

  @override
  Widget build(BuildContext context) {
    final routeTarget = context.select<PageViewerController, (String, String)?>(
      (c) {
        final doc = c.docAt(c.currentIndex);
        return doc == null ? null : (doc.groupId, doc.id);
      },
    );

    return FloatingActionButton.extended(
      icon: const Icon(Icons.image_outlined),
      label: Text(t.docs.transcription.actions.viewImage),
      tooltip: t.docs.transcription.actions.viewImage,
      onPressed: routeTarget == null
          ? null
          : () {
              DocsPageViewerRouteData(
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
