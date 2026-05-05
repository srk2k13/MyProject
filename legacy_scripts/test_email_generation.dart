import 'dart:convert';
import 'package:http/http.dart' as http;

class EmailGeneratorTest {
  // REPLACE THIS WITH YOUR ACTUAL OPENAI API KEY FOR TESTING
  static const String _openaiApiKey = 'sk-your-actual-openai-api-key-here';

  static Future<Map<String, String>> generateEmailContent({
    String agentName = 'Agent Test',
    String recipientName = 'John Doe',
    String context = 'birthday celebration',
    String customInstructions = '',
  }) async {
    final prompt = '''
You are a professional email writer for insurance agents. Generate a personalized, professional email for a client.

Agent Name: $agentName
Recipient Name: $recipientName
Context: $context
${customInstructions.isNotEmpty ? 'Additional Instructions: $customInstructions' : ''}

Please generate:
1. Email Subject (concise and engaging)
2. Email Body (warm, professional, personalized greeting card style)

The email should be suitable for sending to a client and should reflect the agent's professionalism.

Return ONLY a JSON object with "subject" and "body" keys.
Example format:
{"subject": "Happy Birthday!", "body": "Dear John, Wishing you a wonderful birthday..."}
''';

    try {
      print('[TEST] Calling OpenAI API...');
      print('[TEST] Agent: $agentName');
      print('[TEST] Recipient: $recipientName');
      print('[TEST] Context: $context');

      final response = await http.post(
        Uri.parse('https://api.openai.com/v1/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_openaiApiKey',
        },
        body: jsonEncode({
          'model': 'gpt-3.5-turbo',
          'messages': [
            {
              'role': 'user',
              'content': prompt,
            }
          ],
          'max_tokens': 1000,
          'temperature': 0.7,
        }),
      );

      print('[TEST] OpenAI API Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['choices'][0]['content'].trim();

        print('[TEST] Raw OpenAI Response: $content');

        // Parse JSON response
        final jsonResponse = jsonDecode(content);

        final subject = jsonResponse['subject']?.toString() ?? 'No Subject Generated';
        final body = jsonResponse['body']?.toString() ?? 'No Body Generated';

        print('[TEST] SUCCESS - Subject: $subject');
        print('[TEST] SUCCESS - Body Length: ${body.length}');

        return {
          'subject': subject,
          'body': body,
        };
      } else {
        print('[TEST] ERROR - Status: ${response.statusCode}');
        print('[TEST] ERROR - Response: ${response.body}');
        throw Exception('OpenAI API Error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('[TEST] EXCEPTION: $e');
      throw Exception('Failed to generate email content: $e');
    }
  }
}

void main() async {
  print('🚀 Starting Email Generation Test...');

  // Check if API key is set
  if (EmailGeneratorTest._openaiApiKey.contains('your-actual-openai-api-key-here')) {
    print('❌ ERROR: Please replace the OpenAI API key in test_email_generation.dart first!');
    print('   Find: static const String _openaiApiKey = \'sk-your-actual-openai-api-key-here\';');
    print('   Replace with your actual OpenAI API key from https://platform.openai.com/api-keys');
    return;
  }

  try {
    final result = await EmailGeneratorTest.generateEmailContent();

    print('\n✅ TEST SUCCESS!');
    print('📧 Subject: ${result['subject']}');
    print('📝 Body: ${result['body']}');

  } catch (e) {
    print('\n❌ TEST FAILED: $e');
  }

  print('🏁 Test Complete');
}
