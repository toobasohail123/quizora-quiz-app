
import 'package:flutter/material.dart';
import 'history_screen.dart';
import 'settings_screen.dart';
import '../services/history_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  List<Map<String, dynamic>> history = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadProfileData();
  }

  Future<void> loadProfileData() async {
    final data = await HistoryService.getHistory();

    if (!mounted) return;

    setState(() {
      history = data;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final totalQuizzes = history.length;

    final totalPercentage = history.fold<int>(
      0,
      (sum, item) => sum + (item['percentage'] as int? ?? 0),
    );

    final averageScore = totalQuizzes == 0
        ? 0
        : (totalPercentage / totalQuizzes).round();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        centerTitle: true,
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: loadProfileData,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const SizedBox(height: 20),

                  const CircleAvatar(
                    radius: 55,
                    backgroundColor: Color(0xFF6C3BC5),
                    child: Icon(
                      Icons.person,
                      size: 65,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 15),

                  const Center(
                    child: Text(
                      'Tooba',
                      style: TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const Center(
                    child: Text(
                      'Quiz Master Member',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 15,
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  Row(
                    children: [
                      Expanded(
                        child: buildStatCard(
                          'Total Quizzes',
                          '$totalQuizzes',
                          Icons.quiz,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: buildStatCard(
                          'Average Score',
                          '$averageScore%',
                          Icons.trending_up,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),

                  const Text(
                    'My Account',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Card(
                    child: ListTile(
                      leading: const Icon(
                        Icons.history,
                        color: Color(0xFF8B5CF6),
                      ),
                      title: const Text('Quiz History'),
                      subtitle: const Text(
                        'View your previous quiz results',
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios),
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                const HistoryScreen(),
                          ),
                        );
                        loadProfileData();
                      },
                    ),
                  ),

                  const SizedBox(height: 10),

                  Card(
                    child: ListTile(
                      leading: const Icon(
                        Icons.settings,
                        color: Color(0xFF8B5CF6),
                      ),
                      title: const Text('Settings'),
                      subtitle: const Text(
                        'Manage your app preferences',
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                const SettingsScreen(),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 25),

                  Center(
                    child: Text(
                      'Made with ❤️ for Tooba',
                      style: TextStyle(
                        color: Theme.of(context)
                            .colorScheme.secondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget buildStatCard(
    String title,
    String value,
    IconData icon,
  ) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 22,
          horizontal: 8,
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 32,
              color: const Color(0xFF8B5CF6),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
