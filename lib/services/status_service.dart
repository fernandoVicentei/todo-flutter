import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:to_do/constants/api-errors.constants.dart';
import '../models/status_task.dart';

class StatusService {
  final http.Client client;
  final String apiURL = "http://localhost:3000/task-status";

  StatusService([http.Client? client]) : client = client ?? http.Client();

  Future<List<StatusTask>> fetchTaskStatus() async {
    final response = await client.get(Uri.parse(apiURL));

    if (response.statusCode != ApiErrorCodes.ok) {
      throw HttpException(
        ApiErrorMessages.fromStatusCode(response.statusCode),
      );
    }

    final List<dynamic> jsonList = json.decode(response.body);

    return jsonList
        .map<StatusTask>((json) => StatusTask.fromJson(json))
        .toList();
  }
}
