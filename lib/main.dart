import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_markdown/flutter_markdown.dart';

void main() {
  runApp(const RecipeApp());
}

class RecipeApp extends StatelessWidget {
  const RecipeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI Recipe Generator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepOrange,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const RecipeHomePage(),
    );
  }
}

class RecipeHomePage extends StatefulWidget {
  const RecipeHomePage({super.key});

  @override
  State<RecipeHomePage> createState() => _RecipeHomePageState();
}

class _RecipeHomePageState extends State<RecipeHomePage> {
  final TextEditingController _ingredientsController = TextEditingController();
  final TextEditingController _cuisineController = TextEditingController();
  String _selectedDiet = 'Any';
  bool _isLoading = false;
  String? _recipeResult;
  String? _errorMessage;

  static const String apiKey = String.fromEnvironment('GEMINI_API_KEY');

  final List<String> dietOptions = [
    'Any',
    'Vegetarian',
    'Vegan',
    'Gluten-Free',
    'Keto',
    'Low-Carb',
    'Dairy-Free',
  ];

  @override
  void dispose() {
    _ingredientsController.dispose();
    _cuisineController.dispose();
    super.dispose();
  }

  Future<void> generateRecipe() async {
    final ingredients = _ingredientsController.text.trim();

    if (ingredients.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter some ingredients')),
      );
      return;
    }

    if (apiKey.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Gemini API key is missing. Set GEMINI_API_KEY in dart_defines.json '
            'and relaunch with --dart-define-from-file=dart_defines.json.',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _recipeResult = null;
      _errorMessage = null;
    });

    final cuisine = _cuisineController.text.trim();
    final diet = _selectedDiet == 'Any' ? '' : _selectedDiet;

    final prompt = '''
Create one practical, concise recipe from these ingredients:
$ingredients
${cuisine.isNotEmpty ? 'Cuisine: $cuisine' : ''}
${diet.isNotEmpty ? 'Diet: $diet' : ''}

Use this Markdown format. Keep instructions to 5-7 short steps and tips to 1-2 bullets:
# Recipe Title
**Prep Time:** minutes
**Cook Time:** minutes
**Servings:** number
## Ingredients
- item with amount
## Instructions
1. Step
## Tips
- Tip
''';

    try {
      final url = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-3.5-flash-lite:generateContent',
      );

      final headers = {
        'Content-Type': 'application/json',
        'x-goog-api-key': apiKey,
      };
      final requestBody = jsonEncode({
        'contents': [
          {
            'parts': [
              {'text': prompt}
            ]
          }
        ],
        'generationConfig': {'maxOutputTokens': 700},
      });

      var response = await http.post(
        url,
        headers: headers,
        body: requestBody,
      );
      if (response.statusCode == 503) {
        await Future.delayed(const Duration(seconds: 2));
        response = await http.post(
          url,
          headers: headers,
          body: requestBody,
        );
      }

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final text = data['candidates'][0]['content']['parts'][0]['text'];

        setState(() {
          _recipeResult = text;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = response.statusCode == 503
              ? 'Gemini is temporarily busy. Please try again in a minute.'
              : 'Error: ${response.statusCode}\n${response.body}';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Something went wrong: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Recipe Generator'),
        centerTitle: true,
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Ingredients
            TextField(
              controller: _ingredientsController,
              decoration: InputDecoration(
                labelText: 'Ingredients you have',
                hintText: 'e.g. chicken, rice, tomatoes, onion',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.kitchen),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),

            // Cuisine
            TextField(
              controller: _cuisineController,
              decoration: InputDecoration(
                labelText: 'Cuisine (optional)',
                hintText: 'e.g. Italian, Indian, Chinese',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.public),
              ),
            ),
            const SizedBox(height: 16),

            // Diet Preference
            DropdownButtonFormField<String>(
              initialValue: _selectedDiet,
              decoration: InputDecoration(
                labelText: 'Dietary Preference',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.restaurant_menu),
              ),
              items: dietOptions.map((diet) {
                return DropdownMenuItem(
                  value: diet,
                  child: Text(diet),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedDiet = value!;
                });
              },
            ),
            const SizedBox(height: 24),

            // Generate Button
            ElevatedButton.icon(
              onPressed: _isLoading ? null : generateRecipe,
              icon: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.auto_awesome),
              label: Text(
                _isLoading ? 'Generating Recipe...' : 'Generate Recipe with AI',
                style: const TextStyle(fontSize: 16),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepOrange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Error Message
            if (_errorMessage != null)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Text(
                  _errorMessage!,
                  style: TextStyle(color: Colors.red.shade800),
                ),
              ),

            // Recipe Result
            if (_recipeResult != null)
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: MarkdownBody(
                    data: _recipeResult!,
                    styleSheet: MarkdownStyleSheet(
                      h1: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepOrange,
                      ),
                      h2: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      p: const TextStyle(fontSize: 15, height: 1.5),
                      listBullet: const TextStyle(fontSize: 15),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}