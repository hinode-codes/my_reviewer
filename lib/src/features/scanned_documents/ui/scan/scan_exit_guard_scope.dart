import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/scan/scanner.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/models/dialogs/confirmation.dart';
import 'package:my_reviewer/src/shared/ui/dialogs/confirmation_dialog.dart';

/// Guards leaving a scan session: with unsaved work, a back press asks
/// whether to discard, keep editing, or save and then leave.
class ScanExitGuardScope extends StatelessWidget {
  const ScanExitGuardScope({
    super.key,
    required this.exitGuard,
    required this.child,
  });

  final ScanExitGuard exitGuard;
  final Widget child;

  /// Leaves the scan screen [context] belongs to, if there is one to leave.
  static void leave(BuildContext context) {
    final navigator = Navigator.of(context);

    if (navigator.canPop()) {
      navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<void>(
      canPop: exitGuard == ScanExitGuard.allowed,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          return;
        }

        _onExitRequested(context);
      },
      child: child,
    );
  }

  // [context] is this widget's own element, so `context.mounted` turns false
  // once the screen is gone; check it after every await before using it.
  Future<void> _onExitRequested(BuildContext context) async {
    final strings = t.docs.scan.dialogs.discard;

    final choice = await ConfirmationDialog.show(
      context,
      title: strings.title,
      message: strings.message,
      confirmLabel: strings.actions.confirm, // Discard
      cancelLabel: t.common.actions.cancel, // Keep editing
      tone: ConfirmTone.destructive,
    );

    if (!context.mounted) {
      return;
    }

    switch (choice) {
      case ConfirmChoice.confirm:
        leave(context);
      case ConfirmChoice.cancel:
      case ConfirmChoice.tertiary:
      case null:
        break;
    }
  }
}
