import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../auth/login_screen.dart';
import 'statistics_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController taskController = TextEditingController();

  DateTime selectedDate = DateTime.now();
  bool showAllTasks = false;
  bool isSaving = false;

  String get formattedDate => DateFormat('yyyy-MM-dd').format(selectedDate);
  String get headerDate => DateFormat('MMMM dd, yyyy').format(selectedDate);
  String? get uid => FirebaseAuth.instance.currentUser?.uid;

  Query get taskQuery {
    if (uid == null) return FirebaseFirestore.instance.collection('tasks').limit(0);

    final base = FirebaseFirestore.instance
        .collection('tasks')
        .where('userId', isEqualTo: uid);

    if (showAllTasks) {
      return base.orderBy('createdAt', descending: true);
    } else {
      return base
          .where('date', isEqualTo: formattedDate)
          .orderBy('createdAt', descending: true);
    }
  }

  // --- FUNGSI BARU: EDIT TASK ---
  void showEditTaskSheet(String docId, String currentTitle) {
    taskController.text = currentTitle; // Isi text field dengan judul lama

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1A1A25),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (bottomSheetContext) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
                left: 24, right: 24, top: 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Edit Task", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  TextField(
                    controller: taskController,
                    autofocus: true,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: "Update your task...",
                      hintStyle: TextStyle(color: Colors.grey[600]),
                      filled: true,
                      fillColor: const Color(0xFF0E0E14),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      contentPadding: const EdgeInsets.all(16),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueAccent, // Warna beda dikit biar tau ini Edit
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: isSaving ? null : () async {
                        if (taskController.text.trim().isEmpty) return;
                        setSheetState(() => isSaving = true);
                        try {
                          // UPDATE DATA KE FIREBASE
                          await FirebaseFirestore.instance.collection('tasks').doc(docId).update({
                            'title': taskController.text.trim(),
                          });
                          if (mounted) {
                            Navigator.pop(bottomSheetContext);
                            taskController.clear();
                            ScaffoldMessenger.of(this.context).showSnackBar(const SnackBar(content: Text("Task Updated!"), backgroundColor: Colors.blue));
                          }
                        } catch (e) {
                          // Handle error silent
                        } finally {
                          if (mounted) setSheetState(() => isSaving = false);
                        }
                      },
                      child: isSaving
                          ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Text("Save Changes", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // --- FUNGSI ADD TASK ---
  void showAddTaskSheet() {
    taskController.clear();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1A1A25),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (bottomSheetContext) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
                left: 24, right: 24, top: 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("New Task", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  TextField(
                    controller: taskController,
                    autofocus: true,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: "What needs to be done?",
                      hintStyle: TextStyle(color: Colors.grey[600]),
                      filled: true,
                      fillColor: const Color(0xFF0E0E14),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      contentPadding: const EdgeInsets.all(16),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF9B5CFF),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: isSaving ? null : () async {
                        if (taskController.text.trim().isEmpty) return;
                        setSheetState(() => isSaving = true);
                        try {
                          final user = FirebaseAuth.instance.currentUser;
                          await FirebaseFirestore.instance.collection('tasks').add({
                            'title': taskController.text.trim(),
                            'isDone': false,
                            'date': formattedDate,
                            'createdAt': FieldValue.serverTimestamp(),
                            'userId': user?.uid,
                          });
                          if (mounted) {
                            Navigator.pop(bottomSheetContext);
                            taskController.clear();
                            ScaffoldMessenger.of(this.context).showSnackBar(const SnackBar(content: Text("Task Added!"), backgroundColor: Colors.green));
                          }
                        } catch (e) {
                          // Error silent
                        } finally {
                          if (mounted) setSheetState(() => isSaving = false);
                        }
                      },
                      child: isSaving
                          ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Text("Create Task", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E0E14),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0E0E14),
        elevation: 0,
        title: const Text('To-Do List', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: Colors.white)),
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart_rounded, color: Colors.white),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StatisticsScreen())),
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (mounted) Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (route) => false);
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF9B5CFF),
        onPressed: showAddTaskSheet,
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 32),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(showAllTasks ? "Overview" : headerDate, style: TextStyle(color: Colors.grey[400])),
                    const Text("My Tasks", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.calendar_today, color: Color(0xFF9B5CFF)),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context, initialDate: selectedDate, firstDate: DateTime(2023), lastDate: DateTime(2030),
                      builder: (context, child) => Theme(data: Theme.of(context).copyWith(colorScheme: const ColorScheme.dark(primary: Color(0xFF9B5CFF), onPrimary: Colors.white, surface: Color(0xFF1A1A25))), child: child!),
                    );
                    if (picked != null) setState(() => selectedDate = picked);
                  },
                )
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: taskQuery.snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: Color(0xFF9B5CFF)));
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text("No tasks found", style: TextStyle(color: Colors.grey)));

                final docs = snapshot.data!.docs;
                return ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  itemCount: docs.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    final data = doc.data() as Map<String, dynamic>;
                    final isDone = data['isDone'] ?? false;

                    return Dismissible(
                      key: Key(doc.id),
                      background: Container(color: Colors.red, alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 20), child: const Icon(Icons.delete, color: Colors.white)),
                      onDismissed: (_) => FirebaseFirestore.instance.collection('tasks').doc(doc.id).delete(),
                      child: Container(
                        decoration: BoxDecoration(color: const Color(0xFF1A1A25), borderRadius: BorderRadius.circular(16)),
                        child: ListTile(
                          // 🔥 FITUR EDIT: TEKAN TAHAN UNTUK EDIT
                          onLongPress: () {
                            showEditTaskSheet(doc.id, data['title'] ?? '');
                          },
                          leading: Checkbox(
                            activeColor: const Color(0xFF9B5CFF),
                            value: isDone,
                            onChanged: (val) => FirebaseFirestore.instance.collection('tasks').doc(doc.id).update({'isDone': val}),
                            side: BorderSide(color: Colors.grey.shade600),
                          ),
                          title: Text(data['title'] ?? '', style: TextStyle(color: Colors.white, decoration: isDone ? TextDecoration.lineThrough : null)),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}