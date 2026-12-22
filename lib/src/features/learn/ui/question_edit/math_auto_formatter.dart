import 'latex_inline_helper.dart';

typedef AutoFormatEdit = ({int start, int end, String replacement});

typedef BoundaryMergeEdit = ({
  /// Remaining raw text for the previous text segment, or `null`/empty when
  /// the previous segment should be removed.
  String? remainingPreviousText,

  /// Merged math token including delimiters (e.g., `$20\,\mathrm{mg}$`).
  String mergedMathRaw,

  /// End offset inside `textBeforeSpace` consumed by leading spaces + token.
  int trailingConsumeEnd,
});

/// UnicodeMath-style linear-to-LaTeX buildup triggered on Space or commit.
abstract final class MathAutoFormatter {
  static final RegExp _digitsOnly = RegExp(r'^\d+$');
  static final RegExp _plainNumber = RegExp(
    r'^-?(?:(?:\d{1,3}(?:,\d{3})+|\d+)(?:\.\d+)?|\.\d+)$',
  );
  static final RegExp _trailingNumber = RegExp(
    r'(-?(?:(?:\d{1,3}(?:,\d{3})+|\d+)(?:\.\d+)?|\.\d+)(?:[eE][+-]?\d+)?)( *)$',
  );
  static final RegExp _percentage = RegExp(
    r'^(-?(?:(?:\d{1,3}(?:,\d{3})+|\d+)(?:\.\d+)?|\.\d+))%$',
  );
  static final RegExp _scientificNotation = RegExp(
    r'^(-?(?:\d+(?:\.\d+)?|\.\d+))[eE]([+-]?\d+)$',
  );
  static final RegExp _formattedScientific = RegExp(
    r'^-?(?:\d+(?:\.\d+)?|\.\d+) \\times 10\^\{[+-]?\d+\}$',
  );
  static final RegExp _numericPower = RegExp(
    r'^-?(?:(?:\d{1,3}(?:,\d{3})+|\d+)(?:\.\d+)?|\.\d+)\^\{?-?\d+\}?$',
  );
  static final RegExp _attachedNumberAndUnit = RegExp(
    r'^(-?(?:(?:\d{1,3}(?:,\d{3})+|\d+)(?:\.\d+)?|\.\d+)(?:[eE][+-]?\d+)?)([a-zA-Z°µμΩ/][a-zA-Z0-9°µμΩ/^\-]*)$',
  );
  static final RegExp _unitPart = RegExp(r'^([a-zA-Z°µμΩ]+)(?:\^(-?\d+))?$');
  static final RegExp _singleLetter = RegExp(r'^[a-zA-Z]$');
  static final RegExp _signedSingleLetter = RegExp(r'^-?[a-zA-Z]$');
  static final RegExp _coeffVar = RegExp(
    r'^-?(?:(?:\d{1,3}(?:,\d{3})+|\d+)(?:\.\d+)?|\.\d+)[a-zA-Z]$',
  );
  static final RegExp _latexCommand = RegExp(r'^\\[a-zA-Z]+$');
  static final RegExp _signedLatexCommand = RegExp(r'^-?\\[a-zA-Z]+$');
  static final RegExp _numericFraction = RegExp(r'^\\frac\{\d+\}\{\d+\}$');
  static final RegExp _rawNumericFraction = RegExp(r'^\d+/\d+$');
  static final RegExp _mixedNumericFraction = RegExp(
    r'^\d+\\frac\{\d+\}\{\d+\}$',
  );
  static final RegExp _prefixedShortcut = RegExp(
    r'^(-?(?:\d+(?:\.\d+)?|\.\d+)?)([a-zA-Z]+)$',
  );
  static final RegExp _prefixedSqrt = RegExp(
    r'^(-?(?:\d+(?:\.\d+)?|\.\d+)?)sqrt\(',
  );
  static final RegExp _leadingSignOrCoeff = RegExp(
    r'^-?(?:\d+(?:\.\d+)?|\.\d+)?',
  );
  static final RegExp _isoDate = RegExp(r'^\d{4}-\d{2}-\d{2}$');
  static final RegExp _numericDate = RegExp(r'^\d{1,2}-\d{1,2}-\d{2,4}$');
  static final RegExp _trailingPunctuation = RegExp(r'[.,?!;:]+$');
  static final RegExp _spacesOnly = RegExp(r'^ *$');
  static final RegExp _nonToken = RegExp(r'[^\s;]+');

  static const Map<String, String> _wordShortcuts = {
    'pi': r'\pi',
    'theta': r'\theta',
    'alpha': r'\alpha',
    'beta': r'\beta',
    'infty': r'\infty',
  };

  /// Case-sensitive base units. Ambiguous words like `in` are intentionally
  /// omitted so prose like `"5 in Manila"` is never rewritten as inches.
  static const Set<String> _baseUnits = {
    // Mass / dosage
    'mg', 'mcg', 'ug', 'µg', 'μg', 'ng', 'g', 'kg', 'oz', 'lb', 'lbs', 'IU',
    // Volume
    'mL', 'ml', 'uL', 'µL', 'μL', 'dL', 'dl', 'L', 'cc',
    // Length
    'nm', 'um', 'µm', 'μm', 'mm', 'cm', 'dm', 'm', 'km', 'ft', 'yd', 'mi',
    // Time
    'ns', 'us', 'µs', 'μs', 'ms', 's', 'sec', 'min', 'hr', 'hrs', 'h',
    // Physics / electrical / chemistry
    'Hz', 'kHz', 'MHz', 'GHz',
    'N', 'kN', 'J', 'kJ', 'cal', 'kcal', 'W', 'kW', 'MW',
    'V', 'mV', 'kV', 'A', 'mA', 'Ω', 'ohm', 'C', 'F', 'mF', 'µF', 'μF',
    'Pa', 'kPa', 'MPa', 'bar', 'atm', 'mmHg', 'torr', 'psi',
    'mol', 'mmol', 'umol', 'µmol', 'μmol', 'mEq',
    'ppm', 'ppb', 'rpm', 'dB',
    // Temperature / angle
    'K', '°C', '°F', 'deg', 'rad',
  };

  /// Inspects [textBeforeSpace] right before a typed Space (or on submit/blur).
  /// Set [inMathMode] to `true` when editing inside existing delimiters so the
  /// replacement stays raw LaTeX without wrapping `$`.
  /// Set [wrapBareNumbers] to `true` to convert standalone numbers like `20`
  /// into `$20$` (ignored when [inMathMode] is `true`).
  static AutoFormatEdit? formatBeforeSpace(
    String textBeforeSpace, {
    bool inMathMode = false,
    bool wrapBareNumbers = false,
  }) {
    if (textBeforeSpace.isEmpty) return null;

    var end = _stripTrailingPunctuation(
      textBeforeSpace,
      inMathMode: inMathMode,
    );
    var chunkStart = _findTokenStart(textBeforeSpace, end);
    final trimmed = _trimUnmatchedWrappers(textBeforeSpace, chunkStart, end);
    chunkStart = trimmed.start;
    end = trimmed.end;
    if (chunkStart >= end) return null;

    final rawChunk = textBeforeSpace.substring(chunkStart, end);
    if (rawChunk.contains('://') || (!inMathMode && rawChunk.contains(r'$'))) {
      return null;
    }

    // Check number + unit pair BEFORE `_formatExpr` so `5 m/s`, `2.5e-3 mg`,
    // `1/2 kg`, and `10^6 Hz` merge cleanly instead of formatting the unit alone.
    if (_isValidUnit(rawChunk)) {
      final prev = _findPreviousToken(textBeforeSpace, chunkStart);
      if (prev != null && _isUnitBaseToken(prev.text)) {
        final merged = _buildNumberUnitLatex(
          _formatUnitBaseLatex(prev.text),
          rawChunk,
          alreadyFormatted: true,
        );
        return (
          start: prev.start,
          end: end,
          replacement: inMathMode ? merged : '\$$merged\$',
        );
      }
    }

    final formatted = _formatExpr(
      rawChunk,
      inMathMode: inMathMode,
      wrapBareNumbers: wrapBareNumbers && !inMathMode,
    );
    if (!formatted.changed) return null;

    // Mixed fraction merge inside the same buffer: `2 2/4 ` -> `$2\frac{2}{4}$`.
    // `2(2/4)` stays multiplication `$2\left(\frac{2}{4}\right)$`.
    if (_numericFraction.hasMatch(formatted.latex)) {
      final prev = _findPreviousToken(textBeforeSpace, chunkStart);
      if (prev != null && _digitsOnly.hasMatch(prev.text)) {
        final merged = '${prev.text}${formatted.latex}';
        return (
          start: prev.start,
          end: end,
          replacement: inMathMode ? merged : '\$$merged\$',
        );
      }
    }

    return (
      start: chunkStart,
      end: end,
      replacement: inMathMode ? formatted.latex : '\$${formatted.latex}\$',
    );
  }

  /// Checks whether a trailing unit token (e.g., ` mg` or ` m/s^-2`) should
  /// merge with an immediately preceding numeric math chip (`$20$`, `$2.5\times10^{-3}$`,
  /// `$\frac{1}{2}$`, `$10^{6}$`) or text segment ending in a number (`Solve 20 `).
  static BoundaryMergeEdit? tryMergeUnitAcrossBoundary({
    required String previousSegmentRaw,
    required bool previousSegmentIsMath,
    required String textBeforeSpace,
  }) {
    var end = _stripTrailingPunctuation(textBeforeSpace, inMathMode: false);
    var chunkStart = _findTokenStart(textBeforeSpace, end);
    final trimmed = _trimUnmatchedWrappers(textBeforeSpace, chunkStart, end);
    chunkStart = trimmed.start;
    end = trimmed.end;
    if (chunkStart >= end) return null;

    final rawUnit = textBeforeSpace.substring(chunkStart, end);
    if (!_isValidUnit(rawUnit)) return null;

    final gap = textBeforeSpace.substring(0, chunkStart);
    if (!_spacesOnly.hasMatch(gap)) return null;

    if (previousSegmentIsMath) {
      final delim = LatexInlineHelper.splitDelimiters(previousSegmentRaw);
      if (delim == null) return null;
      final inner = delim.inner.trim();
      if (!_isFormattedUnitBase(inner)) return null;

      final merged = _buildNumberUnitLatex(
        inner,
        rawUnit,
        alreadyFormatted: true,
      );
      return (
        remainingPreviousText: null,
        mergedMathRaw: '${delim.open}$merged${delim.close}',
        trailingConsumeEnd: end,
      );
    }

    final match = _trailingNumber.firstMatch(previousSegmentRaw);
    if (match == null) return null;
    if (match.start > 0 &&
        !_isSegmentStartBoundary(
          previousSegmentRaw.codeUnitAt(match.start - 1),
        )) {
      return null;
    }
    if ('${match.group(2)!}$gap'.isEmpty) return null;

    final merged = _buildNumberUnitLatex(match.group(1)!, rawUnit);
    return (
      remainingPreviousText: previousSegmentRaw.substring(0, match.start),
      mergedMathRaw: '\$$merged\$',
      trailingConsumeEnd: end,
    );
  }

  /// Checks whether a freshly formatted bare numeric fraction [edit] should
  /// merge with the immediately preceding committed segment
  /// (e.g., `$2$` + ` 2/4 ` -> `$2\frac{2}{4}$`).
  static BoundaryMergeEdit? tryMergeMixedFractionAcrossBoundary({
    required String previousSegmentRaw,
    required bool previousSegmentIsMath,
    required String textBeforeSpace,
    required AutoFormatEdit edit,
  }) {
    if (!edit.replacement.startsWith(r'$') ||
        !edit.replacement.endsWith(r'$') ||
        edit.replacement.length < 3) {
      return null;
    }

    final fractionLatex = edit.replacement.substring(
      1,
      edit.replacement.length - 1,
    );
    if (!_numericFraction.hasMatch(fractionLatex)) return null;

    final gap = textBeforeSpace.substring(0, edit.start);
    if (!_spacesOnly.hasMatch(gap)) return null;

    if (previousSegmentIsMath) {
      if (gap.isEmpty) return null;
      final delim = LatexInlineHelper.splitDelimiters(previousSegmentRaw);
      if (delim == null) return null;
      final whole = delim.inner.trim();
      if (!_digitsOnly.hasMatch(whole)) return null;

      return (
        remainingPreviousText: null,
        mergedMathRaw: '${delim.open}$whole$fractionLatex${delim.close}',
        trailingConsumeEnd: edit.end,
      );
    }

    final match = _trailingNumber.firstMatch(previousSegmentRaw);
    if (match == null || !_digitsOnly.hasMatch(match.group(1)!)) return null;
    if (match.start > 0 &&
        !_isSegmentStartBoundary(
          previousSegmentRaw.codeUnitAt(match.start - 1),
        )) {
      return null;
    }
    if ('${match.group(2)!}$gap'.isEmpty) return null;

    final whole = match.group(1)!;
    return (
      remainingPreviousText: previousSegmentRaw.substring(0, match.start),
      mergedMathRaw: '\$$whole$fractionLatex\$',
      trailingConsumeEnd: edit.end,
    );
  }

  /// Idempotent one-shot formatter for pasted or pre-loaded strings such as
  /// `"20 mg | 10 mg"` -> `"$20\\,\\mathrm{mg}$ | $10\\,\\mathrm{mg}$"`.
  /// Existing delimited math spans are left untouched.
  static String formatAll(String input, {bool wrapBareNumbers = true}) {
    if (input.isEmpty) return input;
    final segments = LatexInlineHelper.tokenize(input);
    final out = StringBuffer();
    for (final seg in segments) {
      if (seg.isMath) {
        out.write(seg.raw);
      } else {
        out.write(
          _formatPlainSegment(seg.raw, wrapBareNumbers: wrapBareNumbers),
        );
      }
    }
    return out.toString();
  }

  /// Idempotent math-mode formatter for committing text inside the chip edit
  /// bar without introducing `$` delimiters (e.g., `10mg/10mg` ->
  /// `\frac{10\,\mathrm{mg}}{10\,\mathrm{mg}}`).
  static String formatMathContent(String input) {
    if (input.isEmpty) return input;
    return _formatTokens(input, inMathMode: true, wrapBareNumbers: false);
  }

  static String _formatPlainSegment(
    String raw, {
    required bool wrapBareNumbers,
  }) => _formatTokens(raw, inMathMode: false, wrapBareNumbers: wrapBareNumbers);

  static String _formatTokens(
    String raw, {
    required bool inMathMode,
    required bool wrapBareNumbers,
  }) {
    final matches = _nonToken.allMatches(raw).toList();
    if (matches.isEmpty) return raw;

    final out = StringBuffer();
    var cursor = 0;
    var i = 0;

    while (i < matches.length) {
      final current = matches[i];
      out.write(raw.substring(cursor, current.start));

      // Look ahead one token across horizontal spaces for `20 mg`, `(20 mg)`,
      // `1/2 kg`, `2.5e-3 mg`, or `2 2/4`.
      if (i + 1 < matches.length) {
        final next = matches[i + 1];
        final gap = raw.substring(current.end, next.start);
        if (_spacesOnly.hasMatch(gap)) {
          final pairSlice = raw.substring(current.start, next.end);
          final pairEdit = formatBeforeSpace(
            pairSlice,
            inMathMode: inMathMode,
            wrapBareNumbers: false,
          );
          if (pairEdit != null &&
              pairEdit.start < current.end - current.start) {
            out.write(pairSlice.substring(0, pairEdit.start));
            out.write(pairEdit.replacement);
            out.write(pairSlice.substring(pairEdit.end));
            cursor = next.end;
            i += 2;
            continue;
          }
        }
      }

      final token = current.group(0)!;
      final edit = formatBeforeSpace(
        token,
        inMathMode: inMathMode,
        wrapBareNumbers: wrapBareNumbers,
      );
      if (edit != null) {
        out.write(token.substring(0, edit.start));
        out.write(edit.replacement);
        out.write(token.substring(edit.end));
      } else {
        out.write(token);
      }

      cursor = current.end;
      i++;
    }

    out.write(raw.substring(cursor));
    return out.toString();
  }

  static int _stripTrailingPunctuation(String s, {required bool inMathMode}) {
    if (inMathMode) return s.length;
    final punct = _trailingPunctuation.firstMatch(s);
    if (punct != null && !s.endsWith(r'\.')) return punct.start;
    return s.length;
  }

  static ({int start, int end}) _trimUnmatchedWrappers(
    String s,
    int start,
    int end,
  ) {
    final openStack = <int>[];
    final unmatchedClosers = <int>{};
    for (var i = start; i < end; i++) {
      final ch = s.codeUnitAt(i);
      if (ch == 0x28 || ch == 0x5B) {
        openStack.add(i);
      } else if (ch == 0x29 || ch == 0x5D) {
        final opener = ch == 0x29 ? 0x28 : 0x5B;
        if (openStack.isNotEmpty && s.codeUnitAt(openStack.last) == opener) {
          openStack.removeLast();
        } else {
          unmatchedClosers.add(i);
        }
      }
    }
    final unmatchedOpeners = openStack.toSet();
    var nextStart = start;
    var nextEnd = end;
    while (nextStart < nextEnd && unmatchedOpeners.contains(nextStart)) {
      nextStart++;
    }
    while (nextEnd > nextStart && unmatchedClosers.contains(nextEnd - 1)) {
      nextEnd--;
    }
    return (start: nextStart, end: nextEnd);
  }

  static bool _isValidUnit(String candidate) {
    final parts = candidate.split('/');
    if (parts.isEmpty || parts.length > 2) return false;
    for (final part in parts) {
      if (part.isEmpty) return false;
      final match = _unitPart.firstMatch(part);
      if (match == null || !_baseUnits.contains(match.group(1))) return false;
    }
    return true;
  }

  static bool _isUnitBaseToken(String token) =>
      _plainNumber.hasMatch(token) ||
      _scientificNotation.hasMatch(token) ||
      _rawNumericFraction.hasMatch(token) ||
      _numericPower.hasMatch(token);

  static bool _isFormattedUnitBase(String inner) =>
      _plainNumber.hasMatch(inner.replaceAll('{,}', ',')) ||
      _formattedScientific.hasMatch(inner) ||
      _numericFraction.hasMatch(inner) ||
      _mixedNumericFraction.hasMatch(inner) ||
      _numericPower.hasMatch(inner);

  static String _formatUnitBaseLatex(String raw) {
    if (_rawNumericFraction.hasMatch(raw)) {
      final parts = raw.split('/');
      return r'\frac{' + parts[0] + '}{' + parts[1] + '}';
    }
    final powIdx = raw.indexOf('^');
    if (powIdx != -1) {
      final base = _formatNumberLatex(raw.substring(0, powIdx));
      final exp = raw.substring(powIdx + 1);
      final braced = exp.startsWith('{') && exp.endsWith('}') ? exp : '{$exp}';
      return '$base^$braced';
    }
    return _formatNumberLatex(raw);
  }

  static String _formatNumberLatex(String raw) {
    final sci = _scientificNotation.firstMatch(raw);
    if (sci != null) {
      return '${_formatNumberLatex(sci.group(1)!)} \\times 10^{${sci.group(2)}}';
    }
    return raw.replaceAll(',', '{,}');
  }

  static String _unitJoiner(String unit) =>
      (unit == '°C' || unit == '°F') ? '' : r'\,';

  static String _buildNumberUnitLatex(
    String rawNumber,
    String unit, {
    bool alreadyFormatted = false,
  }) {
    final numLatex = alreadyFormatted
        ? rawNumber
        : _formatNumberLatex(rawNumber);
    return '$numLatex${_unitJoiner(unit)}${_formatUnitLatex(unit)}';
  }

  static String _formatUnitLatex(String unit) =>
      unit.split('/').map(_formatUnitPart).join('/');

  static String _formatUnitPart(String part) {
    final expIdx = part.indexOf('^');
    final base = expIdx == -1 ? part : part.substring(0, expIdx);
    final exp = expIdx == -1 ? null : part.substring(expIdx + 1);

    final String baseLatex;
    if (base == '°C' || base == '°F') {
      baseLatex = r'^\circ\mathrm{' + base.substring(1) + '}';
    } else if (base == 'Ω' || base == 'ohm') {
      baseLatex = r'\Omega';
    } else if (base.startsWith('µ') || base.startsWith('μ')) {
      final rest = base.substring(1);
      baseLatex = rest.isEmpty ? r'\mu' : r'\mu\mathrm{' + rest + '}';
    } else {
      baseLatex = r'\mathrm{' + base + '}';
    }

    return exp == null ? baseLatex : '$baseLatex^{$exp}';
  }

  static bool _isSegmentStartBoundary(int ch) =>
      ch == 0x20 ||
      ch == 0x09 ||
      ch == 0x0A ||
      ch == 0x0D ||
      ch == 0x28 || // (
      ch == 0x5B || // [
      ch == 0x3B; // ;

  static bool _isEscaped(String s, int index) {
    var backslashes = 0;
    for (var i = index - 1; i >= 0 && s.codeUnitAt(i) == 0x5C; i--) {
      backslashes++;
    }
    return backslashes.isOdd;
  }

  static bool _isAllowedWordShortcut(String word, {required bool inMathMode}) =>
      _wordShortcuts.containsKey(word) &&
      (inMathMode || word == 'pi' || word == 'theta');

  static String _stripLeadingSignOrCoeff(String s) {
    final match = _leadingSignOrCoeff.firstMatch(s);
    return match == null ? s : s.substring(match.end);
  }

  static ({String latex, bool changed}) _formatOperand(
    String input, {
    required bool inMathMode,
  }) {
    final res = _formatExpr(input, inMathMode: inMathMode);
    if (res.changed) return res;
    if (_plainNumber.hasMatch(res.latex)) {
      final numLatex = _formatNumberLatex(res.latex);
      return (latex: numLatex, changed: numLatex != res.latex);
    }
    return res;
  }

  static ({String latex, bool changed}) _formatExpr(
    String input, {
    required bool inMathMode,
    bool wrapBareNumbers = false,
  }) {
    final s = input.trim();
    if (s.isEmpty) return (latex: '', changed: false);

    if (!inMathMode && s.contains('___')) {
      return (latex: s, changed: false);
    }

    // 1. Keyword shortcuts (`pi`, `-pi`, `2pi`, `theta`, `-sqrt(2)`, `2sqrt(3)`).
    final scMatch = _prefixedShortcut.firstMatch(s);
    if (scMatch != null) {
      final prefix = scMatch.group(1)!;
      final word = scMatch.group(2)!;
      if (_isAllowedWordShortcut(word, inMathMode: inMathMode)) {
        return (latex: '$prefix${_wordShortcuts[word]!}', changed: true);
      }
    }

    final fnFormatted = _tryFormatFunction(s, inMathMode: inMathMode);
    if (fnFormatted != null) return fnFormatted;

    // 2. Scientific notation (`2.5e-3` -> `2.5 \times 10^{-3}`), checked
    // before splitting +/- so the exponent sign isn't split.
    final sciMatch = _scientificNotation.firstMatch(s);
    if (sciMatch != null) {
      return (
        latex: '${sciMatch.group(1)} \\times 10^{${sciMatch.group(2)}}',
        changed: true,
      );
    }

    // 3. Percentages (`50%` -> `50\%`).
    final pctMatch = _percentage.firstMatch(s);
    if (pctMatch != null) {
      return (
        latex: '${_formatNumberLatex(pctMatch.group(1)!)}\\%',
        changed: true,
      );
    }

    // 4. Lowest precedence: relations and binary +/-/* (respecting unary signs
    // and scientific notation exponents like `1e-5+2`).
    final splitTerms = _splitTopLevelTerms(s);
    if (splitTerms.length > 1) {
      var anyChanged = false;
      final evaluated =
          <({String text, String latex, bool isOperator, bool changed})>[];

      for (final part in splitTerms) {
        if (part.isOperator) {
          final mapped = _mapOperator(part.text);
          if (mapped != part.text) anyChanged = true;
          evaluated.add((
            text: part.text,
            latex: mapped,
            isOperator: true,
            changed: mapped != part.text,
          ));
        } else {
          final res = _formatOperand(part.text, inMathMode: inMathMode);
          if (res.changed) anyChanged = true;
          evaluated.add((
            text: part.text,
            latex: res.latex,
            isOperator: false,
            changed: res.changed,
          ));
        }
      }

      final isDate = _isoDate.hasMatch(s) || _numericDate.hasMatch(s);
      final allMathTerms = _allTermsAreMath(evaluated, inMathMode: inMathMode);
      final leadingRel = _isLeadingRelationExpr(
        evaluated,
        inMathMode: inMathMode,
      );
      final shouldPromote =
          !isDate &&
          (leadingRel ||
              (allMathTerms &&
                  _shouldPromoteTopLevelTerms(
                    evaluated,
                    wrapBareNumbers: wrapBareNumbers,
                  )));

      if (shouldPromote) {
        final out = StringBuffer();
        var outputDiffers = false;
        for (final item in evaluated) {
          if (item.isOperator && item.text == '*') {
            out.write(r' \times ');
            outputDiffers = true;
          } else {
            if (item.changed) outputDiffers = true;
            out.write(item.latex);
          }
        }
        return (
          latex: out.toString(),
          changed: inMathMode ? (anyChanged || outputDiffers) : true,
        );
      }

      return (latex: s, changed: false);
    }

    // 5. Attached number + pure unit (`10mg`, `2e-3mg`, `10s^-1`, `9.8m/s^-2`,
    // `10mg/kg`). Checked BEFORE fractions so `10mg/kg` and `9.8m/s^2` keep
    // upright inline unit formatting instead of becoming `\frac{10mg}{kg}`.
    final attachedMatch = _attachedNumberAndUnit.firstMatch(s);
    if (attachedMatch != null && _isValidUnit(attachedMatch.group(2)!)) {
      return (
        latex: _buildNumberUnitLatex(
          attachedMatch.group(1)!,
          attachedMatch.group(2)!,
        ),
        changed: true,
      );
    }

    // 6. Single top-level fraction (`2/4`, `10mg/10mg`, `500mg/5mL`, `2x/3`,
    // `-x/2`, `pi/2`, `sqrt(2)/2`, `1,000/500`, `.5/2`, `50%/100%`, `1e6/1e3`).
    final slashes = _findTopLevelChar(s, 0x2F);
    if (slashes.length == 1) {
      final slash = slashes.first;
      final rawNum = s.substring(0, slash);
      final rawDen = s.substring(slash + 1);
      if (rawNum.isNotEmpty &&
          rawDen.isNotEmpty &&
          _isValidFractionOperand(rawNum, inMathMode: inMathMode) &&
          _isValidFractionOperand(rawDen, inMathMode: inMathMode)) {
        final numRes = _formatOperand(
          _stripOneOuterParens(rawNum),
          inMathMode: inMathMode,
        );
        final denRes = _formatOperand(
          _stripOneOuterParens(rawDen),
          inMathMode: inMathMode,
        );
        return (
          latex: r'\frac{' + numRes.latex + '}{' + denRes.latex + '}',
          changed: true,
        );
      }
    }

    // 7. Rightmost top-level superscript / subscript (`2^4`, `x^-6`, `x^(n+1)`).
    final scriptIdx = _findRightmostTopLevelScript(s);
    if (scriptIdx != -1) {
      final op = s[scriptIdx];
      final rawBase = s.substring(0, scriptIdx);
      final rawArg = s.substring(scriptIdx + 1);
      if (rawBase.isNotEmpty && rawArg.isNotEmpty) {
        final baseRes = _formatOperand(rawBase, inMathMode: inMathMode);
        if (_outerBracesWrapWhole(rawArg)) {
          final inner = rawArg.substring(1, rawArg.length - 1);
          final argRes = _formatOperand(inner, inMathMode: inMathMode);
          if (!baseRes.changed && !argRes.changed) {
            return (latex: s, changed: false);
          }
          return (latex: '${baseRes.latex}$op{${argRes.latex}}', changed: true);
        }
        final argRes = _formatOperand(
          _stripOneOuterParens(rawArg),
          inMathMode: inMathMode,
        );
        return (latex: '${baseRes.latex}$op{${argRes.latex}}', changed: true);
      }
    }

    // 8. Standalone numbers (`20`, `1,000` -> `1{,}000`), only when
    // `wrapBareNumbers` is enabled.
    if (wrapBareNumbers && _plainNumber.hasMatch(s)) {
      return (latex: _formatNumberLatex(s), changed: true);
    }

    // 9. Recurse into parenthesized subexpressions (`2(2/4)`, `(1-1)`, `(20)`).
    if (s.contains('(')) {
      return _formatParenthesizedPieces(
        s,
        inMathMode: inMathMode,
        wrapBareNumbers: wrapBareNumbers,
      );
    }

    return (latex: s, changed: false);
  }

  static ({String latex, bool changed})? _tryFormatFunction(
    String s, {
    required bool inMathMode,
  }) {
    final match = _prefixedSqrt.firstMatch(s);
    if (match == null) return null;
    final openIdx = match.end - 1;
    if (!_outerParensWrapWhole(s, openIdx)) return null;
    final prefix = match.group(1)!;
    final inner = s.substring(openIdx + 1, s.length - 1);
    final innerRes = _formatOperand(inner, inMathMode: inMathMode);
    return (latex: '$prefix\\sqrt{${innerRes.latex}}', changed: true);
  }

  static ({String latex, bool changed}) _formatParenthesizedPieces(
    String s, {
    required bool inMathMode,
    required bool wrapBareNumbers,
  }) {
    final out = StringBuffer();
    var anyChanged = false;
    var i = 0;

    while (i < s.length) {
      if (s.codeUnitAt(i) == 0x28) {
        final close = _findMatchingCloseParen(s, i);
        if (close != -1) {
          final inner = s.substring(i + 1, close);
          final res = _formatExpr(
            inner,
            inMathMode: inMathMode,
            wrapBareNumbers: wrapBareNumbers,
          );
          if (res.changed) {
            anyChanged = true;
            final tall =
                res.latex.contains(r'\frac') || res.latex.contains(r'\sqrt');
            out.write(
              tall ? r'\left(' + res.latex + r'\right)' : '(${res.latex})',
            );
          } else {
            out.write('($inner)');
          }
          i = close + 1;
          continue;
        }
      }
      out.write(s[i]);
      i++;
    }

    return (latex: out.toString(), changed: anyChanged);
  }

  static String _mapOperator(String op) => switch (op) {
    '<=' => r'\le ',
    '>=' => r'\ge ',
    '!=' => r'\ne ',
    '+-' => r'\pm ',
    _ => op,
  };

  static bool _isValidMathTerm(String s, {required bool inMathMode}) {
    if (_plainNumber.hasMatch(s)) return true;
    if (_scientificNotation.hasMatch(s)) return true;
    if (_percentage.hasMatch(s)) return true;
    if (_singleLetter.hasMatch(s)) return true;
    if (_signedSingleLetter.hasMatch(s)) return true;
    if (_coeffVar.hasMatch(s)) return true;
    if (_latexCommand.hasMatch(s)) return true;
    if (_signedLatexCommand.hasMatch(s)) return true;
    final scMatch = _prefixedShortcut.firstMatch(s);
    if (scMatch != null &&
        _isAllowedWordShortcut(scMatch.group(2)!, inMathMode: inMathMode)) {
      return true;
    }
    if (s.length >= 2 && _outerParensWrapWhole(s, 0)) return true;
    return false;
  }

  static bool _allTermsAreMath(
    List<({String text, String latex, bool isOperator, bool changed})> items, {
    required bool inMathMode,
  }) {
    if (items.length < 3 || items.first.isOperator || items.last.isOperator) {
      return false;
    }
    for (final item in items) {
      if (!item.isOperator &&
          !item.changed &&
          !_isValidMathTerm(item.text, inMathMode: inMathMode)) {
        return false;
      }
    }
    return true;
  }

  static bool _isLeadingRelationExpr(
    List<({String text, String latex, bool isOperator, bool changed})> items, {
    required bool inMathMode,
  }) {
    if (items.length != 2 || !items[0].isOperator || items[1].isOperator) {
      return false;
    }
    const allowed = {'<=', '>=', '!=', '+-', '<', '>', '='};
    if (!allowed.contains(items[0].text)) return false;
    return items[1].changed ||
        _isValidMathTerm(items[1].text, inMathMode: inMathMode);
  }

  static bool _shouldPromoteTopLevelTerms(
    List<({String text, String latex, bool isOperator, bool changed})> items, {
    required bool wrapBareNumbers,
  }) {
    // Outside bare-number mode (e.g., prose prompts), leave ascending
    // non-negative ranges like `10-20` or `2020-2026` plain while promoting
    // `1-1`, `5-3`, `-1-1`, `1,000-500`, `1+1`, `x=5`, `2*3`, `a-b`, `1+2-3`.
    if (!wrapBareNumbers && _isAscendingRange(items)) {
      return false;
    }
    return true;
  }

  static bool _isAscendingRange(
    List<({String text, String latex, bool isOperator, bool changed})> items,
  ) {
    if (items.length != 3 || !items[1].isOperator || items[1].text != '-') {
      return false;
    }
    final left = items[0].text;
    final right = items[2].text;
    if (left.startsWith('-') || right.startsWith('-')) return false;
    if (!_plainNumber.hasMatch(left) || !_plainNumber.hasMatch(right)) {
      return false;
    }
    final leftVal = double.tryParse(left.replaceAll(',', ''));
    final rightVal = double.tryParse(right.replaceAll(',', ''));
    return leftVal != null && rightVal != null && leftVal < rightVal;
  }

  static bool _isValidFractionOperand(String s, {required bool inMathMode}) {
    if (s.isEmpty) return false;
    if (inMathMode) {
      // Keep inline `\mathrm{...}/\mathrm{...}` units idempotent on commit.
      return !s.contains(r'\mathrm{') && !s.contains(r'\,');
    }

    final stripped = _stripLeadingSignOrCoeff(s);
    if (stripped.isNotEmpty && _outerParensWrapWhole(stripped, 0)) {
      return true;
    }
    if (_tryFormatFunction(s, inMathMode: false) != null) return true;
    if (_plainNumber.hasMatch(s)) return true;
    if (_scientificNotation.hasMatch(s)) return true;
    if (_percentage.hasMatch(s)) return true;

    final attached = _attachedNumberAndUnit.firstMatch(s);
    if (attached != null && _isValidUnit(attached.group(2)!)) return true;

    if (_signedSingleLetter.hasMatch(s)) return true;
    if (_coeffVar.hasMatch(s)) return true;
    if (_signedLatexCommand.hasMatch(s)) return true;

    final scMatch = _prefixedShortcut.firstMatch(s);
    if (scMatch != null &&
        _isAllowedWordShortcut(scMatch.group(2)!, inMathMode: false)) {
      return true;
    }

    if (s.contains('^') || s.contains('_')) return true;
    return false;
  }

  static int _findTokenStart(String s, int end) {
    var i = end - 1;
    while (i >= 0) {
      final ch = s.codeUnitAt(i);
      if (ch == 0x20 || ch == 0x09 || ch == 0x0A || ch == 0x3B) {
        break;
      }
      i--;
    }
    return i + 1;
  }

  static ({int start, String text})? _findPreviousToken(
    String s,
    int chunkStart,
  ) {
    var end = chunkStart;
    if (end == 0 || s.codeUnitAt(end - 1) != 0x20) return null;
    while (end > 0 && s.codeUnitAt(end - 1) == 0x20) {
      end--;
    }
    var start = _findTokenStart(s, end);
    final trimmed = _trimUnmatchedWrappers(s, start, end);
    start = trimmed.start;
    end = trimmed.end;
    if (start >= end) return null;
    return (start: start, text: s.substring(start, end));
  }

  static List<({String text, bool isOperator})> _splitTopLevelTerms(String s) {
    final parts = <({String text, bool isOperator})>[];
    var depth = 0;
    var start = 0;
    var i = 0;

    void flushOperand(int end) {
      if (end > start) {
        parts.add((text: s.substring(start, end), isOperator: false));
      }
    }

    while (i < s.length) {
      final ch = s.codeUnitAt(i);
      if (ch == 0x28 || ch == 0x5B || ch == 0x7B) {
        depth++;
      } else if ((ch == 0x29 || ch == 0x5D || ch == 0x7D) && depth > 0) {
        depth--;
      } else if (depth == 0) {
        if (i + 1 < s.length) {
          final two = s.substring(i, i + 2);
          if (two == '<=' || two == '>=' || two == '!=' || two == '+-') {
            flushOperand(i);
            parts.add((text: two, isOperator: true));
            i += 2;
            start = i;
            continue;
          }
        }
        final isRel = ch == 0x3D || ch == 0x3C || ch == 0x3E;
        final isAddSub =
            (ch == 0x2B || ch == 0x2D) &&
            i > 0 &&
            !_isUnaryPrev(s, i) &&
            !_isScientificExpSign(s, i);
        final isMul =
            ch == 0x2A && i > 0 && i < s.length - 1 && !_isUnaryPrev(s, i);
        if (isRel || isAddSub || isMul) {
          flushOperand(i);
          parts.add((text: s[i], isOperator: true));
          i++;
          start = i;
          continue;
        }
      }
      i++;
    }

    flushOperand(s.length);
    return parts;
  }

  static bool _isScientificExpSign(String s, int index) {
    if (index < 2) return false;
    final prev = s.codeUnitAt(index - 1);
    if (prev != 0x65 && prev != 0x45) return false; // 'e' or 'E'
    final beforeE = s.codeUnitAt(index - 2);
    if (beforeE < 0x30 || beforeE > 0x39) return false;
    var i = index - 2;
    var sawDot = false;
    while (i >= 0) {
      final ch = s.codeUnitAt(i);
      if (ch >= 0x30 && ch <= 0x39) {
        i--;
      } else if (ch == 0x2E && !sawDot) {
        sawDot = true;
        i--;
      } else {
        break;
      }
    }
    return i < 0 || _isUnaryBoundary(s.codeUnitAt(i));
  }

  static bool _isUnaryPrev(String s, int index) =>
      _isUnaryBoundary(s.codeUnitAt(index - 1));

  static bool _isUnaryBoundary(int prev) =>
      prev == 0x5E || // ^
      prev == 0x5F || // _
      prev == 0x2F || // /
      prev == 0x28 || // (
      prev == 0x5B || // [
      prev == 0x7B || // {
      prev == 0x2C || // ,
      prev == 0x3D || // =
      prev == 0x3C || // <
      prev == 0x3E || // >
      prev == 0x21 || // !
      prev == 0x2B || // +
      prev == 0x2D || // -
      prev == 0x2A; // *

  static List<int> _findTopLevelChar(String s, int target) {
    final indices = <int>[];
    var depth = 0;
    for (var i = 0; i < s.length; i++) {
      final ch = s.codeUnitAt(i);
      if (ch == 0x28 || ch == 0x5B || ch == 0x7B) {
        depth++;
      } else if ((ch == 0x29 || ch == 0x5D || ch == 0x7D) && depth > 0) {
        depth--;
      } else if (depth == 0 && ch == target) {
        indices.add(i);
      }
    }
    return indices;
  }

  static int _findRightmostTopLevelScript(String s) {
    var depth = 0;
    for (var i = s.length - 1; i >= 0; i--) {
      final ch = s.codeUnitAt(i);
      if (ch == 0x29 || ch == 0x5D || ch == 0x7D) {
        depth++;
      } else if (ch == 0x28 || ch == 0x5B || ch == 0x7B) {
        if (depth > 0) depth--;
      } else if (depth == 0 && (ch == 0x5E || ch == 0x5F)) {
        return i;
      }
    }
    return -1;
  }

  static bool _outerBracesWrapWhole(String s) {
    if (s.length < 2 || s.codeUnitAt(0) != 0x7B) return false;
    var depth = 0;
    for (var i = 0; i < s.length; i++) {
      final ch = s.codeUnitAt(i);
      if (ch == 0x7B && !_isEscaped(s, i)) {
        depth++;
      } else if (ch == 0x7D && !_isEscaped(s, i)) {
        depth--;
        if (depth == 0) return i == s.length - 1;
      }
    }
    return false;
  }

  static bool _outerParensWrapWhole(String s, int openIndex) {
    if (openIndex >= s.length || s.codeUnitAt(openIndex) != 0x28) return false;
    return _findMatchingCloseParen(s, openIndex) == s.length - 1;
  }

  static String _stripOneOuterParens(String s) {
    if (s.length >= 2 && _outerParensWrapWhole(s, 0)) {
      return s.substring(1, s.length - 1);
    }
    return s;
  }

  static int _findMatchingCloseParen(String s, int openIndex) {
    var depth = 0;
    for (var i = openIndex; i < s.length; i++) {
      final ch = s.codeUnitAt(i);
      if (ch == 0x28) depth++;
      if (ch == 0x29) {
        depth--;
        if (depth == 0) return i;
      }
    }
    return -1;
  }
}
