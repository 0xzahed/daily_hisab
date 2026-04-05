import 'package:flutter/material.dart';
import '../models/person_model.dart';
import '../models/dena_paona_model.dart';
import '../services/dena_paona_service.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PeopleScreen extends StatefulWidget {
  const PeopleScreen({super.key});

  @override
  State<PeopleScreen> createState() => _PeopleScreenState();
}

class _PeopleScreenState extends State<PeopleScreen> {
  final DenaPaonaService _service = DenaPaonaService();

  @override
  Widget build(BuildContext context) {
    final persons = _service.getAllPersons();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Icon(Icons.people, color: Colors.blue, size: 28),
                  const SizedBox(width: 12),
                  const Text(
                    'Dena-Paona (লেনদেন)',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            // Body
            Expanded(
              child: persons.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.people_outline,
                            size: 80,
                            color: Colors.grey,
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'No people added yet',
                            style: TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: persons.length,
                      itemBuilder: (context, index) {
                        final person = persons[index];
                        return _buildPersonCard(person);
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddPersonDialog(),
        icon: const Icon(Icons.person_add),
        label: const Text('Add Person'),
      ),
    );
  }

  Widget _buildPersonCard(PersonModel person) {
    final netAmount = person.totalReceivable - person.totalPayable;
    final isReceivable = netAmount > 0;
    final color = isReceivable ? Colors.green : Colors.red;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.2),
          child: Text(
            person.name[0].toUpperCase(),
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(
          person.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(person.contact ?? 'No contact'),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              isReceivable ? 'পাবো' : 'দিব',
              style: TextStyle(fontSize: 12, color: color),
            ),
            Text(
              '৳${NumberFormat('#,##0').format(netAmount.abs())}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: color,
                fontSize: 16,
              ),
            ),
          ],
        ),
        onTap: () => _showPersonDetails(person),
      ),
    );
  }

  void _showAddPersonDialog() {
    final nameController = TextEditingController();
    final contactController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Person'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Name *',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: contactController,
              decoration: const InputDecoration(
                labelText: 'Contact (Optional)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.phone,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nameController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Name is required')),
                );
                return;
              }

              final person = PersonModel(
                id: const Uuid().v4(),
                name: nameController.text,
                contact: contactController.text.isEmpty
                    ? null
                    : contactController.text,
                totalReceivable: 0,
                totalPayable: 0,
                userId: FirebaseAuth.instance.currentUser?.uid ?? '',
                createdAt: DateTime.now(),
              );

              await _service.addPerson(person);
              setState(() {});
              Navigator.pop(context);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showPersonDetails(PersonModel person) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PersonDetailsScreen(person: person),
      ),
    ).then((_) => setState(() {}));
  }
}

class PersonDetailsScreen extends StatefulWidget {
  final PersonModel person;

  const PersonDetailsScreen({super.key, required this.person});

  @override
  State<PersonDetailsScreen> createState() => _PersonDetailsScreenState();
}

class _PersonDetailsScreenState extends State<PersonDetailsScreen> {
  final DenaPaonaService _service = DenaPaonaService();

  @override
  Widget build(BuildContext context) {
    final records = _service.getDenaPaonaByPerson(widget.person.id);
    final pending = records.where((r) => r.status == 'pending').toList();
    final paid = records.where((r) => r.status == 'paid').toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.person.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _deletePerson(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Summary
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            color: Colors.blue.shade50,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildSummaryItem(
                      'পাবো (Receivable)',
                      widget.person.totalReceivable,
                      Colors.green,
                    ),
                    _buildSummaryItem(
                      'দিব (Payable)',
                      widget.person.totalPayable,
                      Colors.red,
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Tabs
          Expanded(
            child: DefaultTabController(
              length: 2,
              child: Column(
                children: [
                  const TabBar(
                    tabs: [
                      Tab(text: 'Pending'),
                      Tab(text: 'Paid'),
                    ],
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        _buildRecordsList(pending),
                        _buildRecordsList(paid),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddRecordDialog(),
        icon: const Icon(Icons.add),
        label: const Text('Add Record'),
      ),
    );
  }

  Widget _buildSummaryItem(String label, double amount, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(color: color, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          '৳${NumberFormat('#,##0').format(amount)}',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildRecordsList(List<DenaPaonaModel> records) {
    if (records.isEmpty) {
      return const Center(child: Text('No records'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: records.length,
      itemBuilder: (context, index) {
        final record = records[index];
        final isReceivable = record.type == 'receivable';
        final color = isReceivable ? Colors.green : Colors.red;

        return Card(
          elevation: 2,
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Type Icon
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    isReceivable ? Icons.arrow_downward : Icons.arrow_upward,
                    color: color,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                // Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Person Name
                      Text(
                        record.personName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      // Amount with Type Label
                      Row(
                        children: [
                          Text(
                            '৳${NumberFormat('#,##,##0').format(record.amount)}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                              color: color,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              isReceivable ? 'পাবো' : 'দিব',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: color,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      // Date
                      Text(
                        'Date: ${DateFormat('dd MMM yyyy').format(record.date)}',
                        style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                      ),
                      // Note
                      if (record.note.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          record.note,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey[700],
                          ),
                        ),
                      ],
                      // Due Date
                      if (record.dueDate != null) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.schedule,
                              size: 14,
                              color: Colors.orange,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Due: ${DateFormat('dd MMM yyyy').format(record.dueDate!)}',
                              style: const TextStyle(
                                color: Colors.orange,
                                fontWeight: FontWeight.w500,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                // Action Buttons
                Column(
                  children: [
                    if (record.status == 'pending')
                      IconButton(
                        icon: const Icon(Icons.check_circle_outline),
                        color: Colors.blue,
                        tooltip: 'Mark as Paid',
                        onPressed: () => _markAsPaid(record),
                      )
                    else
                      const Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Icon(
                          Icons.check_circle,
                          color: Colors.green,
                          size: 28,
                        ),
                      ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      color: Colors.red,
                      iconSize: 20,
                      tooltip: 'Delete',
                      onPressed: () => _deleteRecord(record),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showAddRecordDialog() {
    final amountController = TextEditingController();
    final noteController = TextEditingController();
    String type = 'receivable';
    DateTime? dueDate;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Row(
            children: [
              Icon(Icons.add_circle_outline, color: Colors.blue),
              const SizedBox(width: 8),
              Text('Add Record - ${widget.person.name}'),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Type Selection with Radio Buttons
                const Text(
                  'লেনদেনের ধরন *',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      RadioListTile<String>(
                        title: Row(
                          children: [
                            Icon(
                              Icons.arrow_downward,
                              color: Colors.green,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'আমি পাবো (I will receive)',
                              style: TextStyle(fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                        subtitle: const Text('অন্যকে টাকা দিয়েছি'),
                        value: 'receivable',
                        groupValue: type,
                        activeColor: Colors.green,
                        onChanged: (value) {
                          setDialogState(() {
                            type = value!;
                          });
                        },
                      ),
                      Divider(height: 1),
                      RadioListTile<String>(
                        title: Row(
                          children: [
                            Icon(
                              Icons.arrow_upward,
                              color: Colors.red,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'আমি দিব (I will pay)',
                              style: TextStyle(fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                        subtitle: const Text('অন্যের কাছে থেকে টাকা নিয়েছি'),
                        value: 'payable',
                        groupValue: type,
                        activeColor: Colors.red,
                        onChanged: (value) {
                          setDialogState(() {
                            type = value!;
                          });
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: amountController,
                  decoration: InputDecoration(
                    labelText: 'টাকার পরিমাণ (Amount) *',
                    border: OutlineInputBorder(),
                    prefixText: '৳ ',
                    prefixIcon: Icon(Icons.currency_exchange),
                    hintText: 'যেমন: 5000',
                  ),
                  keyboardType: TextInputType.number,
                  autofocus: true,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: noteController,
                  decoration: const InputDecoration(
                    labelText: 'Note (Optional)',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 12),
                ListTile(
                  title: const Text('Due Date (Optional)'),
                  subtitle: Text(
                    dueDate == null
                        ? 'Not set'
                        : DateFormat('dd MMM yyyy').format(dueDate!),
                  ),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date != null) {
                      setDialogState(() {
                        dueDate = date;
                      });
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (amountController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Amount is required')),
                  );
                  return;
                }

                final record = DenaPaonaModel(
                  id: const Uuid().v4(),
                  personId: widget.person.id,
                  personName: widget.person.name,
                  amount: double.parse(amountController.text),
                  type: type,
                  status: 'pending',
                  date: DateTime.now(),
                  dueDate: dueDate,
                  note: noteController.text.isEmpty ? '' : noteController.text,
                  userId: FirebaseAuth.instance.currentUser?.uid ?? '',
                  createdAt: DateTime.now(),
                );

                await _service.addDenaPaona(record);
                setState(() {});
                Navigator.pop(context);
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _markAsPaid(DenaPaonaModel record) async {
    await _service.markAsPaid(record.id);
    setState(() {});
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Marked as paid')));
  }

  Future<void> _deleteRecord(DenaPaonaModel record) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Record'),
        content: const Text('Are you sure you want to delete this record?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _service.deleteDenaPaona(record.id);
      setState(() {});
    }
  }

  Future<void> _deletePerson() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Person'),
        content: const Text(
          'This will delete the person and all their records. Are you sure?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      // Delete all records first
      final records = _service.getDenaPaonaByPerson(widget.person.id);
      for (var record in records) {
        await _service.deleteDenaPaona(record.id);
      }

      await _service.deletePerson(widget.person.id);
      Navigator.pop(context);
    }
  }
}
