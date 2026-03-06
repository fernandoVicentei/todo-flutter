import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:http/http.dart' as http;
import 'package:to_do/models/status_task.dart';
import 'package:to_do/services/status_service.dart';

const expectedStatus = StatusTask(
  id: 1,
  name: 'Creado',
);

void main() {
  test('returns a list of status tasks when the API responds with 200',
      () async {
    final mockClient = MockClient((request) async {
      return http.Response(
        jsonEncode([expectedStatus.toJson()]),
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    final service = StatusService(mockClient);

    final statuses = await service.fetchTaskStatus();

    expect(statuses.length, 1);
    expect(statuses.first.id, expectedStatus.id);
    expect(statuses.first.name, expectedStatus.name);
  });

  test('throws an exception when the API responds with 500', () async {
    final mockClient = MockClient((request) async {
      return http.Response('Internal Server Error', 500);
    });

    final service = StatusService(mockClient);

    expect(
      () async => await service.fetchTaskStatus(),
      throwsA(isA<HttpException>()),
    );
  });

  test('throws an exception when the API responds with 404', () async {
    final mockClient = MockClient((request) async {
      return http.Response('Not Found', 404);
    });

    final service = StatusService(mockClient);

    expect(
      () async => await service.fetchTaskStatus(),
      throwsA(isA<HttpException>()),
    );
  });

  test('throws an exception when the response is not valid JSON', () async {
    final mockClient = MockClient((request) async {
      return http.Response('no es JSON', 200);
    });

    final service = StatusService(mockClient);

    expect(
      () async => await service.fetchTaskStatus(),
      throwsA(isA<FormatException>()),
    );
  });
}
