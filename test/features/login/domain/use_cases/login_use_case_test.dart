import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:qribar_cocina/app/types/result.dart';
import 'package:qribar_cocina/features/login/domain/repositories/login_repository.dart';
import 'package:qribar_cocina/features/login/domain/use_cases/login_user_use_case.dart';
import 'package:qribar_cocina/features/login/domain/use_cases/login_user_use_case_impl.dart';

// Mock del repository
class MockLoginRepository extends Mock implements LoginRepository {}

void main() {
  late LoginUserUseCase useCase;
  late MockLoginRepository mockRepository;

  setUp(() {
    mockRepository = MockLoginRepository();
    useCase = LoginUserUseCaseImpl(mockRepository);
  });

  test(
    'should call loginWithEmailAndPassword and return Result<void>',
    () async {
      // Arrange
      const email = 'test@example.com';
      const password = '123456';
      const expectedResult = Result<void>.success(null);

      when(
        () => mockRepository.loginWithEmailAndPassword(
          email: email,
          password: password,
        ),
      ).thenAnswer((_) async => expectedResult);

      // Act
      final result = await useCase.call(email: email, password: password);

      // Assert
      expect(result, expectedResult);
      verify(
        () => mockRepository.loginWithEmailAndPassword(
          email: email,
          password: password,
        ),
      ).called(1);
      verifyNoMoreInteractions(mockRepository);
    },
  );
}
