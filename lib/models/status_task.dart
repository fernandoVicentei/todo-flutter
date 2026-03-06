class StatusTask {
  final int id;
  final String name;

  const StatusTask({required this.id, required this.name});

  factory StatusTask.fromJson(Map<String, dynamic> json) {
    return StatusTask(
      id: json['id'],
      name: json['name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }
}
