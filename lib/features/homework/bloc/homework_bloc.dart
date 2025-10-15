import 'package:hydrated_bloc/hydrated_bloc.dart';
import '../data/models/homework.dart';

/// App state: tasks + search query + chosen subject filter.
class HomeworkState {
  final List<Homework> tasks;
  final String search;
  final String? subjectFilter;

  const HomeworkState({
    required this.tasks,
    this.search = '',
    this.subjectFilter,
  });

  HomeworkState copyWith({
    List<Homework>? tasks,
    String? search,
    String? subjectFilter,
  }) {
    return HomeworkState(
      tasks: tasks ?? this.tasks,
      search: search ?? this.search,
      subjectFilter: subjectFilter,
    );
  }

  Map<String, dynamic> toMap() => {
    'tasks': tasks.map((e) => e.toMap()).toList(),
    'search': search,
    'subjectFilter': subjectFilter,
  };

  factory HomeworkState.fromMap(Map<String, dynamic> map) => HomeworkState(
    tasks: (map['tasks'] as List)
        .map((e) => Homework.fromMap(e as Map<String, dynamic>))
        .toList(),
    search: (map['search'] ?? '') as String,
    subjectFilter: map['subjectFilter'] as String?,
  );
}

/// Hydrated Cubit = BLoC + persistence
class HomeworkBloc extends HydratedCubit<HomeworkState> {
  HomeworkBloc() : super(const HomeworkState(tasks: []));

  // CRUD
  void add(Homework task) {
    final updated = List<Homework>.from(state.tasks)..add(task);
    emit(state.copyWith(tasks: _sorted(updated)));
  }

  void update(Homework task) {
    final updated = state.tasks.map((t) => t.id == task.id ? task : t).toList();
    emit(state.copyWith(tasks: _sorted(updated)));
  }

  void remove(String id) {
    final updated = state.tasks.where((t) => t.id != id).toList();
    emit(state.copyWith(tasks: _sorted(updated)));
  }

  void toggle(String id) {
    final updated = state.tasks
        .map((t) => t.id == id ? t.copyWith(completed: !t.completed) : t)
        .toList();
    emit(state.copyWith(tasks: _sorted(updated)));
  }

  // Filters
  void setSearch(String q) => emit(state.copyWith(search: q));
  void setSubjectFilter(String? subject) =>
      emit(state.copyWith(subjectFilter: subject));

  // Sorting: undone first, then nearest due
  List<Homework> _sorted(List<Homework> list) {
    final copy = List<Homework>.from(list);
    copy.sort((a, b) {
      if (a.completed != b.completed) return a.completed ? 1 : -1;
      return a.due.compareTo(b.due);
    });
    return copy;
  }

  // Hydration
  @override
  HomeworkState? fromJson(Map<String, dynamic> json) {
    try {
      return HomeworkState.fromMap(json);
    } catch (_) {
      return const HomeworkState(tasks: []);
    }
  }

  @override
  Map<String, dynamic>? toJson(HomeworkState state) => state.toMap();
}
