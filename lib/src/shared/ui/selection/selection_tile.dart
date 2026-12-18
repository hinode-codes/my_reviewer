import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/models/selection/selection.dart';

class SelectionTile extends StatelessWidget {
  const SelectionTile({
    super.key,
    required this._selection,
    required this._onTap,
    required this._onLongPress,
    required this._child,
    this.padding = const EdgeInsets.all(AppPadding.all),
    this.borderRadius = const BorderRadius.all(Radius.circular(AppRadius.md)),
    this.overlayBorder = false,
    this.badgeTop = AppSpacing.sm,
    this.badgeRight = AppSpacing.sm,
    this.handleTapWhenUnavailable = true,
  });

  final ItemSelection _selection;
  final VoidCallback _onTap;
  final VoidCallback _onLongPress;
  final Widget _child;

  final EdgeInsetsGeometry padding;
  final BorderRadius borderRadius;

  /// Draws the selection border as a foreground decoration so bordered cards
  /// swap cleanly to the primary border without double borders or layout shift.
  final bool overlayBorder;
  final double badgeTop;
  final double badgeRight;

  /// When false, taps pass through to [_child] (e.g. its InkWell and tooltips)
  /// outside selection mode, while long-press still starts selection.
  final bool handleTapWhenUnavailable;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final strings = t.common.selection;
    final isSelectionActive = _selection != ItemSelection.unavailable;
    final interceptTap = isSelectionActive || handleTapWhenUnavailable;
    final suppressChildPointers =
        isSelectionActive && !handleTapWhenUnavailable;

    final borderDecoration = BoxDecoration(
      borderRadius: borderRadius,
      border: Border.all(
        color: switch (_selection) {
          ItemSelection.selected => colorScheme.primary,
          ItemSelection.unavailable ||
          ItemSelection.unselected => colorScheme.primary.withValues(alpha: 0),
        },
        width: SelectionConstants.selectedBorderWidth,
      ),
    );

    return Semantics(
      button: true,
      selected: switch (_selection) {
        ItemSelection.unavailable => null,
        ItemSelection.unselected => false,
        ItemSelection.selected => true,
      },
      onTapHint: switch (_selection) {
        ItemSelection.unavailable => null,
        ItemSelection.unselected => strings.semantics.select,
        ItemSelection.selected => strings.semantics.deselect,
      },
      onLongPressHint: switch (_selection) {
        ItemSelection.unavailable => strings.semantics.startSelecting,
        ItemSelection.unselected || ItemSelection.selected => null,
      },
      child: GestureDetector(
        behavior: suppressChildPointers
            ? HitTestBehavior.opaque
            : HitTestBehavior.deferToChild,
        onTap: interceptTap
            ? () {
                HapticFeedback.lightImpact();
                _onTap();
              }
            : null,
        onLongPress: () {
          HapticFeedback.mediumImpact();
          _onLongPress();
        },
        child: AnimatedOpacity(
          duration: AnimationConstants.md,
          opacity: switch (_selection) {
            ItemSelection.unselected => SelectionConstants.unselectedOpacity,
            ItemSelection.unavailable ||
            ItemSelection.selected => SelectionConstants.selectedOpacity,
          },
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              AnimatedContainer(
                duration: AnimationConstants.md,
                padding: padding,
                decoration: overlayBorder ? null : borderDecoration,
                foregroundDecoration: overlayBorder ? borderDecoration : null,
                child: IgnorePointer(
                  ignoring: suppressChildPointers,
                  child: _child,
                ),
              ),
              switch (_selection) {
                ItemSelection.unavailable => const SizedBox.shrink(),
                ItemSelection.unselected ||
                ItemSelection.selected => _SelectionBadge(
                  selection: _selection,
                  top: badgeTop,
                  right: badgeRight,
                ),
              },
            ],
          ),
        ),
      ),
    );
  }
}

class _SelectionBadge extends StatelessWidget {
  const _SelectionBadge({
    required this.selection,
    required this.top,
    required this.right,
  });

  final ItemSelection selection;
  final double top;
  final double right;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isSelected = selection == ItemSelection.selected;

    return Positioned(
      top: top,
      right: right,
      child: AnimatedContainer(
        duration: AnimationConstants.sm,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isSelected
              ? colorScheme.primary
              : colorScheme.scrim.withValues(
                  alpha: SelectionConstants.unselectedScrimOpacity,
                ),
          border: Border.all(
            color: colorScheme.surface,
            width: SelectionConstants.unselectedBorderWidth,
          ),
        ),
        padding: const EdgeInsets.all(AppPadding.sm),
        child: Icon(
          isSelected ? Icons.check_outlined : null,
          size: SelectionConstants.scrimIconSize,
          color: colorScheme.onPrimary,
        ),
      ),
    );
  }
}
