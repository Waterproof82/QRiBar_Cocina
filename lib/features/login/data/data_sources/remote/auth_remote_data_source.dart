/// Abstract interface defining the contract for remote authentication operations.
///
/// This data source handles Firebase authentication interactions.
abstract interface class AuthRemoteDataSource {
  /// Signs in a user with the provided [email] and [password].
  ///
  /// Throws an exception on authentication failure.
  Future<void> signInWithEmailAndPassword({
    required String email,
    required String password,
  });

  /// Signs out the currently authenticated user.
  Future<void> signOut();

  /// Returns the email of the currently authenticated user, or null if not signed in.
  String? getCurrentEmail();

  /// Signs in with stored credentials for biometric re-authentication.
  ///
  /// Returns the result of the sign-in operation.
  Future<void> signInWithStoredCredentials({
    required String email,
    required String password,
  });
}
