import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/task_cubit.dart';

class TaskSearchFilter extends StatefulWidget {
  const TaskSearchFilter({super.key});
  @override
  State<TaskSearchFilter> createState() => _TaskSearchFilterDebounceState();
}

class _TaskSearchFilterDebounceState extends State<TaskSearchFilter> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;
  void _onSearchChanged() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(seconds: 1), () {
      final searchText = _controller.text.trim();
      context
          .read<TaskCubit>()
          .updateSearch(searchText.isNotEmpty ? searchText : null);
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      onChanged: (_) => _onSearchChanged(),
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.search),
        hintText: 'Buscar tarea por titulo o descripción',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          vertical: 12,
          horizontal: 12,
        ),
      ),
    );
  }
}
