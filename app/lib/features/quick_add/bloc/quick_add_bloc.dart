import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'quick_add_event.dart';
part 'quick_add_state.dart';

class QuickAddBloc extends Bloc<QuickAddEvent, QuickAddState> {
  QuickAddBloc() : super(const QuickAddInitial()) {
    // TODO: register event handlers with on<Event>(...).
  }
}
