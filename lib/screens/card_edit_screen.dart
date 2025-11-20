import 'package:flutter/material.dart';
import '../models/card_model.dart';
import '../services/auth_service.dart';
import '../services/card_service.dart';

class CardEditScreen extends StatefulWidget {
  final AuthService authService;
  final int deckId; // Changed from String to int
  final CardModel? card; // Null if creating a new card

  const CardEditScreen({
    super.key,
    required this.authService,
    required this.deckId,
    this.card,
  });

  @override
  State<CardEditScreen> createState() => _CardEditScreenState();
}

class _CardEditScreenState extends State<CardEditScreen> {
  late CardService _cardService;
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _questionController;
  late TextEditingController _answerController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _cardService = CardService(widget.authService);
    _questionController = TextEditingController(
      text: widget.card?.question ?? '',
    );
    _answerController = TextEditingController(text: widget.card?.answer ?? '');
  }

  @override
  void dispose() {
    _questionController.dispose();
    _answerController.dispose();
    super.dispose();
  }

  Future<void> _saveCard() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        final question = _questionController.text;
        final answer = _answerController.text;

        if (widget.card == null) {
          // Create new card
          await _cardService.createCard(widget.deckId, question, answer);
        } else {
          // Update existing card
          await _cardService.updateCard(
            widget.deckId,
            widget.card!.id,
            question,
            answer,
          );
        }

        if (mounted) {
          Navigator.of(
            context,
          ).pop(true); // Pop with a result to indicate success
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Failed to save card: $e')));
        }
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.card == null ? 'Add New Card' : 'Edit Card'),
        actions: [
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              ),
            )
          else
            IconButton(
              icon: const Icon(Icons.save),
              onPressed: _saveCard,
              tooltip: 'Save Card',
            ),
        ],
      ),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : Padding(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      TextFormField(
                        controller: _questionController,
                        decoration: const InputDecoration(
                          labelText: 'Question',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter a question';
                          }
                          return null;
                        },
                        maxLines: null, // Allows multiple lines
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _answerController,
                        decoration: const InputDecoration(
                          labelText: 'Answer',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter an answer';
                          }
                          return null;
                        },
                        maxLines: null, // Allows multiple lines
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _saveCard(),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: _saveCard,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Text('Save Card'),
                      ),
                    ],
                  ),
                ),
              ),
    );
  }
}
