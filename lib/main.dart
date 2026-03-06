import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:to_do/cubit/status_cubit.dart';
import 'package:to_do/services/status_service.dart';
import 'services/task_service.dart';
import 'cubit/task_cubit.dart';
import 'ui/task_page.dart';

void main() {
  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider<TaskCubit>(
          create: (_) => TaskCubit(TaskService()),
        ),
        BlocProvider<StatusCubit>(
          create: (_) => StatusCubit(StatusService())..loadStatuses(),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: TaskPage(),
    );
  }
}
