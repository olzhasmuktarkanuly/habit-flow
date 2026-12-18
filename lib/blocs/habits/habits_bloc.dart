import 'package:flutter_bloc/flutter_bloc.dart';
import '../../services/demo_data.dart';
import '../../services/storage_service.dart';
import '../../utils/date_utils.dart';
import 'habits_event.dart';
import 'habits_state.dart';

/// Главное хранилище приложения (BLoC).
/// Каждое событие -> новый HabitsState -> emit -> все BlocBuilder/watch перерисуются.
/// После каждого изменения данные сохраняются на диск (Kill App & Restart).
class HabitsBloc extends Bloc<HabitsEvent, HabitsState> {
  final StorageService _storage;

  HabitsBloc({required StorageService storage})
      : _storage = storage,
        super(HabitsState(
          habits: storage.loadHabits(),
          completions: storage.loadCompletions(),
        )) {
    on<AddHabitEvent>(_onAdd);
    on<ToggleHabitEvent>(_onToggle);
    on<DeleteHabitEvent>(_onDelete);
    on<LoadDemoDataEvent>(_onLoadDemo);
    on<ClearAllEvent>(_onClearAll);
  }

  void _onAdd(AddHabitEvent event, Emitter<HabitsState> emit) {
    _update(emit, state.copyWith(habits: [...state.habits, event.habit]));
  }

  void _onToggle(ToggleHabitEvent event, Emitter<HabitsState> emit) {
    final day = DateUtilsX.dateOnly(event.day);
    if (day.isAfter(DateUtilsX.dateOnly(DateTime.now()))) return; // будущее нельзя

    // Глубокая копия: новый Map и новые Set. Старое состояние не мутируем,
    // иначе Equatable сочтёт состояния равными и экран не обновится.
    final completions = state.completions
        .map((id, days) => MapEntry(id, Set<String>.of(days)));
    final days = completions.putIfAbsent(event.habitId, () => <String>{});
    final key = DateUtilsX.dayKey(day);
    if (!days.remove(key)) days.add(key);

    _update(emit, state.copyWith(completions: completions));
  }

  void _onDelete(DeleteHabitEvent event, Emitter<HabitsState> emit) {
    final completions = Map<String, Set<String>>.of(state.completions)
      ..remove(event.habitId);
    _update(
      emit,
      state.copyWith(
        habits: state.habits.where((h) => h.id != event.habitId).toList(),
        completions: completions,
      ),
    );
  }

  void _onLoadDemo(LoadDemoDataEvent event, Emitter<HabitsState> emit) {
    final now = DateTime.now();
    final demo = DemoData.habits(now);
    final existingIds = state.habits.map((h) => h.id).toSet();
    _update(
      emit,
      state.copyWith(
        habits: [
          ...state.habits,
          ...demo.where((h) => !existingIds.contains(h.id)),
        ],
        completions: {...state.completions, ...DemoData.completions(now)},
      ),
    );
  }

  void _onClearAll(ClearAllEvent event, Emitter<HabitsState> emit) {
    _update(emit, const HabitsState());
  }

  /// Одна точка обновления: emit + сохранение.
  void _update(Emitter<HabitsState> emit, HabitsState newState) {
    emit(newState); // 1) экраны перерисовываются
    _saveLocal(newState); // 2) диск (Kill App & Restart)
  }

  void _saveLocal(HabitsState s) {
    _storage.saveHabits(s.habits);
    _storage.saveCompletions(s.completions);
  }
}
