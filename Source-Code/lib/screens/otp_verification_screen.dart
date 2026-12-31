import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../providers/auth_store.dart';
import '../theme/app_theme.dart';

/// 6-digit OTP verification screen with live timer and resend support.
class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({
    super.key,
    required this.authStore,
  });

  final AuthStore authStore;

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final List<TextEditingController> _digitControllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  Timer? _cooldownTimer;
  int _resendSeconds = 30;
  bool _isVerifying = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _startCooldown();
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    for (final c in _digitControllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  void _startCooldown() {
    _cooldownTimer?.cancel();
    setState(() => _resendSeconds = 30);
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendSeconds <= 1) {
        timer.cancel();
        setState(() => _resendSeconds = 0);
      } else {
        setState(() => _resendSeconds -= 1);
      }
    });
  }

  String get _enteredCode =>
      _digitControllers.map((c) => c.text.trim()).join();

  void _autoFillCode(String code) {
    if (code.length != 6) return;
    for (var i = 0; i < 6; i++) {
      _digitControllers[i].text = code[i];
    }
    setState(() => _errorMessage = null);
  }

  Future<void> _verify() async {
    final code = _enteredCode;
    if (code.length != 6) {
      setState(() => _errorMessage = 'Enter all 6 digits of your OTP code.');
      return;
    }

    setState(() {
      _isVerifying = true;
      _errorMessage = null;
    });

    final error = await widget.authStore.verifyOtp(code);
    if (!mounted) return;
    setState(() {
      _isVerifying = false;
      _errorMessage = error;
    });
  }

  void _resend() {
    widget.authStore.resendOtp();
    for (final c in _digitControllers) {
      c.clear();
    }
    _focusNodes.first.requestFocus();
    _errorMessage = null;
    _startCooldown();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final challenge = widget.authStore.pendingOtp;
    if (challenge == null) return const SizedBox.shrink();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: widget.authStore.cancelOtp,
        ),
        title: const Text('Verify OTP'),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: PollivaColors.softSurfaceGradient,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: PollivaColors.borderViolet),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: const BoxDecoration(
                            gradient: PollivaColors.brandGradient,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.mark_email_read_outlined,
                            color: PollivaColors.pureWhite,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                '6-Digit Security Code',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: PollivaColors.inkIndigo,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Sent to ${challenge.targetLabel}',
                                style: textTheme.bodySmall?.copyWith(
                                  color: PollivaColors.mutedSlate,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFBFDBFE)),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.sms_outlined,
                          size: 18,
                          color: PollivaColors.electricBlue,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Your Polliva OTP code: ${challenge.code}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: PollivaColors.inkIndigo,
                              fontSize: 13.5,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () => _autoFillCode(challenge.code),
                          child: const Text('Auto-fill'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: List.generate(6, (index) {
                              return SizedBox(
                                width: 46,
                                child: TextField(
                                  controller: _digitControllers[index],
                                  focusNode: _focusNodes[index],
                                  textAlign: TextAlign.center,
                                  keyboardType: TextInputType.number,
                                  maxLength: 1,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                  ],
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    color: PollivaColors.inkIndigo,
                                  ),
                                  decoration: const InputDecoration(
                                    counterText: '',
                                    contentPadding:
                                        EdgeInsets.symmetric(vertical: 12),
                                  ),
                                  onChanged: (value) {
                                    if (value.isNotEmpty && index < 5) {
                                      _focusNodes[index + 1].requestFocus();
                                    } else if (value.isEmpty && index > 0) {
                                      _focusNodes[index - 1].requestFocus();
                                    }
                                    if (_enteredCode.length == 6) {
                                      setState(() => _errorMessage = null);
                                    }
                                  },
                                ),
                              );
                            }),
                          ),
                          if (_errorMessage != null) ...[
                            const SizedBox(height: 14),
                            Text(
                              _errorMessage!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Color(0xFFB91C1C),
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                          const SizedBox(height: 20),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: PollivaColors.brandGradient,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: FilledButton(
                              onPressed: _isVerifying ? null : _verify,
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                foregroundColor: PollivaColors.pureWhite,
                                padding: const EdgeInsets.symmetric(vertical: 15),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              child: _isVerifying
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: PollivaColors.pureWhite,
                                      ),
                                    )
                                  : const Text(
                                      'Verify & Enter Polliva',
                                      style: TextStyle(
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Center(
                            child: TextButton(
                              onPressed: _resendSeconds == 0 ? _resend : null,
                              child: Text(
                                _resendSeconds == 0
                                    ? 'Resend OTP'
                                    : 'Resend OTP in ${_resendSeconds}s',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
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
