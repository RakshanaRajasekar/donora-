import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:donora/core/constants.dart';
import 'package:donora/core/validators.dart';
import 'package:donora/services/auth_service.dart';
import 'package:donora/utils/password_hasher.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('PasswordHasher hashes with unique salts and verifies accurately', () {
    final saltA = PasswordHasher.generateSalt();
    final saltB = PasswordHasher.generateSalt();
    expect(saltA, isNot(equals(saltB)));

    final hashA = PasswordHasher.hashPassword('Strong@2026', salt: saltA);
    final hashB = PasswordHasher.hashPassword('Strong@2026', salt: saltB);
    expect(hashA, isNot(equals(hashB)));
    expect(hashA, isNot(equals('Strong@2026')));

    expect(
      PasswordHasher.verifyPassword(
        password: 'Strong@2026',
        salt: saltA,
        expectedHash: hashA,
      ),
      isTrue,
    );
    expect(
      PasswordHasher.verifyPassword(
        password: 'WrongPassword!1',
        salt: saltA,
        expectedHash: hashA,
      ),
      isFalse,
    );
  });

  test('AuthService supports register, OTP verification, email & phone login, and sign out',
      () async {
    final auth = AuthService();
    await auth.initialize();

    final reg = await auth.register(
      fullName: 'Ananya Sharma',
      email: 'Ananya@Example.org',
      phone: '+91 98201 44512',
      password: 'Donora@2026',
      rememberMe: true,
      requireVerification: true,
    );
    expect(reg.success, isTrue);
    expect(reg.otpCode, hasLength(6));
    expect(auth.isAuthenticated, isFalse);

    final badOtp = await auth.verifyRegistrationOtp(
      userId: reg.user!.id,
      code: '000000',
      rememberMe: true,
    );
    expect(badOtp.success, isFalse);

    final verified = await auth.verifyRegistrationOtp(
      userId: reg.user!.id,
      code: reg.otpCode!,
      rememberMe: true,
    );
    expect(verified.success, isTrue);
    expect(auth.isAuthenticated, isTrue);
    expect(auth.currentUser!.isVerified, isTrue);

    // Sign out and confirm login works with BOTH email and formatted phone number.
    await auth.signOut();
    expect(auth.isAuthenticated, isFalse);

    final emailLogin = await auth.login(
      method: AuthMethod.email,
      identifier: 'ananya@example.org',
      password: 'Donora@2026',
      rememberMe: true,
    );
    expect(emailLogin.success, isTrue);

    await auth.signOut();
    final phoneLogin = await auth.login(
      method: AuthMethod.phone,
      identifier: '+919820144512',
      password: 'Donora@2026',
      rememberMe: true,
    );
    expect(phoneLogin.success, isTrue);

    // Persisted session survives reload when rememberMe = true.
    final reloaded = AuthService();
    await reloaded.initialize();
    expect(reloaded.isAuthenticated, isTrue);
    expect(reloaded.currentUser!.email, 'ananya@example.org');
  });

  test('AuthService locks out after 5 failed attempts and supports OTP password reset',
      () async {
    final auth = AuthService();
    await auth.initialize();

    await auth.register(
      fullName: 'Daniel Brooks',
      email: 'daniel@example.org',
      phone: '+1 415 555 0194',
      password: 'Init@Password1',
      rememberMe: false,
      requireVerification: false,
    );
    await auth.signOut();

    for (var i = 0; i < AuthService.maxFailedAttempts; i++) {
      final res = await auth.login(
        method: AuthMethod.email,
        identifier: 'daniel@example.org',
        password: 'Wrong@Password1',
        rememberMe: false,
      );
      expect(res.success, isFalse);
    }
    expect(auth.isLockedOut, isTrue);

    final resetReq = auth.requestPasswordReset(
      method: AuthMethod.phone,
      identifier: '+1 415 555 0194',
    );
    expect(resetReq.success, isTrue);

    final resetDone = await auth.resetPassword(
      userId: resetReq.user!.id,
      code: resetReq.otpCode!,
      newPassword: 'New@Password2',
    );
    expect(resetDone.success, isTrue);
    expect(auth.isLockedOut, isFalse);

    final loginNew = await auth.login(
      method: AuthMethod.email,
      identifier: 'daniel@example.org',
      password: 'New@Password2',
      rememberMe: false,
    );
    expect(loginNew.success, isTrue);
  });

  test('Password strength validator enforces complexity', () {
    expect(DonoraValidators.strongPassword('short'), isNotNull);
    expect(DonoraValidators.strongPassword('alllowercase1!'), isNotNull);
    expect(DonoraValidators.strongPassword('NoDigits!@#'), isNotNull);
    expect(DonoraValidators.strongPassword('NoSymbol1234'), isNotNull);
    expect(DonoraValidators.strongPassword('Valid@Pass1'), isNull);
  });
}
