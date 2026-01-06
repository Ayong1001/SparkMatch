import 'package:flutter/material.dart';

class PersonalityTestScreen extends StatefulWidget {
  const PersonalityTestScreen({super.key});

  @override
  State<PersonalityTestScreen> createState() => _PersonalityTestScreenState();
}

class _PersonalityTestScreenState extends State<PersonalityTestScreen> {
  // Simple Big 5 proxy questions
  // Each question maps to a trait and has a direction (+ or -)
  // 1 (Strongly Disagree) to 5 (Strongly Agree)
  
  final Map<String, List<Map<String, dynamic>>> _questions = {
    'Openness': [
      {'text': 'I have a vivid imagination.', 'weight': 1},
      {'text': 'I am not interested in abstract ideas.', 'weight': -1},
    ],
    'Conscientiousness': [
      {'text': 'I get chores done right away.', 'weight': 1},
      {'text': 'I often forget to put things back in their proper place.', 'weight': -1},
    ],
    'Extraversion': [
      {'text': 'I am the life of the party.', 'weight': 1},
      {'text': 'I don\'t talk a lot.', 'weight': -1},
    ],
    'Agreeableness': [
      {'text': 'I sympathize with others\' feelings.', 'weight': 1},
      {'text': 'I am not interested in other people\'s problems.', 'weight': -1},
    ],
    'Neuroticism': [
      {'text': 'I get stressed out easily.', 'weight': 1},
      {'text': 'I am relaxed most of the time.', 'weight': -1},
    ],
  };

  final Map<String, int> _answers = {};
  int _currentQuestionIndex = 0;
  List<Map<String, dynamic>> _flatQuestions = [];

  @override
  void initState() {
    super.initState();
    // Flatten questions for linear flow
    _questions.forEach((trait, questions) {
      for (var q in questions) {
        _flatQuestions.add({...q, 'trait': trait});
      }
    });
  }

  void _submitAnswer(int score) {
    setState(() {
      _answers[_currentQuestionIndex.toString()] = score;
      if (_currentQuestionIndex < _flatQuestions.length - 1) {
        _currentQuestionIndex++;
      } else {
        _finishTest();
      }
    });
  }

  void _finishTest() {
    // Calculate scores
    Map<String, double> scores = {
      'Openness': 0,
      'Conscientiousness': 0,
      'Extraversion': 0,
      'Agreeableness': 0,
      'Neuroticism': 0,
    };

    int questionsPerTrait = 2; // Hardcoded for this simple version

    for (int i = 0; i < _flatQuestions.length; i++) {
      var q = _flatQuestions[i];
      String trait = q['trait'];
      int weight = q['weight'];
      int answer = _answers[i.toString()] ?? 3;

      // Adjust score based on weight (reverse coded items)
      // If weight is 1: 1->1, 5->5
      // If weight is -1: 1->5, 5->1  =>  6 - answer
      int effectiveScore = weight == 1 ? answer : (6 - answer);
      
      scores[trait] = (scores[trait] ?? 0) + effectiveScore;
    }

    // Normalize to 0-1 range roughly, or just pass raw sums.
    // Max score per trait = 5 * 2 = 10. Min = 1 * 2 = 2.
    // Normalized = (Score - Min) / (Max - Min)
    
    Map<String, double> normalizedScores = {};
    scores.forEach((key, value) {
      normalizedScores[key] = (value - 2) / 8.0; // range 0.0 to 1.0
    });

    // Navigate back with results
    Navigator.pop(context, normalizedScores);
  }

  @override
  Widget build(BuildContext context) {
    final q = _flatQuestions[_currentQuestionIndex];
    double progress = (_currentQuestionIndex + 1) / _flatQuestions.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Personality Test'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4.0),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.grey[200],
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.pink),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Question ${_currentQuestionIndex + 1}/${_flatQuestions.length}',
              style: TextStyle(color: Colors.grey[600], fontSize: 16),
            ),
            const SizedBox(height: 24),
            Text(
              q['text'],
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 48),
            _buildOptionButton(5, 'Strongly Agree'),
            _buildOptionButton(4, 'Agree'),
            _buildOptionButton(3, 'Neutral'),
            _buildOptionButton(2, 'Disagree'),
            _buildOptionButton(1, 'Strongly Disagree'),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionButton(int score, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton(
          onPressed: () => _submitAnswer(score),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            side: const BorderSide(color: Colors.pink),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: Text(
            label,
            style: const TextStyle(color: Colors.pink, fontSize: 16),
          ),
        ),
      ),
    );
  }
}
