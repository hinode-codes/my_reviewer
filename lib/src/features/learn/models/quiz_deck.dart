// lib/src/features/learn/models/quiz_deck.dart
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';

class DeckCover {
  const DeckCover({required this.kind, required this.reference});

  final DeckCoverKind kind;

  /// Icon key when [kind] is [DeckCoverKind.icon], or app-relative file path
  /// when [kind] is [DeckCoverKind.image].
  final String reference;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DeckCover &&
          runtimeType == other.runtimeType &&
          kind == other.kind &&
          reference == other.reference;

  @override
  int get hashCode => Object.hash(kind, reference);
}

class QuizDeck {
  const QuizDeck({
    required this.id,
    required this.name,
    this.description,
    required this.origin,
    required this.createdAt,
    required this.updatedAt,
    this.cover,
  });

  final String id;
  final String name;
  final String? description;
  final DeckOrigin origin;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DeckCover? cover;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QuizDeck &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          description == other.description &&
          origin == other.origin &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt &&
          cover == other.cover;

  @override
  int get hashCode =>
      Object.hash(id, name, description, origin, createdAt, updatedAt, cover);
}

class DeckSummary {
  const DeckSummary({
    required this.deck,
    required this.questionCount,
    this.lastAttemptAt,
  });

  final QuizDeck deck;
  final int questionCount;
  final DateTime? lastAttemptAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DeckSummary &&
          runtimeType == other.runtimeType &&
          deck == other.deck &&
          questionCount == other.questionCount &&
          lastAttemptAt == other.lastAttemptAt;

  @override
  int get hashCode => Object.hash(deck, questionCount, lastAttemptAt);
}
