import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/failure.dart';
import '../../../data/models/category.dart';
import '../../../data/models/scan_result.dart';
import '../../../data/repositories/ai_repository.dart';

part 'quick_add_event.dart';
part 'quick_add_state.dart';

/// Sends a typed sentence to Penny (the parse_quick_add function) and
/// returns what it understood (FR-15 to FR-17).
class QuickAddBloc extends Bloc<QuickAddEvent, QuickAddState> {
  QuickAddBloc({
    required AiRepository aiRepository,
    required this.baseCurrency,
  })  : _ai = aiRepository,
        super(const QuickAddInitial()) {
    on<QuickAddSubmitted>(_onSubmitted);
  }

  final AiRepository _ai;
  final String baseCurrency;

  Future<void> _onSubmitted(
    QuickAddSubmitted event,
    Emitter<QuickAddState> emit,
  ) async {
    final text = event.text.trim();
    if (text.isEmpty) return;

    emit(const QuickAddLoading());
    try {
      final result = await _ai.parseText(
        text,
        baseCurrency: baseCurrency,
        categories: event.categories,
      );
      emit(QuickAddSuccess(result));
    } on Failure catch (e) {
      emit(QuickAddFailure(e.message));
    }
  }
}
