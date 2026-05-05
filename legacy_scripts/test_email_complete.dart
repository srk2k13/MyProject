import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';

class EmailTester {
  // CONFIGURATION - REPLACE THESE WITH YOUR ACTUAL KEYS
  static const String openaiApiKey = 'sk-your-openai-api-key-here';
  static const String gmailEmail = 'your-gmail@gmail.com';
  static const String gmailAppPassword = 'your-gmail-app-password';

  static Future<Map<String, String>> generateEmailContent({
    required String agentName,
    required String recipientName,
    required String context,
  }) async {
    print('🤖 Generating email content with OpenAI...');

    final prompt = '''
You are a professional email writer for insurance agents. Generate a personalized, professional email for a client.

Agent Name: $agentName
Recipient Name: $recipientName
Context: $context

Please generate:
1. Email Subject (concise and engaging)
2. Email Body (warm, professional, personalized greeting card style)

The email should be suitable for sending to a client and should reflect the agent's professionalism.

Return ONLY a JSON object with "subject" and "body" keys.
Example: {"subject": "Happy Birthday!", "body": "Dear John, Wishing you a wonderful birthday..."}
''';

    final response = await http.post(
      Uri.parse('https://api.openai.com/v1/chat/completions'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $openaiApiKey',
      },
      body: jsonEncode({
        'model': 'gpt-3.5-turbo',
        'messages': [{'role': 'user', 'content': prompt}],
        'max_tokens': 1000,
        'temperature': 0.7,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('OpenAI API failed: ${response.statusCode} - ${response.body}');
    }

    final data = jsonDecode(response.body);
    final content = data['choices'][0]['content'].trim();
    final jsonResponse = jsonDecode(content);

    return {
      'subject': jsonResponse['subject'].toString(),
      'body': jsonResponse['body'].toString(),
    };
  }

  static Future<void> sendEmail({
    required String toEmail,
    required String subject,
    required String body,
    required String agentName,
  }) async {
    print('📧 Sending REAL email via Gmail SMTP...');

    if (gmailEmail.contains('your-gmail@gmail.com') ||
        gmailAppPassword.contains('your-gmail-app-password')) {
      throw Exception('❌ Gmail credentials not configured. Please set gmailEmail and gmailAppPassword in test_email_complete.dart');
    }

    // Configure Gmail SMTP server
    final smtpServer = gmail(gmailEmail, gmailAppPassword);

    // Create email message
    final message = Message()
      ..from = Address(gmailEmail, 'AgentMitra - $agentName')
      ..recipients.add(toEmail)
      ..subject = subject
      ..text = body
      ..html = '''
<html>
<body>
<p>${body.replaceAll('\n', '<br>')}</p>
<br>
<p>Best regards,<br>$agentName<br>AgentMitra Insurance Services</p>
</body>
</html>
''';

    print('📧 TO: $toEmail');
    print('📧 FROM: $gmailEmail (AgentMitra - $agentName)');
    print('📧 SUBJECT: $subject');
    print('📧 BODY LENGTH: ${body.length} characters');

    try {
      // Send the email
      final sendReport = await send(message, smtpServer);
      print('✅ Email sent successfully!');
      print('📧 Send Report: $sendReport');

      // The mailer package returns different info based on the SMTP server
      // Gmail typically returns basic success/failure
      print('📧 Email delivered to SMTP server successfully');
    } catch (e) {
      print('❌ Email sending failed: $e');
      throw Exception('Failed to send email: $e');
    }
  }

  static Future<void> runCompleteTest() async {
    print('🚀 Starting Complete Email Test Suite');
    print('=' * 50);

    try {
      // Test 1: OpenAI Email Generation
      print('\n📝 TEST 1: OpenAI Email Generation');
      print('-' * 30);

      if (openaiApiKey.contains('your-openai-api-key-here')) {
        throw Exception('❌ OpenAI API key not configured. Please replace the key in test_email_complete.dart');
      }

      final emailContent = await generateEmailContent(
        agentName: 'John Smith',
        recipientName: 'Sarah Johnson',
        context: 'birthday celebration',
      );

      print('✅ Email generation successful!');
      print('📧 Subject: ${emailContent['subject']}');
      print('📝 Body Preview: ${emailContent['body']!.substring(0, 100)}...');

      // Test 2: Email Sending
      print('\n📧 TEST 2: REAL Email Sending');
      print('-' * 30);

      await sendEmail(
        toEmail: 'test@example.com', // Change this to your actual test email
        subject: emailContent['subject']!,
        body: emailContent['body']!,
        agentName: 'John Smith',
      );

      // Test 3: Complete Flow
      print('\n🎯 TEST 3: Complete Email Flow');
      print('-' * 30);

      print('✅ OpenAI API working');
      print('✅ Email content generation working');
      print('✅ REAL email sending working');
      print('✅ All systems operational!');

      print('\n🎉 ALL TESTS PASSED!');
      print('=' * 50);
      print('✅ REAL email generation and sending capability confirmed!');
      print('📧 Check your inbox at test@example.com for the actual email!');
      print('📧 Ready to integrate into AgentMitra app');

    } catch (e) {
      print('\n❌ TEST FAILED!');
      print('💥 Error: $e');
      print('\n🔧 Troubleshooting:');
      print('1. Check your OpenAI API key is valid');
      print('2. Check your internet connection');
      print('3. Verify the API key has sufficient credits');
      exit(1);
    }
  }
}

void main() async {
  await EmailTester.runCompleteTest();
}
