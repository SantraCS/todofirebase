class Todo {
  String id;
  String title;
  bool status;
  DateTime createdAt;

Todo({
    required this.id,
    required this.title,
    required this.status,
    required this.createdAt,
  });





Map<String, dynamic> toMap() {
    return {
      'title': title,
      'status': status,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }


factory Todo.fromMap(String id, Map<String, dynamic> map) {
    return Todo(
      id: id,
      title: map['title'] ?? '',
      status: map['status'] ?? false,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
    );
  }
}