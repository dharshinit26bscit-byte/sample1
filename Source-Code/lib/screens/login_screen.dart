import 'package:flutter/material.dart';

import '../providers/auth_store.dart';
import '../theme/app_theme.dart';

enum _LoginMode { email, phone }

/// Secure login screen supporting any email + password, phone OTP, and Google login.
class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.authStore,
    required this.onGoToRegister,
  });

  final AuthStore authStore;
  final VoidCallback onGoToRegister;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();

  _LoginMode _mode = _LoginMode.email;
  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    String? error;
    if (_mode == _LoginMode.email) {
      error = await widget.authStore.loginWithEmail(
        email: _emailController.text,
        password: _passwordController.text,
      );
    } else {
      await widget.authStore.startOtpLogin(identifier: _phoneController.text);
    }

    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _errorMessage = error;
    });
  }

  Future<void> _showGooglePicker() async {
    final customEmailController = TextEditingController();
    final result = await showModalBottomSheet<Map<String, String>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: PollivaColors.pureWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(sheetContext).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: PollivaColors.softViolet,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.g_mobiledata_rounded,
                      size: 28,
                      color: PollivaColors.royalPurple,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Choose a Google Account',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: PollivaColors.inkIndigo,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _GoogleAccountTile(
                name: 'Dharshini T',
                email: 'dharshinit.26bscit@gmail.com',
                onTap: () => Navigator.pop(sheetContext, {
                  'name': 'Dharshini T',
                  'email': 'dharshinit.26bscit@gmail.com',
                }),
              ),
              const SizedBox(height: 10),
              _GoogleAccountTile(
                name: 'Polliva Workspace',
                email: 'team@polliva.app',
                onTap: () => Navigator.pop(sheetContext, {
                  'name': 'Polliva Workspace',
                  'email': 'team@polliva.app',
                }),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: customEmailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  hintText: 'Or enter any Google email...',
                  suffixIcon: IconButton(
                    icon: const Icon(
                      Icons.arrow_forward_rounded,
                      color: PollivaColors.royalPurple,
                    ),
                    onPressed: () {
                      final email = customEmailController.text.trim();
                      if (email.contains('@') && email.contains('.')) {
                        final rawName = email.split('@').first;
                        Navigator.pop(sheetContext, {
                          'name': rawName.isEmpty ? 'Google User' : rawName,
                          'email': email,
                        });
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
    customEmailController.dispose();

    if (result != null && mounted) {
      await widget.authStore.signInWithGoogle(
        name: result['name']!,
        email: result['email']!,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 20, 22, 28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          gradient: PollivaColors.brandGradient,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: const Icon(
                          Icons.equalizer_rounded,
                          color: PollivaColors.pureWhite,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome to Polliva',
                            style: textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: PollivaColors.inkIndigo,
                            ),
                          ),
                          Text(
                            'Sign in securely to vote and create polls',
                            style: textTheme.bodySmall?.copyWith(
                              color: PollivaColors.mutedSlate,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SegmentedButton<_LoginMode>(
                    segments: const [
                      ButtonSegment(
                        value: _LoginMode.email,
                        label: Text('Email'),
                        icon: Icon(Icons.email_outlined),
                      ),
                      ButtonSegment(
                        value: _LoginMode.phone,
                        label: Text('Phone OTP'),
                        icon: Icon(Icons.phone_android_rounded),
                      ),
                    ],
                    selected: {_mode},
                    onSelectionChanged: (selection) {
                      setState(() {
                        _mode = selection.first;
                        _errorMessage = null;
                      });
                    },
                  ),
                  const SizedBox(height: 18),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (_mode == _LoginMode.email) ...[
                              TextFormField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                autofillHints: const [AutofillHints.email],
                                decoration: const InputDecoration(
                                  labelText: 'Email Address',
                                  hintText: 'you@example.com',
                                  prefixIcon: Icon(
                                    Icons.alternate_email_rounded,
                                    color: PollivaColors.royalPurple,
                                  ),
                                ),
                                validator: (value) {
                                  final v = value?.trim() ?? '';
                                  final emailRegex = RegExp(
                                    r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                                  );
                                  if (!emailRegex.hasMatch(v)) {
                                    return 'Enter a valid email address';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _passwordController,
                                obscureText: _obscurePassword,
                                decoration: InputDecoration(
                                  labelText: 'Password',
                                  hintText: 'Minimum 6 characters',
                                  prefixIcon: const Icon(
                                    Icons.lock_outline_rounded,
                                    color: PollivaColors.royalPurple,
                                  ),
                                  suffixIcon: IconButton(
                                    onPressed: () => setState(
                                      () => _obscurePassword = !_obscurePassword,
                                    ),
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                    ),
                                  ),
                                ),
                                validator: (value) {
                                  if (value == null || value.length < 6) {
                                    return 'Password must be at least 6 characters';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 10),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: () {
                                    final email = _emailController.text.trim();
                                    if (email.contains('@') && email.contains('.')) {
                                      widget.authStore.startOtpLogin(
                                        identifier: email,
                                      );
                                    } else {
                                      setState(() {
                                        _errorMessage =
                                            'Enter your email above to receive a one-time login code.';
                                      });
                                    }
                                  },
                                  child: const Text('Sign in with OTP instead'),
                                ),
                              ),
                            ] else ...[
                              TextFormField(
                                controller: _phoneController,
                                keyboardType: TextInputType.phone,
                                decoration: const InputDecoration(
                                  labelText: 'Phone Number',
                                  hintText: '+91 98765 43210',
                                  prefixIcon: Icon(
                                    Icons.phone_outlined,
                                    color: PollivaColors.electricBlue,
                                  ),
                                ),
                                validator: (value) {
                                  final digits = (value ?? '')
                                      .replaceAll(RegExp(r'[^0-9]'), '');
                                  if (digits.length < 10 || digits.length > 15) {
                                    return 'Enter a valid 10–15 digit phone number';
                                  }
                                  return null;
                                },
                              ),
                            ],
                            if (_errorMessage != null) ...[
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEF2F2),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: const Color(0xFFFECACA),
                                  ),
                                ),
                                child: Text(
                                  _errorMessage!,
                                  style: const TextStyle(
                                    color: Color(0xFFB91C1C),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: 16),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: PollivaColors.brandGradient,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: FilledButton(
                                onPressed: _isLoading ? null : _submit,
                                style: FilledButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  foregroundColor: PollivaColors.pureWhite,
                                  padding: const EdgeInsets.symmetric(vertical: 15),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                child: _isLoading
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: PollivaColors.pureWhite,
                                        ),
                                      )
                                    : Text(
                                        _mode == _LoginMode.email
                                            ? 'Continue & Verify OTP'
                                            : 'Send OTP Code',
                                        style: const TextStyle(
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Expanded(
                        child: Divider(color: PollivaColors.borderViolet),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          'or continue with',
                          style: textTheme.bodySmall?.copyWith(
                            color: PollivaColors.mutedSlate,
                          ),
                        ),
                      ),
                      const Expanded(
                        child: Divider(color: PollivaColors.borderViolet),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: _showGooglePicker,
                    style: OutlinedButton.styleFrom(
                      backgroundColor: PollivaColors.pureWhite,
                      foregroundColor: PollivaColors.inkIndigo,
                      side: const BorderSide(color: PollivaColors.borderViolet),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: const Icon(
                      Icons.g_mobiledata_rounded,
                      size: 28,
                      color: PollivaColors.electricBlue,
                    ),
                    label: const Text(
                      'Continue with Google',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'New to Polliva?',
                        style: textTheme.bodyMedium?.copyWith(
                          color: PollivaColors.mutedSlate,
                        ),
                      ),
                      TextButton(
                        onPressed: widget.onGoToRegister,
                        child: const Text(
                          'Create account',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GoogleAccountTile extends StatelessWidget {
  const _GoogleAccountTile({
    required this.name,
    required this.email,
    required this.onTap,
  });

  final String name;
  final String email;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Ink(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: PollivaColors.iceWhite,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: PollivaColors.borderViolet),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: PollivaColors.royalPurple,
              foregroundColor: PollivaColors.pureWhite,
              child: Text(name[0]),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: PollivaColors.inkIndigo,
                    ),
                  ),
                  Text(
                    email,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: PollivaColors.mutedSlate,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: PollivaColors.mutedSlate,
            ),
          ],
        ),
      ),
    );
  }
}
