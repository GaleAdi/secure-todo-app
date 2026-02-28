class TaskModel {
  final String title;
  final bool isDone;
  final DateTime createdAt;

  TaskModel({
    required this.title,
    this.isDone = false,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'isDone': isDone,
      'createdAt': createdAt,
    };
  }
}
