import '../core/validators.dart';

class SpamCheckResult {
  const SpamCheckResult({
    required this.allowed,
    this.reason,
  });

  final bool allowed;
  final String? reason;
}

/// Lightweight client-side spam prevention:
/// - Enforces a short cooldown between consecutive submissions per action key.
/// - Blocks identical duplicate submissions within the active session.
/// - Flags repetitive character floods or excessive URLs.
class SpamGuard {
  SpamGuard({
    this.cooldown = const Duration(seconds: 3),
  });

  final Duration cooldown;
  final Map<String, DateTime> _lastActionAt = {};
  final Map<String, String> _lastContent = {};

  SpamCheckResult checkSubmission({
    required String actionKey,
    required String content,
    DateTime? now,
  }) {
    final current = now ?? DateTime.now();
    final cleaned = DonoraValidators.sanitizeText(content);

    if (DonoraValidators.containsSpamContent(cleaned)) {
      return const SpamCheckResult(
        allowed: false,
        reason: 'Submission blocked: repetitive or spam-like content detected.',
      );
    }

    final previousTime = _lastActionAt[actionKey];
    if (previousTime != null) {
      final elapsed = current.difference(previousTime);
      if (elapsed < cooldown) {
        final waitSec = (cooldown - elapsed).inSeconds.clamp(1, 60);
        return SpamCheckResult(
          allowed: false,
          reason: 'Please wait ${waitSec}s before submitting again.',
        );
      }
    }

    final normalized = cleaned.toLowerCase();
    if (normalized.isNotEmpty && _lastContent[actionKey] == normalized) {
      return const SpamCheckResult(
        allowed: false,
        reason: 'Duplicate submission detected.',
      );
    }

    _lastActionAt[actionKey] = current;
    _lastContent[actionKey] = normalized;
    return const SpamCheckResult(allowed: true);
  }

  void reset() {
    _lastActionAt.clear();
    _lastContent.clear();
  }
}
