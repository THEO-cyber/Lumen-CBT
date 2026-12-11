import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lumen/domain/entities/student_account.dart';
import 'package:lumen/domain/entities/user_account.dart';

/// Who, if anyone, is currently logged in on this machine. Lumen is a
/// single-session desktop app (one student/teacher/admin at a time), so
/// this is process-wide state rather than per-route.
sealed class SessionState extends Equatable {
  const SessionState();
}

class LoggedOut extends SessionState {
  const LoggedOut();

  @override
  List<Object?> get props => [];
}

/// SuperAdmin or Teacher.
class StaffSession extends SessionState {
  const StaffSession(this.user);
  final UserAccount user;

  @override
  List<Object?> get props => [user];
}

class StudentSession extends SessionState {
  const StudentSession(this.account);
  final StudentAccount account;

  @override
  List<Object?> get props => [account];
}

class SessionController extends Notifier<SessionState> {
  @override
  SessionState build() => const LoggedOut();

  void loginStaff(UserAccount user) => state = StaffSession(user);
  void loginStudent(StudentAccount account) => state = StudentSession(account);
  void logout() => state = const LoggedOut();

  /// Refreshes the signed-in staff member's cached account (e.g. after a
  /// password change) without requiring them to log in again.
  void updateStaffUser(UserAccount user) {
    if (state is StaffSession) state = StaffSession(user);
  }
}

final sessionProvider = NotifierProvider<SessionController, SessionState>(SessionController.new);
