import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart'; // You'll need to create this or use the existing config

void main() async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final firestore = FirebaseFirestore.instance;

  print('=== CHECKING FIRESTORE DATA ===\n');

  // Check agents
  print('1. AGENTS:');
  final agents = await firestore.collection('agents').get();
  for (var doc in agents.docs) {
    print('  Agent ${doc.id}: ${doc.data()}');
  }
  print('');

  // Check clients
  print('2. CLIENTS:');
  final clients = await firestore.collection('clients').get();
  for (var doc in clients.docs.take(5)) { // Show first 5
    print('  Client ${doc.id}: ${doc.data()}');
  }
  print('  Total clients: ${clients.docs.length}\n');

  // Check policies
  print('3. POLICIES:');
  final policies = await firestore.collection('policies').get();
  for (var doc in policies.docs.take(10)) { // Show first 10
    print('  Policy ${doc.id}: ${doc.data()}');
  }
  print('  Total policies: ${policies.docs.length}\n');

  // Check premium reminders
  print('4. PREMIUM REMINDERS:');
  final reminders = await firestore.collection('premium_reminders').get();
  for (var doc in reminders.docs.take(5)) { // Show first 5
    print('  Reminder ${doc.id}: ${doc.data()}');
  }
  print('  Total reminders: ${reminders.docs.length}\n');

  // Check specific agent-client relationships
  if (agents.docs.isNotEmpty) {
    final agentId = agents.docs.first.id;
    print('5. CLIENTS FOR AGENT ${agentId}:');
    final agentClients = await firestore.collection('clients').where('agentId', isEqualTo: agentId).get();
    print('  Clients for this agent: ${agentClients.docs.length}');
    for (var doc in agentClients.docs.take(3)) {
      print('    Client ${doc.id}: ${doc.data()['fullName']}');
    }
    print('');

    // Check policies for these clients
    print('6. POLICIES FOR AGENT ${agentId} CLIENTS:');
    final clientIds = agentClients.docs.map((doc) => doc.id).toList();
    if (clientIds.isNotEmpty) {
      final agentPolicies = await firestore.collection('policies')
          .where('clientId', whereIn: clientIds.take(10))
          .get();
      print('  Policies for agent clients: ${agentPolicies.docs.length}');
      for (var doc in agentPolicies.docs.take(5)) {
        final data = doc.data();
        print('    Policy ${doc.id}: status="${data['status']}", clientId="${data['clientId']}", policyNumber="${data['policyNumber']}"');
      }
    }
  }

  print('=== END CHECK ===');
}