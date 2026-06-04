import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:tf_mood_journal/local_storage/local_storage.dart';
import 'package:tf_mood_journal/models/journal_entry.dart';
import 'package:tf_mood_journal/services/ml_service.dart';

class NewEntryScreen extends StatefulWidget {
  const NewEntryScreen({super.key});

  @override
  State<NewEntryScreen> createState() => _NewEntryScreenState();
}

class _NewEntryScreenState extends State<NewEntryScreen> {
  final TextEditingController _textEditingController = TextEditingController();
  final MLService _mlService = MLService();

  bool _isAnalyzing = false; //True if AI is analyzing text
  bool _isInitializing = true; //True if TFLite model is loading
  String? _mood; //Stores the result like "Positive"
  double? _confidence; //Stores result like 0.92
  String? _errorMessage; //Stores any error to show the user

  @override
  void initState() {
    super.initState();
    _initializeMode();
  }

  Future<void> _initializeMode() async {
    try {
      await _mlService.initialize();

      //if initialization is successful, then set _isInitializing to false.
      setState(() {
        _isInitializing = false;
      });
    } catch (e) {
      _isInitializing = false;
      _errorMessage = "Failed to load AI model: $e";
    }
  }

  Future<void> _analyzeMood() async {
    final text = _textEditingController.text.trim();

    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please write something first!")),
      );
      return;
    }

    setState(() {
      _isAnalyzing = true;
      _mood = null;
      _confidence = null;
    });

    try {
      //ask the ml service to analyze text
      //returns mood accordingly
      final result = await _mlService.analyzeSentiment(text);

      setState(() {
        _mood = result['mood'] as String;
        _confidence = result['confidence'] as double;
        _isAnalyzing = false;
      });
    } catch (e) {
      setState(() {
        _isAnalyzing = false;
        _errorMessage = "Failed to analyze mood: $e";
      });
    }
  }

  Future<void> _saveEntry() async {
    if (_mood == null || _confidence == null) return;

    final entry = JournalEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: _textEditingController.text.trim(),
      mood: _mood!,
      confidence: _confidence!,
      date: DateTime.now(),
    );

    //Load the existing ones
    final List<String> existing = await LocalStorage().loadEntries();

    //convert entry to json and save it in the shared preferences
    existing.add(jsonEncode(entry.toMap()));

    //Save the updated list back to shared preferences
    await LocalStorage().saveEntries(existing);

    if (!mounted) return;

    //Pop the route and show a confirmation message
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Entry saved!")));
    Navigator.pop(context);
  }

  String _getMoodEmoji(String mood) {
    switch (mood) {
      case 'Positive':
        return '😊';
      case 'Negative':
        return '😔';
      default:
        return '😐';
    }
  }

  Color _getMoodColor(String mood) {
    switch (mood) {
      case 'Positive':
        return Colors.green.shade400;
      case 'Negative':
        return Colors.red.shade400;
      default:
        return Colors.grey.shade400;
    }
  }

  @override
  void dispose() {
    _textEditingController.dispose();
    //dispose the ml service
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '✍️ New Entry',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'How are you feeling today?',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Write anything — a sentence or a full paragraph. The AI will detect your mood.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),

            // ── Section 2: Text Input Field ───────────────────────
            TextField(
              controller:
                  _textEditingController, // Connected to our controller above
              maxLines: 6, // Shows 6 lines tall
              maxLength: 500, // Limit to 500 characters
              decoration: InputDecoration(
                hintText: 'e.g. Today was really great, I felt energetic...',
                // OutlineInputBorder gives it a nice rounded border
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                filled: true,
                fillColor: Colors.grey.shade50,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: (_isInitializing || _isAnalyzing)
                  ? null
                  : _analyzeMood,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
              ),
              child: _isInitializing
                  ? const Row(
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(width: 10, height: 10),
                        Text("Loading AI..."),
                      ],
                    )
                  : _isAnalyzing
                  ? const Row(
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(width: 10, height: 10),
                        Text("Analyzing your Mood..."),
                      ],
                    )
                  : const Text("Analyze My Mood"),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Text(
                  _errorMessage!,
                  style: TextStyle(color: Colors.red.shade700),
                ),
              ),
            ],
            if (_mood != null) ...[
              const SizedBox(height: 24),

              // Animated container that slides in with the result
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _getMoodColor(_mood!).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _getMoodColor(_mood!).withOpacity(0.5),
                    width: 2,
                  ),
                ),
                child: Column(
                  children: [
                    // Big mood emoji
                    Text(
                      _getMoodEmoji(_mood!),
                      style: const TextStyle(fontSize: 64),
                    ),
                    const SizedBox(height: 8),

                    // Mood label
                    Text(
                      _mood!,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: _getMoodColor(_mood!),
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Confidence bar
                    Text(
                      'AI Confidence: ${(_confidence! * 100).toStringAsFixed(1)}%',
                      style: const TextStyle(color: Colors.black54),
                    ),
                    const SizedBox(height: 12),

                    // Visual progress bar showing confidence level
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        // confidence is 0.0 to 1.0, perfect for this widget
                        value: _confidence,
                        minHeight: 10,
                        backgroundColor: Colors.grey.shade200,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          _getMoodColor(_mood!),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Save button — only appears after result is shown
                    ElevatedButton.icon(
                      onPressed: _saveEntry,
                      icon: const Icon(Icons.save),
                      label: const Text('Save to Journal'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _getMoodColor(_mood!),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
