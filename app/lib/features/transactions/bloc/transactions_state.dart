part of 'transactions_bloc.dart';

sealed class TransactionState extends Equatable {
  const TransactionState();

  @override
  List<Object?> get props => [];
}

final class TransactionInitial extends TransactionState {
  const TransactionInitial();
}

final class TransactionSaving extends TransactionState {
  const TransactionSaving();
}

/// Saved. [isNew] is true for an add, false for an edit.
final class TransactionSaved extends TransactionState {
  const TransactionSaved(this.transaction, {required this.isNew});

  final Transaction transaction;
  final bool isNew;

  @override
  List<Object?> get props => [transaction, isNew];
}

final class TransactionDeleted extends TransactionState {
  const TransactionDeleted(this.transaction);

  final Transaction transaction;

  @override
  List<Object?> get props => [transaction];
}

/// Something went wrong; [message] is safe to show on screen.
final class TransactionFailure extends TransactionState {
  const TransactionFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
