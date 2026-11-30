import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_theme.dart';
import '../../shared-screen-components/shared_components.dart';
import '../cubit/auth_cubit.dart';
import '../widgets/auth_art.dart';

/// Screen 1: Sign up / Log in on one screen. Artwork on top, the form on a
/// white sheet below it.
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

  /// The red lines under the fields, set when "Create account" is tapped.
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
      _nameError = _isSignUp && _name.text.trim().isEmpty
          ? 'Enter your name.'
          : null;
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

    final email = _email.text.trim();
    final password = _password.text;
    if (_isSignUp) {
      cubit.signUp(email, password, _name.text.trim());
    } else {
      cubit.signIn(email, password);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // The sheet's color shows below the form when the page is overscrolled.
      backgroundColor: AppColors.surface,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFA9F0C9), Color(0xFFD3F7E3), AppColors.surface],
            stops: [0, 0.26, 0.5],
          ),
        ),
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: BlocBuilder<AuthCubit, AuthState>(
            builder: (context, auth) => CustomScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                const SliverToBoxAdapter(child: AuthArt()),
                // At least fills the screen; grows and scrolls when needed.
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _sheet(context, auth),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sheet(BuildContext context, AuthState auth) {
    final isLoading = auth is Unauthenticated && auth.isLoading;
    final error = _hideBlocError || auth is! Unauthenticated
        ? null
        : auth.error;
    final bottom = max(MediaQuery.paddingOf(context).bottom, 12.0) + 16;
    return Container(
      padding: EdgeInsets.fromLTRB(20, 26, 20, bottom),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: Color(0x1F006446),
            offset: Offset(0, -14),
            blurRadius: 40,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              _isSignUp ? 'Create your account' : 'Welcome back',
              style: AppText.title1,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            _isSignUp
                ? 'It takes less than a minute.'
                : 'Log in to see where your money went this month.',
            style: AppText.subheadline.copyWith(color: AppColors.inkSecondary),
          ),
          const SizedBox(height: AppSpacing.lg),
          SegmentedToggle(
            options: const ['Sign up', 'Log in'],
            selectedIndex: _isSignUp ? 0 : 1,
            onChanged: _setMode,
          ),
          if (error != null) ...[
            const SizedBox(height: 14),
            PennyBanner(
              tone: BannerTone.error,
              title: _isSignUp
                  ? "Penny couldn't create your account"
                  : "Penny couldn't log you in",
              body: error,
            ),
          ],
          const SizedBox(height: 14),
          FieldGroup(
            color: const Color(0xFFF2F8F5),
            children: [
              if (_isSignUp)
                FieldRow(
                  key: const ValueKey('name'),
                  label: 'Name',
                  controller: _name,
                  hint: 'Maria Santos',
                  hasError: _nameError != null,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                ),
              FieldRow(
                key: const ValueKey('email'),
                label: 'Email',
                controller: _email,
                hint: 'maria@example.com',
                hasError: _emailError != null,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
              ),
              FieldRow(
                key: const ValueKey('password'),
                label: 'Password',
                controller: _password,
                isPassword: true,
                hasError: _passwordError != null,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ..._helpLines(),
          const SizedBox(height: AppSpacing.xl),
          const Spacer(),
          PennyButton(
            label: _isSignUp ? 'Create account' : 'Log in',
            loading: isLoading,
            loadingLabel: _isSignUp ? 'Creating account…' : 'Logging in…',
            onPressed: _submit,
          ),
        ],
      ),
    );
  }

  /// The errors in red, or the password rule while signing up (with a check
  /// once it's met).
  List<Widget> _helpLines() {
    Widget line(String text, TextStyle style) => Padding(
      padding: const EdgeInsets.only(left: 6, bottom: 2),
      child: Text(text, style: style),
    );
    final errors = [_nameError, _emailError, _passwordError].nonNulls;
    if (errors.isNotEmpty) {
      final style = AppText.footnote.copyWith(
        color: AppColors.dangerText,
        fontWeight: FontWeight.w600,
      );
      return [for (final e in errors) line(e, style)];
    }
    if (!_isSignUp) return const [];
    final ok = _password.text.length >= _minPasswordLength;
    return [
      line(
        '${ok ? '✓ ' : ''}At least $_minPasswordLength characters',
        AppText.footnote.copyWith(color: AppColors.inkSecondary),
      ),
    ];
  }
}
