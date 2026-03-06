import 'package:to_do/models/status_task.dart';

class Task {
  final String id;
  final String title;
  final String description;
  final StatusTask status;
  final String code;
  final String createdAt;
  final String updatedAt;

  const Task(
      {required this.id,
      required this.title,
      required this.description,
      required this.status,
      required this.code,
      required this.createdAt,
      required this.updatedAt});

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['_id'],
      title: json['title'],
      description: json['description'],
      status: StatusTask.fromJson(json['status']),
      code: json['code'],
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'title': title,
      'description': description,
      'status': status.toJson(),
      'code': code,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}
