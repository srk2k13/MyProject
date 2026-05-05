import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

// Script to create agent profile in Firestore
void main() async {
  try {
    // Load environment variables
    await dotenv.load(fileName: 'agentmitra/.env');

    // Initialize Firebase
    await Firebase.initializeApp(
      options: FirebaseOptions(
        apiKey: dotenv.env['FIREBASE_API_KEY'] ?? '',
        appId: dotenv.env['FIREBASE_APP_ID'] ?? '',
        messagingSenderId: dotenv.env['FIREBASE_MESSAGING_SENDER_ID'] ?? '',
        projectId: dotenv.env['FIREBASE_PROJECT_ID'] ?? '',
        authDomain: dotenv.env['FIREBASE_AUTH_DOMAIN'] ?? '',
        storageBucket: dotenv.env['FIREBASE_STORAGE_BUCKET'] ?? '',
        measurementId: dotenv.env['FIREBASE_MEASUREMENT_ID'],
      ),
    );

    final firestore = FirebaseFirestore.instance;

    // Get the Firebase Auth user ID for agent@agentmitra.com
    // From the auth export, the localId was: kvzOLHRHsDaZklTGEtsD2RD7Nkl1

    final agentData = {
      'agentCode': 'agent',
      'name': 'Test Agent',
      'phone': '+91-9876543210',
      'email': 'agent@agentmitra.com',
      'languagePreference': 'en',
      'status': 'active',
      'createdAt': FieldValue.serverTimestamp(),
    };

    // Create agent profile with the Firebase Auth UID
    await firestore.collection('agents').doc('kvzOLHRHsDaZklTGEtsD2RD7Nkl1').set(agentData);

    print('✅ Agent profile created successfully!');
    print('Agent ID: kvzOLHRHsDaZklTGEtsD2RD7Nkl1');
    print('Agent Code: agent');
    print('Email: agent@agentmitra.com');

    // Verify the document was created
    final doc = await firestore.collection('agents').doc('kvzOLHRHsDaZklTGEtsD2RD7Nkl1').get();
    if (doc.exists) {
      print('✅ Agent profile verified in Firestore');
      print('Data: ${doc.data()}');
    } else {
      print('❌ Agent profile not found after creation');
    }

  } catch (e) {
    print('❌ Error creating agent profile: $e');
  }
}
