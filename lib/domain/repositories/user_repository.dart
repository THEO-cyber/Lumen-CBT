import 'package:lumen/domain/entities/user_account.dart';
import 'package:lumen/domain/enums.dart';

abstract class UserRepository {
  Future<UserAccount?> findByUsername(String username);
  Future<UserAccount?> findById(String id);
  Future<void> insert(UserAccount user);
  Future<void> update(UserAccount user);

  /// Used by the setup wizard to decide whether first-launch setup is
  /// still required (FR-AUTH-01).
  Future<bool> anyUserExists();

  Future<List<UserAccount>> listByRole(UserRole role);
}
