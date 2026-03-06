import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:to_do/constants/api-errors.constants.dart';
import 'package:to_do/constants/config.dart';
import '../models/task.dart';

class TaskService {
  final http.Client client;
  final String apiURL;

  TaskService({http.Client? client, String? apiURL})
      : client = client ?? http.Client(),
        apiURL = apiURL ?? AppConfig.apiURL;

  Future<List<Task>> fetchTasks({int? statusId, String? search}) async {
    var uri = Uri.parse(apiURL);
    Map<String, String> queryParams = {};

    if (statusId != null) queryParams['statusId'] = statusId.toString();
    if (search != null && search.isNotEmpty) queryParams['search'] = search;

    if (queryParams.isNotEmpty) {
      uri = uri.replace(queryParameters: queryParams);
    }

    final response = await client.get(uri);

    if (response.statusCode != ApiErrorCodes.ok) {
      throw HttpException(ApiErrorMessages.fromStatusCode(response.statusCode));
    }

    final Map<String, dynamic> jsonResponse = json.decode(response.body);
    final List<dynamic> taskListJson = jsonResponse['tasks'];

    return taskListJson.map<Task>((json) => Task.fromJson(json)).toList();
  }

  Future<Task> createTasks(
      {required String title,
      required String description,
      required String code}) async {
    var uri = Uri.parse(apiURL);

    final body =
        jsonEncode({'title': title, 'description': description, 'code': code});

    final response = await client.post(uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: body);

    if (response.statusCode != ApiErrorCodes.ok &&
        response.statusCode != ApiErrorCodes.created) {
      final Map<String, dynamic> errorBody = json.decode(response.body);
      throw Exception(errorBody['message']);
    }
    final Map<String, dynamic> jsonResponse = json.decode(response.body);
    return Task.fromJson(jsonResponse);
  }

  Future<Task> updateTaskStatus({
    required String taskId,
    required String newStatusId,
  }) async {
    var uri = Uri.parse('$apiURL/$taskId/status');

    final body = jsonEncode({
      'statusId': newStatusId,
    });

    final response = await client.patch(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: body,
    );

    if (response.statusCode != ApiErrorCodes.ok &&
        response.statusCode != ApiErrorCodes.created) {
      final Map<String, dynamic> errorBody = json.decode(response.body);
      throw Exception(errorBody['message'] ??
          ApiErrorMessages.fromStatusCode(response.statusCode));
    }

    final Map<String, dynamic> jsonResponse = json.decode(response.body);
    return Task.fromJson(jsonResponse);
  }

  Future<Task> updateTask({
    String? taskId,
    int? newStatusId,
    String? newTitle,
    String? newDescription,
  }) async {
    var uri = Uri.parse('$apiURL/$taskId');
    Map<String, String> queryParams = {};

    if (newStatusId != null) queryParams['statusId'] = newStatusId.toString();
    if (newTitle != null) queryParams['title'] = newTitle;
    if (newDescription != null) queryParams['description'] = newDescription;

    final body = jsonEncode(queryParams);

    final response = await client.put(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: body,
    );

    if (response.statusCode != ApiErrorCodes.ok &&
        response.statusCode != ApiErrorCodes.created) {
      final Map<String, dynamic> errorBody = json.decode(response.body);
      throw Exception(errorBody['message'] ??
          ApiErrorMessages.fromStatusCode(response.statusCode));
    }

    final Map<String, dynamic> jsonResponse = json.decode(response.body);
    return Task.fromJson(jsonResponse);
  }
}
