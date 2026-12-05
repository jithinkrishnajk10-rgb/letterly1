
import 'package:firebase_ai/firebase_ai.dart';

class AILetterService {
  final GenerativeModel _model =
  FirebaseAI.googleAI().generativeModel(
    model: 'gemini-3.5-flash-lite',
  );

  Future<Map<String, String>> generateLetter({
    required String subject,
    required String purpose,
  }) async {
    final prompt = '''
You are a professional formal college letter writing assistant.

STUDENT INPUT:
Subject: $subject
Purpose and keywords: $purpose

TASK:
Generate a short, clear and professional college letter.

LETTER WRITING RULES:

1. Correct all spelling and grammar mistakes.
2. Generate a clear and professional subject.
3. Use simple, natural and formal English.
4. Keep the body strictly between 40 and 60 words.
5. Write exactly 2 short paragraphs.
6. Use 1 or 2 sentences in each paragraph.
7. Begin with a polite introduction.
8. Clearly explain the student's purpose.
9. Make the request politely and respectfully.
10. Convert the keywords into meaningful sentences.
11. Avoid unnecessary explanations and repetition.
12. Use short and meaningful sentences.
13. Never invent names, dates, events or facts.
14. Do not assume missing information.
15. Do not generate From or To details.
16. Do not generate the salutation.
17. Do not generate Thank you or Yours faithfully.
18. Do not generate the student's name, roll number,
    department, college address or signatures.
19. Do not use bullet points, numbering or markdown.
20. Do not include placeholders such as [Name] or [Date].

IMPORTANT:
The letter will be printed on a single A4 page.
Keep the body short to leave enough space for
the sender, receiver, subject and signature sections.
Never exceed 60 words.

EXPECTED OUTPUT FORMAT:

SUBJECT: Professional subject

BODY:
First short paragraph.

Second short paragraph.

Return only this format. Do not add explanations.
''';

    try {
      // First AI generation.
      var response = await _model.generateContent([
        Content.text(prompt),
      ]);

      var result = response.text;

      if (result == null || result.trim().isEmpty) {
        throw Exception('Gemini returned an empty response.');
      }

      var match = RegExp(
        r'SUBJECT:\s*(.*?)\s*BODY:\s*([\s\S]*)',
        caseSensitive: false,
      ).firstMatch(result);

      if (match == null) {
        throw Exception('Could not read the AI response.');
      }

      var generatedSubject = match.group(1)!.trim();
      var generatedBody = match.group(2)!.trim();

      if (generatedSubject.isEmpty || generatedBody.isEmpty) {
        throw Exception('AI generated an incomplete letter.');
      }

      // Count words in the generated body.
      int wordCount = generatedBody
          .split(RegExp(r'\s+'))
          .where((word) => word.isNotEmpty)
          .length;

      // Regenerate if the body exceeds 60 words.
      if (wordCount > 60) {
        final shorterPrompt = '''
Rewrite the following formal college letter body.

RULES:
- Keep the meaning unchanged.
- Use simple and professional English.
- Write exactly 2 short paragraphs.
- Use between 40 and 60 words.
- Never exceed 60 words.
- Do not add salutation, thank you or closing.
- Return only the revised body.

SUBJECT: $generatedSubject

BODY:
$generatedBody
''';

        response = await _model.generateContent([
          Content.text(shorterPrompt),
        ]);

        final shorterBody = response.text?.trim();

        if (shorterBody != null && shorterBody.isNotEmpty) {
          generatedBody = shorterBody;

          // Remove BODY label if Gemini includes it.
          generatedBody = generatedBody.replaceFirst(
            RegExp(r'^BODY:\s*', caseSensitive: false),
            '',
          ).trim();
        }

        wordCount = generatedBody
            .split(RegExp(r'\s+'))
            .where((word) => word.isNotEmpty)
            .length;

        if (wordCount > 60) {
          throw Exception(
            'AI could not generate a letter within 60 words. Please try again.',
          );
        }
      }

      return {
        'subject': generatedSubject,
        'body': generatedBody,
      };
    } catch (e) {
      throw Exception('AI generation failed: $e');
    }
  }
}
