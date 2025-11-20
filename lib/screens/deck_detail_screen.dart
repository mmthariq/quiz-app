import 'package:flutter/material.dart';
import '../models/deck_model.dart';
import '../models/card_model.dart';
import '../models/user_role.dart';
import '../services/auth_service.dart';
import '../services/card_service.dart';
import '../services/statistics_service.dart'; // For QuizModeScreen and StatisticsScreen
import 'card_edit_screen.dart';
import 'quiz_mode_screen.dart';
import 'statistics_screen.dart';

class DeckDetailScreen extends StatefulWidget {
  final DeckModel deck;
  final AuthService authService;

  const DeckDetailScreen({
    super.key,
    required this.deck,
    required this.authService,
  });

  @override
  State<DeckDetailScreen> createState() => _DeckDetailScreenState();
}

class _DeckDetailScreenState extends State<DeckDetailScreen> {
  late CardService _cardService;
  Future<List<CardModel>>? _cardsFuture;
  UserRole? _currentUserRole;

  @override
  void initState() {
    super.initState();
    _cardService = CardService(widget.authService);
    _currentUserRole = widget.authService.currentUserRole;
    _loadCards();
  }

  void _loadCards() {
    print('Loading cards for deck: ${widget.deck.id}'); // Debug log

    // Cancel any previous future to avoid race conditions
    setState(() {
      _cardsFuture = null;
    });

    // Use a small delay to ensure setState has completed
    Future.delayed(Duration.zero, () {
      if (!mounted) return;

      setState(() {
        _cardsFuture = _cardService
            .getCards(widget.deck.id)
            .then((cards) {
              print(
                'Cards loaded successfully: ${cards.length} cards',
              ); // Debug log
              // Force UI update by creating a new list
              return List<CardModel>.from(cards);
            })
            .catchError((error) {
              print('Error loading cards: $error'); // Debug log
              // Show a snackbar with the error
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Failed to load cards: $error'),
                    duration: const Duration(seconds: 3),
                  ),
                );
              }
              // Return empty list instead of throwing to avoid red error screen
              return <CardModel>[];
            });
      });
    });
  }

  void _navigateToCardEditScreen({CardModel? card}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => CardEditScreen(
              authService: widget.authService,
              deckId: widget.deck.id,
              card: card,
            ),
      ),
    );
    // If CardEditScreen pops with true, it means a card was saved.
    if (result == true && mounted) {
      _loadCards();
    }
  }

  void _startQuiz() {
    // We need to ensure cards are loaded before starting quiz, or handle empty deck in QuizModeScreen
    if (_cardsFuture == null) {
      _loadCards(); // Ensure cards are being loaded if not already
    }

    _cardsFuture
        ?.then((cards) {
          if (cards.isNotEmpty) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder:
                    (context) => QuizModeScreen(
                      deckId: widget.deck.id,
                      authService: widget.authService,
                      statisticsService: StatisticsService(
                        widget.authService,
                      ), // Pass the service
                    ),
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'This deck has no cards. Add some before starting a quiz!',
                ),
              ),
            );
          }
        })
        .catchError((error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Could not load cards to start quiz: $error'),
            ),
          );
        });
  }

  void _navigateToStatisticsScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => StatisticsScreen(
              deck: widget.deck,
              authService: widget.authService,
            ),
      ),
    );
  }

  void _showAddCardDialog() {
    final questionController = TextEditingController();
    final answerController = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false, // Prevent dismissing by tapping outside
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Add New Card'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              TextField(
                controller: questionController,
                decoration: const InputDecoration(labelText: 'Question'),
                maxLines: null,
                autofocus: true,
              ),
              TextField(
                controller: answerController,
                decoration: const InputDecoration(labelText: 'Answer'),
                maxLines: null,
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Add'),
              onPressed: () async {
                if (questionController.text.isEmpty ||
                    answerController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please enter both question and answer'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                  return;
                }

                // Show loading indicator
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (BuildContext context) {
                    return const AlertDialog(
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 16),
                          Text('Adding card...'),
                        ],
                      ),
                    );
                  },
                );

                try {
                  print('Adding card to deck ${widget.deck.id}'); // Debug log
                  print('Question: ${questionController.text}'); // Debug log
                  print('Answer: ${answerController.text}'); // Debug log

                  await _cardService.createCard(
                    widget.deck.id,
                    questionController.text,
                    answerController.text,
                  );

                  print('Card added successfully'); // Debug log

                  // Close both dialogs
                  if (mounted) {
                    Navigator.of(context).pop(); // Close loading dialog
                    Navigator.of(context).pop(); // Close add card dialog

                    // Show success message
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Card added successfully'),
                        backgroundColor: Colors.green,
                      ),
                    );

                    // Refresh the list with a small delay
                    Future.delayed(const Duration(milliseconds: 500), () {
                      if (mounted) {
                        _loadCards();
                        print('Refreshing card list'); // Debug log
                      }
                    });
                  }
                } catch (e) {
                  print('Error adding card: $e'); // Debug log

                  // Close loading dialog but keep add card dialog open
                  if (mounted) {
                    Navigator.of(context).pop(); // Close loading dialog

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Failed to add card: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.deck.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.quiz),
            tooltip: 'Start Quiz',
            onPressed: _startQuiz,
          ),
          IconButton(
            icon: const Icon(Icons.bar_chart),
            tooltip: 'View Statistics',
            onPressed: _navigateToStatisticsScreen,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              widget.deck.description,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          Expanded(
            child: FutureBuilder<List<CardModel>>(
              future: _cardsFuture,
              builder: (context, snapshot) {
                // Show loading indicator while waiting
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('Loading cards...'),
                      ],
                    ),
                  );
                }

                // Handle error state
                if (snapshot.hasError) {
                  print('FutureBuilder error: ${snapshot.error}'); // Debug log
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Colors.red,
                          size: 48,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Failed to load cards',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Error: ${snapshot.error}',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _loadCards,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                // Handle empty state (no data or empty list)
                final cards = snapshot.data ?? [];
                if (cards.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.note_add,
                          color: Colors.grey,
                          size: 64,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No cards in this deck yet',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Add some cards to start learning!',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        if (_currentUserRole == UserRole.teacher)
                          ElevatedButton.icon(
                            onPressed: _showAddCardDialog,
                            icon: const Icon(Icons.add),
                            label: const Text('Add Card'),
                          ),
                      ],
                    ),
                  );
                }

                // Show the list of cards
                return ListView.builder(
                  itemCount: cards.length,
                  itemBuilder: (context, index) {
                    final card = cards[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 8.0,
                        vertical: 4.0,
                      ),
                      child: ListTile(
                        title: Text(card.question),
                        subtitle: Text(card.answer),
                        trailing:
                            _currentUserRole == UserRole.teacher
                                ? Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit, size: 20),
                                      tooltip: 'Edit Card',
                                      onPressed:
                                          () => _navigateToCardEditScreen(
                                            card: card,
                                          ),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete, size: 20),
                                      tooltip: 'Delete Card',
                                      onPressed: () async {
                                        // Add confirmation dialog
                                        final confirm = await showDialog<bool>(
                                          context: context,
                                          builder: (BuildContext context) {
                                            return AlertDialog(
                                              title: const Text(
                                                'Confirm Delete',
                                              ),
                                              content: const Text(
                                                'Are you sure you want to delete this card?',
                                              ),
                                              actions: <Widget>[
                                                TextButton(
                                                  onPressed:
                                                      () => Navigator.of(
                                                        context,
                                                      ).pop(false),
                                                  child: const Text('Cancel'),
                                                ),
                                                TextButton(
                                                  onPressed:
                                                      () => Navigator.of(
                                                        context,
                                                      ).pop(true),
                                                  child: const Text('Delete'),
                                                ),
                                              ],
                                            );
                                          },
                                        );

                                        if (confirm == true) {
                                          try {
                                            await _cardService.deleteCard(
                                              widget.deck.id,
                                              card.id,
                                            );
                                            _loadCards();
                                            if (mounted) {
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    'Card "${card.question}" deleted',
                                                  ),
                                                  backgroundColor: Colors.green,
                                                ),
                                              );
                                            }
                                          } catch (e) {
                                            if (mounted) {
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    'Failed to delete card: $e',
                                                  ),
                                                  backgroundColor: Colors.red,
                                                ),
                                              );
                                            }
                                          }
                                        }
                                      },
                                    ),
                                  ],
                                )
                                : null,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton:
          _currentUserRole == UserRole.teacher
              ? FloatingActionButton(
                onPressed: _showAddCardDialog,
                tooltip: 'Add Card',
                child: const Icon(Icons.add),
              )
              : null,
    );
  }
}
