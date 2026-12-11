import 'package:equatable/equatable.dart';

/// Base type for expected, business-meaningful failures that flow through
/// [Result] rather than being thrown. Each subtype corresponds to a class of
/// requirement failure called out in the SRS (validation, auth, state, ...).
sealed class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [runtimeType, message];

  @override
  String toString() => '$runtimeType: $message';
}

/// Input failed validation before it ever reached a business rule
/// (e.g. a CSV row missing a required column).
final class ValidationFailure extends Failure {
  const ValidationFailure(super.message, {this.fieldErrors = const {}});

  /// Field name -> human-readable reason, for form/import surfaces.
  final Map<String, String> fieldErrors;

  @override
  List<Object?> get props => [...super.props, fieldErrors];
}

/// Credentials were wrong, the account is locked, or the session expired.
final class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

/// The caller is authenticated but not permitted to perform the action.
final class PermissionFailure extends Failure {
  const PermissionFailure(super.message);
}

/// The requested entity does not exist (or is soft-deleted).
final class NotFoundFailure extends Failure {
  const NotFoundFailure(super.message);
}

/// The write would violate a uniqueness or business invariant
/// (duplicate exam number, overlapping active attempt, ...).
final class ConflictFailure extends Failure {
  const ConflictFailure(super.message);
}

/// The entity is not in a state that allows the requested transition
/// (e.g. submitting an already-submitted attempt).
final class InvalidStateFailure extends Failure {
  const InvalidStateFailure(super.message);
}

/// A time-based rule was violated: exam window closed, deadline passed, ...
final class TimingFailure extends Failure {
  const TimingFailure(super.message);
}

/// Wraps an unexpected lower-layer error (I/O, DB) that a use case chose to
/// surface as a Result instead of letting propagate as an exception.
final class UnexpectedFailure extends Failure {
  const UnexpectedFailure(super.message, {this.cause});

  final Object? cause;

  @override
  List<Object?> get props => [...super.props, cause];
}
