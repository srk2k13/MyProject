import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';
import 'lib/core/services/auth_service.dart';
import 'lib/core/services/firebase_service.dart';
import 'lib/core/services/firestore_service.dart';

void main() async {
  print('🚀 Starting Agent Authentication Test...');

  try {
    // Initialize Firebase
    print('📱 Initializing Firebase...');
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    await FirebaseService.initializeFirebase();
    print('✅ Firebase initialized');

    // Create AuthService
    print('🔐 Creating AuthService...');
    final authService = AuthService();
    await authService.initializeAuthStateListener();
    print('✅ AuthService created and initialized');

    // Test agent login with email (if you have an existing agent)
    // Replace these with actual agent credentials for testing
    final testEmail = 'test@example.com'; // Replace with actual agent email
    final testPassword = 'password123'; // Replace with actual password

    print('🔑 Testing agent login with email: $testEmail');

    // Wait for any existing auth state to settle
    await Future.delayed(const Duration(seconds: 2));

    try {
      final success = await authService.loginAgent(testEmail, testPassword);
      print('📊 Agent login result: $success');

      if (success) {
        print('✅ Agent login successful');

        // Test getting current agent
        await Future.delayed(const Duration(seconds: 1));
        final currentAgent = await authService.getCurrentAgent();
        if (currentAgent != null) {
          print('✅ Current agent retrieved: ${currentAgent.name}');
          print('   Agent ID: ${currentAgent.id}');
          print('   Agent Code: ${currentAgent.agentCode}');
        } else {
          print('❌ Failed to get current agent');
        }

        // Test role detection
        final role = await authService.getCurrentUserRole();
        print('📋 Detected role: $role');

        if (role == UserRole.agent) {
          print('✅ Role detection working correctly');
        } else {
          print('❌ Role detection failed - expected agent, got $role');
        }

      } else {
        print('❌ Agent login failed');
      }

    } catch (e) {
      print('❌ Agent login exception: $e');
    }

    // Test agent code login (if you have an agent code)
    // Replace with actual agent code
    final testAgentCode = 'AGENT001'; // Replace with actual agent code

    print('\n🔢 Testing agent login with code: $testAgentCode');

    try {
      final success = await authService.loginAgent(testAgentCode, testPassword);
      print('📊 Agent code login result: $success');

      if (success) {
        print('✅ Agent code login successful');
      } else {
        print('❌ Agent code login failed');
      }

    } catch (e) {
      print('❌ Agent code login exception: $e');
    }

    print('\n🏁 Agent Authentication Test Complete');

  } catch (e, stackTrace) {
    print('💥 Test failed with exception: $e');
    print('Stack trace: $stackTrace');
  }
}