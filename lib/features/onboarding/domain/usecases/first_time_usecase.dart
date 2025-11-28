abstract interface class FirstTimeUseCase {
  Future<bool> isFirstTime();
  Future<void> setFirstTime();
  Future<void> resetFirstTime();
}
