
import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import '../data/questions.dart';
import 'result_screen.dart';

class QuizScreen extends StatefulWidget {
  final String category;

  const QuizScreen({
    super.key,
    required this.category,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  static const Color purple = Color(0xFF6C3BC5);

  static const int questionTime = 15;

  int currentQuestion = 0;
  int score = 0;
  int remainingSeconds = questionTime;

  int? selectedAnswer;

  Timer? timer;

  bool isTimeUp = false;
  bool isExplanationVisible = false;

  late List<Map<String, dynamic>> questions;

  final Map<int, int> userAnswers = {};
  final Map<int, int> questionTimes = {};
  final Map<int, bool> timedOutQuestions = {};

  @override
  void initState() {
    super.initState();

    final categoryQuestions =
        quizQuestions[widget.category] ??
        quizQuestions['General Knowledge']!;

    questions = List<Map<String, dynamic>>.from(
      categoryQuestions,
    );

    questions.shuffle(Random());

    startTimer();
  }

  void startTimer() {
    timer?.cancel();

    remainingSeconds = questionTime;
    isTimeUp = false;

    timer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }

        if (remainingSeconds > 0) {
          setState(() {
            remainingSeconds--;
          });
        } else {
          timer.cancel();
          handleTimeUp();
        }
      },
    );
  }

  void handleTimeUp() {
    if (selectedAnswer != null) return;

    setState(() {
      isTimeUp = true;
      timedOutQuestions[currentQuestion] = true;
    });

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted && isTimeUp) {
        moveNext();
      }
    });
  }

  void selectAnswer(int index) {
    if (selectedAnswer != null || isTimeUp) return;

    timer?.cancel();

    setState(() {
      selectedAnswer = index;
      userAnswers[currentQuestion] = index;

      questionTimes[currentQuestion] =
          questionTime - remainingSeconds;

      if (index == questions[currentQuestion]['answer']) {
        score++;
      }
    });
  }

  void moveNext() {
    timer?.cancel();

    if (currentQuestion < questions.length - 1) {
      setState(() {
        currentQuestion++;
        selectedAnswer = userAnswers[currentQuestion];

        isTimeUp =
            timedOutQuestions[currentQuestion] ?? false;

        isExplanationVisible = false;

        if (selectedAnswer == null && !isTimeUp) {
          startTimer();
        } else {
          remainingSeconds =
              questionTime -
              (questionTimes[currentQuestion] ?? questionTime);
        }
      });
    } else {
      finishQuiz();
    }
  }

  void movePrevious() {
    if (currentQuestion == 0) return;

    timer?.cancel();

    setState(() {
      currentQuestion--;

      selectedAnswer = userAnswers[currentQuestion];

      isTimeUp =
          timedOutQuestions[currentQuestion] ?? false;

      isExplanationVisible = false;

      if (selectedAnswer == null && !isTimeUp) {
        startTimer();
      } else {
        remainingSeconds =
            questionTime -
            (questionTimes[currentQuestion] ?? questionTime);
      }
    });
  }

  void finishQuiz() {
    timer?.cancel();

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ResultScreen(
          score: score,
          totalQuestions: questions.length,
        ),
      ),
    );
  }

  void restartQuiz() {
    timer?.cancel();

    setState(() {
      currentQuestion = 0;
      score = 0;
      selectedAnswer = null;

      userAnswers.clear();
      questionTimes.clear();
      timedOutQuestions.clear();

      questions.shuffle(Random());

      isTimeUp = false;
      isExplanationVisible = false;
    });

    startTimer();
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final question = questions[currentQuestion];

    final options = question['options'] as List<String>;

    final correctAnswer = question['answer'] as int;

    final answered = selectedAnswer != null || isTimeUp;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category),
        actions: [
          IconButton(
            tooltip: 'Restart Quiz',
            icon: const Icon(Icons.refresh),
            onPressed: restartQuiz,
          ),
        ],
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              // Score and timer

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  scoreCard(
                    Icons.emoji_events,
                    'Score',
                    '$score',
                  ),

                  scoreCard(
                    Icons.timer,
                    'Time',
                    '${remainingSeconds}s',
                  ),
                ],
              ),

              const SizedBox(height: 25),

              // Question counter

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Question ${currentQuestion + 1}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: purple,
                    ),
                  ),

                  Text(
                    '${questions.length} Questions',
                    style: const TextStyle(
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Progress bar

              ClipRRect(
                borderRadius: BorderRadius.circular(20),

                child: LinearProgressIndicator(
                  value:
                      (currentQuestion + 1) / questions.length,
                  minHeight: 9,
                  color: purple,
                  backgroundColor: Colors.purple.shade100,
                ),
              ),

              const SizedBox(height: 30),

              // Timer progress

              ClipRRect(
                borderRadius: BorderRadius.circular(20),

                child: LinearProgressIndicator(
                  value: remainingSeconds / questionTime,
                  minHeight: 7,
                  color: remainingSeconds <= 5
                      ? Colors.red
                      : purple,
                  backgroundColor: Colors.grey.shade200,
                ),
              ),

              const SizedBox(height: 30),

              // Question card

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),

                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.purple.withValues(alpha: 0.08),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),

                child: Text(
                  question['question'],
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(height: 25),

              const Text(
                'Choose Your Answer',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 15),

              // Answer options

              ...List.generate(options.length, (index) {
                final isCorrect = index == correctAnswer;

                final isSelected = selectedAnswer == index;

                Color background = Colors.white;
                Color foreground = Colors.black87;
                Color border = purple;

                if (answered) {
                  if (isCorrect) {
                    background = Colors.green.shade600;
                    foreground = Colors.white;
                    border = Colors.green;
                  } else if (isSelected) {
                    background = Colors.red.shade600;
                    foreground = Colors.white;
                    border = Colors.red;
                  }
                }

                return Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 13),

                  child: OutlinedButton(
                    onPressed: answered
                        ? null
                        : () => selectAnswer(index),

                    style: OutlinedButton.styleFrom(
                      backgroundColor: background,
                      foregroundColor: foreground,
                      disabledForegroundColor: foreground,
                      side: BorderSide(color: border),
                      padding: const EdgeInsets.all(18),

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),

                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            options[index],
                            style: const TextStyle(
                              fontSize: 16,
                            ),
                          ),
                        ),

                        if (answered && isCorrect)
                          const Icon(Icons.check_circle),

                        if (isSelected && !isCorrect)
                          const Icon(Icons.cancel),
                      ],
                    ),
                  ),
                );
              }),

              const SizedBox(height: 10),

              // Feedback and explanation

              if (answered)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(15),

                  decoration: BoxDecoration(
                    color: isTimeUp
                        ? Colors.orange.shade50
                        : selectedAnswer == correctAnswer
                            ? Colors.green.shade50
                            : Colors.red.shade50,

                    borderRadius: BorderRadius.circular(14),
                  ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      Text(
                        isTimeUp
                            ? 'Time is up!'
                            : selectedAnswer == correctAnswer
                                ? 'Correct Answer! 🎉'
                                : 'Wrong Answer!',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                          color: isTimeUp
                              ? Colors.orange.shade800
                              : selectedAnswer == correctAnswer
                                  ? Colors.green.shade800
                                  : Colors.red.shade800,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        'Correct answer: ${options[correctAnswer]}',
                      ),

                      if (question['explanation'] != null) ...[
                        const SizedBox(height: 8),

                        Text(
                          question['explanation'],
                          style: const TextStyle(
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

              const SizedBox(height: 25),

              // Previous and Next buttons

              Row(
                children: [
                  if (currentQuestion > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: movePrevious,
                        child: const Text('Previous'),
                      ),
                    ),

                  if (currentQuestion > 0)
                    const SizedBox(width: 12),

                  Expanded(
                    child: ElevatedButton(
                      onPressed: answered ? moveNext : null,

                      child: Text(
                        currentQuestion == questions.length - 1
                            ? 'Finish Quiz'
                            : 'Next Question',
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 15),

              Center(
                child: TextButton.icon(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Restart Quiz?'),
                        content: const Text(
                          'Your current score will be reset.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () =>
                                Navigator.pop(context),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                              restartQuiz();
                            },
                            child: const Text('Restart'),
                          ),
                        ],
                      ),
                    );
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Restart Quiz'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget scoreCard(
    IconData icon,
    String title,
    String value,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 12,
      ),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),

      child: Row(
        children: [
          Icon(icon, color: purple),

          const SizedBox(width: 8),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.black54,
                ),
              ),

              Text(
                value,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: purple,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
