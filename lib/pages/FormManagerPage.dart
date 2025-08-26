import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/form.dart';
import 'package:intl/intl.dart';

// ===== Form Manager Page =====
class FormManagerPage extends StatefulWidget {
  const FormManagerPage({super.key});

  @override
  _FormManagerPageState createState() => _FormManagerPageState();
}

class _FormManagerPageState extends State<FormManagerPage> {
  List<FormModel> forms = [];
  bool _isSearching = false;
  String _searchQuery = "";
  final TextEditingController _searchController = TextEditingController();

  // === APPBAR WITH SEARCH ===
  AppBar appBar() {
    return AppBar(
      title: !_isSearching
          ? const Text(
              'Forms Manager',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            )
          : TextField(
              controller: _searchController,
              autofocus: true,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: 'Search forms...',
                hintStyle: TextStyle(color: Colors.white70),
                border: InputBorder.none,
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.toLowerCase();
                });
              },
            ),
      backgroundColor: Colors.blue,
      elevation: 0.0,
      actions: [
        !_isSearching
            ? IconButton(
                icon: const Icon(Icons.search, color: Colors.white),
                onPressed: () {
                  setState(() {
                    _isSearching = true;
                  });
                },
              )
            : IconButton(
                icon: const Icon(Icons.clear, color: Colors.white),
                onPressed: () {
                  setState(() {
                    _isSearching = false;
                    _searchController.clear();
                    _searchQuery = "";
                  });
                },
              ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return DateFormat('yyyy-MM-dd HH:mm').format(date);
  }

  void _updateFormTimestamp(FormModel form) {
    setState(() {
      form.lastUpdated = DateTime.now();
    });
  }

  // === ADD/EDIT FORM ===
  void _addOrEditForm({FormModel? form, int? index}) {
    final titleController = TextEditingController(text: form?.title);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(form == null ? 'Add Form' : 'Edit Form'),
        content: TextField(
          controller: titleController,
          decoration: const InputDecoration(labelText: 'Form Title'),
        ),
        actions: [
          TextButton(
            child: const Text('Cancel', style: TextStyle(color: Colors.red)),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            child: Text(form == null ? 'Add' : 'Update'),
            onPressed: () {
              final newForm = FormModel(
                title: titleController.text,
                questions: form?.questions ?? [],
              );

              setState(() {
                if (form == null) {
                  forms.add(newForm);
                } else if (index != null) {
                  forms[index] = newForm;
                }
              });

              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  // === ADD/EDIT QUESTION with dynamic type ===
  void _addOrEditQuestion(FormModel form, {Question? question, int? index}) {
    final questionController = TextEditingController(text: question?.text);
    QuestionType selectedType = question?.type ?? QuestionType.radio;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(question == null ? 'Add Question' : 'Edit Question'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: questionController,
                decoration: const InputDecoration(labelText: 'Question Text'),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('Type: '),
                  const SizedBox(width: 12),
                  DropdownButton<QuestionType>(
                    value: selectedType,
                    items: const [
                      DropdownMenuItem(
                        value: QuestionType.text,
                        child: Text('Text'),
                      ),
                      DropdownMenuItem(
                        value: QuestionType.radio,
                        child: Text('Radio'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value == null) return;
                      setDialogState(() => selectedType = value);
                    },
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              child: const Text('Cancel', style: TextStyle(color: Colors.red)),
              onPressed: () => Navigator.pop(context),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
              child: Text(question == null ? 'Add' : 'Update'),
              onPressed: () {
                setState(() {
                  final newQuestion = Question(
                    text: questionController.text,
                    type: selectedType,
                  );

                  if (question == null) {
                    form.questions.add(newQuestion);
                  } else if (index != null) {
                    form.questions[index] = newQuestion;
                  }
                  _updateFormTimestamp(form);
                });

                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  // === DELETE FORM ===
  void _deleteForm(int index) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Form"),
        content: const Text("Are you sure you want to delete this form?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("Delete"),
            onPressed: () {
              setState(() {
                forms.removeAt(index);
              });
              Navigator.pop(ctx);
            },
          ),
        ],
      ),
    );
  }

  // === DELETE QUESTION ===
  void _deleteQuestion(FormModel form, int index) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Question"),
        content: const Text("Are you sure you want to delete this question?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("Delete"),
            onPressed: () {
              setState(() {
                form.questions.removeAt(index);
                _updateFormTimestamp(form);
              });
              Navigator.pop(ctx);
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredForms = forms.where((form) {
      return form.title.toLowerCase().contains(_searchQuery);
    }).toList();

    return Scaffold(
      appBar: appBar(),
      body: filteredForms.isEmpty
          ? const Center(
              child: Text('No forms found',
                  style: TextStyle(fontSize: 18, color: Colors.grey)))
          : ListView.builder(
              itemCount: filteredForms.length,
              itemBuilder: (context, formIndex) {
                final form = filteredForms[formIndex];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ExpansionTile(
                    title: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(form.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text(_formatDate(form.lastUpdated),
                            style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      ],
                    ),
                    children: [
                      ...form.questions.asMap().entries.map((entry) {
                        final qIndex = entry.key;
                        final question = entry.value;
                        return ListTile(
                          title: Text(question.text),
                          subtitle: Text(question.type == QuestionType.radio ? 'Radio' : 'Text'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                  icon: const Icon(Icons.edit, color: Colors.blue),
                                  onPressed: () => _addOrEditQuestion(form,
                                      question: question, index: qIndex)),
                              IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => _deleteQuestion(form, qIndex)),
                            ],
                          ),
                        );
                      }),
                      OverflowBar(
                        children: [
                          TextButton.icon(
                            icon: const Icon(Icons.add, color: Colors.blue),
                            label: const Text("Add Question", style: TextStyle(color: Colors.blue)),
                            onPressed: () => _addOrEditQuestion(form),
                          ),
                          TextButton.icon(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            label: const Text("Edit Form", style: TextStyle(color: Colors.blue)),
                            onPressed: () => _addOrEditForm(form: form, index: formIndex),
                          ),
                          TextButton.icon(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            label: const Text("Delete Form", style: TextStyle(color: Colors.red)),
                            onPressed: () => _deleteForm(formIndex),
                          ),
                        ],
                      )
                    ],
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () => _addOrEditForm(),
      ),
    );
  }
}

// void main() {
//   runApp(const MaterialApp(home: FormManagerPage()));
// }
