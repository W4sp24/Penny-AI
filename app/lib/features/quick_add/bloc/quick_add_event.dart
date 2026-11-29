part of 'quick_add_bloc.dart';

sealed class QuickAddEvent extends Equatable {
  const QuickAddEvent();

  @override
  List<Object?> get props => [];
}

/// The person typed a sentence like "lunch 180 at Jollibee" and tapped
/// send (FR-15). [categories] are sent along so Penny picks one of them.
final class QuickAddSubmitted extends QuickAddEvent {
  const QuickAddSubmitted(this.text, this.categories);

  final String text;
  final List<Category> categories;

  @override
  List<Object?> get props => [text, categories];
}
