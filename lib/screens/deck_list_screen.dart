import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/deck_service.dart';
import '../models/deck_model.dart';
import '../models/user_role.dart';
// Import other screens that will be navigated to
import 'deck_detail_screen.dart';
import 'login_screen.dart'; // For logout

class DeckListScreen extends StatefulWidget {
  final AuthService authService;

  const DeckListScreen({super.key, required this.authService});

  @override
  State<DeckListScreen> createState() => _DeckListScreenState();
}

class _DeckListScreenState extends State<DeckListScreen> {
  late DeckService _deckService;
  Future<List<DeckModel>>? _decksFuture;
  UserRole? _currentUserRole;

  @override
  void initState() {
    super.initState();
    _deckService = DeckService(widget.authService);
    _currentUserRole = widget.authService.currentUserRole;
    _loadDecks();
  }

  void _loadDecks() {
    setState(() {
      _decksFuture = _deckService.getDecks();
    });
  }

  void _logout() async {
    await widget.authService.logout();
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (context) => LoginScreen(authService: widget.authService),
        ),
        (Route<dynamic> route) => false, // Remove all previous routes
      );
    }
  }

  void _navigateToDeckDetail(DeckModel deck) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) =>
                DeckDetailScreen(deck: deck, authService: widget.authService),
      ),
    ).then((value) {
      // value could be used to indicate if a refresh is needed, e.g. if deck details were saved.
      // For simplicity, always refresh for now.
      _loadDecks();
    });
  }

  void _showCreateDeckDialog() {
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Create New Deck'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Deck Name'),
              ),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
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
              child: const Text('Create'),
              onPressed: () async {
                if (nameController.text.isNotEmpty) {
                  try {
                    await _deckService.createDeck(
                      nameController.text,
                      descriptionController.text,
                    );
                    Navigator.of(context).pop();
                    _loadDecks(); // Refresh the list
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Failed to create deck: $e')),
                      );
                    }
                  }
                }
              },
            ),
          ],
        );
      },
    );
  }

  void _showEditDeckDialog(DeckModel deck) {
    final nameController = TextEditingController(text: deck.title);
    final descriptionController = TextEditingController(text: deck.description);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Edit "${deck.title}"'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Deck Name'),
              ),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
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
              child: const Text('Save'),
              onPressed: () async {
                if (nameController.text.isNotEmpty) {
                  try {
                    await _deckService.updateDeck(
                      deck.id,
                      nameController.text,
                      descriptionController.text,
                    );
                    Navigator.of(context).pop();
                    _loadDecks(); // Refresh the list
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Failed to update deck: $e')),
                      );
                    }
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
        title: const Text('My Decks'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: _logout,
          ),
        ],
      ),
      body: FutureBuilder<List<DeckModel>>(
        future: _decksFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No decks found. Create one!'));
          }

          final decks = snapshot.data!;
          return ListView.builder(
            itemCount: decks.length,
            itemBuilder: (context, index) {
              final deck = decks[index];
              return ListTile(
                title: Text(deck.title),
                subtitle: Text(deck.description),
                trailing:
                    _currentUserRole == UserRole.teacher
                        ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: () => _showEditDeckDialog(deck),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () async {
                                final confirm = await showDialog<bool>(
                                  context: context,
                                  builder: (BuildContext context) {
                                    return AlertDialog(
                                      title: const Text('Confirm Delete'),
                                      content: Text(
                                        'Are you sure you want to delete the deck "${deck.title}"? This will also delete all cards within it.',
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
                                    await _deckService.deleteDeck(deck.id);
                                    _loadDecks();
                                    if (mounted) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Deck "${deck.title}" deleted',
                                          ),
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
                                            'Failed to delete deck: $e',
                                          ),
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
                onTap: () => _navigateToDeckDetail(deck),
              );
            },
          );
        },
      ),
      floatingActionButton:
          _currentUserRole == UserRole.teacher
              ? FloatingActionButton(
                onPressed: _showCreateDeckDialog,
                tooltip: 'Create Deck',
                child: const Icon(Icons.add),
              )
              : null,
    );
  }
}
