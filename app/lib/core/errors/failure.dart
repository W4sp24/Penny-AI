import 'package:equatable/equatable.dart';

/// Error type repositories return instead of throwing raw exceptions.
class Failure extends Equatable {
  const Failure(this.message, {this.code});

  final String message;
  final String? code;

  @override
  List<Object?> get props => [message, code];
}
