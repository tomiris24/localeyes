import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../data/mock_backend.dart';
import '../providers/auth_controller.dart';

/// "I forgot my password", in two steps: ask for a code, then use it.
///
/// We mail a one-time code rather than a new password. A password sent by
/// email sits in a mailbox for ever and travels through servers nobody here
/// controls; a code that works once and expires in half an hour does not.
class ForgotPasswordSheet extends StatefulWidget {
  const ForgotPasswordSheet({super.key, this.email = ''});

  /// Whatever was typed into the sign-in form, so it does not have to be
  /// typed twice.
  final String email;

  @override
  State<ForgotPasswordSheet> createState() => _ForgotPasswordSheetState();
}

class _ForgotPasswordSheetState extends State<ForgotPasswordSheet> {
  late final TextEditingController _email = TextEditingController(
    text: widget.email,
  );
  final TextEditingController _code = TextEditingController();
  final TextEditingController _password = TextEditingController();

  bool _codeSent = false;
  bool _busy = false;
  String? _note;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    final String email = _email.text.trim();
    if (!email.contains('@')) {
      setState(() => _error = 'Enter the address you signed up with');
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final String message = await AuthController.instance.forgotPassword(
        email: email,
      );
      if (!mounted) return;
      setState(() {
        _busy = false;
        _codeSent = true;
        _note = message;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = error.message;
      });
    }
  }

  Future<void> _reset() async {
    setState(() {
      _busy = true;
      _error = null;
    });

    final bool ok = await AuthController.instance.resetPassword(
      email: _email.text.trim(),
      code: _code.text.trim(),
      password: _password.text,
    );
    if (!mounted) return;

    if (ok) {
      // Signed in already — the gate behind this sheet swaps the screen.
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _busy = false;
      _error = AuthController.instance.error ?? 'That did not work';
    });
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('Forgot your password', style: text.titleMedium),
          const SizedBox(height: 4),
          Text(
            _codeSent
                ? 'Type the six digits from the email, and the password you '
                      'want instead.'
                : 'We send a six-digit code to your address. It works once '
                      'and expires in 30 minutes.',
            style: text.bodySmall,
          ),
          const SizedBox(height: AppSpacing.lg),
          TextField(
            controller: _email,
            enabled: !_codeSent,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email'),
          ),
          if (_codeSent) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _code,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: const InputDecoration(
                labelText: 'Code from the email',
                counterText: '',
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _password,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'New password',
                helperText: 'At least 6 characters',
              ),
            ),
          ],
          if (_note != null && _error == null) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            Text(_note!, style: text.bodySmall),
          ],
          if (_error != null) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            Text(
              _error!,
              style: text.bodySmall?.copyWith(color: context.palette.error),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _busy ? null : (_codeSent ? _reset : _sendCode),
              child: Text(_codeSent ? 'Set new password' : 'Send me a code'),
            ),
          ),
          if (_codeSent) ...<Widget>[
            const SizedBox(height: AppSpacing.xs),
            TextButton(
              onPressed: _busy ? null : _sendCode,
              child: const Text('Send another code'),
            ),
          ],
        ],
      ),
    );
  }
}
