import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/auth/auth_cubit.dart';
import '../core/app_theme.dart';
import '../models/account.dart';
import '../state/auth_controller.dart';
import '../widgets/brand_mark.dart';
import 'forgot_password_sheet.dart';
import 'policy_screen.dart';

/// Which form the screen is showing.
enum AuthMode { signIn, register }

/// The door into LocalEyes: a photograph of the way there, and a white sheet
/// with the form on it.
///
/// It is the first screen of the app when nobody is signed in, and the screen
/// the traveller lands on again after signing out. Both forms share one
/// [Form] and one set of validators — only the extra sign-up fields come and
/// go, so there is one place where a field's rule is written.
///
/// The form is driven by [AuthCubit] through a `BlocConsumer`: `listener`
/// does what happens once (the red SnackBar, the switch to the sign-in form),
/// `builder` only draws the state it is handed.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, this.initialMode});

  /// Defaults to "Log in" on a device where somebody has registered before,
  /// and to the sign-up form on a fresh install.
  final AuthMode? initialMode;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  late AuthMode _mode =
      widget.initialMode ??
      (AuthController.instance.hasAccountOnDevice
          ? AuthMode.signIn
          : AuthMode.register);

  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  UserRole _role = UserRole.traveller;

  // Errors appear while typing only after the first submit attempt, so the
  // form does not shout at somebody who has not finished filling it in.
  AutovalidateMode _autovalidate = AutovalidateMode.disabled;

  bool get _isRegister => _mode == AuthMode.register;

  @override
  void initState() {
    super.initState();
    // Signing out leaves the cubit on its last answer. Clear it after the
    // first frame — emitting during a build is an error — so the form comes
    // back blank instead of showing the old red line.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AuthCubit>().reset();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------- validators

  String? _validateName(String? value) {
    final String name = (value ?? '').trim();
    if (name.isEmpty) return 'Please enter your full name';
    if (name.length < 2) return 'Name is too short';
    return null;
  }

  String? _validateEmail(String? value) {
    final String email = (value ?? '').trim();
    if (email.isEmpty) return 'Please enter your email';

    final int at = email.indexOf('@');
    if (at < 0) return 'Email must contain @';
    if (at == 0) return 'Enter a valid email, for example name@narxoz.kz';

    // Only the domain's dot counts. A dot in the name is ordinary —
    // "name.surname@narxoz.kz" is a real address — so testing the first dot
    // in the whole string rejects most university and company mailboxes.
    final String domain = email.substring(at + 1);
    if (!domain.contains('.')) {
      return 'Email must contain a dot, for example name@narxoz.kz';
    }
    if (domain.contains('@') ||
        domain.startsWith('.') ||
        domain.endsWith('.')) {
      return 'Enter a valid email, for example name@narxoz.kz';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    final String password = value ?? '';
    if (password.isEmpty) return 'Please enter a password';
    if (_isRegister && password.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  String? _validateConfirm(String? value) {
    final String confirm = value ?? '';
    if (confirm.isEmpty) return 'Please repeat the password';
    if (confirm != _passwordController.text) return 'Passwords do not match';
    return null;
  }

  // ---------------------------------------------------------------- actions

  void _switchTo(AuthMode mode) {
    if (_mode == mode) return;
    setState(() {
      _mode = mode;
      _autovalidate = AutovalidateMode.disabled;
      _confirmController.clear();
    });
    context.read<AuthCubit>().reset();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      setState(() => _autovalidate = AutovalidateMode.onUserInteraction);
      return;
    }

    final AuthCubit auth = context.read<AuthCubit>();
    final String email = _emailController.text.trim();

    // Nothing is awaited here: the cubit emits loading, then success or the
    // error, and the listener below reacts to whichever arrives.
    if (_isRegister) {
      auth.register(
        name: _nameController.text.trim(),
        email: email,
        password: _passwordController.text,
        role: _role,
      );
    } else {
      auth.login(email: email, password: _passwordController.text);
    }
  }

  /// The side-effects — everything that happens *once* when the state
  /// changes, and nothing that is drawn.
  void _onAuthState(BuildContext context, AuthState state) {
    if (state is AuthError) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: context.palette.error,
            content: Text(state.message),
          ),
        );

      // The one failure worth more than a red line: the account is already
      // there, so there is nothing to create — show the sign-in form with the
      // email already in it.
      if (state.code == 'email_taken') {
        setState(() {
          _mode = AuthMode.signIn;
          _autovalidate = AutovalidateMode.disabled;
          _passwordController.clear();
          _confirmController.clear();
        });
      }
      return;
    }

    if (state is AuthSuccess) {
      // The route is the gate's job: [AuthController] has just flipped to
      // signed in, so `AuthGate` swaps this screen for the app by itself —
      // this greeting rides on the messenger above both of them.
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text('Welcome, ${state.username.split(' ').first}'),
          ),
        );
    }
  }

  void _socialNotReady(String provider) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            '$provider sign-in is not connected yet — create the account with '
            'an email for now.',
          ),
        ),
      );
  }

  void _openPolicy() => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (BuildContext context) => const PolicyScreen(),
    ),
  );

  // ------------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: _onAuthState,
      builder: (BuildContext context, AuthState state) => _form(context, state),
    );
  }

  Widget _form(BuildContext context, AuthState state) {
    return Scaffold(
      // The sheet's colour, so the page has nothing to show beneath the form
      // once the photograph has scrolled away.
      backgroundColor: context.palette.surface,
      resizeToAvoidBottomInset: false,
      body: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          // Logging in is two fields, so the photograph keeps more of the
          // screen; signing up gives the room back to the form.
          final double hero =
              constraints.maxHeight * (_isRegister ? 0.30 : 0.38);
          const double dip = SheetShape.cornerRadius;

          // One scroll view for the whole page: the photograph is the first
          // block of the page, not a backdrop pinned behind it, so it scrolls
          // up with the form.
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    // A floor, not a fixed height: with a large text scale
                    // the headline takes what it needs instead of
                    // overflowing.
                    ConstrainedBox(
                      constraints: BoxConstraints(minHeight: hero),
                      child: _hero(context, dip),
                    ),
                    Expanded(child: _sheet(context, state)),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// The photograph half: the picture, the mark, and what the app is for.
  ///
  /// The picture bleeds [dip] past the bottom of the block, because the top
  /// corners of the sheet below are rounded off and have to show the
  /// photograph rather than the canvas.
  Widget _hero(BuildContext context, double dip) {
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          bottom: -dip,
          child: Image.asset('assets/images/mangystau.jpg', fit: BoxFit.cover),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          bottom: -dip,
          child: ColoredBox(color: context.palette.photoScrim),
        ),
        // The picture runs under the status bar; only the words keep clear
        // of it.
        SafeArea(bottom: false, child: _heroText(context)),
      ],
    );
  }

  Widget _heroText(BuildContext context) {
    return Container(
      // Full width, because the words are what the photograph behind them is
      // sized against.
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.md,
        AppSpacing.xl,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const BrandMark(color: Colors.white, size: 26),
          const SizedBox(height: AppSpacing.xl),
          Text.rich(
            TextSpan(
              children: <InlineSpan>[
                const TextSpan(text: 'Be a traveler,\nnot a '),
                TextSpan(
                  text: 'tourist',
                  style: TextStyle(color: context.palette.brand),
                ),
              ],
            ),
            style: const TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 34,
              height: 1.15,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const Text(
            'Meet locals, find travel buddies,\nand discover more.',
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 14,
              height: 1.45,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }

  /// The white sheet with the form, curved where it meets the photograph.
  Widget _sheet(BuildContext context, AuthState state) {
    // The sheet is as tall as what is left under the photograph. Logging in
    // needs fewer fields than signing up, so the form is laid out against the
    // full height and the "New here?" line sits on the bottom edge instead of
    // leaving a hole under it. When the fields do not fit — sign-up on a small
    // phone — the spacer collapses and the page scrolls.
    return ClipRRect(
      borderRadius: SheetShape.border,
      child: ColoredBox(
        color: context.palette.surface,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.xxl,
            AppSpacing.xl,
            MediaQuery.viewInsetsOf(context).bottom + AppSpacing.xl,
          ),
          child: Form(
            key: _formKey,
            autovalidateMode: _autovalidate,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _modeToggle(context),
                const SizedBox(height: AppSpacing.lg),
                // The same message the SnackBar carried, but this
                // one stays until the next attempt.
                if (state is AuthError) ...<Widget>[
                  _ServerMessage(message: state.message),
                  const SizedBox(height: AppSpacing.md),
                ],
                if (_isRegister) ...<Widget>[
                  _field(
                    controller: _nameController,
                    hint: 'Full name',
                    icon: Icons.person_outline_rounded,
                    validator: _validateName,
                    capitalise: true,
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                _field(
                  controller: _emailController,
                  hint: 'Email address',
                  icon: Icons.mail_outline_rounded,
                  validator: _validateEmail,
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: AppSpacing.md),
                _field(
                  controller: _passwordController,
                  hint: 'Password',
                  icon: Icons.lock_outline_rounded,
                  validator: _validatePassword,
                  obscure: _obscurePassword,
                  onToggleObscure: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                  onChanged: (_) {
                    if (_autovalidate != AutovalidateMode.disabled) {
                      _formKey.currentState!.validate();
                    }
                  },
                ),
                if (_isRegister) ...<Widget>[
                  const SizedBox(height: AppSpacing.md),
                  _field(
                    controller: _confirmController,
                    hint: 'Confirm password',
                    icon: Icons.lock_outline_rounded,
                    validator: _validateConfirm,
                    obscure: _obscureConfirm,
                    onToggleObscure: () =>
                        setState(() => _obscureConfirm = !_obscureConfirm),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _roleToggle(context),
                ],
                const SizedBox(height: AppSpacing.lg),
                _primaryButton(context, state),
                if (!_isRegister) _forgotLine(context),
                const SizedBox(height: AppSpacing.lg),
                _divider(context),
                const SizedBox(height: AppSpacing.lg),
                _socialButtons(context),
                const SizedBox(height: AppSpacing.lg),
                if (_isRegister) _consentLine(context),
                const Spacer(),
                const SizedBox(height: AppSpacing.md),
                _switchLine(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Only on the sign-in side: there is nothing to recover before an account
  /// exists.
  Widget _forgotLine(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: TextButton(
        onPressed: () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          showDragHandle: true,
          builder: (BuildContext sheetContext) =>
              ForgotPasswordSheet(email: _emailController.text.trim()),
        ),
        child: const Text('Forgot password?'),
      ),
    );
  }

  Widget _modeToggle(BuildContext context) {
    return Container(
      height: 54,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: context.palette.surfaceHigh,
        borderRadius: AppRadius.pillAll,
      ),
      child: Row(
        children: <Widget>[
          _modeTab(context, AuthMode.register, 'Sign up'),
          _modeTab(context, AuthMode.signIn, 'Log in'),
        ],
      ),
    );
  }

  Widget _modeTab(BuildContext context, AuthMode mode, String label) {
    final bool selected = _mode == mode;
    return Expanded(
      child: GestureDetector(
        onTap: () => _switchTo(mode),
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? context.palette.brandDeep : Colors.transparent,
            borderRadius: AppRadius.pillAll,
          ),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : context.palette.inkMuted,
            ),
          ),
        ),
      ),
    );
  }

  /// Which side of the marketplace this account is for. The design has one
  /// form; the product has two kinds of people, and a guide needs to be one
  /// from the first screen so their tours carry their name.
  Widget _roleToggle(BuildContext context) {
    return Row(
      children: <Widget>[
        for (final UserRole role in UserRole.values) ...<Widget>[
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _role = role),
              behavior: HitTestBehavior.opaque,
              child: Container(
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _role == role
                      ? context.palette.chipTint
                      : context.palette.surfaceHigh,
                  borderRadius: AppRadius.pillAll,
                  border: Border.all(
                    color: _role == role
                        ? context.palette.brandDeep
                        : Colors.transparent,
                    width: 1.5,
                  ),
                ),
                child: Text(
                  role == UserRole.traveller ? 'I travel' : 'I guide',
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: _role == role
                        ? context.palette.brandDeep
                        : context.palette.inkMuted,
                  ),
                ),
              ),
            ),
          ),
          if (role == UserRole.traveller) const SizedBox(width: AppSpacing.md),
        ],
      ],
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required String? Function(String?) validator,
    bool obscure = false,
    VoidCallback? onToggleObscure,
    TextInputType? keyboardType,
    bool capitalise = false,
    ValueChanged<String>? onChanged,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      onChanged: onChanged,
      onFieldSubmitted: (_) => _submit(),
      textCapitalization: capitalise
          ? TextCapitalization.words
          : TextCapitalization.none,
      style: TextStyle(
        fontFamily: AppTheme.fontFamily,
        fontSize: 15,
        color: context.palette.ink,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          fontFamily: AppTheme.fontFamily,
          fontSize: 15,
          color: context.palette.inkMuted,
        ),
        prefixIcon: Padding(
          padding: const EdgeInsets.only(
            left: AppSpacing.lg,
            right: AppSpacing.md,
          ),
          child: Icon(icon, size: 20, color: context.palette.inkMuted),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        suffixIcon: onToggleObscure == null
            ? null
            : IconButton(
                onPressed: onToggleObscure,
                icon: Icon(
                  obscure
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 20,
                  color: context.palette.inkMuted,
                ),
              ),
        filled: true,
        fillColor: context.palette.surfaceHigh,
        contentPadding: const EdgeInsets.symmetric(vertical: 18),
        border: const OutlineInputBorder(
          borderRadius: AppRadius.pillAll,
          borderSide: BorderSide.none,
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: AppRadius.pillAll,
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.pillAll,
          borderSide: BorderSide(color: context.palette.brandDeep, width: 1.5),
        ),
        errorBorder: const OutlineInputBorder(
          borderRadius: AppRadius.pillAll,
          borderSide: BorderSide(color: Color(0xFFEF4444)),
        ),
        focusedErrorBorder: const OutlineInputBorder(
          borderRadius: AppRadius.pillAll,
          borderSide: BorderSide(color: Color(0xFFEF4444), width: 1.5),
        ),
      ),
      validator: validator,
    );
  }

  Widget _primaryButton(BuildContext context, AuthState state) {
    return SizedBox(
      height: 58,
      child: ElevatedButton(
        onPressed: state.isBusy ? null : _submit,
        style: ElevatedButton.styleFrom(
          backgroundColor: context.palette.brandDeep,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.pillAll),
        ),
        child: state.isBusy
            ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  // Flexible, so a long label or a large text scale shortens
                  // the word instead of overflowing the button.
                  Flexible(
                    child: Text(
                      _isRegister ? 'Create account' : 'Log in',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  const Icon(Icons.arrow_forward_rounded, size: 19),
                ],
              ),
      ),
    );
  }

  Widget _divider(BuildContext context) {
    final Widget line = Expanded(
      child: Divider(color: context.palette.line, thickness: 1),
    );
    return Row(
      children: <Widget>[
        line,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Text(
            'or continue with',
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 12.5,
              color: context.palette.inkMuted,
            ),
          ),
        ),
        line,
      ],
    );
  }

  /// Google and Apple, honestly: the buttons are here because the product
  /// will have them, and they say so rather than pretending to work.
  Widget _socialButtons(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        _socialButton(
          context,
          const Text(
            'G',
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 21,
              fontWeight: FontWeight.w700,
            ),
          ),
          'Google',
        ),
        const SizedBox(width: AppSpacing.lg),
        // The Apple logo is a glyph of the system font only, so the Material
        // icon is what renders in the app's own typeface.
        _socialButton(context, const Icon(Icons.apple, size: 24), 'Apple'),
      ],
    );
  }

  Widget _socialButton(BuildContext context, Widget mark, String provider) {
    return GestureDetector(
      onTap: () => _socialNotReady(provider),
      child: Container(
        width: 62,
        height: 52,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: context.palette.surface,
          borderRadius: AppRadius.pillAll,
          border: Border.all(color: context.palette.line),
        ),
        child: IconTheme(
          data: IconThemeData(color: context.palette.ink),
          child: DefaultTextStyle(
            style: TextStyle(color: context.palette.ink),
            child: mark,
          ),
        ),
      ),
    );
  }

  /// Consent, as the design states it: signing up is the agreement, and both
  /// documents are one tap away.
  Widget _consentLine(BuildContext context) {
    final TextStyle base = TextStyle(
      fontFamily: AppTheme.fontFamily,
      fontSize: 12.5,
      height: 1.45,
      color: context.palette.inkMuted,
    );
    final TextStyle link = base.copyWith(
      color: context.palette.brandDeep,
      fontWeight: FontWeight.w600,
      decoration: TextDecoration.underline,
      decorationColor: context.palette.brandDeep,
    );

    return Text.rich(
      TextSpan(
        children: <InlineSpan>[
          const TextSpan(text: 'By signing up, you agree to our '),
          TextSpan(
            text: 'Terms of Service',
            style: link,
            recognizer: TapGestureRecognizer()..onTap = _openPolicy,
          ),
          const TextSpan(text: ' and '),
          TextSpan(
            text: 'Privacy Policy',
            style: link,
            recognizer: TapGestureRecognizer()..onTap = _openPolicy,
          ),
          const TextSpan(text: '.'),
        ],
      ),
      textAlign: TextAlign.center,
      style: base,
    );
  }

  Widget _switchLine(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: <InlineSpan>[
          TextSpan(
            text: _isRegister
                ? 'Already have an account? '
                : 'New to LocalEyes? ',
          ),
          TextSpan(
            text: _isRegister ? 'Sign in' : 'Create an account',
            style: TextStyle(
              color: context.palette.brandDeep,
              fontWeight: FontWeight.w700,
            ),
            recognizer: TapGestureRecognizer()
              ..onTap = () =>
                  _switchTo(_isRegister ? AuthMode.signIn : AuthMode.register),
          ),
        ],
      ),
      textAlign: TextAlign.center,
      style: TextStyle(
        fontFamily: AppTheme.fontFamily,
        fontSize: 13.5,
        color: context.palette.inkMuted,
      ),
    );
  }
}

/// What the server said went wrong — a wrong password, an email already
/// taken — above the fields it is about.
class _ServerMessage extends StatelessWidget {
  const _ServerMessage({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: AppRadius.cardAll,
        border: Border.all(color: const Color(0xFFFECACA)),
      ),
      child: Row(
        children: <Widget>[
          const Icon(
            Icons.error_outline_rounded,
            color: Color(0xFFB91C1C),
            size: 20,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 13,
                height: 1.35,
                color: Color(0xFFB91C1C),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
