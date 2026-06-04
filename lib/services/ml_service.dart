import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

class MLService {
  //Interpreter is TFLite engine that runs the model
  //Think of it as the "oven" that bakes the ingredients
  Interpreter? _interpreter;

  // Vocabulary map: word->number
  Map<String, int> _vocab = {};

  //These numbers must match what the model was trained with - don't change!
  static const int _maxLength = 256; //Max words we feed the model
  // static const int _vocabSize = 1; //Padding token(empty slot =1)

  //Step A: Initialize

  Future<void> initialize() async {
    await _loadModel();
    await _loadVocab();
  }

  Future<void> _loadModel() async {
    //Interpreter.fromAsset() reads the model fiel and prepares it to run
    // This is like "turning on the oven" before baking

    _interpreter = await Interpreter.fromAsset(
      "assets/model/text_classification.tflite",
    );
  }

  //Loads teh vocabulary file and builds our word->number dictionary
  Future<void> _loadVocab() async {
    //rootBundle.loadString reads a text file from assets as a String
    final vocabContent = await rootBundle.loadString(
      "assets/model/text_classification_vocab.txt",
    );

    //The vocab file has one word per line, like"
    //<PAD>
    //good
    // ....

    //Split by newline to get each word, then loop through them
    final preview = vocabContent.split('\n').take(5).toList();
    for (int i = 0; i < preview.length; i++) {
      print('Line $i: "${preview[i]}"');
    }

    final lines = vocabContent.split('\n');
    for (int i = 0; i < lines.length; i++) {
      final line = lines[i].trim();
      if (line.isEmpty) continue;

      // The vocab file format is: "word  index" (separated by a space/tab)
      // Example: "happy 42" → we store vocab["happy"] = 42
      // Previously we were storing vocab["happy"] = line_number — WRONG!
      final parts = line.split(RegExp(r'\s+'));

      if (parts.length >= 2) {
        final word = parts[0]; // e.g. "happy"
        final index = int.tryParse(parts[1]); // e.g. 42
        if (index != null) {
          _vocab[word] = index; // ✅ now correctly mapped
        }
      }
    }
  }

  //Tokenize - Turn text into numbers
  List<int> _tokenize(String text) {
    //1. Clean the text - lowercase and remove special characters
    // Models are trained on clean text, so we must clean too
    final cleanText = text.toLowerCase().replaceAll(RegExp(r'[^\w\s]'), '');

    // 2. split into words
    // "i had a great day " -> ["i", "had", "a", "great", "day"]
    final words = cleanText.split(RegExp(r'\s+'));

    // 3. Convert each word to its number using our vocabulary
    // If a word is not in the vocab, we use 0(unkown word)

    List<int> tokens = words.map((word) {
      // If word not found in vocab, use <UNKNOWN> token which is index 2
      // Previously we used 0 (<PAD>) for unknown — but <UNKNOWN> is more correct
      return _vocab[word] ?? _vocab['<UNKNOWN>'] ?? 2;
    }).toList();

    //4. Make the list exactly _maxLength long
    // Models need a FIXED size input - like a form with exactly 256 boxes
    if (tokens.length > _maxLength) {
      tokens = tokens.sublist(0, _maxLength);
    } else {
      // Too short? Fill remaining boxes with 1 (padding token
      // Padding just means "nothing here" - it won't affect the result

      while (tokens.length < _maxLength) {
        // Pad with <PAD> token which is index 0 (not 1 like before!)
        // We can now look it up directly from vocab
        tokens.add(_vocab['<PAD>'] ?? 0);
      }
    }
    return tokens;
  }

  // Analyze - Run model & read result
  Future<Map<String, dynamic>> analyzeSentiment(String text) async {
    if (_interpreter == null) {
      throw Exception("Model not initialized. Call initialize() first");
    }

    final tokens = _tokenize(text);

    final input = [tokens];

    final output = List.generate(1, (_) => List.filled(2, 0.0));

    // Run the model
    _interpreter!.run(input, output);

    final negativeScore = (output[0][0] as num)
        .toDouble(); //Negative class (index 0)
    final positiveScore = (output[0][1] as num)
        .toDouble(); //Positive class (index 1)

    String mood;
    double confidence;

    if (positiveScore > 0.6) {
      mood = "Positive";
      confidence = positiveScore;
    } else if (negativeScore > 0.6) {
      mood = "Negative";
      confidence = negativeScore;
    } else {
      mood = "Neutral";
      confidence = positiveScore > negativeScore
          ? positiveScore
          : negativeScore;
    }

    return {
      "mood": mood, // "Positive", "Negative", or "Neutral"
      "confidence": confidence, // 0.0 to 1.0
    };
  }

  // Dispose of the interpreter to free memory
  void dispose() {
    _interpreter?.close();
  }
}
