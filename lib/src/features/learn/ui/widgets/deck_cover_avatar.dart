import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/models/material_icon_catalog.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_deck.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class DeckCoverAvatar extends StatelessWidget {
  const DeckCoverAvatar({
    super.key,
    required this.cover,
    this.size = 120,
    this.onEditTap,
  });

  final DeckCover? cover;
  final double size;
  final VoidCallback? onEditTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final ringWidth = (size * 0.032).clamp(2.5, 4.5);

    final avatar = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colorScheme.surfaceContainerLow,
      ),
      foregroundDecoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.65),
          width: ringWidth,
        ),
      ),
      child: ClipOval(child: _buildContent(colorScheme)),
    );

    if (onEditTap == null) {
      return avatar;
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        GestureDetector(onTap: onEditTap, child: avatar),
        Positioned(
          right: 2,
          bottom: 2,
          child: Material(
            color: colorScheme.primary,
            shape: CircleBorder(
              side: BorderSide(color: colorScheme.surface, width: 2),
            ),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onEditTap,
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Icon(
                  Icons.edit_rounded,
                  size: 16,
                  color: colorScheme.onPrimary,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContent(ColorScheme colorScheme) {
    return switch (cover) {
      null => _buildContainedIcon(colorScheme, Icons.style_rounded),
      DeckCover(:final kind, :final reference) => switch (kind) {
        DeckCoverKind.icon => _buildContainedIcon(
          colorScheme,
          MaterialIconCatalog.resolve(reference),
        ),
        DeckCoverKind.image => _CoverImage(
          reference: reference,
          fallback: _buildContainedIcon(colorScheme, Icons.style_rounded),
        ),
      },
    };
  }

  Widget _buildContainedIcon(ColorScheme colorScheme, IconData icon) {
    return ColoredBox(
      color: colorScheme.secondaryContainer.withValues(alpha: 0.35),
      child: Padding(
        padding: EdgeInsets.all(size * 0.23),
        child: FittedBox(
          fit: BoxFit.contain,
          child: Icon(icon, color: colorScheme.primary),
        ),
      ),
    );
  }
}

class _CoverImage extends StatefulWidget {
  const _CoverImage({required this.reference, required this.fallback});

  final String reference;
  final Widget fallback;

  @override
  State<_CoverImage> createState() => _CoverImageState();
}

class _CoverImageState extends State<_CoverImage> {
  Future<File>? _fileFuture;

  @override
  void initState() {
    super.initState();
    _fileFuture = _resolveFile(widget.reference);
  }

  @override
  void didUpdateWidget(covariant _CoverImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reference != widget.reference) {
      _fileFuture = _resolveFile(widget.reference);
    }
  }

  Future<File> _resolveFile(String reference) async {
    if (p.isAbsolute(reference)) {
      return File(reference);
    }
    final appDir = await getApplicationDocumentsDirectory();
    return File(p.join(appDir.path, reference));
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<File>(
      future: _fileFuture,
      builder: (context, snapshot) {
        final file = snapshot.data;
        if (file == null) {
          return widget.fallback;
        }
        return SizedBox.expand(
          child: Image.file(
            file,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            errorBuilder: (_, _, _) => widget.fallback,
          ),
        );
      },
    );
  }
}
