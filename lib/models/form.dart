enum QuestionType { radio, text }

class Question {
  final String text;
  final QuestionType type;

  Question({required this.text, this.type = QuestionType.radio});
}

class FormModel {
  final String title;
  final List<Question> questions;
  DateTime lastUpdated;

  FormModel({
    required this.title,
    this.questions = const [],
    DateTime? lastUpdated,
  }) : lastUpdated = lastUpdated ?? DateTime.now();
}