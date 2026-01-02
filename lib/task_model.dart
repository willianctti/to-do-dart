class Task {
  final int? id;
  final String title;
  final bool done;

  Task({this.id, required this.title, this.done = false});

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(id: map['id'], title: map['title'], done: map['done'] ?? false);
  }

  Map<String, dynamic> toMap() {
    return {if (id != null) 'id': id, 'title': title, 'done': done};
  }
}
