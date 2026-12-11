import 'package:equatable/equatable.dart';

import 'package:lumen/domain/entities/user_account.dart';

/// A student's [UserAccount] and [StudentProfile] together, since the two
/// rows are always created, read and locked as one unit.
class StudentAccount extends Equatable {
  const StudentAccount({required this.user, required this.profile});

  final UserAccount user;
  final StudentProfile profile;

  @override
  List<Object?> get props => [user, profile];
}
