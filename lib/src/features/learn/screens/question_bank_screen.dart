import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/question_bank_controller.dart';
import 'package:my_reviewer/src/features/learn/ui/question_bank/sliver_question_bank.dart';
import 'package:my_reviewer/src/routes.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';

class QuestionBankScreen extends StatelessWidget {
  const QuestionBankScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isLoading = context.select<QuestionBankController, bool>(
      (c) => c.isLoading,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(t.learn.questionBank.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_outlined),
            tooltip: t.learn.questionBank.addQuestionTooltip,
            onPressed: () => unawaited(_handleAddQuestion(context)),
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : const CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.only(top: 16),
                  sliver: SliverQuestionBank(),
                ),
                SliverToBoxAdapter(child: SizedBox(height: 24)),
              ],
            ),
    );
  }

  Future<void> _handleAddQuestion(BuildContext context) async {
    final controller = context.read<QuestionBankController>();
    final created = await const LearnQuestionCreateRouteData().push<bool>(
      context,
    );
    if (created == true && context.mounted) {
      await controller.reload();
    }
  }
}
