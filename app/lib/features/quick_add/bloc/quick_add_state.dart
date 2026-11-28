part of 'quick_add_bloc.dart';

sealed class QuickAddState extends Equatable {
  const QuickAddState();

  @override
  List<Object?> get props => [];
}

final class QuickAddInitial extends QuickAddState {
  const QuickAddInitial();
}

// TODO: add QuickAdd states.
