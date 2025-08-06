import 'package:flutter/material.dart';

class SatisfactionFormPage extends StatefulWidget {
  @override
  _SatisfactionFormPageState createState() => _SatisfactionFormPageState();
}

class _SatisfactionFormPageState extends State<SatisfactionFormPage> {
  final List<String> satisfactionLevels = [
    'Very Unsatisfied',
    'Unsatisfied',
    'Neutral',
    'Satisfied',
    'Very Satisfied',
  ];

  final List<String> questions = [
    'How satisfied are you with our service?',
    'How satisfied are you with the product quality?',
    'How satisfied are you with the response time?',
    'How satisfied are you with the website usability?',
  ];

  List<int?> selectedIndexes = [];

  @override
  void initState() {
    super.initState();
    selectedIndexes = List.filled(questions.length, null);
  }

  void _submitForm() {
    bool allAnswered = selectedIndexes.every((index) => index != null);

    if (!allAnswered) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please answer all questions.")),
      );
      return;
    }

    // Print or handle answers
    for (int i = 0; i < questions.length; i++) {
      print('${questions[i]} => ${satisfactionLevels[selectedIndexes[i]!]}');
    }

    // Show success dialog
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Thank You!'),
        content: Text('Your responses have been submitted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK'),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Satisfaction Survey'),
      ),
      body: ListView.builder(
        padding: EdgeInsets.all(16),
        itemCount: questions.length + 1,
        itemBuilder: (context, index) {
          if (index == questions.length) {
            return Padding(
              padding: EdgeInsets.only  (top: 20),
              child: ElevatedButton(
                onPressed: _submitForm,
                child: Text('Submit'),
              ),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                questions[index],
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              ...List.generate(satisfactionLevels.length, (i) {
                return RadioListTile<int>(
                  title: Text(satisfactionLevels[i]),
                  value: i,
                  groupValue: selectedIndexes[index],
                  onChanged: (value) {
                    setState(() {
                      selectedIndexes[index] = value;
                    });
                  },
                );
              }),
              Divider(),
            ],
          );
        },
      ),
    );
  }
}
