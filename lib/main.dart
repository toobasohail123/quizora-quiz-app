import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(QuizoraApp(prefs: prefs));
}

const Color purple = Color(0xFF7152D9);
const Color deepPurple = Color(0xFF5032B5);
const Color lavender = Color(0xFFF1EDFF);
const Color ink = Color(0xFF24213A);

class QuizoraApp extends StatefulWidget {
  final SharedPreferences prefs;
  const QuizoraApp({super.key, required this.prefs});

  @override
  State<QuizoraApp> createState() => _QuizoraAppState();
}

class _QuizoraAppState extends State<QuizoraApp> {
  bool dark = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Quizora',
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF8F7FC),
        colorScheme: ColorScheme.fromSeed(seedColor: purple),
        fontFamily: 'Arial',
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF8F7FC),
          foregroundColor: ink,
          elevation: 0,
          centerTitle: false,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(seedColor: purple, brightness: Brightness.dark),
        scaffoldBackgroundColor: const Color(0xFF171522),
        appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF171522), elevation: 0),
      ),
      home: SplashScreen(prefs: widget.prefs, onThemeChanged: (v) => setState(() => dark = v)),
    );
  }
}

class QuizQuestion {
  final String question;
  final List<String> options;
  final int answer;
  final String explanation;
  const QuizQuestion(this.question, this.options, this.answer, this.explanation);
}

class QuizCategory {
  final String name;
  final String subtitle;
  final IconData icon;
  final Color color;
  final List<QuizQuestion> questions;
  const QuizCategory(this.name, this.subtitle, this.icon, this.color, this.questions);
}

final List<QuizCategory> categories = [
  QuizCategory('General Knowledge', 'Explore the world', Icons.public_rounded, const Color(0xFF4D9DE0), [
    QuizQuestion('Which is the largest ocean on Earth?', ['Atlantic Ocean', 'Indian Ocean', 'Pacific Ocean', 'Arctic Ocean'], 2, 'The Pacific Ocean is the largest and deepest ocean.'),
    QuizQuestion('How many continents are there?', ['5', '6', '7', '8'], 2, 'There are seven continents on Earth.'),
    QuizQuestion('What is the capital of Japan?', ['Seoul', 'Tokyo', 'Beijing', 'Bangkok'], 1, 'Tokyo is the capital city of Japan.'),
    QuizQuestion('Which planet is known as the Red Planet?', ['Venus', 'Mars', 'Jupiter', 'Mercury'], 1, 'Iron-rich dust gives Mars its reddish appearance.'),
    QuizQuestion('What is the fastest land animal?', ['Lion', 'Horse', 'Cheetah', 'Leopard'], 2, 'A cheetah can sprint at around 100 km/h.'),
  ]),
  QuizCategory('Science', 'Discover how things work', Icons.science_rounded, const Color(0xFF22A699), [
    QuizQuestion('What is the chemical symbol for water?', ['O2', 'CO2', 'H2O', 'NaCl'], 2, 'A water molecule contains two hydrogen atoms and one oxygen atom.'),
    QuizQuestion('Which planet is closest to the Sun?', ['Earth', 'Mercury', 'Venus', 'Mars'], 1, 'Mercury is the closest planet to the Sun.'),
    QuizQuestion('What gas do plants absorb?', ['Oxygen', 'Nitrogen', 'Carbon dioxide', 'Hydrogen'], 2, 'Plants absorb carbon dioxide during photosynthesis.'),
    QuizQuestion('What is the center of an atom called?', ['Electron', 'Nucleus', 'Cell', 'Core'], 1, 'The nucleus contains protons and neutrons.'),
    QuizQuestion('Which organ pumps blood?', ['Lungs', 'Brain', 'Heart', 'Liver'], 2, 'The heart pumps blood around the body.'),
  ]),
  QuizCategory('Computer', 'Build your tech knowledge', Icons.computer_rounded, const Color(0xFF8B63D9), [
    QuizQuestion('What does CPU stand for?', ['Central Processing Unit', 'Computer Personal Unit', 'Central Program Utility', 'Control Power Unit'], 0, 'CPU means Central Processing Unit.'),
    QuizQuestion('Which language is used to style web pages?', ['HTML', 'Python', 'CSS', 'SQL'], 2, 'CSS controls the visual style and layout of web pages.'),
    QuizQuestion('What does RAM stand for?', ['Read Access Memory', 'Random Access Memory', 'Run Active Memory', 'Remote Access Module'], 1, 'RAM is short-term working memory for a computer.'),
    QuizQuestion('Which one is an operating system?', ['Google', 'Windows', 'Intel', 'Java'], 1, 'Windows is an operating system.'),
    QuizQuestion('What is the full form of URL?', ['Uniform Resource Locator', 'Universal Record Link', 'United Resource Line', 'Uniform Read Location'], 0, 'URL stands for Uniform Resource Locator.'),
  ]),
  QuizCategory('Mathematics', 'Make numbers your strength', Icons.calculate_rounded, const Color(0xFFE59A36), [
    QuizQuestion('What is 12 × 8?', ['86', '96', '108', '88'], 1, '12 multiplied by 8 equals 96.'),
    QuizQuestion('What is the square root of 81?', ['7', '8', '9', '10'], 2, '9 × 9 = 81.'),
    QuizQuestion('How many sides does a hexagon have?', ['5', '6', '7', '8'], 1, 'A hexagon has six sides.'),
    QuizQuestion('What is 25% of 200?', ['25', '40', '50', '75'], 2, 'One quarter of 200 is 50.'),
    QuizQuestion('What is the value of 7 squared?', ['14', '42', '49', '56'], 2, '7 squared means 7 multiplied by 7.'),
  ]),
  QuizCategory('History', 'Travel through time', Icons.account_balance_rounded, const Color(0xFFE16B8C), [
    QuizQuestion('Who was the first person to walk on the Moon?', ['Buzz Aldrin', 'Neil Armstrong', 'Yuri Gagarin', 'Michael Collins'], 1, 'Neil Armstrong stepped onto the Moon in 1969.'),
    QuizQuestion('The Great Wall is in which country?', ['India', 'Japan', 'China', 'Egypt'], 2, 'The Great Wall is a historic series of fortifications in China.'),
    QuizQuestion('In which year did World War II end?', ['1942', '1945', '1950', '1939'], 1, 'World War II ended in 1945.'),
    QuizQuestion('Who was known as the Maid of Orléans?', ['Cleopatra', 'Joan of Arc', 'Queen Victoria', 'Rosa Parks'], 1, 'Joan of Arc was a French heroine.'),
    QuizQuestion('Which ancient civilization built the pyramids at Giza?', ['Romans', 'Greeks', 'Egyptians', 'Persians'], 2, 'The ancient Egyptians built the Giza pyramids.'),
  ]),
  QuizCategory('Sports', 'Test your sports IQ', Icons.sports_basketball_rounded, const Color(0xFF4EAE78), [
    QuizQuestion('How many players are on a football team on the field?', ['9', '10', '11', '12'], 2, 'A football team has eleven players on the field.'),
    QuizQuestion('Wimbledon is associated with which sport?', ['Cricket', 'Tennis', 'Golf', 'Hockey'], 1, 'Wimbledon is a famous tennis tournament.'),
    QuizQuestion('How many rings are on the Olympic symbol?', ['4', '5', '6', '7'], 1, 'The Olympic symbol has five interlocking rings.'),
    QuizQuestion('Which sport uses a shuttlecock?', ['Badminton', 'Squash', 'Baseball', 'Rugby'], 0, 'Badminton is played with a shuttlecock.'),
    QuizQuestion('How long is a standard marathon?', ['21.1 km', '30 km', '42.195 km', '50 km'], 2, 'A standard marathon is 42.195 kilometres long.'),
  ]),
];

class SplashScreen extends StatefulWidget {
  final SharedPreferences prefs;
  final ValueChanged<bool> onThemeChanged;
  const SplashScreen({super.key, required this.prefs, required this.onThemeChanged});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..forward();

  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(MaterialPageRoute(
          builder: (_) => HomeScreen(prefs: widget.prefs, onThemeChanged: widget.onThemeChanged),
        ));
      }
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF8D70EE), Color(0xFF5737B9)], begin: Alignment.topLeft, end: Alignment.bottomRight)),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          ScaleTransition(scale: CurvedAnimation(parent: controller, curve: Curves.elasticOut),
            child: Container(width: 104, height: 104, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(32)),
              child: const Icon(Icons.quiz_rounded, size: 60, color: purple))),
          const SizedBox(height: 22),
          const Text('Quizora', style: TextStyle(fontSize: 38, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 1)),
          const SizedBox(height: 8),
          Text('LEARN • PLAY • ACHIEVE', style: TextStyle(color: Colors.white.withOpacity(.85), fontSize: 12, letterSpacing: 2, fontWeight: FontWeight.w700)),
          const SizedBox(height: 48),
          const SizedBox(width: 25, height: 25, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white)),
        ]),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  final SharedPreferences prefs;
  final ValueChanged<bool> onThemeChanged;
  const HomeScreen({super.key, required this.prefs, required this.onThemeChanged});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedTab = 0;
  String get userName => widget.prefs.getString('quizora_name') ?? 'Learner';
  int get totalPlayed => (jsonDecode(widget.prefs.getString('quizora_history') ?? '[]') as List).length;
  int get bestScore => widget.prefs.getInt('quizora_best') ?? 0;

  void openCategory(QuizCategory category) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => DifficultyScreen(prefs: widget.prefs, category: category)));
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _homeContent(),
      LeaderboardScreen(prefs: widget.prefs),
      ProfileScreen(prefs: widget.prefs),
      SettingsScreen(prefs: widget.prefs, onThemeChanged: widget.onThemeChanged),
    ];
    return Scaffold(
      body: SafeArea(child: pages[selectedTab]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedTab,
        onDestinationSelected: (v) => setState(() => selectedTab = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.emoji_events_outlined), selectedIcon: Icon(Icons.emoji_events), label: 'Ranks'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }

  Widget _homeContent() {
    final completed = totalPlayed;
    return CustomScrollView(slivers: [
      SliverPadding(padding: const EdgeInsets.fromLTRB(20, 16, 20, 28), sliver: SliverList(delegate: SliverChildListDelegate([
        Row(children: [
          Container(width: 45, height: 45, decoration: BoxDecoration(color: lavender, borderRadius: BorderRadius.circular(15)), child: const Icon(Icons.quiz_rounded, color: purple, size: 28)),
          const SizedBox(width: 10),
          const Text('Quizora', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900, color: purple)),
          const Spacer(),
          InkWell(onTap: () => setState(() => selectedTab = 2), borderRadius: BorderRadius.circular(30), child: CircleAvatar(radius: 22, backgroundColor: lavender, child: _avatar(widget.prefs, 22))),
        ]),
        const SizedBox(height: 27),
        Text('Hello, $userName! 👋', style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
        const SizedBox(height: 5),
        Text('Ready to challenge your knowledge today?', style: TextStyle(color: Theme.of(context).hintColor, fontSize: 13)),
        const SizedBox(height: 22),
        Container(padding: const EdgeInsets.all(21), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF8969E8), Color(0xFF5636B7)], begin: Alignment.topLeft, end: Alignment.bottomRight), borderRadius: BorderRadius.circular(25), boxShadow: [BoxShadow(color: purple.withOpacity(.2), blurRadius: 20, offset: const Offset(0, 10))]),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: Colors.white.withOpacity(.18), borderRadius: BorderRadius.circular(20)), child: const Text('✦ DAILY CHALLENGE', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1))), const Spacer(), const Icon(Icons.bolt_rounded, color: Color(0xFFFFD66B), size: 28)]),
            const SizedBox(height: 15),
            const Text('A little quiz.\nA big brain boost.', style: TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w900, height: 1.15)),
            const SizedBox(height: 7),
            Text('Take today’s 5-question challenge and keep learning.', style: TextStyle(color: Colors.white.withOpacity(.82), fontSize: 12)),
            const SizedBox(height: 17),
            ElevatedButton.icon(onPressed: () => openCategory(categories[0]), icon: const Icon(Icons.play_arrow_rounded), label: const Text('Start daily quiz'), style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: deepPurple, elevation: 0, padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)))),
          ])),
        const SizedBox(height: 22),
        Row(children: [
          _statCard('Quizzes', '$completed', Icons.assignment_turned_in_rounded),
          const SizedBox(width: 10),
          _statCard('Best score', '$bestScore%', Icons.stars_rounded),
          const SizedBox(width: 10),
          _statCard('Categories', '06', Icons.grid_view_rounded),
        ]),
        const SizedBox(height: 27),
        Row(children: [const Text('Explore categories', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)), const Spacer(), Text('6 topics', style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12))]),
        const SizedBox(height: 13),
        GridView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), itemCount: categories.length, gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.42),
          itemBuilder: (context, index) {
            final c = categories[index];
            return InkWell(onTap: () => openCategory(c), borderRadius: BorderRadius.circular(19), child: Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(19), border: Border.all(color: Theme.of(context).dividerColor.withOpacity(.5))),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(width: 39, height: 39, decoration: BoxDecoration(color: c.color.withOpacity(.13), borderRadius: BorderRadius.circular(13)), child: Icon(c.icon, color: c.color, size: 23)),
                const Spacer(),
                Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                const SizedBox(height: 3),
                Text(c.subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10, color: Theme.of(context).hintColor)),
              ])));
          }),
      ]))),
    ]);
  }

  Widget _statCard(String label, String value, IconData icon) => Expanded(child: Container(padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 8), decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: Theme.of(context).dividerColor.withOpacity(.5))), child: Column(children: [Icon(icon, color: purple, size: 20), const SizedBox(height: 7), Text(value, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)), Text(label, style: TextStyle(fontSize: 10, color: Theme.of(context).hintColor))])));
}

class DifficultyScreen extends StatelessWidget {
  final SharedPreferences prefs;
  final QuizCategory category;
  const DifficultyScreen({super.key, required this.prefs, required this.category});

  @override
  Widget build(BuildContext context) {
    final levels = [
      ('Easy', 'Relax and warm up', const Color(0xFF38A879), 25),
      ('Medium', 'A balanced challenge', const Color(0xFFE5A13A), 20),
      ('Hard', 'Ready for a brain workout?', const Color(0xFFE16B78), 15),
    ];
    return Scaffold(appBar: AppBar(title: const Text('Choose difficulty', style: TextStyle(fontWeight: FontWeight.w800))),
      body: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: category.color.withOpacity(.12), borderRadius: BorderRadius.circular(20)), child: Row(children: [Icon(category.icon, color: category.color, size: 35), const SizedBox(width: 13), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(category.name, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17)), Text('${category.questions.length} questions • Choose your level', style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12))]))])),
        const SizedBox(height: 28),
        const Text('How confident are you?', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
        const SizedBox(height: 7),
        Text('Select a difficulty to begin your quiz.', style: TextStyle(color: Theme.of(context).hintColor)),
        const SizedBox(height: 22),
        ...levels.map((level) => Padding(padding: const EdgeInsets.only(bottom: 13), child: InkWell(borderRadius: BorderRadius.circular(18), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => QuizScreen(prefs: prefs, category: category, difficulty: level.$1, seconds: level.$4))),
          child: Container(padding: const EdgeInsets.all(17), decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(18), border: Border.all(color: level.$3.withOpacity(.4))), child: Row(children: [Container(width: 46, height: 46, decoration: BoxDecoration(color: level.$3.withOpacity(.13), borderRadius: BorderRadius.circular(14)), child: Icon(Icons.bolt_rounded, color: level.$3)), const SizedBox(width: 13), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(level.$1, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)), Text(level.$2, style: TextStyle(fontSize: 12, color: Theme.of(context).hintColor))])), Text('${level.$4}s / Q', style: TextStyle(color: level.$3, fontWeight: FontWeight.w800, fontSize: 12)), const SizedBox(width: 6), const Icon(Icons.chevron_right_rounded)]))))),
      ])));
  }
}

class QuizScreen extends StatefulWidget {
  final SharedPreferences prefs;
  final QuizCategory category;
  final String difficulty;
  final int seconds;
  const QuizScreen({super.key, required this.prefs, required this.category, required this.difficulty, required this.seconds});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int index = 0;
  int? selected;
  int remaining = 0;
  int score = 0;
  Timer? timer;
  bool answered = false;
  final List<int> answers = [];

  @override
  void initState() {
    super.initState();
    remaining = widget.seconds;
    _startTimer();
  }

  void _startTimer() {
    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (remaining <= 1) {
        setState(() => remaining = 0);
        _next();
      } else {
        setState(() => remaining--);
      }
    });
  }

  void _choose(int choice) {
    if (answered) return;
    setState(() {
      selected = choice;
      answered = true;
      answers.add(choice);
      if (choice == widget.category.questions[index].answer) score++;
    });
  }

  void _next() {
    if (!answered) answers.add(-1);
    if (index == widget.category.questions.length - 1) {
      _finish();
    } else {
      setState(() {
        index++;
        selected = null;
        answered = false;
        remaining = widget.seconds;
      });
    }
  }

  Future<void> _finish() async {
    timer?.cancel();
    final percent = ((score / widget.category.questions.length) * 100).round();
    final oldBest = widget.prefs.getInt('quizora_best') ?? 0;
    if (percent > oldBest) await widget.prefs.setInt('quizora_best', percent);
    final history = jsonDecode(widget.prefs.getString('quizora_history') ?? '[]') as List;
    history.insert(0, {'category': widget.category.name, 'difficulty': widget.difficulty, 'score': score, 'total': widget.category.questions.length, 'percent': percent, 'date': DateTime.now().toIso8601String()});
    if (history.length > 50) history.removeRange(50, history.length);
    await widget.prefs.setString('quizora_history', jsonEncode(history));
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => ResultScreen(category: widget.category, score: score, answers: List<int>.from(answers), difficulty: widget.difficulty, prefs: widget.prefs)));
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.category.questions[index];
    final progress = (index + 1) / widget.category.questions.length;
    return Scaffold(appBar: AppBar(automaticallyImplyLeading: false, title: Text(widget.category.name, style: const TextStyle(fontWeight: FontWeight.w800)), actions: [TextButton(onPressed: () => _showExit(), child: const Text('Exit'))]),
      body: Padding(padding: const EdgeInsets.fromLTRB(20, 8, 20, 20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Text('QUESTION ${index + 1} OF ${widget.category.questions.length}', style: TextStyle(color: Theme.of(context).hintColor, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1)), const Spacer(), Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), decoration: BoxDecoration(color: remaining <= 5 ? Colors.red.withOpacity(.12) : lavender, borderRadius: BorderRadius.circular(20)), child: Row(children: [Icon(Icons.timer_outlined, size: 16, color: remaining <= 5 ? Colors.red : purple), const SizedBox(width: 5), Text('00:${remaining.toString().padLeft(2, '0')}', style: TextStyle(color: remaining <= 5 ? Colors.red : purple, fontWeight: FontWeight.w900))]))]),
        const SizedBox(height: 13),
        ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(value: progress, minHeight: 7, backgroundColor: lavender, color: purple)),
        const SizedBox(height: 28),
        Text(q.question, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900, height: 1.25)),
        const SizedBox(height: 22),
        ...List.generate(q.options.length, (i) {
          final isCorrect = i == q.answer;
          final isSelected = selected == i;
          Color border = Theme.of(context).dividerColor;
          Color bg = Theme.of(context).cardColor;
          if (answered && isCorrect) { border = const Color(0xFF2EAD79); bg = const Color(0xFF2EAD79).withOpacity(.10); }
          else if (answered && isSelected && !isCorrect) { border = Colors.red; bg = Colors.red.withOpacity(.08); }
          return Padding(padding: const EdgeInsets.only(bottom: 12), child: InkWell(onTap: () => _choose(i), borderRadius: BorderRadius.circular(16), child: Container(padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 16), decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16), border: Border.all(color: border, width: 1.3)), child: Row(children: [Container(width: 30, height: 30, alignment: Alignment.center, decoration: BoxDecoration(color: answered && isCorrect ? const Color(0xFF2EAD79) : lavender, borderRadius: BorderRadius.circular(9)), child: Text(String.fromCharCode(65 + i), style: TextStyle(color: answered && isCorrect ? Colors.white : purple, fontWeight: FontWeight.w900))), const SizedBox(width: 12), Expanded(child: Text(q.options[i], style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14))), if (answered && isCorrect) const Icon(Icons.check_circle, color: Color(0xFF2EAD79)) else if (answered && isSelected) const Icon(Icons.cancel, color: Colors.red)]))));
        }),
        if (answered) Container(width: double.infinity, padding: const EdgeInsets.all(13), margin: const EdgeInsets.only(top: 3), decoration: BoxDecoration(color: lavender, borderRadius: BorderRadius.circular(14)), child: Text(q.explanation, style: const TextStyle(color: deepPurple, fontSize: 12, fontWeight: FontWeight.w600))),
        const Spacer(),
        SizedBox(width: double.infinity, child: ElevatedButton(onPressed: answered ? _next : null, style: ElevatedButton.styleFrom(backgroundColor: purple, foregroundColor: Colors.white, disabledBackgroundColor: purple.withOpacity(.35), padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))), child: Text(index == widget.category.questions.length - 1 ? 'Finish quiz' : 'Next question', style: const TextStyle(fontWeight: FontWeight.w800)))),
      ])));
  }

  Future<void> _showExit() async {
    final leave = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(title: const Text('Leave quiz?'), content: const Text('Your current quiz progress will not be saved.'), actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Continue quiz')), TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Exit'))]));
    if (leave == true && mounted) { timer?.cancel(); Navigator.pop(context); }
  }
}

class ResultScreen extends StatelessWidget {
  final QuizCategory category;
  final int score;
  final List<int> answers;
  final String difficulty;
  final SharedPreferences prefs;
  const ResultScreen({super.key, required this.category, required this.score, required this.answers, required this.difficulty, required this.prefs});

  @override
  Widget build(BuildContext context) {
    final total = category.questions.length;
    final percent = (score / total * 100).round();
    final message = percent >= 80 ? 'Outstanding work!' : percent >= 60 ? 'Great effort!' : percent >= 40 ? 'Good try!' : 'Keep practising!';
    return Scaffold(body: SafeArea(child: SingleChildScrollView(padding: const EdgeInsets.all(22), child: Column(children: [
      const SizedBox(height: 20),
      Container(width: 88, height: 88, decoration: BoxDecoration(color: lavender, borderRadius: BorderRadius.circular(28)), child: const Icon(Icons.emoji_events_rounded, color: purple, size: 52)),
      const SizedBox(height: 18),
      const Text('Quiz completed', style: TextStyle(fontSize: 14, color: purple, fontWeight: FontWeight.w800, letterSpacing: 1)),
      const SizedBox(height: 8),
      Text(message, style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w900)),
      const SizedBox(height: 6),
      Text('${category.name} • $difficulty', style: TextStyle(color: Theme.of(context).hintColor)),
      const SizedBox(height: 24),
      Container(width: 190, height: 190, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: lavender, width: 13)), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Text('$percent%', style: const TextStyle(fontSize: 42, color: purple, fontWeight: FontWeight.w900)), Text('YOUR SCORE', style: TextStyle(fontSize: 10, color: Theme.of(context).hintColor, letterSpacing: 1.5, fontWeight: FontWeight.w800))])),
      const SizedBox(height: 22),
      Row(children: [_resultStat('Correct', '$score', const Color(0xFF2EAD79)), _resultStat('Incorrect', '${total - score}', Colors.red), _resultStat('Total', '$total', purple)]),
      const SizedBox(height: 27),
      Align(alignment: Alignment.centerLeft, child: Text('Answer review', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900))),
      const SizedBox(height: 10),
      ...List.generate(total, (i) { final q = category.questions[i]; final correct = answers.length > i && answers[i] == q.answer; return Container(margin: const EdgeInsets.only(bottom: 9), padding: const EdgeInsets.all(13), decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(14)), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(correct ? Icons.check_circle : Icons.cancel, color: correct ? const Color(0xFF2EAD79) : Colors.red, size: 19), const SizedBox(width: 9), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(q.question, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)), const SizedBox(height: 4), Text('Correct answer: ${q.options[q.answer]}', style: TextStyle(fontSize: 11, color: Theme.of(context).hintColor))]))])); }),
      const SizedBox(height: 15),
      SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () => Navigator.popUntil(context, (route) => route.isFirst), style: ElevatedButton.styleFrom(backgroundColor: purple, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))), child: const Text('Back to home', style: TextStyle(fontWeight: FontWeight.w800)))),
    ]))));
  }

  Widget _resultStat(String label, String value, Color color) => Expanded(child: Container(margin: const EdgeInsets.symmetric(horizontal: 4), padding: const EdgeInsets.symmetric(vertical: 14), decoration: BoxDecoration(color: color.withOpacity(.10), borderRadius: BorderRadius.circular(15)), child: Column(children: [Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: color)), Text(label, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w700))])));
}

class ProfileScreen extends StatefulWidget {
  final SharedPreferences prefs;
  const ProfileScreen({super.key, required this.prefs});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Future<void> _editName() async {
    final controller = TextEditingController(text: widget.prefs.getString('quizora_name') ?? 'Learner');
    final value = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(title: const Text('Your name'), content: TextField(controller: controller, autofocus: true, decoration: const InputDecoration(hintText: 'Enter your name')), actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')), TextButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: const Text('Save'))]));
    if (value != null && value.isNotEmpty) { await widget.prefs.setString('quizora_name', value); setState(() {}); }
  }

  Future<void> _pickPhoto() async {
    try {
      final file = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 75, maxWidth: 500);
      if (file != null) { final bytes = await file.readAsBytes(); await widget.prefs.setString('quizora_avatar', base64Encode(bytes)); setState(() {}); }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not select image. Please try again.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final history = jsonDecode(widget.prefs.getString('quizora_history') ?? '[]') as List;
    final name = widget.prefs.getString('quizora_name') ?? 'Learner';
    final best = widget.prefs.getInt('quizora_best') ?? 0;
    final totalCorrect = history.fold<int>(0, (sum, item) => sum + ((item['score'] ?? 0) as int));
    return ListView(padding: const EdgeInsets.fromLTRB(20, 18, 20, 25), children: [
      const Text('My Profile', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
      const SizedBox(height: 22),
      Center(child: GestureDetector(onTap: _pickPhoto, child: Stack(children: [CircleAvatar(radius: 48, backgroundColor: lavender, child: _avatar(widget.prefs, 48)), Positioned(right: 0, bottom: 0, child: Container(padding: const EdgeInsets.all(7), decoration: const BoxDecoration(color: purple, shape: BoxShape.circle), child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 17)))]))),
      const SizedBox(height: 12),
      Center(child: Text(name, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900))),
      Center(child: Text('Quizora learner', style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12))),
      Center(child: TextButton.icon(onPressed: _editName, icon: const Icon(Icons.edit, size: 15), label: const Text('Edit profile name'))),
      const SizedBox(height: 15),
      Row(children: [_profileStat('Quizzes', '${history.length}', Icons.quiz), _profileStat('Best score', '$best%', Icons.star), _profileStat('Correct', '$totalCorrect', Icons.check_circle)]),
      const SizedBox(height: 27),
      Row(children: [const Text('Quiz history', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)), const Spacer(), Text('${history.length} records', style: TextStyle(color: Theme.of(context).hintColor, fontSize: 11))]),
      const SizedBox(height: 12),
      if (history.isEmpty) Container(padding: const EdgeInsets.all(25), decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(18)), child: Column(children: [Icon(Icons.history_rounded, color: Theme.of(context).hintColor, size: 36), const SizedBox(height: 9), const Text('No quizzes yet', style: TextStyle(fontWeight: FontWeight.w800)), Text('Complete your first quiz to see it here.', style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12))]))
      else ...history.map((item) => Container(margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(15)), child: Row(children: [Container(width: 40, height: 40, decoration: BoxDecoration(color: lavender, borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.menu_book_rounded, color: purple)), const SizedBox(width: 11), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('${item['category']}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)), Text('${item['difficulty']} • ${item['score']}/${item['total']} correct', style: TextStyle(fontSize: 11, color: Theme.of(context).hintColor))])), Text('${item['percent']}%', style: const TextStyle(fontWeight: FontWeight.w900, color: purple, fontSize: 17))]))),
    ]);
  }

  Widget _profileStat(String label, String value, IconData icon) => Expanded(child: Container(margin: const EdgeInsets.symmetric(horizontal: 4), padding: const EdgeInsets.symmetric(vertical: 13), decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(15)), child: Column(children: [Icon(icon, color: purple, size: 19), const SizedBox(height: 5), Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)), Text(label, style: TextStyle(fontSize: 10, color: Theme.of(context).hintColor))])));
}

class LeaderboardScreen extends StatelessWidget {
  final SharedPreferences prefs;
  const LeaderboardScreen({super.key, required this.prefs});

  @override
  Widget build(BuildContext context) {
    final history = jsonDecode(prefs.getString('quizora_history') ?? '[]') as List;
    final best = prefs.getInt('quizora_best') ?? 0;
    final played = history.length;
    final entries = [
      ('Ayesha', 98, const Color(0xFFFFD66B)),
      ('Hamza', 94, const Color(0xFFC6CEDB)),
      ('Zain', 91, const Color(0xFFD69B70)),
      (prefs.getString('quizora_name') ?? 'You', best, purple),
    ];
    return ListView(padding: const EdgeInsets.all(20), children: [
      const Text('Leaderboard', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
      const SizedBox(height: 6),
      Text('A little friendly competition keeps you going.', style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12)),
      const SizedBox(height: 22),
      Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF8969E8), Color(0xFF5636B7)]), borderRadius: BorderRadius.circular(22)), child: Column(children: [const Icon(Icons.emoji_events_rounded, color: Color(0xFFFFD66B), size: 45), const SizedBox(height: 8), const Text('YOUR LEARNING JOURNEY', style: TextStyle(color: Colors.white70, fontSize: 10, letterSpacing: 1.4, fontWeight: FontWeight.bold)), const SizedBox(height: 8), Text('$played quizzes completed', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 22)), Text('Personal best: $best%', style: const TextStyle(color: Colors.white70, fontSize: 12))])),
      const SizedBox(height: 25),
      const Text('Top learners', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
      const SizedBox(height: 12),
      ...List.generate(entries.length, (i) { final e = entries[i]; return Container(margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(15)), child: Row(children: [Text('#${i + 1}', style: TextStyle(fontWeight: FontWeight.w900, color: Theme.of(context).hintColor)), const SizedBox(width: 13), CircleAvatar(backgroundColor: e.$3.withOpacity(.17), child: Text(e.$1.characters.first.toUpperCase(), style: TextStyle(color: e.$3, fontWeight: FontWeight.w900))), const SizedBox(width: 11), Expanded(child: Text(e.$1, style: const TextStyle(fontWeight: FontWeight.w800))), Text('${e.$2}%', style: TextStyle(fontWeight: FontWeight.w900, color: e.$3, fontSize: 17))])); }),
      const SizedBox(height: 15),
      const Text('Achievements', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
      const SizedBox(height: 12),
      Wrap(spacing: 9, runSpacing: 9, children: [
        _achievement(context, Icons.flag_rounded, 'First quiz', played >= 1),
        _achievement(context, Icons.local_fire_department_rounded, 'Quiz explorer', played >= 5),
        _achievement(context, Icons.workspace_premium_rounded, 'Top score', best >= 80),
      ]),
      const SizedBox(height: 15),
      Text('Note: leaderboard names and scores are sample demo entries. Your personal score is saved on this device.', style: TextStyle(color: Theme.of(context).hintColor, fontSize: 11)),
    ]);
  }

  Widget _achievement(BuildContext context, IconData icon, String title, bool unlocked) => Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11), decoration: BoxDecoration(color: unlocked ? lavender : Theme.of(context).cardColor, borderRadius: BorderRadius.circular(13), border: Border.all(color: unlocked ? purple.withOpacity(.25) : Theme.of(context).dividerColor)), child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(icon, color: unlocked ? purple : Theme.of(context).hintColor, size: 18), const SizedBox(width: 7), Text(title, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: unlocked ? deepPurple : Theme.of(context).hintColor))]));
}

class SettingsScreen extends StatefulWidget {
  final SharedPreferences prefs;
  final ValueChanged<bool> onThemeChanged;
  const SettingsScreen({super.key, required this.prefs, required this.onThemeChanged});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool dark = false;
  bool sound = true;
  bool notifications = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    dark = Theme.of(context).brightness == Brightness.dark;
  }

  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.fromLTRB(20, 18, 20, 25), children: [
      const Text('Settings', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
      const SizedBox(height: 6),
      Text('Make Quizora feel like yours.', style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12)),
      const SizedBox(height: 22),
      _section('APPEARANCE'),
      SwitchListTile(contentPadding: const EdgeInsets.symmetric(horizontal: 13), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), tileColor: Theme.of(context).cardColor, secondary: const Icon(Icons.dark_mode_outlined, color: purple), title: const Text('Dark mode', style: TextStyle(fontWeight: FontWeight.w700)), subtitle: const Text('Switch between light and dark theme', style: TextStyle(fontSize: 11)), value: dark, onChanged: (v) { setState(() => dark = v); widget.onThemeChanged(v); }),
      const SizedBox(height: 20),
      _section('PREFERENCES'),
      SwitchListTile(contentPadding: const EdgeInsets.symmetric(horizontal: 13), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), tileColor: Theme.of(context).cardColor, secondary: const Icon(Icons.volume_up_outlined, color: purple), title: const Text('Sound effects', style: TextStyle(fontWeight: FontWeight.w700)), subtitle: const Text('Quiz sound preference (visual demo)', style: TextStyle(fontSize: 11)), value: sound, onChanged: (v) => setState(() => sound = v)),
      const SizedBox(height: 8),
      SwitchListTile(contentPadding: const EdgeInsets.symmetric(horizontal: 13), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), tileColor: Theme.of(context).cardColor, secondary: const Icon(Icons.notifications_outlined, color: purple), title: const Text('Notifications', style: TextStyle(fontWeight: FontWeight.w700)), subtitle: const Text('Reminder preference (visual demo)', style: TextStyle(fontSize: 11)), value: notifications, onChanged: (v) => setState(() => notifications = v)),
      const SizedBox(height: 20),
      _section('ABOUT'),
      ListTile(tileColor: Theme.of(context).cardColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), leading: const Icon(Icons.info_outline, color: purple), title: const Text('About Quizora', style: TextStyle(fontWeight: FontWeight.w700)), subtitle: const Text('Smart Quiz & Learning App • Version 1.0.0', style: TextStyle(fontSize: 11)), onTap: () => showAboutDialog(context: context, applicationName: 'Quizora', applicationVersion: '1.0.0', applicationLegalese: 'Learn • Play • Achieve')),
      const SizedBox(height: 20),
      Container(padding: const EdgeInsets.all(17), decoration: BoxDecoration(color: lavender, borderRadius: BorderRadius.circular(17)), child: const Row(children: [Icon(Icons.lightbulb_outline, color: purple, size: 25), SizedBox(width: 11), Expanded(child: Text('Small steps every day lead to big achievements.', style: TextStyle(color: deepPurple, fontWeight: FontWeight.w700, fontSize: 12)))])),
    ]);
  }

  Widget _section(String text) => Padding(padding: const EdgeInsets.only(left: 4, bottom: 9), child: Text(text, style: TextStyle(color: Theme.of(context).hintColor, fontWeight: FontWeight.w900, fontSize: 10, letterSpacing: 1.3)));
}

Widget _avatar(SharedPreferences prefs, double radius) {
  final encoded = prefs.getString('quizora_avatar');
  if (encoded != null) {
    try { return ClipOval(child: Image.memory(base64Decode(encoded), width: radius * 2, height: radius * 2, fit: BoxFit.cover)); } catch (_) {}
  }
  return Icon(Icons.person_rounded, color: purple, size: radius * 1.25);
}
