import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../bloc/homework_bloc.dart';
import '../widgets/task_tile.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeworkBloc, HomeworkState>(
      builder: (context, state) {
        final bloc = context.read<HomeworkBloc>();

        // unique subjects
        final subjects = {
          for (final t in state.tasks) t.subject,
        }.toList()
          ..sort();

        // filtering
        final q = state.search.toLowerCase().trim();
        final filtered = state.tasks.where((t) {
          final bySubject =
              state.subjectFilter == null || t.subject == state.subjectFilter;
          final byQuery = q.isEmpty ||
              t.title.toLowerCase().contains(q) ||
              t.subject.toLowerCase().contains(q);
          return bySubject && byQuery;
        }).toList();

        // progress
        final total = filtered.length;
        final done = filtered.where((t) => t.completed).length;
        final progress = total == 0 ? 0.0 : done / total;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Homework'),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(56),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: TextField(
                  onChanged: bloc.setSearch,
                  decoration: InputDecoration(
                    hintText: 'Search by subject or title',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    // safer across Flutter versions than surfaceContainerHighest
                    fillColor: Theme.of(context).colorScheme.surfaceVariant,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
            ),
          ),
          body: Column(
            children: [
              if (subjects.isNotEmpty)
                SizedBox(
                  height: 46,
                  child: ListView(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    scrollDirection: Axis.horizontal,
                    children: [
                      ChoiceChip(
                        label: const Text('All'),
                        selected: state.subjectFilter == null,
                        onSelected: (_) => bloc.setSubjectFilter(null),
                      ),
                      const SizedBox(width: 8),
                      ...subjects.map(
                            (s) => Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: ChoiceChip(
                            label: Text(s),
                            selected: state.subjectFilter == s,
                            onSelected: (_) => bloc.setSubjectFilter(s),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Row(
                  children: [
                    Expanded(child: LinearProgressIndicator(value: progress)),
                    const SizedBox(width: 12),
                    Text('$done / $total'),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: filtered.isEmpty
                    ? const Center(child: Text('No homework yet. Add some!'))
                    : ListView.separated(
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final t = filtered[i];
                    return TaskTile(
                      task: t,
                      onToggle: () => bloc.toggle(t.id),
                      onEdit: () => context.go('/edit/${t.id}'),
                      onDelete: () => bloc.remove(t.id),
                    );
                  },
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => context.go('/add'),
            icon: const Icon(Icons.add),
            label: const Text('Add'),
          ),
        );
      },
    );
  }
}
