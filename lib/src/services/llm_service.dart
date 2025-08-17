import 'dart:async';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

import '../models/layout_instruction.dart';

/// Thin wrapper around Gemini to convert natural language to structured UI instructions.
class LlmService {
  LlmService();

  static final String _apiKey = dotenv.env['GEMINI_API_KEY'] ?? '';

  static const String _systemPrompt =
      'You are a UI instruction compiler. Convert the user\'s short prompt into a JSON object '
      'that updates a simple profile-screen playground. Use only these JSON keys: '
      '{"titleText": string, "backgroundColor": string, "accentColor": string, '
      '"emphasizeSaveButton": boolean, "profileCard": {"nameLabel": string, "emailLabel": string}}. '
      'Only output strict minified JSON with no commentary.';

  Future<LayoutInstruction> compile(String userPrompt) async {
    if (_apiKey.isEmpty) {
      // If no key, fallback to some tiny deterministic parser for demo.
      return _fallbackCompile(userPrompt);
    }

    final model = GenerativeModel(model: 'gemini-1.5-flash', apiKey: _apiKey);
    final content = [
      Content.text(_systemPrompt),
      Content.text('User: $userPrompt'),
    ];
    try {
      final response = await model.generateContent(content);
      final String? text = response.text;
      if (text == null) return const LayoutInstruction();
      return LayoutInstruction.fromJsonString(text);
    } catch (_) {
      return _fallbackCompile(userPrompt);
    }
  }

  LayoutInstruction _fallbackCompile(String prompt) {
    final lower = prompt.toLowerCase();
    String? background;
    if (lower.contains('green')) background = 'green';
    if (lower.contains('blue')) background = 'blue';
    if (lower.contains('red')) background = 'red';
    String? accent;
    if (lower.contains('accent')) {
      if (lower.contains('black')) accent = 'black';
      if (lower.contains('white')) accent = 'white';
    }
    final bool emphasize = lower.contains('emphasize') || lower.contains('highlight');
    String? title;
    final titleMatch = RegExp(r'(change\s+)?title\s+(to|as)\s+(.+)', caseSensitive: false).firstMatch(prompt);
    if (titleMatch != null) {
      title = titleMatch.group(3)?.trim();
    }
    String? nameLabel;
    final nameMatch = RegExp(r'(set\s+)?name\s+label\s+(to|as)\s+(.+)', caseSensitive: false).firstMatch(prompt);
    if (nameMatch != null) {
      nameLabel = nameMatch.group(3)?.trim();
    }
    String? emailLabel;
    final emailMatch = RegExp(r'(set\s+)?email\s+label\s+(to|as)\s+(.+)', caseSensitive: false).firstMatch(prompt);
    if (emailMatch != null) {
      emailLabel = emailMatch.group(3)?.trim();
    }
    if (lower.contains('reset')) {
      return const LayoutInstruction();
    }
    return LayoutInstruction(
      backgroundColor: background,
      accentColor: accent,
      titleText: title,
      emphasizeSaveButton: emphasize ? true : null,
      profileCard: {
        if (nameLabel != null) 'nameLabel': nameLabel,
        if (emailLabel != null) 'emailLabel': emailLabel,
      }.isEmpty
          ? null
          : {
              if (nameLabel != null) 'nameLabel': nameLabel,
              if (emailLabel != null) 'emailLabel': emailLabel,
            },
    );
  }
}


