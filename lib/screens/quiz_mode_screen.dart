import 'dart:math';
import 'package:flutter/material.dart';
import '../models/card_model.dart';
import '../models/quiz_attempt_model.dart';
import '../services/auth_service.dart';
import '../services/card_service.dart';
import '../services/statistics_service.dart';

class QuizModeScreen extends StatefulWidget {
  final int deckId; // Changed from String to int
  final AuthService authService;
  final StatisticsService statisticsService;

  const QuizModeScreen({
    super.key,
    required this.deckId,
    required this.authService,
    required this.statisticsService,
  });

  @override
  State<QuizModeScreen> createState() => _QuizModeScreenState();
}

class _QuizModeScreenState extends State<QuizModeScreen> {
  late CardService _cardService;
  late StatisticsService _statisticsService;
  List<CardModel> _cards = [];
  List<CardModel> _shuffledCards = [];
  int _currentIndex = 0;
  bool _showAnswer = false;
  bool _isLoading = true;
  String? _errorMessage;

  // Quiz results
  int _correctAnswers = 0;
  int _incorrectAnswers = 0;
  bool _quizFinished = false;

  @override
  void initState() {
    super.initState();
    _cardService = CardService(widget.authService);
    _statisticsService = widget.statisticsService; // Initialize from widget
    _loadAndShuffleCards();
  }

  Future<void> _loadAndShuffleCards() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _quizFinished = false;
    });
    try {
      _cards = await _cardService.getCards(widget.deckId);
      if (_cards.isEmpty) {
        _errorMessage = 'This deck has no cards to quiz!';
      } else {
        _shuffledCards = List.from(_cards)..shuffle(Random());
        _resetQuizState();
      }
    } catch (e) {
      _errorMessage = 'Failed to load cards: $e';
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _resetQuizState() {
    _currentIndex = 0;
    _showAnswer = false;
    _correctAnswers = 0;
    _incorrectAnswers = 0;
    _quizFinished = false;
  }

  void _toggleAnswer() {
    setState(() {
      _showAnswer = !_showAnswer;
    });
  }

  void _markAnswer(bool correct) {
    if (correct) {
      _correctAnswers++;
    } else {
      _incorrectAnswers++;
    }
    _goToNextCard();
  }

  void _goToNextCard() {
    if (_currentIndex < _shuffledCards.length - 1) {
      setState(() {
        _currentIndex++;
        _showAnswer = false;
      });
    } else {
      // Quiz finished
      _finishQuiz();
    }
  }

  Future<void> _finishQuiz() async {
    setState(() {
      _quizFinished = true;
      _isLoading = true; // Show loading while saving attempt
    });

    if (_shuffledCards.isEmpty) {
      // Should not happen if checks are in place, but as a safeguard
      setState(() {
        _isLoading = false;
      });
      return;
    }

    final attempt = QuizAttemptModel(
      id: '', // API should generate ID, or remove if not needed for POST
      deckId: widget.deckId, // No need to convert to string, model expects int
      date: DateTime.now(),
      score:
          _shuffledCards.isNotEmpty
              ? ((_correctAnswers / _shuffledCards.length) * 100).round()
              : 0,
      correctAnswers: _correctAnswers,
      incorrectAnswers: _incorrectAnswers,
    );

    try {
      await _statisticsService.saveAttempt(attempt);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Quiz attempt saved!')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save quiz attempt: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading && !_quizFinished) {
      return Scaffold(
        appBar: AppBar(title: const Text('Quiz Mode')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_errorMessage != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Quiz Mode')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              _errorMessage!,
              style: const TextStyle(color: Colors.red, fontSize: 16),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    if (_shuffledCards.isEmpty && !_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Quiz Mode')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              "No cards in this deck to start a quiz.",
              style: TextStyle(fontSize: 16),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    if (_quizFinished) {
      return Scaffold(
        appBar: AppBar(title: const Text('Quiz Results')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Quiz Complete!',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 20),
                Text(
                  'Correct Answers: $_correctAnswers',
                  style: const TextStyle(fontSize: 18),
                ),
                Text(
                  'Incorrect Answers: $_incorrectAnswers',
                  style: const TextStyle(fontSize: 18),
                ),
                Text(
                  'Total Cards: ${_shuffledCards.length}',
                  style: const TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 10),
                Text(
                  'Score: ${((_correctAnswers / _shuffledCards.length) * 100).toStringAsFixed(1)}%',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 30),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop(); // Go back to deck detail
                  },
                  child: const Text('Back to Deck'),
                ),
                TextButton(
                  onPressed: () {
                    _loadAndShuffleCards(); // Restart quiz with same deck
                  },
                  child: const Text('Try Again'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final currentCard = _shuffledCards[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Quiz: Card ${_currentIndex + 1} of ${_shuffledCards.length}',
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Question:',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        currentCard.question,
                        style: Theme.of(context).textTheme.headlineSmall,
                        textAlign: TextAlign.center,
                      ),
                      if (_showAnswer) ...[
                        const SizedBox(height: 24),
                        const Divider(),
                        const SizedBox(height: 8),
                        Text(
                          'Answer:',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          currentCard.answer,
                          style: Theme.of(context).textTheme.titleLarge,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (!_showAnswer)
              ElevatedButton(
                onPressed: _toggleAnswer,
                child: const Text('Show Answer'),
              )
            else
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  ElevatedButton(
                    onPressed: () => _markAnswer(true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                    ),
                    child: const Text('Correct'),
                  ),
                  ElevatedButton(
                    onPressed: () => _markAnswer(false),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                    ),
                    child: const Text('Incorrect'),
                  ),
                ],
              ),
            const SizedBox(height: 10),
            if (_showAnswer)
              TextButton(
                onPressed: _goToNextCard,
                child: Text(
                  _currentIndex < _shuffledCards.length - 1
                      ? 'Next Card'
                      : 'Finish Quiz',
                ),
              ),
          ],
        ),
      ),
    );
  }
}
