import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/ui/shared/math_text.dart';

import 'latex_inline_helper.dart';
import 'math_auto_formatter.dart';

class InlineMathTextField extends StatefulWidget {
  const InlineMathTextField({
    super.key,
    required this.value,
    required this.hintText,
    required this.onChanged,
    this.minLines,
    this.maxLines = 1,
    this.textCapitalization = TextCapitalization.sentences,
    this.wrapBareNumbers = false,
  }) : assert(maxLines == null || maxLines > 0),
       assert(minLines == null || minLines > 0),
       assert(minLines == null || maxLines == null || maxLines >= minLines);

  final String value;
  final String hintText;
  final ValueChanged<String> onChanged;
  final int? minLines;
  final int? maxLines;
  final TextCapitalization textCapitalization;
  final bool wrapBareNumbers;

  @override
  State<InlineMathTextField> createState() => _InlineMathTextFieldState();
}

class _InlineMathTextFieldState extends State<InlineMathTextField> {
  static const String _sentinel = '\u200B';
  int? _deferredSpaceFormatCursor;
  final List<OptionTextSegment> _segments = [];
  late final TextEditingController _trailingController;
  late final FocusNode _trailingFocusNode;
  late final TextEditingController _inlineEditController;
  late final FocusNode _inlineEditFocusNode;
  late final ScrollController _scrollController;

  int? _editingSegmentIndex;
  String? _editingOpenDelim;
  String? _editingCloseDelim;
  String _lastTrailingText = '';
  String _lastInlineText = '';
  String _lastEmittedValue = '';
  bool _isSyncingTrailing = false;
  bool _isSyncingInline = false;
  bool _isSwitchingEditTarget = false;
  _AutoFormatUndo? _lastAutoFormatUndo;
  _InlineAutoFormatUndo? _lastInlineAutoFormatUndo;

  bool get _isMultiline => widget.maxLines == null || widget.maxLines! > 1;

  @override
  void initState() {
    super.initState();
    _trailingController = TextEditingController()
      ..addListener(_handleTrailingSelectionChanged);
    _trailingFocusNode = FocusNode()..addListener(_handleTrailingFocusChange);
    _inlineEditController = TextEditingController()
      ..addListener(_handleInlineSelectionChanged);
    _inlineEditFocusNode = FocusNode()..addListener(_handleInlineFocusChange);
    _scrollController = ScrollController();

    _lastEmittedValue = widget.value;
    _loadFromRawValue(widget.value);
  }

  @override
  void didUpdateWidget(covariant InlineMathTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value && widget.value != _lastEmittedValue) {
      _lastEmittedValue = widget.value;
      _deferredSpaceFormatCursor = null;
      _clearEditingState();
      _lastAutoFormatUndo = null;
      _loadFromRawValue(widget.value);
    }
  }

  @override
  void dispose() {
    _trailingController
      ..removeListener(_handleTrailingSelectionChanged)
      ..dispose();
    _trailingFocusNode
      ..removeListener(_handleTrailingFocusChange)
      ..dispose();
    _inlineEditController
      ..removeListener(_handleInlineSelectionChanged)
      ..dispose();
    _inlineEditFocusNode
      ..removeListener(_handleInlineFocusChange)
      ..dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _clearEditingState() {
    _editingSegmentIndex = null;
    _editingOpenDelim = null;
    _editingCloseDelim = null;
    _lastInlineAutoFormatUndo = null;
  }

  void _handleTrailingFocusChange() {
    if (!mounted) return;
    if (!_trailingFocusNode.hasFocus) {
      _lastAutoFormatUndo = null;
      _deferredSpaceFormatCursor = null;
      _tryAutoFormatTrailingOnCommit();
      _commitTrailingBoundaries(allowInsideComposing: true);
      _emitChanged();
    }
    setState(() {});
  }

  void _handleInlineFocusChange() {
    if (!mounted || _isSwitchingEditTarget) return;
    if (!_inlineEditFocusNode.hasFocus && _editingSegmentIndex != null) {
      _commitInlineEdit();
    } else {
      setState(() {});
    }
  }

  void _handleTrailingSelectionChanged() {
    if (_isSyncingTrailing) return;

    final value = _trailingController.value;
    final undo = _lastAutoFormatUndo;
    if (undo != null) {
      final realText = _realTrailingText();
      final delta = _segments.isNotEmpty && value.text.startsWith(_sentinel)
          ? 1
          : 0;
      final sel = value.selection;
      final movedAway =
          !sel.isValid ||
          !sel.isCollapsed ||
          (sel.baseOffset - delta) != undo.afterTrailingCursor;
      if (realText == undo.afterTrailingText && movedAway) {
        _lastAutoFormatUndo = null;
      }
    }

    final deferredCursor = _deferredSpaceFormatCursor;
    if (deferredCursor != null) {
      final composing = value.composing;
      final composingDone = !composing.isValid || composing.isCollapsed;
      final realText = _realTrailingText();
      final realCursor = _realTrailingCursor();
      if (realCursor != deferredCursor ||
          realCursor <= 0 ||
          realCursor > realText.length ||
          realText[realCursor - 1] != ' ') {
        _deferredSpaceFormatCursor = null;
      } else if (composingDone) {
        _deferredSpaceFormatCursor = null;
        final pendingUndo = _tryAutoFormatBeforeSpace(
          realText,
          forcedSpaceCursor: deferredCursor,
        );
        final committed = _commitTrailingBoundaries(
          allowInsideComposing: false,
        );
        if (pendingUndo != null) {
          _lastAutoFormatUndo = pendingUndo.finalize(
            afterSegments: List<OptionTextSegment>.of(_segments),
            afterTrailingText: _realTrailingText(),
            afterTrailingCursor: _realTrailingCursor(),
          );
        }
        _emitChanged();
        if (pendingUndo != null || committed) {
          setState(() {});
        }
      }
    }

    if (_segments.isEmpty || !value.text.startsWith(_sentinel)) return;
    final sel = value.selection;
    if (!sel.isValid) return;

    final base = math.max(1, sel.baseOffset);
    final extent = math.max(1, sel.extentOffset);
    if (base != sel.baseOffset || extent != sel.extentOffset) {
      _isSyncingTrailing = true;
      _trailingController.selection = TextSelection(
        baseOffset: base,
        extentOffset: extent,
      );
      _isSyncingTrailing = false;
    }
  }

  void _handleInlineSelectionChanged() {
    if (_isSyncingInline) return;
    final undo = _lastInlineAutoFormatUndo;
    if (undo == null) return;

    final value = _inlineEditController.value;
    final sel = value.selection;
    final movedAway =
        !sel.isValid || !sel.isCollapsed || sel.baseOffset != undo.afterCursor;
    if (value.text == undo.afterText && movedAway) {
      _lastInlineAutoFormatUndo = null;
    }
  }

  void _loadFromRawValue(String raw) {
    final parsed = LatexInlineHelper.tokenize(raw);
    _segments.clear();
    final trailing = _normalizeSegments(parsed, '');
    _segments.addAll(parsed);
    _syncTrailingText(trailing);
  }

  String _realTrailingText() {
    final raw = _trailingController.text;
    if (_segments.isNotEmpty && raw.startsWith(_sentinel)) {
      return raw.substring(_sentinel.length).replaceAll(_sentinel, '');
    }
    return raw.replaceAll(_sentinel, '');
  }

  int _realTrailingCursor() {
    final value = _trailingController.value;
    final sel = value.selection;
    if (!sel.isValid || !sel.isCollapsed) return -1;
    final delta = _segments.isNotEmpty && value.text.startsWith(_sentinel)
        ? 1
        : 0;
    return sel.baseOffset - delta;
  }

  /// Re-wraps the delimiter-free text from the edit bar back into its
  /// original delimiters unless the user explicitly pasted delimited math.
  String _buildEditedSegmentRaw(String innerText) {
    final trimmed = innerText.trim();
    if (trimmed.isEmpty) return '';

    final open = _editingOpenDelim;
    final close = _editingCloseDelim;
    if (open != null && close != null) {
      final tokens = LatexInlineHelper.tokenize(trimmed);
      if (tokens.any((s) => s.isMath)) {
        return trimmed;
      }
      return '$open$trimmed$close';
    }
    return trimmed;
  }

  String _serialize() {
    final buffer = StringBuffer();
    for (var i = 0; i < _segments.length; i++) {
      buffer.write(
        i == _editingSegmentIndex
            ? _buildEditedSegmentRaw(_inlineEditController.text)
            : _segments[i].raw,
      );
    }
    buffer.write(_realTrailingText());
    return buffer.toString();
  }

  void _emitChanged() {
    final serialized = _serialize();
    if (serialized != _lastEmittedValue) {
      _lastEmittedValue = serialized;
      widget.onChanged(serialized);
    }
  }

  void _syncTrailingText(String realText, {TextSelection? selection}) {
    final hasSegments = _segments.isNotEmpty;
    final full = hasSegments ? '$_sentinel$realText' : realText;
    final minOffset = hasSegments ? 1 : 0;

    final TextSelection nextSelection;
    if (selection != null && selection.isValid) {
      final delta = hasSegments ? 1 : 0;
      nextSelection = TextSelection(
        baseOffset: (selection.baseOffset + delta).clamp(
          minOffset,
          full.length,
        ),
        extentOffset: (selection.extentOffset + delta).clamp(
          minOffset,
          full.length,
        ),
      );
    } else {
      nextSelection = TextSelection.collapsed(offset: full.length);
    }

    _isSyncingTrailing = true;
    _trailingController.value = TextEditingValue(
      text: full,
      selection: nextSelection,
    );
    _lastTrailingText = full;
    _isSyncingTrailing = false;
  }

  void _syncInlineText(String rawText, {required int cursor}) {
    _isSyncingInline = true;
    _inlineEditController.value = TextEditingValue(
      text: rawText,
      selection: TextSelection.collapsed(
        offset: cursor.clamp(0, rawText.length),
      ),
    );
    _lastInlineText = rawText;
    _isSyncingInline = false;
  }

  String _normalizeSegments(
    List<OptionTextSegment> list,
    String existingTrailing,
  ) {
    if (list.isEmpty) return existingTrailing;

    final merged = <OptionTextSegment>[];
    for (final seg in list) {
      if (seg.raw.isEmpty) continue;
      if (!seg.isMath && merged.isNotEmpty && !merged.last.isMath) {
        merged[merged.length - 1] = OptionTextSegment.text(
          '${merged.last.raw}${seg.raw}',
        );
      } else {
        merged.add(seg);
      }
    }

    list
      ..clear()
      ..addAll(merged);

    final lastMathIdx = list.lastIndexWhere((s) => s.isMath);
    if (lastMathIdx == -1) {
      final combined = list.map((s) => s.raw).join() + existingTrailing;
      list.clear();
      return combined;
    }

    if (lastMathIdx < list.length - 1) {
      final tail = list.sublist(lastMathIdx + 1).map((s) => s.raw).join();
      list.removeRange(lastMathIdx + 1, list.length);

      if (_isMultiline) {
        final lastNewline = tail.lastIndexOf('\n');
        if (lastNewline != -1) {
          list.add(OptionTextSegment.text(tail.substring(0, lastNewline + 1)));
          return tail.substring(lastNewline + 1) + existingTrailing;
        }
      }
      return tail + existingTrailing;
    }

    return existingTrailing;
  }

  void _handleTrailingChanged(String rawValue) {
    if (_isSyncingTrailing) return;

    final previous = _lastTrailingText;
    final hasSegments = _segments.isNotEmpty;
    final previousReal = hasSegments && previous.startsWith(_sentinel)
        ? previous.substring(_sentinel.length).replaceAll(_sentinel, '')
        : previous.replaceAll(_sentinel, '');
    var needsRebuild = false;

    if (hasSegments && !rawValue.startsWith(_sentinel)) {
      _lastAutoFormatUndo = null;
      if (rawValue.isEmpty && previous == _sentinel) {
        _handleBackspaceIntoPreviousSegment();
        return;
      }
      final cleaned = rawValue.replaceAll(_sentinel, '');
      final sel = _trailingController.selection;
      final realSel = sel.isValid
          ? TextSelection(
              baseOffset: sel.baseOffset.clamp(0, cleaned.length),
              extentOffset: sel.extentOffset.clamp(0, cleaned.length),
            )
          : null;
      _syncTrailingText(cleaned, selection: realSel);
      needsRebuild = true;
    } else {
      _lastTrailingText = rawValue;
      if (hasSegments &&
          rawValue.substring(_sentinel.length).contains(_sentinel)) {
        final cleaned = rawValue
            .substring(_sentinel.length)
            .replaceAll(_sentinel, '');
        _syncTrailingText(cleaned);
      }

      if (_tryUndoLastAutoFormat()) {
        return;
      }
      _lastAutoFormatUndo = null;
    }

    final pendingUndo = _tryAutoFormatBeforeSpace(previousReal);
    final committed = _commitTrailingBoundaries(allowInsideComposing: false);
    if (pendingUndo != null) {
      _lastAutoFormatUndo = pendingUndo.finalize(
        afterSegments: List<OptionTextSegment>.of(_segments),
        afterTrailingText: _realTrailingText(),
        afterTrailingCursor: _realTrailingCursor(),
      );
    }

    _emitChanged();
    if (needsRebuild ||
        pendingUndo != null ||
        committed ||
        _realTrailingText().isEmpty != (hasSegments && previous == _sentinel)) {
      setState(() {});
    }
  }

  bool _tryUndoLastAutoFormat() {
    final undo = _lastAutoFormatUndo;
    if (undo == null || _editingSegmentIndex != null) return false;
    if (undo.afterTrailingCursor <= 0) return false;
    if (!_segmentsEqual(_segments, undo.afterSegments)) return false;

    final currentText = _realTrailingText();
    final currentCursor = _realTrailingCursor();
    final expectedCursor = undo.afterTrailingCursor - 1;
    if (currentCursor != expectedCursor) return false;

    final expectedText =
        undo.afterTrailingText.substring(0, expectedCursor) +
        undo.afterTrailingText.substring(undo.afterTrailingCursor);
    if (currentText != expectedText) return false;

    _lastAutoFormatUndo = null;
    _segments
      ..clear()
      ..addAll(undo.beforeSegments);
    _syncTrailingText(
      undo.beforeTrailingText,
      selection: TextSelection.collapsed(offset: undo.beforeTrailingCursor),
    );
    _emitChanged();
    setState(() {});
    return true;
  }

  _PendingAutoFormatUndo? _tryAutoFormatBeforeSpace(
    String previousReal, {
    int? forcedSpaceCursor,
  }) {
    final value = _trailingController.value;
    final composing = value.composing;
    final sel = value.selection;
    if (!sel.isValid || !sel.isCollapsed) return null;

    final delta = _segments.isNotEmpty && value.text.startsWith(_sentinel)
        ? 1
        : 0;
    final realCursor = sel.baseOffset - delta;
    final realText = _realTrailingText();

    final grewWithSpace = forcedSpaceCursor != null
        ? realCursor == forcedSpaceCursor
        : realText.length > previousReal.length;

    if (!grewWithSpace ||
        realCursor <= 0 ||
        realCursor > realText.length ||
        realText[realCursor - 1] != ' ') {
      _deferredSpaceFormatCursor = null;
      return null;
    }

    // Android Gboard often inserts the space before collapsing composing.
    // Defer until composing collapses instead of silently dropping the format.
    if (composing.isValid && !composing.isCollapsed) {
      _deferredSpaceFormatCursor = realCursor;
      return null;
    }
    _deferredSpaceFormatCursor = null;

    final prefix = realText.substring(0, realCursor - 1);
    return _runAutoFormatOnPrefix(prefix, realText, realCursor);
  }

  void _tryAutoFormatTrailingOnCommit() {
    final realText = _realTrailingText();
    if (realText.isEmpty) return;
    _runAutoFormatOnPrefix(realText, realText, realText.length);
  }

  _PendingAutoFormatUndo? _runAutoFormatOnPrefix(
    String prefix,
    String realText,
    int realCursor,
  ) {
    final pendingUndo = _PendingAutoFormatUndo(
      beforeSegments: List<OptionTextSegment>.of(_segments),
      beforeTrailingText: realText,
      beforeTrailingCursor: realCursor,
    );

    if (_segments.isNotEmpty) {
      final last = _segments.last;
      final unitMerge = MathAutoFormatter.tryMergeUnitAcrossBoundary(
        previousSegmentRaw: last.raw,
        previousSegmentIsMath: last.isMath,
        textBeforeSpace: prefix,
      );
      if (unitMerge != null) {
        _applyBoundaryMerge(unitMerge, realText, realCursor);
        return pendingUndo;
      }
    }

    final edit = MathAutoFormatter.formatBeforeSpace(
      prefix,
      wrapBareNumbers: widget.wrapBareNumbers,
    );
    if (edit == null) return null;

    if (_segments.isNotEmpty) {
      final last = _segments.last;
      final fractionMerge =
          MathAutoFormatter.tryMergeMixedFractionAcrossBoundary(
            previousSegmentRaw: last.raw,
            previousSegmentIsMath: last.isMath,
            textBeforeSpace: prefix,
            edit: edit,
          );
      if (fractionMerge != null) {
        _applyBoundaryMerge(fractionMerge, realText, realCursor);
        return pendingUndo;
      }
    }

    final replaced =
        realText.substring(0, edit.start) +
        edit.replacement +
        realText.substring(edit.end);
    final cursorDelta = edit.replacement.length - (edit.end - edit.start);
    _syncTrailingText(
      replaced,
      selection: TextSelection.collapsed(offset: realCursor + cursorDelta),
    );
    return pendingUndo;
  }

  void _applyBoundaryMerge(
    BoundaryMergeEdit merge,
    String realText,
    int realCursor,
  ) {
    final remainingPrev = merge.remainingPreviousText;
    _segments.removeLast();
    if (remainingPrev != null && remainingPrev.isNotEmpty) {
      _segments.add(OptionTextSegment.text(remainingPrev));
    }
    _segments.add(OptionTextSegment.math(merge.mergedMathRaw));

    final remainingTrailing = realText.substring(merge.trailingConsumeEnd);
    _syncTrailingText(
      remainingTrailing,
      selection: TextSelection.collapsed(
        offset: realCursor - merge.trailingConsumeEnd,
      ),
    );
  }

  void _handleInlineChanged(String rawValue) {
    if (_isSyncingInline) return;

    final previous = _lastInlineText;
    _lastInlineText = rawValue;

    if (_tryUndoInlineAutoFormat()) {
      return;
    }
    _lastInlineAutoFormatUndo = null;

    _tryAutoFormatInlineBeforeSpace(previous);
    _emitChanged();
    // Re-render the highlighted chip in place so changes appear live.
    setState(() {});
  }

  bool _tryUndoInlineAutoFormat() {
    final undo = _lastInlineAutoFormatUndo;
    if (undo == null || undo.afterCursor <= 0) return false;

    final value = _inlineEditController.value;
    final sel = value.selection;
    if (!sel.isValid || !sel.isCollapsed) return false;

    final expectedCursor = undo.afterCursor - 1;
    if (sel.baseOffset != expectedCursor) return false;

    final expectedText =
        undo.afterText.substring(0, expectedCursor) +
        undo.afterText.substring(undo.afterCursor);
    if (value.text != expectedText) return false;

    _lastInlineAutoFormatUndo = null;
    _syncInlineText(undo.beforeText, cursor: undo.beforeCursor);
    _emitChanged();
    setState(() {});
    return true;
  }

  void _tryAutoFormatInlineBeforeSpace(String previousRaw) {
    final value = _inlineEditController.value;
    final composing = value.composing;
    if (composing.isValid && !composing.isCollapsed) return;

    final sel = value.selection;
    if (!sel.isValid || !sel.isCollapsed) return;

    final raw = value.text;
    final cursor = sel.baseOffset;
    if (raw.length <= previousRaw.length ||
        cursor <= 0 ||
        cursor > raw.length ||
        raw[cursor - 1] != ' ') {
      return;
    }

    final prefix = raw.substring(0, cursor - 1);
    final edit = MathAutoFormatter.formatBeforeSpace(prefix, inMathMode: true);
    if (edit == null) return;

    final nextRaw =
        raw.substring(0, edit.start) +
        edit.replacement +
        raw.substring(edit.end);
    final cursorDelta = edit.replacement.length - (edit.end - edit.start);
    final nextCursor = cursor + cursorDelta;

    _lastInlineAutoFormatUndo = _InlineAutoFormatUndo(
      beforeText: raw,
      beforeCursor: cursor,
      afterText: nextRaw,
      afterCursor: nextCursor,
    );
    _syncInlineText(nextRaw, cursor: nextCursor);
  }

  bool _commitTrailingBoundaries({required bool allowInsideComposing}) {
    final value = _trailingController.value;
    final composing = value.composing;
    final delta = _segments.isNotEmpty && value.text.startsWith(_sentinel)
        ? 1
        : 0;
    final realText = _realTrailingText();
    if (realText.isEmpty) return false;

    final composingActive = composing.isValid && !composing.isCollapsed;
    final composingStart = composingActive
        ? math.max(0, composing.start - delta)
        : realText.length;

    final searchText = allowInsideComposing
        ? realText
        : realText.substring(0, composingStart.clamp(0, realText.length));
    if (searchText.isEmpty) return false;

    final tokens = LatexInlineHelper.tokenize(searchText);
    final lastMathIdx = tokens.lastIndexWhere((s) => s.isMath);

    final toAdd = <OptionTextSegment>[];
    var committedLength = 0;

    if (lastMathIdx != -1) {
      final prefix = tokens.sublist(0, lastMathIdx + 1);
      toAdd.addAll(prefix);
      committedLength = prefix.fold<int>(0, (sum, seg) => sum + seg.raw.length);
    }

    final sel = value.selection;
    if (_isMultiline && (_segments.isNotEmpty || lastMathIdx != -1)) {
      final afterCommitted = searchText.substring(committedLength);
      final lastNewline = afterCommitted.lastIndexOf('\n');
      if (lastNewline != -1) {
        final nlEnd = lastNewline + 1;
        final cursorPastNewline =
            allowInsideComposing ||
            !sel.isValid ||
            (sel.baseOffset - delta >= committedLength + nlEnd &&
                sel.extentOffset - delta >= committedLength + nlEnd);
        if (cursorPastNewline) {
          final nlSlice = afterCommitted.substring(0, nlEnd);
          toAdd.add(OptionTextSegment.text(nlSlice));
          committedLength += nlSlice.length;
        }
      }
    }

    if (committedLength == 0) return false;

    final remainingText = realText.substring(committedLength);
    final nextSel = sel.isValid
        ? TextSelection(
            baseOffset: (sel.baseOffset - delta - committedLength).clamp(
              0,
              remainingText.length,
            ),
            extentOffset: (sel.extentOffset - delta - committedLength).clamp(
              0,
              remainingText.length,
            ),
          )
        : null;

    _segments.addAll(toAdd);
    final trailing = _normalizeSegments(_segments, remainingText);
    _syncTrailingText(trailing, selection: nextSel);
    return true;
  }

  void _handleBackspaceIntoPreviousSegment() {
    if (_segments.isEmpty) {
      _syncTrailingText('');
      return;
    }

    final last = _segments.last;
    if (last.isMath) {
      final updated = LatexInlineHelper.deleteLastAtom(last.raw);
      if (updated != null) {
        _segments[_segments.length - 1] = OptionTextSegment.math(updated);
        _syncTrailingText('');
      } else {
        _segments.removeLast();
        final trailing = _normalizeSegments(_segments, '');
        _syncTrailingText(trailing);
      }
    } else {
      final shortened = LatexInlineHelper.removeLastCodePoint(last.raw);
      if (shortened.isEmpty) {
        _segments.removeLast();
      } else {
        _segments[_segments.length - 1] = OptionTextSegment.text(shortened);
      }
      final trailing = _normalizeSegments(_segments, '');
      _syncTrailingText(trailing);
    }

    _emitChanged();
    setState(() {});
  }

  void _startEditingSegment(int index) {
    if (index < 0 || index >= _segments.length) return;
    if (_editingSegmentIndex == index) {
      _requestKeyboardFor(_inlineEditFocusNode);
      return;
    }

    _lastAutoFormatUndo = null;
    _deferredSpaceFormatCursor = null;
    _lastInlineAutoFormatUndo = null;
    _isSwitchingEditTarget = true;
    var targetIndex = index;
    try {
      if (_editingSegmentIndex != null) {
        final previousIdx = _editingSegmentIndex!;
        final formattedInner = MathAutoFormatter.formatMathContent(
          _inlineEditController.text.trim(),
        );
        final previousRaw = _buildEditedSegmentRaw(formattedInner);
        final delta = _replaceSegment(previousIdx, previousRaw);
        if (previousIdx < targetIndex) {
          targetIndex += delta;
        }
        if (targetIndex < 0 ||
            targetIndex >= _segments.length ||
            !_segments[targetIndex].isMath) {
          _clearEditingState();
          setState(() {});
          return;
        }
      }

      final target = _segments[targetIndex];
      final delim = LatexInlineHelper.splitDelimiters(target.raw);
      final initialInner = delim?.inner ?? target.raw;

      setState(() {
        _editingSegmentIndex = targetIndex;
        _editingOpenDelim = delim?.open ?? r'$';
        _editingCloseDelim = delim?.close ?? r'$';
        _syncInlineText(initialInner, cursor: initialInner.length);
      });

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _editingSegmentIndex == targetIndex) {
          _requestKeyboardFor(_inlineEditFocusNode);
        }
      });
    } finally {
      _isSwitchingEditTarget = false;
    }
  }

  int _replaceSegment(int index, String raw) {
    final replacement = LatexInlineHelper.tokenize(raw);
    _segments
      ..removeAt(index)
      ..insertAll(index, replacement);
    final trailing = _normalizeSegments(_segments, _realTrailingText());
    _syncTrailingText(trailing);
    _emitChanged();
    return replacement.length - 1;
  }

  void _commitInlineEdit({bool focusTrailing = false}) {
    final idx = _editingSegmentIndex;
    if (idx == null) return;

    final formattedInner = MathAutoFormatter.formatMathContent(
      _inlineEditController.text.trim(),
    );
    final raw = _buildEditedSegmentRaw(formattedInner);
    _clearEditingState();

    if (idx >= 0 && idx < _segments.length) {
      _replaceSegment(idx, raw);
    }
    setState(() {});

    if (focusTrailing) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _requestKeyboardFor(_trailingFocusNode);
      });
    }
  }

  void _deleteEditingSegment() {
    final idx = _editingSegmentIndex;
    if (idx == null) return;

    _clearEditingState();
    if (idx >= 0 && idx < _segments.length) {
      _segments.removeAt(idx);
      final trailing = _normalizeSegments(_segments, _realTrailingText());
      _syncTrailingText(trailing);
      _emitChanged();
    }
    setState(() {});

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _requestKeyboardFor(_trailingFocusNode);
    });
  }

  void _requestKeyboardFor(FocusNode node) {
    if (node.hasFocus) {
      // Android closes the IME connection on Back without dropping FocusNode
      // focus; call requestKeyboard() explicitly to reopen it.
      node.context
          ?.findAncestorStateOfType<EditableTextState>()
          ?.requestKeyboard();
      return;
    }
    node.requestFocus();
  }

  void _focusTrailingEditor() {
    if (_editingSegmentIndex != null) {
      _commitInlineEdit(focusTrailing: true);
      return;
    }
    _requestKeyboardFor(_trailingFocusNode);
  }

  static bool _segmentsEqual(
    List<OptionTextSegment> a,
    List<OptionTextSegment> b,
  ) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].isMath != b[i].isMath || a[i].raw != b[i].raw) return false;
    }
    return true;
  }

  double _computeLineHeight(BuildContext context, TextStyle? textStyle) {
    final effectiveStyle = DefaultTextStyle.of(context).style.merge(textStyle);
    final painter = TextPainter(
      text: TextSpan(text: ' ', style: effectiveStyle),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final height = painter.preferredLineHeight;
    painter.dispose();
    return math.max(24.0, height);
  }

  Widget _buildSegmentedContent({
    required TextStyle? textStyle,
    required Widget trailingField,
    required double lineHeight,
    required double? maxWidth,
  }) {
    final lines = <List<Widget>>[[]];

    for (var i = 0; i < _segments.length; i++) {
      final segment = _segments[i];
      if (!segment.isMath) {
        if (_isMultiline) {
          final parts = segment.raw.split('\n');
          for (var p = 0; p < parts.length; p++) {
            if (parts[p].isNotEmpty) {
              lines.last.add(
                Text(parts[p], key: ValueKey(('txt', i, p)), style: textStyle),
              );
            }
            if (p < parts.length - 1) {
              lines.add([]);
            }
          }
        } else {
          lines.last.add(
            Text(segment.raw, key: ValueKey(('seg', i)), style: textStyle),
          );
        }
        continue;
      }

      final isEditing = _editingSegmentIndex == i;
      final displayLatex = isEditing
          ? _buildEditedSegmentRaw(_inlineEditController.text)
          : segment.raw;

      lines.last.add(
        _InlineMathChip(
          key: ValueKey(('seg', i)),
          rawLatex: displayLatex,
          isSelected: isEditing,
          textStyle: textStyle,
          onTap: () => _startEditingSegment(i),
        ),
      );
    }

    final lastItems = lines.last;
    final trailingSlot = ConstrainedBox(
      key: const ValueKey('trailing'),
      constraints: BoxConstraints(
        minWidth: lastItems.isEmpty && maxWidth != null ? maxWidth : 24,
        maxWidth: maxWidth ?? double.infinity,
      ),
      child: IntrinsicWidth(child: trailingField),
    );

    final lastLine = Wrap(
      key: const ValueKey('last_line'),
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 2,
      runSpacing: 6,
      children: [...lastItems, trailingSlot],
    );

    if (!_isMultiline) {
      return lastLine;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var l = 0; l < lines.length - 1; l++)
          Padding(
            key: ValueKey(('line', l)),
            padding: const EdgeInsets.only(bottom: 6),
            child: lines[l].isEmpty
                ? SizedBox(height: lineHeight)
                : Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 2,
                    runSpacing: 6,
                    children: lines[l],
                  ),
          ),
        lastLine,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textStyle = theme.textTheme.bodyLarge?.copyWith(
      color: theme.colorScheme.onSurface,
    );
    final hasFocus =
        _trailingFocusNode.hasFocus || _inlineEditFocusNode.hasFocus;
    final isCompletelyEmpty =
        _segments.isEmpty &&
        _realTrailingText().isEmpty &&
        _editingSegmentIndex == null;

    final trailingCapitalization =
        _segments.isEmpty || (_isMultiline && _segments.last.raw.endsWith('\n'))
        ? widget.textCapitalization
        : TextCapitalization.none;

    final trailingField = _TrailingTextInput(
      controller: _trailingController,
      focusNode: _trailingFocusNode,
      textStyle: textStyle,
      hintText: _segments.isEmpty ? widget.hintText : '',
      minLines: _segments.isEmpty ? widget.minLines : null,
      maxLines: _isMultiline ? null : 1,
      isMultiline: _isMultiline,
      textCapitalization: trailingCapitalization,
      onChanged: _handleTrailingChanged,
      onSubmitted: () {
        _tryAutoFormatTrailingOnCommit();
        _commitTrailingBoundaries(allowInsideComposing: true);
        _emitChanged();
        setState(() {});
      },
    );

    final lineHeight = _computeLineHeight(context, textStyle);
    final content = ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: _isMultiline ? (widget.minLines ?? 1) * lineHeight : 24.0,
        maxHeight: _isMultiline && widget.maxLines != null
            ? widget.maxLines! * lineHeight
            : double.infinity,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final maxWidth = constraints.hasBoundedWidth
              ? constraints.maxWidth
              : null;
          final body = _buildSegmentedContent(
            textStyle: textStyle,
            trailingField: trailingField,
            lineHeight: lineHeight,
            maxWidth: maxWidth,
          );
          if (_isMultiline && widget.maxLines != null) {
            return SingleChildScrollView(
              controller: _scrollController,
              child: body,
            );
          }
          return body;
        },
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _focusTrailingEditor,
          child: InputDecorator(
            isFocused: hasFocus,
            isEmpty: isCompletelyEmpty,
            baseStyle: textStyle,
            decoration: const InputDecoration(border: OutlineInputBorder()),
            child: content,
          ),
        ),
        if (_editingSegmentIndex != null) ...[
          const SizedBox(height: 6),
          _MathChipEditBar(
            controller: _inlineEditController,
            focusNode: _inlineEditFocusNode,
            textStyle: textStyle,
            onChanged: _handleInlineChanged,
            onDone: () => _commitInlineEdit(focusTrailing: true),
            onDelete: _deleteEditingSegment,
          ),
        ],
      ],
    );
  }
}

class _PendingAutoFormatUndo {
  const _PendingAutoFormatUndo({
    required this.beforeSegments,
    required this.beforeTrailingText,
    required this.beforeTrailingCursor,
  });

  final List<OptionTextSegment> beforeSegments;
  final String beforeTrailingText;
  final int beforeTrailingCursor;

  _AutoFormatUndo finalize({
    required List<OptionTextSegment> afterSegments,
    required String afterTrailingText,
    required int afterTrailingCursor,
  }) {
    return _AutoFormatUndo(
      beforeSegments: beforeSegments,
      beforeTrailingText: beforeTrailingText,
      beforeTrailingCursor: beforeTrailingCursor,
      afterSegments: afterSegments,
      afterTrailingText: afterTrailingText,
      afterTrailingCursor: afterTrailingCursor,
    );
  }
}

class _AutoFormatUndo {
  const _AutoFormatUndo({
    required this.beforeSegments,
    required this.beforeTrailingText,
    required this.beforeTrailingCursor,
    required this.afterSegments,
    required this.afterTrailingText,
    required this.afterTrailingCursor,
  });

  final List<OptionTextSegment> beforeSegments;
  final String beforeTrailingText;
  final int beforeTrailingCursor;
  final List<OptionTextSegment> afterSegments;
  final String afterTrailingText;
  final int afterTrailingCursor;
}

class _InlineAutoFormatUndo {
  const _InlineAutoFormatUndo({
    required this.beforeText,
    required this.beforeCursor,
    required this.afterText,
    required this.afterCursor,
  });

  final String beforeText;
  final int beforeCursor;
  final String afterText;
  final int afterCursor;
}

class _InlineMathChip extends StatelessWidget {
  const _InlineMathChip({
    super.key,
    required this.rawLatex,
    required this.isSelected,
    required this.textStyle,
    required this.onTap,
  });

  final String rawLatex;
  final bool isSelected;
  final TextStyle? textStyle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final bgColor = isSelected
        ? colorScheme.primaryContainer.withValues(alpha: 0.7)
        : colorScheme.surfaceContainerHighest.withValues(alpha: 0.65);
    final borderColor = isSelected
        ? colorScheme.primary
        : colorScheme.outlineVariant.withValues(alpha: 0.85);

    return Material(
      color: bgColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: BorderSide(color: borderColor, width: isSelected ? 1.5 : 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          child: rawLatex.isEmpty
              ? Icon(
                  Icons.functions_rounded,
                  size: 16,
                  color: colorScheme.primary.withValues(alpha: 0.7),
                )
              : MathText(rawLatex, style: textStyle),
        ),
      ),
    );
  }
}

class _MathChipEditBar extends StatelessWidget {
  const _MathChipEditBar({
    required this.controller,
    required this.focusNode,
    required this.textStyle,
    required this.onChanged,
    required this.onDone,
    required this.onDelete,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final TextStyle? textStyle;
  final ValueChanged<String> onChanged;
  final VoidCallback onDone;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return TextFieldTapRegion(
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 4, 4, 4),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: colorScheme.primary.withValues(alpha: 0.45),
          ),
        ),
        child: Row(
          children: [
            Icon(Icons.functions_rounded, size: 18, color: colorScheme.primary),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                style: textStyle,
                maxLines: 1,
                autocorrect: false,
                enableSuggestions: false,
                textCapitalization: TextCapitalization.none,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration.collapsed(
                  hintText: r'\frac{a}{b}',
                ),
                onChanged: onChanged,
                onSubmitted: (_) => onDone(),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded),
              iconSize: 18,
              visualDensity: VisualDensity.compact,
              color: colorScheme.onSurfaceVariant,
              onPressed: onDelete,
            ),
            IconButton(
              icon: const Icon(Icons.check_rounded),
              iconSize: 18,
              visualDensity: VisualDensity.compact,
              color: colorScheme.primary,
              onPressed: onDone,
            ),
          ],
        ),
      ),
    );
  }
}

class _TrailingTextInput extends StatelessWidget {
  const _TrailingTextInput({
    required this.controller,
    required this.focusNode,
    required this.textStyle,
    required this.hintText,
    required this.minLines,
    required this.maxLines,
    required this.isMultiline,
    required this.textCapitalization,
    required this.onChanged,
    required this.onSubmitted,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final TextStyle? textStyle;
  final String hintText;
  final int? minLines;
  final int? maxLines;
  final bool isMultiline;
  final TextCapitalization textCapitalization;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmitted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return TextField(
      controller: controller,
      focusNode: focusNode,
      style: textStyle,
      minLines: minLines,
      maxLines: maxLines,
      keyboardType: isMultiline ? TextInputType.multiline : TextInputType.text,
      textInputAction: isMultiline ? TextInputAction.newline : null,
      textCapitalization: textCapitalization,
      decoration: InputDecoration.collapsed(
        hintText: hintText,
        hintStyle: theme.inputDecorationTheme.hintStyle,
      ),
      onChanged: onChanged,
      onSubmitted: (_) => onSubmitted(),
    );
  }
}
