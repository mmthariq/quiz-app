import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // For date formatting
import '../models/deck_model.dart';
import '../models/quiz_attempt_model.dart';
import '../services/auth_service.dart';
import '../services/statistics_service.dart';

class StatisticsScreen extends StatefulWidget {
  final DeckModel deck;
  final AuthService authService;

  const StatisticsScreen({
    super.key,
    required this.deck,
    required this.authService,
  });

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  late StatisticsService _statisticsService;
  Future<List<QuizAttemptModel>>? _attemptsFuture;

  @override
  void initState() {
    super.initState();
    _statisticsService = StatisticsService(widget.authService);
    _loadAttempts();
  }

  void _loadAttempts() {
    final userId = widget.authService.currentUserId;
    if (userId == null) {
      // Handle case where user is not logged in or ID is unavailable
      setState(() {
        _attemptsFuture = Future.error(
          Exception("User not logged in. Cannot load statistics."),
        );
      });
      return;
    }
    setState(() {
      // Now fetching attempts for the current user.
      // If you want to filter these by widget.deck.id, you'll do it in the FutureBuilder.
      _attemptsFuture = _statisticsService.getAttemptsForUser(userId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Stats: ${widget.deck.title}')),
      body: FutureBuilder<List<QuizAttemptModel>>(
        future: _attemptsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: Text('Error loading statistics: ${snapshot.error}'),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text('No quiz attempts recorded for this deck yet.'),
            );
          }

          final allUserAttempts = snapshot.data!;
          // Filter attempts for the specific deck this screen is for
          final attempts =
              allUserAttempts
                  .where((attempt) => attempt.deckId == widget.deck.id)
                  .toList();

          double averageScore = 0;
          if (attempts.isNotEmpty) {
            averageScore =
                attempts.map((a) => a.score).reduce((a, b) => a + b) /
                attempts.length;
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Summary for "${widget.deck.title}"',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        _buildStatRow('Times Played:', '${attempts.length}'),
                        _buildStatRow(
                          'Average Score:',
                          '${averageScore.toStringAsFixed(1)}%',
                        ),
                        // Add more summary stats if needed (e.g., highest score)
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Attempt History:',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                if (attempts.isEmpty)
                  const Text('No attempts yet.')
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics:
                        const NeverScrollableScrollPhysics(), // Disable scrolling within ListView
                    itemCount: attempts.length,
                    itemBuilder: (context, index) {
                      final attempt = attempts[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 4.0),
                        child: ListTile(
                          leading: CircleAvatar(
                            child: Text('${attempt.score}%'),
                          ),
                          title: Text(
                            'Attempt on ${DateFormat.yMd().add_jm().format(attempt.date)}',
                          ),
                          subtitle: Text(
                            'Correct: ${attempt.correctAnswers}, Incorrect: ${attempt.incorrectAnswers}',
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.titleMedium),
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
