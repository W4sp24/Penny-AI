part of 'scan_bloc.dart';

sealed class ScanEvent extends Equatable {
  const ScanEvent();

  @override
  List<Object?> get props => [];
}

/// A receipt photo was taken or picked (FR-10). Upload it and ask Penny
/// to read it (FR-11 to FR-13).
final class ScanStarted extends ScanEvent {
  const ScanStarted(this.photo, this.categories);

  final File photo;
  final List<Category> categories;

  @override
  List<Object?> get props => [photo.path, categories];
}
