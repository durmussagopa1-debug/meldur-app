import 'dart:async';

typedef ConfirmationPrompt = Future<bool> Function({
  required String action,
  required String details,
});

class ConfirmationGate {
  ConfirmationGate._();
  static final ConfirmationGate instance = ConfirmationGate._();

  ConfirmationPrompt? _prompt;

  void registerPrompt(ConfirmationPrompt prompt) {
    _prompt = prompt;
  }

  void clearPrompt() {
    _prompt = null;
  }

  Future<bool> requestApproval({
    required String action,
    required String details,
  }) async {
    final prompt = _prompt;
    if (prompt == null) {
      // UI onay kancası bağlı değilse güvenli varsayılan: reddet
      return false;
    }
    return prompt(action: action, details: details);
  }
}
