import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants.dart';
import '../core/validators.dart';
import '../models/user_account.dart';
import '../utils/id_generator.dart';
import '../utils/password_hasher.dart';
import 'firebase_service.dart';

class AuthResult {
  const AuthResult({
    required this.success,
    this.message,
    this.user,
    this.otpCode,
  });

  final bool success;
  final String? message;
  final UserAccount? user;
  final String? otpCode;
}

class AuthService extends ChangeNotifier {
  AuthService({FirebaseService? firebaseService})
      : _firebase = firebaseService ?? FirebaseService();

  static const int maxFailedAttempts = 5;
  static const Duration lockoutDuration = Duration(seconds: 30);

  final FirebaseService _firebase;

  List<UserAccount> _users = [];
  UserAccount? _currentUser;
  String? _activeSessionToken;
  bool _initialized = false;

  int _failedAttempts = 0;
  DateTime? _lockoutUntil;

  // Pending in-memory OTP challenges (never persisted in plaintext).
  String? _pendingOtpCode;
  String? _pendingOtpUserId;
  DateTime? _pendingOtpExpiry;

  bool get initialized => _initialized;
  bool get isAuthenticated => _currentUser != null;
  UserAccount? get currentUser => _currentUser;
  List<UserAccount> get users => List.unmodifiable(_users);
  int get registeredUserCount => _users.length;
  int get failedAttempts => _failedAttempts;

  Duration get remainingLockout {
    final until = _lockoutUntil;
    if (until == null) return Duration.zero;
    final diff = until.difference(DateTime.now());
    if (diff.isNegative) {
      _lockoutUntil = null;
      _failedAttempts = 0;
      return Duration.zero;
    }
    return diff;
  }

  bool get isLockedOut => remainingLockout > Duration.zero;

  Future<void> initialize() async {
    if (_initialized) return;
    final prefs = await SharedPreferences.getInstance();

    final rawUsers = prefs.getString(DonoraConstants.storageKeyUsers);
    if (rawUsers != null && rawUsers.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawUsers);
        if (decoded is List) {
          _users = decoded
              .whereType<Map<String, dynamic>>()
              .map(UserAccount.fromJson)
              .toList();
        }
      } catch (_) {
        _users = [];
      }
    }

    final rawSession = prefs.getString(DonoraConstants.storageKeySession);
    if (rawSession != null && rawSession.isNotEmpty) {
      try {
        final session = jsonDecode(rawSession);
        if (session is Map<String, dynamic>) {
          final userId = session['userId'] as String?;
          final token = session['token'] as String?;
          final remember = (session['remember'] as bool?) ?? false;
          if (remember && userId != null && token != null && token.isNotEmpty) {
            final match = _findById(userId);
            if (match != null) {
              _currentUser = match;
              _activeSessionToken = token;
            }
          }
        }
      } catch (_) {
        // Ignore corrupted session payload.
      }
    }

    _initialized = true;
    notifyListeners();
  }

  Future<AuthResult> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required bool rememberMe,
    bool requireVerification = true,
  }) async {
    final cleanName = fullName.trim();
    final normalizedEmail = DonoraValidators.normalizeEmail(email);
    final normalizedPhone = DonoraValidators.normalizePhone(phone);

    if (cleanName.isEmpty) {
      return const AuthResult(success: false, message: 'Full name is required.');
    }
    final emailErr = DonoraValidators.email(normalizedEmail, required: true);
    if (emailErr != null) {
      return AuthResult(success: false, message: emailErr);
    }
    final phoneErr = DonoraValidators.phone(normalizedPhone, required: true);
    if (phoneErr != null) {
      return AuthResult(success: false, message: phoneErr);
    }
    final pwdErr = DonoraValidators.strongPassword(password);
    if (pwdErr != null) {
      return AuthResult(success: false, message: pwdErr);
    }

    if (_users.any((u) => DonoraValidators.normalizeEmail(u.email) == normalizedEmail)) {
      return const AuthResult(
        success: false,
        message: 'An account with this email already exists.',
      );
    }
    if (_users.any((u) => DonoraValidators.normalizePhone(u.phone) == normalizedPhone)) {
      return const AuthResult(
        success: false,
        message: 'An account with this phone number already exists.',
      );
    }

    final salt = PasswordHasher.generateSalt();
    final hash = PasswordHasher.hashPassword(password, salt: salt);
    final user = UserAccount(
      id: IdGenerator.nextId('user'),
      fullName: cleanName,
      email: normalizedEmail,
      phone: phone.trim(),
      passwordHash: hash,
      passwordSalt: salt,
      hashIterations: PasswordHasher.defaultIterations,
      createdAt: DateTime.now(),
      isVerified: !requireVerification,
    );

    _users = [..._users, user];
    await _saveUsers();
    await _firebase.syncRegister(
      email: normalizedEmail,
      password: password,
      displayName: cleanName,
    );

    if (requireVerification) {
      final code = _issueOtp(user.id);
      return AuthResult(
        success: true,
        user: user,
        otpCode: code,
        message: 'Verification code generated.',
      );
    }

    await _startSession(user, remember: rememberMe);
    return AuthResult(success: true, user: user);
  }

  Future<AuthResult> verifyRegistrationOtp({
    required String userId,
    required String code,
    required bool rememberMe,
  }) async {
    if (!_validateOtp(userId: userId, code: code)) {
      return const AuthResult(
        success: false,
        message: 'Invalid or expired verification code.',
      );
    }

    final user = _findById(userId);
    if (user == null) {
      return const AuthResult(success: false, message: 'Account not found.');
    }

    final verified = user.copyWith(isVerified: true);
    _users = [
      for (final u in _users) u.id == verified.id ? verified : u,
    ];
    _clearOtp();
    await _saveUsers();
    await _startSession(verified, remember: rememberMe);
    return AuthResult(success: true, user: verified);
  }

  Future<AuthResult> login({
    required AuthMethod method,
    required String identifier,
    required String password,
    required bool rememberMe,
  }) async {
    if (isLockedOut) {
      final seconds = remainingLockout.inSeconds.clamp(1, 30);
      return AuthResult(
        success: false,
        message: 'Too many failed attempts. Try again in ${seconds}s.',
      );
    }

    final user = _findByIdentifier(method: method, identifier: identifier);
    if (user == null) {
      _recordFailure();
      return AuthResult(
        success: false,
        message: method == AuthMethod.email
            ? 'Invalid email or password.'
            : 'Invalid phone number or password.',
      );
    }

    final valid = PasswordHasher.verifyPassword(
      password: password,
      salt: user.passwordSalt,
      expectedHash: user.passwordHash,
      iterations: user.hashIterations,
    );

    if (!valid) {
      _recordFailure();
      if (isLockedOut) {
        return AuthResult(
          success: false,
          message:
              'Account temporarily locked for ${lockoutDuration.inSeconds} seconds.',
        );
      }
      final left = maxFailedAttempts - _failedAttempts;
      return AuthResult(
        success: false,
        message: 'Incorrect credentials. $left attempt${left == 1 ? '' : 's'} remaining.',
      );
    }

    _failedAttempts = 0;
    _lockoutUntil = null;
    await _startSession(user, remember: rememberMe);
    await _firebase.syncSignIn(email: user.email, password: password);
    return AuthResult(success: true, user: user);
  }

  AuthResult requestPasswordReset({
    required AuthMethod method,
    required String identifier,
  }) {
    final user = _findByIdentifier(method: method, identifier: identifier);
    if (user == null) {
      return AuthResult(
        success: false,
        message: method == AuthMethod.email
            ? 'No account found with that email.'
            : 'No account found with that phone number.',
      );
    }

    final code = _issueOtp(user.id);
    return AuthResult(
      success: true,
      user: user,
      otpCode: code,
      message: 'Verification code ready.',
    );
  }

  Future<AuthResult> resetPassword({
    required String userId,
    required String code,
    required String newPassword,
  }) async {
    if (!_validateOtp(userId: userId, code: code)) {
      return const AuthResult(
        success: false,
        message: 'Invalid or expired verification code.',
      );
    }

    final pwdErr = DonoraValidators.strongPassword(newPassword);
    if (pwdErr != null) {
      return AuthResult(success: false, message: pwdErr);
    }

    final user = _findById(userId);
    if (user == null) {
      return const AuthResult(success: false, message: 'Account not found.');
    }

    final newSalt = PasswordHasher.generateSalt();
    final newHash = PasswordHasher.hashPassword(newPassword, salt: newSalt);
    final updated = user.copyWith(
      passwordHash: newHash,
      passwordSalt: newSalt,
      hashIterations: PasswordHasher.defaultIterations,
    );

    _users = [
      for (final u in _users) u.id == updated.id ? updated : u,
    ];
    if (_currentUser?.id == updated.id) {
      _currentUser = updated;
    }
    _failedAttempts = 0;
    _lockoutUntil = null;
    _clearOtp();

    await _saveUsers();
    notifyListeners();
    return AuthResult(success: true, user: updated, message: 'Password updated.');
  }

  Future<AuthResult> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _currentUser;
    if (user == null) {
      return const AuthResult(success: false, message: 'You are not signed in.');
    }

    final verified = PasswordHasher.verifyPassword(
      password: currentPassword,
      salt: user.passwordSalt,
      expectedHash: user.passwordHash,
      iterations: user.hashIterations,
    );
    if (!verified) {
      return const AuthResult(
        success: false,
        message: 'Current password is incorrect.',
      );
    }

    final pwdErr = DonoraValidators.strongPassword(newPassword);
    if (pwdErr != null) {
      return AuthResult(success: false, message: pwdErr);
    }

    final newSalt = PasswordHasher.generateSalt();
    final newHash = PasswordHasher.hashPassword(newPassword, salt: newSalt);
    final updated = user.copyWith(
      passwordHash: newHash,
      passwordSalt: newSalt,
      hashIterations: PasswordHasher.defaultIterations,
    );

    _users = [
      for (final u in _users) u.id == updated.id ? updated : u,
    ];
    _currentUser = updated;
    await _saveUsers();
    notifyListeners();
    return AuthResult(
      success: true,
      user: updated,
      message: 'Password changed successfully.',
    );
  }

  Future<AuthResult> updateProfile({
    required String fullName,
    required String email,
    required String phone,
    int? avatarHex,
    String? photoBase64,
  }) async {
    final user = _currentUser;
    if (user == null) {
      return const AuthResult(success: false, message: 'Not signed in.');
    }

    final cleanName = fullName.trim();
    if (cleanName.isEmpty) {
      return const AuthResult(
        success: false,
        message: 'Full name is required.',
      );
    }
    final emailErr = DonoraValidators.email(email, required: true);
    if (emailErr != null) {
      return AuthResult(success: false, message: emailErr);
    }
    final phoneErr = DonoraValidators.phone(phone, required: true);
    if (phoneErr != null) {
      return AuthResult(success: false, message: phoneErr);
    }

    final updated = user.copyWith(
      fullName: cleanName,
      email: DonoraValidators.normalizeEmail(email),
      phone: phone.trim(),
      avatarHex: avatarHex ?? user.avatarHex,
      photoBase64: photoBase64 ?? user.photoBase64,
    );
    _users = [
      for (final u in _users) u.id == updated.id ? updated : u,
    ];
    _currentUser = updated;
    await _saveUsers();
    notifyListeners();
    return AuthResult(
      success: true,
      user: updated,
      message: 'Profile updated successfully.',
    );
  }

  Future<void> toggleUserVerified(String userId) async {
    _users = [
      for (final u in _users)
        u.id == userId ? u.copyWith(isVerified: !u.isVerified) : u,
    ];
    if (_currentUser?.id == userId) {
      _currentUser = _findById(userId);
    }
    await _saveUsers();
    notifyListeners();
  }

  Future<void> deleteUser(String userId) async {
    _users = _users.where((u) => u.id != userId).toList();
    if (_currentUser?.id == userId) {
      await signOut();
    } else {
      await _saveUsers();
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    _currentUser = null;
    _activeSessionToken = null;
    await _firebase.syncSignOut();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(DonoraConstants.storageKeySession);
    notifyListeners();
  }

  String? get activeSessionToken => _activeSessionToken;

  UserAccount? _findById(String id) {
    for (final user in _users) {
      if (user.id == id) return user;
    }
    return null;
  }

  UserAccount? _findByIdentifier({
    required AuthMethod method,
    required String identifier,
  }) {
    if (method == AuthMethod.email) {
      final target = DonoraValidators.normalizeEmail(identifier);
      for (final user in _users) {
        if (DonoraValidators.normalizeEmail(user.email) == target) return user;
      }
    } else {
      final target = DonoraValidators.normalizePhone(identifier);
      if (target.isEmpty) return null;
      for (final user in _users) {
        if (DonoraValidators.normalizePhone(user.phone) == target) return user;
      }
    }
    return null;
  }

  String _issueOtp(String userId) {
    final code = PasswordHasher.generateOtpCode();
    _pendingOtpCode = code;
    _pendingOtpUserId = userId;
    _pendingOtpExpiry = DateTime.now().add(const Duration(minutes: 5));
    return code;
  }

  bool _validateOtp({required String userId, required String code}) {
    final expiry = _pendingOtpExpiry;
    if (_pendingOtpUserId != userId || _pendingOtpCode == null || expiry == null) {
      return false;
    }
    if (DateTime.now().isAfter(expiry)) {
      _clearOtp();
      return false;
    }
    return _pendingOtpCode == code.trim();
  }

  void _clearOtp() {
    _pendingOtpCode = null;
    _pendingOtpUserId = null;
    _pendingOtpExpiry = null;
  }

  void _recordFailure() {
    _failedAttempts += 1;
    if (_failedAttempts >= maxFailedAttempts) {
      _lockoutUntil = DateTime.now().add(lockoutDuration);
    }
    notifyListeners();
  }

  Future<void> _startSession(UserAccount user, {required bool remember}) async {
    _currentUser = user;
    _activeSessionToken = PasswordHasher.generateSessionToken();
    final prefs = await SharedPreferences.getInstance();
    if (remember) {
      final payload = jsonEncode({
        'userId': user.id,
        'token': _activeSessionToken,
        'remember': true,
      });
      await prefs.setString(DonoraConstants.storageKeySession, payload);
    } else {
      await prefs.remove(DonoraConstants.storageKeySession);
    }
    notifyListeners();
  }

  Future<void> _saveUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final payload = jsonEncode(_users.map((u) => u.toJson()).toList());
    await prefs.setString(DonoraConstants.storageKeyUsers, payload);
  }
}
