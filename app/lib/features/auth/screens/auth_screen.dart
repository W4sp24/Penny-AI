import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_theme.dart';
import '../../shared-screen-components/shared_components.dart';
import '../cubit/auth_cubit.dart';

/// Screen 1: Sign up / Log in on one screen (v4 "Sign up or log in").
/// It only calls methods on AuthCubit. When the sign-in works, the Dashboard
/// screen's gate sees the new status and shows the app.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  static const _minPasswordLength = 8;
  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  bool _isSignUp = true;

  /// The red line under each field, set when "Create account" is tapped.
  String? _nameError;
  String? _emailError;
  String? _passwordError;

  /// Hides AuthCubit's last error after switching between Sign up and Log in.
  bool _hideBlocError = false;

  @override
  void initState() {
    super.initState();
    // Rebuild on each keystroke so the "At least 8 characters" help updates.
    _password.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _setMode(int index) {
    setState(() {
      _isSignUp = index == 0;
      _nameError = _emailError = _passwordError = null;
      _hideBlocError = true;
    });
  }

  /// Checks the fields and returns true when they are all fine.
  bool _validate() {
    final email = _email.text.trim();
    final password = _password.text;
    setState(() {
      _nameError =
          _isSignUp && _name.text.trim().isEmpty ? 'Enter your name.' : null;
      _emailError = email.isEmpty
          ? 'Enter your email.'
          : !_emailPattern.hasMatch(email)
              ? 'Enter an email like maria@example.com.'
              : null;
      _passwordError = password.isEmpty
          ? 'Enter your password.'
          : _isSignUp && password.length < _minPasswordLength
              ? 'Use at least $_minPasswordLength characters.'
              : null;
    });
    return _nameError == null && _emailError == null && _passwordError == null;
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    final cubit = context.read<AuthCubit>();
    final current = cubit.state;
    if ((current is Unauthenticated && current.isLoading) || !_validate()) {
      return;
    }
    setState(() => _hideBlocError = false);

    // The Name field is collected but not saved yet: the repository's
    // signUpWithEmail only takes email and password.
    final email = _email.text.trim();
    final password = _password.text;
    if (_isSignUp) {
      cubit.signUp(email, password);
    } else {
      cubit.signIn(email, password);
    }
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Scaffold(
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: BlocBuilder<AuthCubit, AuthState>(
          builder: (context, auth) {
            final isLoading = auth is Unauthenticated && auth.isLoading;
            final error = _hideBlocError || auth is! Unauthenticated
                ? null
                : auth.error;
            return ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(16, top + 32, 16, 34),
              children: [
                _Heading(isSignUp: _isSignUp),
                const SizedBox(height: AppSpacing.lg),
                SegmentedToggle(
                  options: const ['Sign up', 'Log in'],
                  selectedIndex: _isSignUp ? 0 : 1,
                  onChanged: _setMode,
                ),
                if (error != null) ...[
                  const SizedBox(height: AppSpacing.lg),
                  PennyBanner(
                    tone: BannerTone.error,
                    title: _isSignUp
                        ? "Penny couldn't create your account"
                        : "Penny couldn't log you in",
                    body: error,
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                if (_isSignUp) ...[
                  PennyField(
                    label: 'Name',
                    controller: _name,
                    hint: 'Maria Santos',
                    error: _nameError,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
                PennyField(
                  label: 'Email',
                  controller: _email,
                  hint: 'maria@example.com',
                  error: _emailError,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: AppSpacing.lg),
                PennyField(
                  label: 'Password',
                  controller: _password,
                  isPassword: true,
                  error: _passwordError,
                  help: _passwordHelp,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(),
                ),
                const SizedBox(height: AppSpacing.xxl),
                PennyButton(
                  label: _isSignUp ? 'Create account' : 'Log in',
                  loading: isLoading,
                  loadingLabel: _isSignUp ? 'Creating account…' : 'Logging in…',
                  onPressed: _submit,
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// "At least 8 characters" while signing up, with a check once it's met.
  String? get _passwordHelp {
    if (!_isSignUp) return null;
    final ok = _password.text.length >= _minPasswordLength;
    return ok
        ? '✓ At least $_minPasswordLength characters'
        : 'At least $_minPasswordLength characters';
  }
}

/// The Penny badge, title and one line under it.
class _Heading extends StatelessWidget {
  const _Heading({required this.isSignUp});

  final bool isSignUp;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const IconTile.penny(size: 36),
            const SizedBox(width: AppSpacing.sm),
            Text(
              'Penny AI',
              style: AppText.headline.copyWith(color: AppColors.pennyText),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        Text(
          isSignUp ? 'Create your account' : 'Welcome back',
          style: AppText.title1,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          isSignUp
              ? 'It takes less than a minute.'
              : 'Log in to see where your money went this month.',
          style: AppText.body.copyWith(color: AppColors.inkSecondary),
        ),
      ],
    );
  }
}
