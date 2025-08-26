import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/form.dart';
import 'package:intl/intl.dart' hide TextDirection; // avoid intl.TextDirection clash
import 'package:translator/translator.dart';

// ===== FormAnswerWidget =====
class FormAnswerWidget extends StatefulWidget {
  final FormModel form;
  final String selectedLanguage; // 'en', 'fr', 'ar'

  const FormAnswerWidget({
    super.key,
    required this.form,
    required this.selectedLanguage,
  });

  @override
  _FormAnswerWidgetState createState() => _FormAnswerWidgetState();
}

class _FormAnswerWidgetState extends State<FormAnswerWidget> {
  final translator = GoogleTranslator();

  final Map<int, int> radioAnswers = {};
  final Map<int, TextEditingController> textControllers = {};

  late final List<String> _baseQuestions;
  late final String _baseTitle;

  late List<String> _shownQuestions;
  late String _shownTitle;
  List<String> _headers = ["Not Satisfied", "Satisfied", "Much Satisfied"];
  bool _isTranslating = false;

  @override
  void initState() {
    super.initState();

    _baseQuestions = widget.form.questions.map((q) => q.text).toList();
    _baseTitle = widget.form.title;

    _shownQuestions = List<String>.from(_baseQuestions);
    _shownTitle = _baseTitle;

    for (int i = 0; i < widget.form.questions.length; i++) {
      if (widget.form.questions[i].type == QuestionType.text) {
        textControllers[i] = TextEditingController();
      }
    }

    if (widget.selectedLanguage != 'en') {
      _translateTo(widget.selectedLanguage);
    }
  }

  @override
  void didUpdateWidget(covariant FormAnswerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedLanguage != widget.selectedLanguage) {
      if (widget.selectedLanguage == 'en') {
        setState(() {
          _shownQuestions = List<String>.from(_baseQuestions);
          _shownTitle = _baseTitle;
          _headers = ["Not Satisfied", "Satisfied", "Much Satisfied"];
        });
      } else {
        _translateTo(widget.selectedLanguage);
      }
    }
  }

  Future<void> _translateTo(String lang) async {
    setState(() => _isTranslating = true);
    try {
      // Force translation from English
      final qTranslations = await Future.wait(
        _baseQuestions.map((t) => translator.translate(t, from: 'en', to: lang)),
      );

      final titleTr = await translator.translate(_baseTitle, from: 'en', to: lang);

      final headersTr = await Future.wait([
        translator.translate("Not Satisfied", from: 'en', to: lang),
        translator.translate("Satisfied", from: 'en', to: lang),
        translator.translate("Much Satisfied", from: 'en', to: lang),
      ]);

      if (!mounted) return;
      setState(() {
        _shownQuestions = qTranslations.map((t) => t.text).toList();
        _shownTitle = titleTr.text;
        _headers = headersTr.map((t) => t.text).toList();
        _isTranslating = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _shownQuestions = List<String>.from(_baseQuestions);
        _shownTitle = _baseTitle;
        _headers = ["Not Satisfied", "Satisfied", "Much Satisfied"];
        _isTranslating = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Translation failed — showing original text.')),
      );
    }
  }

  Widget _buildAnswerTable(int questionIndex) {
    final List<List<int>> table = [
      [0, 1], // Not Satisfied
      [2, 3], // Satisfied
      [4, 5], // Much Satisfied
    ];

    return Row(
      children: List.generate(table.length, (colIndex) {
        return Expanded(
          child: Column(
            children: table[colIndex].map((val) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Radio<int>(
                    value: val,
                    groupValue: radioAnswers[questionIndex],
                    onChanged: (v) {
                      setState(() {
                        radioAnswers[questionIndex] = v!;
                      });
                    },
                  ),
                  Text('$val'),
                ],
              );
            }).toList(),
          ),
        );
      }),
    );
  }

  void _submitForm() {
    setState(() {
      widget.form.lastUpdated = DateTime.now();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Form '${widget.form.title}' submitted!")),
    );
  }

  @override
  void dispose() {
    for (final c in textControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isRTL = widget.selectedLanguage == 'ar';

    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_isTranslating) const LinearProgressIndicator(minHeight: 2),
              const SizedBox(height: 6),
              Text(_shownTitle, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text(DateFormat('yyyy-MM-dd HH:mm').format(widget.form.lastUpdated),
                  style: const TextStyle(fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 12),

              ...widget.form.questions.asMap().entries.map((entry) {
                final idx = entry.key;
                final q = entry.value;
                final text = _shownQuestions[idx];

                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),

                        if (q.type == QuestionType.radio) ...[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: _headers
                                .map((h) => Expanded(
                                      child: Center(child: Text(h, style: const TextStyle(fontWeight: FontWeight.bold))),
                                    ))
                                .toList(),
                          ),
                          const SizedBox(height: 6),
                          _buildAnswerTable(idx),
                        ] else ...[
                          TextField(
                            controller: textControllers[idx],
                            textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
                            decoration: InputDecoration(
                              border: const OutlineInputBorder(),
                              hintText: isRTL ? 'أدخل إجابتك' : 'Type your answer',
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }).toList(),

              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  onPressed: _submitForm,
                  child: Text(isRTL ? "إرسال / تحديث" : "Submit / Update"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ===== Forms list page =====
class FormsListPage extends StatefulWidget {
  const FormsListPage({super.key});
  @override
  State<FormsListPage> createState() => _FormsListPageState();
}

class _FormsListPageState extends State<FormsListPage> {
  String selectedLanguage = 'en';

  final List<FormModel> forms = [
    FormModel(title: "Customer Satisfaction", questions: [
      Question(text: "How satisfied are you with the service?", type: QuestionType.radio),
      Question(text: "Any additional comments?", type: QuestionType.text),
    ]),
    FormModel(title: "Product Feedback", questions: [
      Question(text: "Rate the product quality", type: QuestionType.radio),
      Question(text: "Suggestions for improvement", type: QuestionType.text),
    ]),
  ];

  AppBar appBar() {
    return AppBar(
      title: const Text(
        'Dayem-Team',
        style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
      ),
      backgroundColor: Colors.blue,
      elevation: 0.0,
      actions: [
        DropdownButton<String>(
          value: selectedLanguage,
          underline: const SizedBox(),
          dropdownColor: Colors.blue,
          iconEnabledColor: Colors.white,
          items: const [
            DropdownMenuItem(value: 'en', child: Text("English")),
            DropdownMenuItem(value: 'fr', child: Text("French")),
            DropdownMenuItem(value: 'ar', child: Text("Arabic")),
          ],
          onChanged: (val) {
            if (val == null) return;
            setState(() => selectedLanguage = val);
          },
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isRTL = selectedLanguage == 'ar';
    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: appBar(),
        body: ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: forms.length,
          itemBuilder: (context, index) {
            return FormAnswerWidget(
              form: forms[index],
              selectedLanguage: selectedLanguage,
            );
          },
        ),
      ),
    );
  }
}

// void main() {
//   runApp(const MaterialApp(home: FormsListPage()));
// }
