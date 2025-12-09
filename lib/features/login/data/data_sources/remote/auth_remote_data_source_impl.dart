import 'package:firebase_auth/firebase_auth.dart';
import 'package:qribar_cocina/app/types/repository_error.dart';
import 'package:qribar_cocina/app/types/result.dart';
import 'package:qribar_cocina/features/login/data/data_sources/remote/auth_remote_data_source.dart';

/// Concrete implementation of [AuthRemoteDataSource].
///
/// This class provides authentication operations using Firebase Authentication.
final class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  /// The instance of [FirebaseAuth] used for authentication.
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Creates an instance of [AuthRemoteDataSourceImpl].
  AuthRemoteDataSourceImpl();

  @override
  Future<void> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );
  }

  @override
  Future<Result<void>> signInWithStoredCredentials({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return const Result.success(null);
    } on FirebaseAuthException catch (e) {
      return Result.failure(
        error: RepositoryError.fromFirebaseAuthError(e.code),
      );
    } catch (e) {
      return const Result.failure(error: RepositoryError.serverError());
    }
  }

  @override
  Future<void> signOut() async {
    await _auth.signOut();
  }

  @override
  String? getCurrentEmail() {
    return _auth.currentUser?.email;
  }
}
