part of 'scan_bloc.dart';

sealed class ScanState extends Equatable {
  const ScanState();

  @override
  List<Object?> get props => [];
}

final class ScanInitial extends ScanState {
  const ScanInitial();
}

// TODO: add Scan states.
