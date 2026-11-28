import 'package:equatable/equatable.dart';

/// Error type repositories throw instead of raw Firebase exceptions.
/// [message] is safe to show to the user; [code] is the original error code.
class Failure extends Equatable implements Exception {
  const Failure(this.message, {this.code});

  final String message;
  final String? code;

  @override
  List<Object?> get props => [message, code];

  @override
  String toString() => 'Failure($code): $message';
}
