import 'dart:convert' show jsonDecode;

import 'package:flutter/material.dart';
import 'package:tf_mood_journal/local_storage/local_storage.dart';
import 'package:tf_mood_journal/models/journal_entry.dart';
import 'package:tf_mood_journal/screens/new_entry_screen.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  List<JournalEntry> _entries = [];

  String _getMoodEmoji(String mood) {
    switch (mood) {
      case 'Positive':
        return '😊';
      case 'Negative':
        return '😔';
      default:
        return '😐'; // Neutral
    }
  }

  // Returns a color for each mood — makes the UI feel alive
  Color _getMoodColor(String mood) {
    switch (mood) {
      case 'Positive':
        return Colors.green.shade100;
      case 'Negative':
        return Colors.red.shade100;
      default:
        return Colors.grey.shade200;
    }
  }

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  Future<void> _loadEntries() async {
    final journalEntries = await LocalStorage().loadEntries();

    setState(() {
      _entries =
          journalEntries
              .map(
                (entryString) =>
                    // Each saved string is JSON — convert it back to a JournalEntry object
                    JournalEntry.fromMap(jsonDecode(entryString)),
              )
              .toList()
            // Sort so newest entries appear at the top
            ..sort((a, b) => b.date.compareTo(a.date));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text("Mood Journal"),
      ),
      body: _entries.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('📝', style: TextStyle(fontSize: 60)),
                  SizedBox(height: 16),
                  Text(
                    'No entries yet!',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Tap + to write your first mood entry',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              itemCount: _entries.length,
              itemBuilder: (context, index) {
                final entry = _entries[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    // Color changes based on mood
                    color: _getMoodColor(entry.mood),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),

                    // Big emoji on the left
                    leading: Text(
                      _getMoodEmoji(entry.mood),
                      style: const TextStyle(fontSize: 36),
                    ),

                    // The journal text (truncated if too long)
                    title: Text(
                      entry.text,
                      maxLines: 2,
                      overflow: TextOverflow
                          .ellipsis, // Shows "..." if text is too long
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),

                    // Mood label + confidence score
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Row(
                        children: [
                          // Mood chip (small rounded label)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white54,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              entry.mood,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),

                          // Confidence percentage from AI
                          Text(
                            '${(entry.confidence * 100).toStringAsFixed(0)}% sure',
                            style: const TextStyle(color: Colors.black54),
                          ),

                          const Spacer(), // Pushes date to the right
                          // Date of the entry
                          Text(
                            '${entry.date.day}/${entry.date.month}/${entry.date.year}',
                            style: const TextStyle(
                              color: Colors.black45,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const NewEntryScreen()),
          ).then((_) {
            _loadEntries();
          });
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
