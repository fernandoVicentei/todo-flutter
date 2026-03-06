import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:http/http.dart' as http;
import 'package:to_do/models/task.dart';
import 'package:to_do/models/status_task.dart';
import 'package:to_do/services/task_service.dart';

const expectedStatus = StatusTask(
  id: 1,
  name: 'En Proceso',
);

const expectedTask = Task(
    id: '1',
    title: 'Reunion',
    description: 'Reunion con devs',
    status: expectedStatus,
    code: 'ref12343',
    createdAt: '05/01/2026 09:53:38',
    updatedAt: '05/02/2026 10:53:38');

void main() {
  test('return a list of tasks when the API responds with 200', () async {
    final mockClient = MockClient((request) async {
      return http.Response(
        jsonEncode({
          'total': 1,
          'tasks': [expectedTask.toJson()],
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    final service = TaskService(client: mockClient);

    final tasks = await service.fetchTasks();

    expect(tasks.first.id, expectedTask.id);
    expect(tasks.first.title, expectedTask.title);
    expect(tasks.first.description, expectedTask.description);
    expect(tasks.first.code, expectedTask.code);
    expect(tasks.first.status.id, expectedTask.status.id);
    expect(tasks.first.status.name, expectedTask.status.name);
  });

  test('throws an exception when the API responds with 500', () async {
    final mockClient = MockClient((request) async {
      return http.Response(
        'Internal Server Error',
        500,
      );
    });

    final service = TaskService( client: mockClient);

    expect(
      () async => await service.fetchTasks(),
      throwsA(isA<HttpException>()),
    );
  });

  test('throws an exception when the API responds with 404', () async {
    final mockClient = MockClient((request) async {
      return http.Response(
        'Not Found',
        404,
      );
    });

    final service = TaskService( client: mockClient);

    expect(
      service.fetchTasks,
      throwsA(isA<HttpException>()),
    );
  });

  test('throws an exception when the response is not valid JSON', () async {
    final mockClient = MockClient((request) async {
      return http.Response(
        'respuesta no json',
        200,
      );
    });

    final service = TaskService( client: mockClient);

    expect(
      service.fetchTasks,
      throwsA(isA<FormatException>()),
    );
  });
}
