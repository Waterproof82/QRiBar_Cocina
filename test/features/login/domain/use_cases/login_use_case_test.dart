import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:qribar_cocina/app/types/result.dart';
import 'package:qribar_cocina/features/login/domain/ports/login_port.dart';
import 'package:qribar_cocina/features/login/domain/use_cases/login_use_case.dart';
import 'package:qribar_cocina/features/login/domain/use_cases/login_use_case_impl.dart';

// Mock del port
class MockLoginPort extends Mock implements LoginPort {}

void main() {
  late LoginUseCase useCase;
  late MockLoginPort mockPort;

  setUp(() {
    mockPort = MockLoginPort();
    useCase = LoginUseCaseImpl(mockPort);
  });

  test(
    'should call loginWithEmailAndPassword and return Result<void>',
    () async {
      // Arrange
      const email = 'test@example.com';
      const password = '123456';
      const expectedResult = Result<void>.success(null);

      when(
        () => mockPort.loginWithEmailAndPassword(
          email: email,
          password: password,
        ),
      ).thenAnswer((_) async => expectedResult);

      // Act
      final result = await useCase.call(email: email, password: password);

      // Assert
      expect(result, expectedResult);
      verify(
        () => mockPort.loginWithEmailAndPassword(
          email: email,
          password: password,
        ),
      ).called(1);
      verifyNoMoreInteractions(mockPort);
    },
  );
}
