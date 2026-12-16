import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/deck_edit_controller.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_question.dart';
import 'package:my_reviewer/src/features/learn/ui/deck_edit/add_question_flow/select_category_sheet.dart';
import 'package:my_reviewer/src/features/learn/ui/deck_edit/add_question_flow/select_difficulty_sheet.dart';
import 'package:my_reviewer/src/features/learn/ui/deck_edit/add_question_flow/select_question_sheet.dart';

abstract final class AddDeckQuestionFlow {
  static Future<QuizQuestion?> run(
    BuildContext context, {
    required DeckEditController controller,
  }) async {
    if (!controller.hasAvailableQuestionsToAdd || !context.mounted) {
      return null;
    }

    return showModalBottomSheet<QuizQuestion>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _AddDeckQuestionFlowSheet(controller: controller),
    );
  }
}

enum _AddQuestionStep { category, difficulty, question }

class _AddDeckQuestionFlowSheet extends StatefulWidget {
  const _AddDeckQuestionFlowSheet({required this.controller});

  final DeckEditController controller;

  @override
  State<_AddDeckQuestionFlowSheet> createState() =>
      _AddDeckQuestionFlowSheetState();
}

class _AddDeckQuestionFlowSheetState extends State<_AddDeckQuestionFlowSheet> {
  _AddQuestionStep _step = _AddQuestionStep.category;
  ({String? categoryId, String categoryName})? _selectedCategory;
  QuestionDifficulty? _selectedDifficulty;

  void _goBack() {
    setState(() {
      switch (_step) {
        case _AddQuestionStep.category:
          break;
        case _AddQuestionStep.difficulty:
          _step = _AddQuestionStep.category;
        case _AddQuestionStep.question:
          _step = _AddQuestionStep.difficulty;
      }
    });
  }

  void _cancelFlow() {
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isFirstStep = _step == _AddQuestionStep.category;

    return PopScope(
      canPop: isFirstStep,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _goBack();
        }
      },
      child: switch (_step) {
        _AddQuestionStep.category => SelectCategorySheet(
          categories: widget.controller.availableCategories,
          onSelectCategory: (category) {
            setState(() {
              _selectedCategory = category;
              _step = _AddQuestionStep.difficulty;
            });
          },
          onCancel: _cancelFlow,
        ),
        _AddQuestionStep.difficulty => SelectDifficultySheet(
          categoryName: _selectedCategory!.categoryName,
          onBack: _goBack,
          onSelectDifficulty: (difficulty) {
            setState(() {
              _selectedDifficulty = difficulty;
              _step = _AddQuestionStep.question;
            });
          },
          onCancel: _cancelFlow,
        ),
        _AddQuestionStep.question => SelectQuestionSheet(
          categoryName: _selectedCategory!.categoryName,
          difficulty: _selectedDifficulty!,
          questions: widget.controller.unaddedQuestionsFor(
            categoryId: _selectedCategory!.categoryId,
            difficulty: _selectedDifficulty!,
          ),
          onBack: _goBack,
          onConfirm: (question) => Navigator.of(context).pop(question),
          onCancel: _cancelFlow,
        ),
      },
    );
  }
}
