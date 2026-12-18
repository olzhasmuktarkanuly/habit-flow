import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/habits/habits_bloc.dart';
import '../blocs/habits/habits_event.dart';
import '../models/habit.dart';
import '../models/habit_icons.dart';
import '../widgets/habit_pickers.dart';

/// Создание привычки или тренировки.
class AddHabitScreen extends StatefulWidget {
  const AddHabitScreen({super.key});

  @override
  State<AddHabitScreen> createState() => _AddHabitScreenState();
}

class _AddHabitScreenState extends State<AddHabitScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  HabitKind _kind = HabitKind.habit;
  String _icon = HabitIcons.icons.keys.first;
  int _color = HabitIcons.colors.first;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final habit = Habit(
      id: 'h_${DateTime.now().microsecondsSinceEpoch}',
      name: _nameController.text.trim(),
      kind: _kind,
      iconKey: _icon,
      colorValue: _color,
      createdAt: DateTime.now(),
    );
    context.read<HabitsBloc>().add(AddHabitEvent(habit));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Новая привычка')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Название',
                hintText: 'Например: 10 000 шагов',
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Введите название' : null,
            ),
            const SizedBox(height: 20),
            SegmentedButton<HabitKind>(
              segments: const [
                ButtonSegment(
                    value: HabitKind.habit,
                    icon: Icon(Icons.repeat_rounded),
                    label: Text('Привычка')),
                ButtonSegment(
                    value: HabitKind.workout,
                    icon: Icon(Icons.fitness_center_rounded),
                    label: Text('Тренировка')),
              ],
              selected: {_kind},
              onSelectionChanged: (s) => setState(() => _kind = s.first),
            ),
            const SizedBox(height: 8),
            Text(
              _kind == HabitKind.workout ? '+15 XP за выполнение' : '+10 XP за выполнение',
              style: const TextStyle(fontSize: 12.5),
            ),
            const SizedBox(height: 20),
            const Text('Иконка', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            IconPicker(
              selected: _icon,
              colorValue: _color,
              onChanged: (v) => setState(() => _icon = v),
            ),
            const SizedBox(height: 20),
            const Text('Цвет', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            ColorPicker(
              selected: _color,
              onChanged: (v) => setState(() => _color = v),
            ),
            const SizedBox(height: 28),
            FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              onPressed: _save,
              icon: const Icon(Icons.check_rounded),
              label: const Text('Сохранить'),
            ),
          ],
        ),
      ),
    );
  }
}
