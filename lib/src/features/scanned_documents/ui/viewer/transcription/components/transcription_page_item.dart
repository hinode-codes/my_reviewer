import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/page_viewer_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/page_flight_shuttle.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/transcription/page_transcription_body.dart';
import 'package:my_reviewer/src/features/scanned_documents/utils/hero_tags.dart';
import 'package:my_reviewer/src/locators/main_locator.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/services/storage/i_file_storage_service.dart';
import 'package:provider/provider.dart';

class TranscriptionPageItem extends StatelessWidget {
  const TranscriptionPageItem({super.key, required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    final doc = context.select<PageViewerController, dynamic>(
      (c) => c.docAt(index),
    );

    if (doc == null) {
      return Center(
        child: CircularProgressIndicator.adaptive(
          semanticsLabel: t.common.status.loading,
        ),
      );
    }

    final isCurrent = context.select<PageViewerController, bool>(
      (c) => c.currentIndex == index,
    );

    return ExcludeSemantics(
      excluding: !isCurrent,
      child: HeroMode(
        enabled: isCurrent,
        child: Hero(
          tag: pageHeroTag(
            doc.groupId,
            getIt<IFileStorageService>().resolveAbsolutePath(doc.relativePath),
          ),
          transitionOnUserGestures: true,
          flightShuttleBuilder: buildPageFlightShuttle(
            getIt<IFileStorageService>().resolveAbsolutePath(doc.relativePath),
          ),
          child: Material(
            color: Theme.of(context).colorScheme.surface,
            child: PageTranscriptionBody(docId: doc.id),
          ),
        ),
      ),
    );
  }
}
