
import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await AppSettings.load();

  runApp(const QuizMasterApp());
}

// ======================================================
// APP SETTINGS AND THEME
// ======================================================

class AppSettings {
  static final ValueNotifier<bool> darkMode =
      ValueNotifier<bool>(false);

  static bool notifications = true;
  static bool sound = true;
  static String? profilePhotoBase64;

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();

    darkMode.value = prefs.getBool('dark_mode') ?? false;
    notifications = prefs.getBool('notifications') ?? true;
    sound = prefs.getBool('sound') ?? true;
    profilePhotoBase64 = prefs.getString('profile_photo');
  }

  static Future<void> setDarkMode(bool value) async {
    darkMode.value = value;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode', value);
  }

  static Future<void> setNotifications(bool value) async {
    notifications = value;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications', value);
  }

  static Future<void> setSound(bool value) async {
    sound = value;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('sound', value);
  }

  static Future<void> setProfilePhoto(String? photoBase64) async {
    profilePhotoBase64 = photoBase64;

    final prefs = await SharedPreferences.getInstance();
    if (photoBase64 == null) {
      await prefs.remove('profile_photo');
    } else {
      await prefs.setString('profile_photo', photoBase64);
    }
  }
}

// ======================================================
// QUIZ HISTORY STORAGE
// ======================================================

class HistoryService {
  static const String historyKey = 'quiz_history';

  static Future<List<Map<String, dynamic>>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(historyKey);

    if (data == null) return [];

    try {
      final decoded = jsonDecode(data) as List;

      return decoded
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveResult({
    required String category,
    required int score,
    required int total,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final history = await getHistory();

    history.insert(0, {
      'category': category,
      'score': score,
      'total': total,
      'percentage': total == 0 ? 0 : (score * 100 / total).round(),
      'date': DateTime.now().toIso8601String(),
    });

    await prefs.setString(historyKey, jsonEncode(history));
  }

  static Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(historyKey);
  }
}

// ======================================================
// QUESTIONS DATABASE
// ======================================================

final Map<String, List<Map<String, dynamic>>> questions = {
  'General Knowledge': [
    {
      'question': 'What is the capital of Pakistan?',
      'options': ['Lahore', 'Karachi', 'Islamabad', 'Quetta'],
      'answer': 2,
    },
    {
      'question': 'How many days are there in a week?',
      'options': ['5', '6', '7', '8'],
      'answer': 2,
    },
    {
      'question': 'Which is the largest ocean?',
      'options': ['Atlantic', 'Indian', 'Arctic', 'Pacific'],
      'answer': 3,
    },
    {
      'question': 'Which planet do we live on?',
      'options': ['Mars', 'Earth', 'Venus', 'Jupiter'],
      'answer': 1,
    },
  ],

  'Science': [
    {
      'question': 'Which planet is known as the Red Planet?',
      'options': ['Earth', 'Mars', 'Jupiter', 'Venus'],
      'answer': 1,
    },
    {
      'question': 'Which gas do plants absorb?',
      'options': ['Oxygen', 'Nitrogen', 'Carbon dioxide', 'Hydrogen'],
      'answer': 2,
    },
    {
      'question': 'What is the chemical formula of water?',
      'options': ['CO2', 'H2O', 'O2', 'NaCl'],
      'answer': 1,
    },
    {
      'question': 'Which organ pumps blood?',
      'options': ['Brain', 'Lungs', 'Heart', 'Kidney'],
      'answer': 2,
    },
  ],

  'Computer': [
    {
      'question': 'Which language is used by Flutter?',
      'options': ['Java', 'Python', 'Dart', 'C++'],
      'answer': 2,
    },
    {
      'question': 'What does CPU stand for?',
      'options': [
        'Central Processing Unit',
        'Computer Personal Unit',
        'Central Program Utility',
        'Control Processing User'
      ],
      'answer': 0,
    },
    {
      'question': 'Which device is used for typing?',
      'options': ['Mouse', 'Monitor', 'Keyboard', 'Printer'],
      'answer': 2,
    },
    {
      'question': 'What does RAM stand for?',
      'options': [
        'Read Access Memory',
        'Random Access Memory',
        'Run Access Memory',
        'Rapid Action Machine'
      ],
      'answer': 1,
    },
  ],

  'Mathematics': [
    {
      'question': 'What is 10 × 5?',
      'options': ['40', '45', '50', '55'],
      'answer': 2,
    },
    {
      'question': 'What is 100 ÷ 10?',
      'options': ['5', '10', '15', '20'],
      'answer': 1,
    },
    {
      'question': 'What is 12 + 8?',
      'options': ['18', '20', '22', '24'],
      'answer': 1,
    },
    {
      'question': 'What is the square of 6?',
      'options': ['12', '24', '30', '36'],
      'answer': 3,
    },
  ],

  'History': [
    {
      'question': 'When did Pakistan become independent?',
      'options': ['1940', '1945', '1947', '1950'],
      'answer': 2,
    },
    {
      'question': 'Who was the founder of Pakistan?',
      'options': [
        'Allama Iqbal',
        'Quaid-e-Azam',
        'Liaquat Ali Khan',
        'Sir Syed Ahmad Khan'
      ],
      'answer': 1,
    },
    {
      'question': 'The pyramids are found in which country?',
      'options': ['Pakistan', 'Egypt', 'China', 'Turkey'],
      'answer': 1,
    },
    {
      'question': 'Who was the first man on the Moon?',
      'options': [
        'Neil Armstrong',
        'Yuri Gagarin',
        'Buzz Aldrin',
        'John Glenn'
      ],
      'answer': 0,
    },
  ],

  'Sports': [
    {
      'question': 'How many players are in a cricket team?',
      'options': ['9', '10', '11', '12'],
      'answer': 2,
    },
    {
      'question': 'Which sport uses a football?',
      'options': ['Tennis', 'Football', 'Hockey', 'Badminton'],
      'answer': 1,
    },
    {
      'question': 'How many rings are in the Olympic symbol?',
      'options': ['3', '4', '5', '6'],
      'answer': 2,
    },
    {
      'question': 'Which sport uses a racket?',
      'options': ['Cricket', 'Tennis', 'Football', 'Swimming'],
      'answer': 1,
    },
  ],
};

// ======================================================
// MAIN APP
// ======================================================

class QuizMasterApp extends StatelessWidget {
  const QuizMasterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: AppSettings.darkMode,
      builder: (context, isDark, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Quiz Master',
          themeMode: isDark ? ThemeMode.dark : ThemeMode.light,

          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF6C3BC5),
              brightness: Brightness.light,
            ),
            scaffoldBackgroundColor: const Color(0xFFF8F6FF),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF6C3BC5),
              foregroundColor: Colors.white,
              centerTitle: true,
            ),
          ),

          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF9B75E8),
              brightness: Brightness.dark,
            ),
            scaffoldBackgroundColor: const Color(0xFF121212),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF292039),
              foregroundColor: Colors.white,
              centerTitle: true,
            ),
            cardTheme: const CardThemeData(
              color: Color(0xFF242424),
            ),
          ),

          home: const SplashScreen(),
        );
      },
    );
  }
}

// ======================================================
// 3 SECOND SPLASH SCREEN
// ======================================================

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const HomeScreen(),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF6C3BC5),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(25),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.quiz,
                size: 75,
                color: Color(0xFF6C3BC5),
              ),
            ),
            const SizedBox(height: 25),
            const Text(
              'QUIZ MASTER',
              style: TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Learn • Play • Improve',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 35),
            const CircularProgressIndicator(
              color: Colors.white,
            ),
          ],
        ),
      ),
    );
  }
}

// ======================================================
// HOME SCREEN
// ======================================================


class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz Master'),
        actions: [
          IconButton(
            tooltip: 'Profile',
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ProfileScreen(),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SettingsScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Hello, Tooba! 👋',
              style: TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Ready to test your knowledge?',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 25),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: const Color(0xFF6C3BC5),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.emoji_events,
                    color: Colors.white,
                    size: 40,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Challenge Yourself!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Choose a category and start your quiz.',
                    style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF6C3BC5),
                        padding: const EdgeInsets.all(14),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const CategoryScreen(),
                          ),
                        );
                      },
                      child: const Text('Start Quiz'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ======================================================
// CATEGORY SCREEN
// ======================================================

class CategoryScreen extends StatelessWidget {
  const CategoryScreen({super.key});

  final List<Map<String, dynamic>> categories = const [
    {'name': 'General Knowledge', 'icon': Icons.public},
    {'name': 'Science', 'icon': Icons.science},
    {'name': 'Computer', 'icon': Icons.computer},
    {'name': 'Mathematics', 'icon': Icons.calculate},
    {'name': 'History', 'icon': Icons.history_edu},
    {'name': 'Sports', 'icon': Icons.sports_cricket},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Choose Category')),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: categories.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 1.1,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemBuilder: (context, index) {
          final category = categories[index];

          return Card(
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => QuizScreen(
                      category: category['name'] as String,
                    ),
                  ),
                );
              },
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    category['icon'] as IconData,
                    size: 45,
                    color: const Color(0xFF8B5CF6),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: Text(
                      category['name'] as String,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ======================================================
// QUIZ SCREEN
// ======================================================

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
  late List<Map<String, dynamic>> quizQuestions;
  late List<int?> answers;

  int currentQuestion = 0;
  int remainingSeconds = 15;
  bool timedOut = false;
  Timer? timer;

  @override
  void initState() {
    super.initState();

    quizQuestions = List<Map<String, dynamic>>.from(
      questions[widget.category]!,
    );

    quizQuestions.shuffle(Random());

    answers = List<int?>.filled(quizQuestions.length, null);

    startTimer();
  }

  void startTimer() {
    timer?.cancel();

    remainingSeconds = 15;
    timedOut = false;

    if (answers[currentQuestion] != null) return;

    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }

      if (remainingSeconds <= 1) {
        t.cancel();

        setState(() {
          remainingSeconds = 0;
          timedOut = true;
        });
      } else {
        setState(() {
          remainingSeconds--;
        });
      }
    });
  }

  void selectAnswer(int index) {
    if (answers[currentQuestion] != null || timedOut) return;

    timer?.cancel();

    setState(() {
      answers[currentQuestion] = index;
    });
  }

  void nextQuestion() {
    if (currentQuestion < quizQuestions.length - 1) {
      setState(() {
        currentQuestion++;
        startTimer();
      });
    } else {
      finishQuiz();
    }
  }

  void previousQuestion() {
    if (currentQuestion > 0) {
      setState(() {
        currentQuestion--;
        startTimer();
      });
    }
  }

  void finishQuiz() {
    timer?.cancel();

    int score = 0;

    for (int i = 0; i < quizQuestions.length; i++) {
      if (answers[i] == quizQuestions[i]['answer']) {
        score++;
      }
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ResultScreen(
          category: widget.category,
          score: score,
          total: quizQuestions.length,
        ),
      ),
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final question = quizQuestions[currentQuestion];
    final options = question['options'] as List<String>;
    final correctAnswer = question['answer'] as int;
    final selectedAnswer = answers[currentQuestion];

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category),
      ),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Question ${currentQuestion + 1} of ${quizQuestions.length}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),

            const SizedBox(height: 12),

            LinearProgressIndicator(
              value: (currentQuestion + 1) / quizQuestions.length,
              minHeight: 8,
              backgroundColor: Colors.grey.shade300,
              color: const Color(0xFF8B5CF6),
            ),

            const SizedBox(height: 22),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Time remaining',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  '$remainingSeconds sec',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: remainingSeconds <= 5 ? Colors.red : null,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            LinearProgressIndicator(
              value: remainingSeconds / 15,
              minHeight: 8,
              color: remainingSeconds <= 5 ? Colors.red : Colors.green,
            ),

            const SizedBox(height: 30),

            Text(
              question['question'] as String,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 22),

            ...List.generate(options.length, (index) {
              Color? tileColor;

              if (selectedAnswer != null) {
                if (index == correctAnswer) {
                  tileColor = Colors.green.withValues(alpha: 0.20);
                } else if (index == selectedAnswer) {
                  tileColor = Colors.red.withValues(alpha: 0.20);
                }
              }

              return Card(
                color: tileColor,
                child: ListTile(
                  onTap: () => selectAnswer(index),
                  leading: CircleAvatar(
                    backgroundColor: const Color(0xFF6C3BC5),
                    foregroundColor: Colors.white,
                    child: Text(String.fromCharCode(65 + index)),
                  ),
                  title: Text(options[index]),
                  trailing: selectedAnswer != null &&
                          index == correctAnswer
                      ? const Icon(Icons.check_circle, color: Colors.green)
                      : selectedAnswer == index
                          ? const Icon(Icons.cancel, color: Colors.red)
                          : null,
                ),
              );
            }),

            if (timedOut)
              const Padding(
                padding: EdgeInsets.all(8),
                child: Text(
                  'Time is up! Move to the next question.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

            const Spacer(),

            Row(
              children: [
                if (currentQuestion > 0)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: previousQuestion,
                      child: const Text('Previous'),
                    ),
                  ),

                if (currentQuestion > 0)
                  const SizedBox(width: 10),

                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6C3BC5),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.all(14),
                    ),
                    onPressed: selectedAnswer != null || timedOut
                        ? nextQuestion
                        : null,
                    child: Text(
                      currentQuestion == quizQuestions.length - 1
                          ? 'Finish Quiz'
                          : 'Next',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ======================================================
// RESULT SCREEN
// ======================================================

class ResultScreen extends StatefulWidget {
  final String category;
  final int score;
  final int total;

  const ResultScreen({
    super.key,
    required this.category,
    required this.score,
    required this.total,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  @override
  void initState() {
    super.initState();

    HistoryService.saveResult(
      category: widget.category,
      score: widget.score,
      total: widget.total,
    );
  }

  @override
  Widget build(BuildContext context) {
    final percentage = widget.total == 0
        ? 0
        : (widget.score * 100 / widget.total).round();

    final wrong = widget.total - widget.score;

    final message = percentage >= 80
        ? 'Excellent Work!'
        : percentage >= 50
            ? 'Good Job!'
            : 'Keep Practicing!';

    final resultIcon = percentage >= 80
        ? Icons.emoji_events
        : percentage >= 50
            ? Icons.thumb_up
            : Icons.school;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz Result'),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 15),

            Icon(
              resultIcon,
              size: 80,
              color: const Color(0xFF8B5CF6),
            ),

            const SizedBox(height: 15),

            Text(
              message,
              style: const TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(widget.category),

            const SizedBox(height: 25),

            Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFF8B5CF6),
                  width: 9,
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$percentage%',
                      style: const TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF8B5CF6),
                      ),
                    ),
                    const Text('Your Score'),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            Row(
              children: [
                Expanded(
                  child: resultCard(
                    'Correct',
                    '${widget.score}',
                    Colors.green,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: resultCard(
                    'Wrong',
                    '$wrong',
                    Colors.red,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: resultCard(
                    'Total',
                    '${widget.total}',
                    Colors.deepPurple,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C3BC5),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(15),
                ),
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CategoryScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Play Again'),
              ),
            ),

            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const HistoryScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.history),
                label: const Text('View Quiz History'),
              ),
            ),

            TextButton.icon(
              onPressed: () {
                Navigator.popUntil(context, (route) => route.isFirst);
              },
              icon: const Icon(Icons.home),
              label: const Text('Back to Home'),
            ),
          ],
        ),
      ),
    );
  }

  Widget resultCard(String title, String value, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 5),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 5),
            Text(title),
          ],
        ),
      ),
    );
  }
}

// ======================================================
// HISTORY SCREEN
// ======================================================

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Map<String, dynamic>> history = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadHistory();
  }

  Future<void> loadHistory() async {
    final data = await HistoryService.getHistory();

    if (!mounted) return;

    setState(() {
      history = data;
      loading = false;
    });
  }

  Future<void> deleteHistory() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete History?'),
        content: const Text('Delete all saved quiz results?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await HistoryService.clearHistory();
      await loadHistory();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz History'),
        actions: [
          if (history.isNotEmpty)
            IconButton(
              onPressed: deleteHistory,
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : history.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.history, size: 75, color: Colors.deepPurple),
                      SizedBox(height: 15),
                      Text(
                        'No Quiz History Yet!',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text('Complete a quiz to see your results.'),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(15),
                  itemCount: history.length,
                  itemBuilder: (context, index) {
                    final item = history[index];

                    final date = DateTime.tryParse(
                      item['date']?.toString() ?? '',
                    );

                    final score = item['score'] as int? ?? 0;
                    final total = item['total'] as int? ?? 0;
                    final percentage = item['percentage'] as int? ?? 0;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Color(0xFFEDE4FF),
                          child: Icon(
                            Icons.quiz,
                            color: Color(0xFF6C3BC5),
                          ),
                        ),
                        title: Text(
                          item['category']?.toString() ?? 'Quiz',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          'Score: $score / $total\n'
                          'Date: ${date == null ? 'Unknown' : '${date.day}/${date.month}/${date.year}'}',
                        ),
                        trailing: Text(
                          '$percentage%',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                            color: percentage >= 50
                                ? Colors.green
                                : Colors.red,
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}

// ======================================================
// PROFILE SCREEN
// ======================================================

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  List<Map<String, dynamic>> history = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    final data = await HistoryService.getHistory();

    if (!mounted) return;

    setState(() {
      history = data;
      loading = false;
    });
  }

  Future<void> _pickProfilePhoto() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 75,
        maxWidth: 600,
      );

      if (pickedFile == null) return;

      final bytes = await pickedFile.readAsBytes();
      await AppSettings.setProfilePhoto(base64Encode(bytes));

      if (!mounted) return;
      setState(() {});

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile photo updated!')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not select photo: $error')),
      );
    }
  }

  Future<void> _removeProfilePhoto() async {
    await AppSettings.setProfilePhoto(null);
    if (!mounted) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final total = history.length;

    final sum = history.fold<int>(
      0,
      (value, item) => value + (item['percentage'] as int? ?? 0),
    );

    final average = total == 0 ? 0 : (sum / total).round();

    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: loadProfile,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const SizedBox(height: 15),

                  CircleAvatar(
                    radius: 58,
                    backgroundColor: const Color(0xFF6C3BC5),
                    backgroundImage: AppSettings.profilePhotoBase64 == null
                        ? null
                        : MemoryImage(
                            base64Decode(AppSettings.profilePhotoBase64!),
                          ),
                    child: AppSettings.profilePhotoBase64 == null
                        ? const Icon(
                            Icons.person,
                            size: 65,
                            color: Colors.white,
                          )
                        : null,
                  ),

                  const SizedBox(height: 8),

                  TextButton.icon(
                    onPressed: _pickProfilePhoto,
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Change Profile Photo'),
                  ),

                  if (AppSettings.profilePhotoBase64 != null)
                    TextButton(
                      onPressed: _removeProfilePhoto,
                      child: const Text('Remove Photo'),
                    ),

                  const SizedBox(height: 15),

                  const Center(
                    child: Text(
                      'Tooba',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const Center(
                    child: Text('Quiz Master Member'),
                  ),

                  const SizedBox(height: 30),

                  Row(
                    children: [
                      Expanded(
                        child: profileStat(
                          'Total Quizzes',
                          '$total',
                          Icons.quiz,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: profileStat(
                          'Average Score',
                          '$average%',
                          Icons.trending_up,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.history),
                      title: const Text('Quiz History'),
                      trailing: const Icon(Icons.arrow_forward_ios),
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const HistoryScreen(),
                          ),
                        );
                        loadProfile();
                      },
                    ),
                  ),

                  const SizedBox(height: 25),

                  const Center(
                    child: Text('Made with ❤️ for Tooba'),
                  ),
                ],
              ),
            ),
    );
  }

  Widget profileStat(String title, String value, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Icon(
              icon,
              size: 32,
              color: const Color(0xFF8B5CF6),
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(title, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

// ======================================================
// SETTINGS SCREEN
// ======================================================

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'General Settings',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          Card(
            child: SwitchListTile(
              secondary: const Icon(Icons.notifications),
              title: const Text('Notifications'),
              subtitle: const Text('Enable or disable notifications'),
              value: AppSettings.notifications,
              onChanged: (value) async {
                await AppSettings.setNotifications(value);
                setState(() {});
              },
            ),
          ),

          Card(
            child: SwitchListTile(
              secondary: const Icon(Icons.volume_up),
              title: const Text('Sound'),
              subtitle: const Text('Enable or disable quiz sounds'),
              value: AppSettings.sound,
              onChanged: (value) async {
                await AppSettings.setSound(value);
                setState(() {});
              },
            ),
          ),

          Card(
            child: ValueListenableBuilder<bool>(
              valueListenable: AppSettings.darkMode,
              builder: (context, isDark, child) {
                return SwitchListTile(
                  secondary: Icon(
                    isDark ? Icons.dark_mode : Icons.light_mode,
                  ),
                  title: const Text('Dark Mode'),
                  subtitle: Text(
                    isDark ? 'Dark theme is ON' : 'Light theme is ON',
                  ),
                  value: isDark,
                  onChanged: (value) {
                    AppSettings.setDarkMode(value);
                  },
                );
              },
            ),
          ),

          const SizedBox(height: 25),

          const Text(
            'About',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          Card(
            child: ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('About Quiz Master'),
              subtitle: const Text('Version 1.0.0'),
              onTap: () {
                showAboutDialog(
                  context: context,
                  applicationName: 'Quiz Master',
                  applicationVersion: '1.0.0',
                  applicationIcon: const Icon(
                    Icons.quiz,
                    size: 40,
                    color: Color(0xFF6C3BC5),
                  ),
                  children: const [
                    Text('Test your knowledge with Quiz Master!'),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
