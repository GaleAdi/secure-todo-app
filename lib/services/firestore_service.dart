import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task_model.dart';

class FirestoreService {
  final CollectionReference tasks =
  FirebaseFirestore.instance.collection('tasks');

  Future<void> addTask(TaskModel task) {
    return tasks.add(task.toMap());
  }

  Stream<QuerySnapshot> getTasks() {
    return tasks.snapshots();
  }

  Future<void> updateTask(String id, bool isDone) {
    return tasks.doc(id).update({'isDone': isDone});
  }

  Future<void> deleteTask(String id) {
    return tasks.doc(id).delete();
  }
}
