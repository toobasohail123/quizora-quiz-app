
import 'package:flutter/material.dart';
import 'category_screen.dart';

class ResultScreen extends StatelessWidget {
  final int score;
  final int totalQuestions;

  const ResultScreen({
    super.key,
    required this.score,
    required this.totalQuestions,
  });

  static const Color purple = Color(0xFF6C3BC5);

  @override
  Widget build(BuildContext context) {
    final percentage = totalQuestions == 0
        ? 0
        : ((score / totalQuestions) * 100).round();

    final wrongAnswers = totalQuestions - score;

    String message;
    String subtitle;
    IconData resultIcon;
    Color resultColor;

    if (percentage >= 80) {
      message = 'Excellent!';
      subtitle = 'Amazing work! You are a Quiz Champion.';
      resultIcon = Icons.emoji_events;
      resultColor = Colors.amber;
    } else if (percentage >= 50) {
      message = 'Good Job!';
      subtitle = 'Well done! Keep improving your knowledge.';
      resultIcon = Icons.thumb_up;
      resultColor = Colors.green;
    } else {
      message = 'Keep Practicing!';
      subtitle = 'Do not give up. You can do better next time.';
      resultIcon = Icons.school;
      resultColor = Colors.orange;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz Results'),
        automaticallyImplyLeading: false,
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),

          child: Column(
            children: [
              const SizedBox(height: 15),

              Icon(
                resultIcon,
                size: 85,
                color: resultColor,
              ),

              const SizedBox(height: 15),

              Text(
                message,
                style: const TextStyle(
                  fontSize: 29,
                  fontWeight: FontWeight.bold,
                  color: purple,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  color: Colors.black54,
                ),
              ),

              const SizedBox(height: 30),

              // Circular score indicator

              Container(
                width: 190,
                height: 190,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: purple.withValues(alpha: 0.2),
                    width: 8,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: purple.withValues(alpha: 0.12),
                      blurRadius: 20,
                    ),
                  ],
                ),

                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$percentage%',
                      style: const TextStyle(
                        fontSize: 43,
                        fontWeight: FontWeight.bold,
                        color: purple,
                      ),
                    ),

                    const Text(
                      'Your Score',
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // Score details

              Row(
                children: [
                  Expanded(
                    child: resultCard(
                      Icons.check_circle,
                      'Correct',
                      '$score',
                      Colors.green,
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: resultCard(
                      Icons.cancel,
                      'Incorrect',
                      '$wrongAnswers',
                      Colors.red,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 15),

              resultCard(
                Icons.quiz,
                'Total Questions',
                '$totalQuestions',
                purple,
              ),

              const SizedBox(height: 30),

              // Play again

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CategoryScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text(
                    'Play Again',
                    style: TextStyle(fontSize: 17),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Home button

              SizedBox(
                width: double.infinity,
                height: 55,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.popUntil(
                      context,
                      (route) => route.isFirst,
                    );
                  },
                  icon: const Icon(Icons.home),
                  label: const Text(
                    'Back to Home',
                    style: TextStyle(fontSize: 17),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: purple,
                    side: const BorderSide(color: purple),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget resultCard(
    IconData icon,
    String title,
    String value,
    Color color,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
       // color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),

      child: Row(
        children: [
          Icon(
            icon,
            color: color,
            size: 30,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black54,
                  ),
                ),

                Text(
                  value,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
