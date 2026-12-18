import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/quiz_quick_scan_controller.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_create_action_state.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_generation_source.dart';
import 'package:my_reviewer/src/features/learn/ui/quiz_create/quiz_create_action_bar.dart';
import 'package:my_reviewer/src/features/learn/ui/stats/stats_selection_header.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/ui/selection/selection_pop_scope.dart';
import 'package:my_reviewer/src/shared/ui/selection/selection_tile.dart';
import 'package:provider/provider.dart';

class QuizCreateQuickScanScreen extends StatefulWidget {
  const QuizCreateQuickScanScreen({super.key, required this.onContinue});

  final ValueChanged<QuizGenerationSource> onContinue;

  @override
  State<QuizCreateQuickScanScreen> createState() =>
      _QuizCreateQuickScanScreenState();
}

class _QuizCreateQuickScanScreenState extends State<QuizCreateQuickScanScreen> {
  static const double _gridGap = 4;
  static const double _maxSquareExtent = 148;
  static const int _thumbnailCacheWidth = 400;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(_triggerScan());
      }
    });
  }

  Future<void> _triggerScan() async {
    final controller = context.read<QuizQuickScanController>();
    final outcome = await controller.scanMore();
    if (!mounted) return;

    final strings = t.learn.create.quickScan;
    final messenger = ScaffoldMessenger.of(context);
    if (outcome.failed) {
      messenger.showSnackBar(SnackBar(content: Text(strings.scanFailed)));
    } else if (outcome.dropped > 0) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            strings.excessPruned(
              max: QuizQuickScanController.maxImages,
              dropped: outcome.dropped,
            ),
          ),
        ),
      );
    }
  }

  Future<void> _previewImage(List<String> paths, int initialIndex) {
    return showDialog<void>(
      context: context,
      useSafeArea: false,
      barrierColor: Colors.black,
      builder: (_) =>
          _QuickScanPreviewDialog(paths: paths, initialIndex: initialIndex),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.read<QuizQuickScanController>();
    final selection = controller.selection;
    final imagePaths = context.select<QuizQuickScanController, List<String>>(
      (c) => c.imagePaths,
    );
    final isScanning = context.select<QuizQuickScanController, bool>(
      (c) => c.isScanning,
    );
    final isAtLimit = context.select<QuizQuickScanController, bool>(
      (c) => c.isAtLimit,
    );
    final saveDocuments = context.select<QuizQuickScanController, bool>(
      (c) => c.saveDocuments,
    );

    final strings = t.learn.create.quickScan;
    final actions = t.learn.sourcePicker.actions;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SelectionPopScope(
      selection: selection,
      child: Scaffold(
        appBar: AppBar(title: Text(strings.title)),
        body: isScanning && imagePaths.isEmpty
            ? Center(
                child: CircularProgressIndicator.adaptive(
                  semanticsLabel: t.common.status.loading,
                ),
              )
            : imagePaths.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppPadding.all),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 360),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.document_scanner_outlined,
                          size: 56,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          strings.emptyTitle,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          strings.emptySubtitle(
                            max: QuizQuickScanController.maxImages,
                          ),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        FilledButton.tonalIcon(
                          onPressed: isScanning
                              ? null
                              : () => unawaited(_triggerScan()),
                          icon: const Icon(Icons.document_scanner_outlined),
                          label: Text(strings.scanPages),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.sm,
                      AppSpacing.md,
                      AppSpacing.xs,
                    ),
                    child: StatsSelectionHeader(
                      title: strings.sectionTitle(
                        count: imagePaths.length,
                        max: QuizQuickScanController.maxImages,
                      ),
                      selection: selection,
                      onDeletePressed: controller.removeSelected,
                    ),
                  ),
                  Expanded(
                    child: ListenableBuilder(
                      listenable: selection,
                      builder: (context, _) {
                        final isSelectionActive = selection.mode.isActive;

                        return GridView.builder(
                          padding: const EdgeInsets.fromLTRB(
                            _gridGap,
                            _gridGap,
                            _gridGap,
                            AppSpacing.md,
                          ),
                          gridDelegate:
                              const SliverGridDelegateWithMaxCrossAxisExtent(
                                maxCrossAxisExtent: _maxSquareExtent,
                                mainAxisSpacing: _gridGap,
                                crossAxisSpacing: _gridGap,
                                childAspectRatio: 1,
                              ),
                          itemCount: imagePaths.length,
                          itemBuilder: (context, index) {
                            final path = imagePaths[index];

                            return SelectionTile(
                              key: ValueKey(path),
                              selection: selection.selectionOf(path),
                              padding: EdgeInsets.zero,
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                              overlayBorder: true,
                              badgeTop: 6,
                              badgeRight: 6,
                              handleTapWhenUnavailable: false,
                              onTap: () => selection.tap(path),
                              onLongPress: () => selection.longPress(path),
                              child: _QuickScanGalleryTile(
                                path: path,
                                pageNumber: index + 1,
                                cacheWidth: _thumbnailCacheWidth,
                                isSelectionActive: isSelectionActive,
                                onTap: () =>
                                    unawaited(_previewImage(imagePaths, index)),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
        bottomNavigationBar: ListenableBuilder(
          listenable: selection,
          builder: (context, _) {
            final isSelectionActive = selection.mode.isActive;
            final actionState = isScanning
                ? QuizCreateActionState.busy
                : (imagePaths.isNotEmpty && !isSelectionActive)
                ? QuizCreateActionState.enabled
                : QuizCreateActionState.disabled;

            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppPadding.all,
                    AppSpacing.xs,
                    AppPadding.all,
                    0,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CheckboxListTile(
                        value: saveDocuments,
                        onChanged: isSelectionActive
                            ? null
                            : (value) =>
                                  controller.setSaveDocuments(value ?? false),
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        visualDensity: VisualDensity.compact,
                        title: Text(strings.saveDocumentsLabel),
                      ),
                      if (imagePaths.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.xs),
                        OutlinedButton.icon(
                          onPressed:
                              (!isAtLimit && !isScanning && !isSelectionActive)
                              ? () => unawaited(_triggerScan())
                              : null,
                          icon: const Icon(Icons.document_scanner_outlined),
                          label: Text(
                            isAtLimit
                                ? strings.limitReached(
                                    max: QuizQuickScanController.maxImages,
                                  )
                                : strings.scanAgain,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                QuizCreateActionBar(
                  label: imagePaths.isNotEmpty
                      ? actions.continueWithPages(n: imagePaths.length)
                      : actions.continueNext,
                  state: actionState,
                  onPressed: () {
                    final source = controller.buildSource();
                    if (source != null) widget.onContinue(source);
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _QuickScanGalleryTile extends StatelessWidget {
  const _QuickScanGalleryTile({
    required this.path,
    required this.pageNumber,
    required this.cacheWidth,
    required this.isSelectionActive,
    required this.onTap,
  });

  final String path;
  final int pageNumber;
  final int cacheWidth;
  final bool isSelectionActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: isSelectionActive ? null : onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.file(
              File(path),
              fit: BoxFit.cover,
              cacheWidth: cacheWidth,
              errorBuilder: (_, _, _) => Icon(
                Icons.broken_image_outlined,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            Positioned(
              left: 6,
              bottom: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Text(
                  '$pageNumber',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickScanPreviewDialog extends StatefulWidget {
  const _QuickScanPreviewDialog({
    required this.paths,
    required this.initialIndex,
  });

  final List<String> paths;
  final int initialIndex;

  @override
  State<_QuickScanPreviewDialog> createState() =>
      _QuickScanPreviewDialogState();
}

class _QuickScanPreviewDialogState extends State<_QuickScanPreviewDialog> {
  late final PageController _pageController = PageController(
    initialPage: widget.initialIndex,
  );
  late int _currentIndex = widget.initialIndex;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text('${_currentIndex + 1} / ${widget.paths.length}'),
      ),
      body: PageView.builder(
        controller: _pageController,
        itemCount: widget.paths.length,
        onPageChanged: (index) => setState(() => _currentIndex = index),
        itemBuilder: (context, index) {
          return InteractiveViewer(
            minScale: 1,
            maxScale: 4,
            child: Center(
              child: Image.file(
                File(widget.paths[index]),
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.broken_image_outlined,
                  color: Colors.white70,
                  size: 48,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
