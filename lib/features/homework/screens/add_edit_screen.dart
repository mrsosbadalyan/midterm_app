import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../bloc/homework_bloc.dart';
import '../data/models/homework.dart';

class AddEditScreen extends StatefulWidget {
  final String? editId; // null => add, not null => edit
  const AddEditScreen({super.key, this.editId});

  @override
  State<AddEditScreen> createState() => _AddEditScreenState();
}

class _AddEditScreenState extends State<AddEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subject = TextEditingController();
  final _title = TextEditingController();
  DateTime _due = DateTime.now().add(const Duration(days: 1));

  @override
  void initState() {
    super.initState();
    if (widget.editId != null) {
      final bloc = context.read<HomeworkBloc>();
      final existing =
      bloc.state.tasks.firstWhere((t) => t.id == widget.editId);
      _subject.text = existing.subject;
      _title.text = existing.title;
      _due = existing.due;
    }
  }

  @override
  void dispose() {
    _subject.dispose();
    _title.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final res = await showDatePicker(
      context: context,
      initialDate: _due,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (res != null) setState(() => _due = res);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final bloc = context.read<HomeworkBloc>();
    if (widget.editId == null) {
      final id = DateTime.now().microsecondsSinceEpoch.toString();
      bloc.add(Homework(
        id: id,
        subject: _subject.text.trim(),
        title: _title.text.trim(),
        due: _due,
      ));
    } else {
      final existing =
      bloc.state.tasks.firstWhere((t) => t.id == widget.editId);
      bloc.update(existing.copyWith(
        subject: _subject.text.trim(),
        title: _title.text.trim(),
        due: _due,
      ));
    }
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.editId != null;
    final fmt = DateFormat('yyyy-MM-dd');

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Homework' : 'Add Homework')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _subject,
                decoration: const InputDecoration(
                  labelText: 'Subject',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Enter subject' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _title,
                decoration: const InputDecoration(
                  labelText: 'Homework title/description',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Enter title/description'
                    : null,
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Due date',
                    border: OutlineInputBorder(),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(fmt.format(_due)),
                      const Icon(Icons.calendar_today),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save),
                label: Text(isEdit ? 'Update' : 'Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
