import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/hive_service.dart';

class DebugScreen extends StatefulWidget {
  const DebugScreen({super.key});

  @override
  State<DebugScreen> createState() => _DebugScreenState();
}

class _DebugScreenState extends State<DebugScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String _userId = '';
  Map<String, int> _hiveCounts = {};
  Map<String, int> _firestoreCounts = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);

    _userId = _auth.currentUser?.uid ?? 'Not logged in';

    // Count Hive data
    _hiveCounts = {
      'Transactions': HiveService.getTransactionBox().length,
      'Wallets': HiveService.getWalletBox().length,
      'Persons': HiveService.getPersonBox().length,
      'Dena-Paona': HiveService.getDenaPaonaBox().length,
      'Budgets': HiveService.getBudgetBox().length,
    };

    // Count Firestore data
    if (_auth.currentUser != null) {
      try {
        final wallets = await _firestore
            .collection('users')
            .doc(_userId)
            .collection('wallets')
            .get();

        final transactions = await _firestore
            .collection('users')
            .doc(_userId)
            .collection('transactions')
            .get();

        final persons = await _firestore
            .collection('users')
            .doc(_userId)
            .collection('persons')
            .get();

        final denaPaona = await _firestore
            .collection('users')
            .doc(_userId)
            .collection('dena_paona')
            .get();

        final budgets = await _firestore
            .collection('users')
            .doc(_userId)
            .collection('budgets')
            .get();

        _firestoreCounts = {
          'Transactions': transactions.docs.length,
          'Wallets': wallets.docs.length,
          'Persons': persons.docs.length,
          'Dena-Paona': denaPaona.docs.length,
          'Budgets': budgets.docs.length,
        };
      } catch (e) {
        print('Error loading Firestore data: $e');
        _firestoreCounts = {'Error': 0};
      }
    }

    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Database Debug Info'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadData),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // User Info
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'User Info',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text('User ID: $_userId'),
                          Text('Email: ${_auth.currentUser?.email ?? "N/A"}'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Hive (Local) Data
                  Card(
                    color: Colors.blue.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.storage, color: Colors.blue),
                              const SizedBox(width: 8),
                              const Text(
                                'Hive (Local Storage)',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const Divider(),
                          ..._hiveCounts.entries.map(
                            (e) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(e.key),
                                  Text(
                                    '${e.value} items',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Firestore (Cloud) Data
                  Card(
                    color: Colors.orange.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.cloud, color: Colors.orange),
                              const SizedBox(width: 8),
                              const Text(
                                'Firestore (Cloud Database)',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const Divider(),
                          ..._firestoreCounts.entries.map(
                            (e) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(e.key),
                                  Text(
                                    '${e.value} items',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.orange,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Status
                  Card(
                    color: _firestoreCounts.values.any((v) => v > 0)
                        ? Colors.green.shade50
                        : Colors.red.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                _firestoreCounts.values.any((v) => v > 0)
                                    ? Icons.check_circle
                                    : Icons.warning,
                                color: _firestoreCounts.values.any((v) => v > 0)
                                    ? Colors.green
                                    : Colors.red,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _firestoreCounts.values.any((v) => v > 0)
                                    ? 'Database Working! ✅'
                                    : 'No Data in Firestore',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color:
                                      _firestoreCounts.values.any((v) => v > 0)
                                      ? Colors.green
                                      : Colors.red,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _firestoreCounts.values.any((v) => v > 0)
                                ? 'Data is being saved to cloud successfully!'
                                : 'Try adding some data (transaction, wallet, person)',
                            style: const TextStyle(fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
