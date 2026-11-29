part of 'quick_add_bloc.dart';

sealed class QuickAddState extends Equatable {
  const QuickAddState();

  @override
  List<Object?> get props => [];
}

final class QuickAddInitial extends QuickAddState {
  const QuickAddInitial();
}

final class QuickAddLoading extends QuickAddState {
  const QuickAddLoading();
}

/// Penny read the sentence. The form fills itself from [result] (FR-16);
/// nothing is saved until the person taps Add (FR-17).
final class QuickAddSuccess extends QuickAddState {
  const QuickAddSuccess(this.result);

  final ScanResult result;

  @override
  List<Object?> get props => [result];
}

final class QuickAddFailure extends QuickAddState {
  const QuickAddFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
