import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'lib/firebase_options.dart';

void main() async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    final firestore = FirebaseFirestore.instance;

    print('=== CHECKING RECENT EMAIL DELIVERIES ===\n');

    final deliveries = await firestore
        .collection('email_deliveries')
        .orderBy('sentAt', descending: true)
        .limit(5)
        .get();

    if (deliveries.docs.isEmpty) {
      print('No email delivery logs found in the last 5 entries.');
    } else {
      for (var doc in deliveries.docs) {
        final data = doc.data();
        print('Email to: ${data['toEmail']}');
        print('Subject: ${data['subject']}');
        print('Status: ${data['status']}');
        if (data['status'] == 'failed') {
          print('Error: ${data['error']}');
          print('Code: ${data['code']}');
        }
        print('Sent At: ${data['sentAt']?.toDate()}');
        print('Message ID: ${data['messageId']}');
        print('-----------------------------------');
      }
    }
  } catch (e) {
    print('Error: $e');
  }
}
