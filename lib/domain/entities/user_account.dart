import 'package:equatable/equatable.dart';

import 'package:lumen/domain/enums.dart';

/// A login-capable account. SuperAdmin and Teacher authenticate with
/// [username]/[passwordHash]; Student accounts authenticate with only the
/// exam number on their [StudentProfile] (FR-AUTH-02) and never read
/// [passwordHash] - it is set to an unused random value at creation
/// because the column is shared with staff rows.
class UserAccount extends Equatable {
  const UserAccount({
    required this.id,
    required this.role,
    required this.username,
    required this.passwordHash,
    required this.fullName,
    required this.status,
    required this.failedLogins,
    this.lockedUntil,
    required this.mustChangePassword,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  final String id;
  final UserRole role;
  final String username;
  final String passwordHash;
  final String fullName;
  final AccountStatus status;
  final int failedLogins;
  final DateTime? lockedUntil;

  /// FR-AUTH-09: teachers must change a temporary password at first login.
  final bool mustChangePassword;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  bool isLockedAt(DateTime now) =>
      status == AccountStatus.locked &&
      lockedUntil != null &&
      now.isBefore(lockedUntil!);

  UserAccount copyWith({
    String? passwordHash,
    String? fullName,
    AccountStatus? status,
    int? failedLogins,
    DateTime? lockedUntil,
    bool clearLockedUntil = false,
    bool? mustChangePassword,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) =>
      UserAccount(
        id: id,
        role: role,
        username: username,
        passwordHash: passwordHash ?? this.passwordHash,
        fullName: fullName ?? this.fullName,
        status: status ?? this.status,
        failedLogins: failedLogins ?? this.failedLogins,
        lockedUntil: clearLockedUntil ? null : (lockedUntil ?? this.lockedUntil),
        mustChangePassword: mustChangePassword ?? this.mustChangePassword,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt ?? this.deletedAt,
      );

  @override
  List<Object?> get props => [
        id,
        role,
        username,
        passwordHash,
        fullName,
        status,
        failedLogins,
        lockedUntil,
        mustChangePassword,
        createdAt,
        updatedAt,
        deletedAt,
      ];
}

/// Extra fields for a [UserAccount] whose role is [UserRole.student].
class StudentProfile extends Equatable {
  const StudentProfile({
    required this.userId,
    required this.examNumber,
    required this.pinHash,
    required this.classId,
    this.gender,
    this.matricule,
    required this.createdAt,
    required this.updatedAt,
  });

  final String userId;

  /// The only credential a student needs to log in. A SuperAdmin or
  /// Teacher regenerates it per exam sitting, which invalidates the
  /// previous number (FR-AUTH-02/FR-AUTH-04).
  final String examNumber;

  /// Never read by any login path - kept only because the database
  /// column is shared with historical/legacy data and dropping it would
  /// require a schema migration this app does not yet have.
  final String pinHash;
  final String classId;
  final String? gender;
  final String? matricule;
  final DateTime createdAt;
  final DateTime updatedAt;

  StudentProfile copyWith({
    String? examNumber,
    String? pinHash,
    String? classId,
    DateTime? updatedAt,
  }) =>
      StudentProfile(
        userId: userId,
        examNumber: examNumber ?? this.examNumber,
        pinHash: pinHash ?? this.pinHash,
        classId: classId ?? this.classId,
        gender: gender,
        matricule: matricule,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  @override
  List<Object?> get props => [
        userId,
        examNumber,
        pinHash,
        classId,
        gender,
        matricule,
        createdAt,
        updatedAt,
      ];
}
