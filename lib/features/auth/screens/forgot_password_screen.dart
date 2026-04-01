import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/auth_right_panel.dart';

// ─────────────────────────────────────────────
// Design tokens (matching login_screen)
// ─────────────────────────────────────────────
class _C {
  static const violet          = Color(0xFF3A0148);
  static const dark            = Color(0xFF1B1C1E);
  static const labelGray       = Color(0xFF717182);
  static const placeholderGray = Color(0xFF8B8B8B);
  static const btnText         = Color(0xFFF8F7F7);
}

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _isLoading = false;
  bool _sent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleSend() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      await Future.delayed(const Duration(seconds: 2));
      setState(() {
        _isLoading = false;
        _sent = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth > 1024;
          final isTablet =
              constraints.maxWidth > 600 && constraints.maxWidth <= 1024;

          final form = _ForgotForm(
            formKey: _formKey,
            emailController: _emailController,
            isLoading: _isLoading,
            sent: _sent,
            onSend: _handleSend,
            isDesktop: isDesktop,
          );

          if (isDesktop) {
            // ── Desktop: split screen ────────────────
            return Row(
              children: [
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 60, vertical: 24),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 400),
                        child: form,
                      ),
                    ),
                  ),
                ),
                const Expanded(child: AuthRightPanel()),
              ],
            );
          } else if (isTablet) {
            return Center(
              child: Container(
                width: 440,
                padding: const EdgeInsets.all(40),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: form,
              ),
            );
          } else {
            // ── Mobile: full height with bottom link ──
            return Padding(
              padding: const EdgeInsets.fromLTRB(17, 16, 17, 32),
              child: form,
            );
          }
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────
// FORM
// ─────────────────────────────────────────────
class _ForgotForm extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final bool isLoading;
  final bool sent;
  final VoidCallback onSend;
  final bool isDesktop;

  const _ForgotForm({
    required this.formKey,
    required this.emailController,
    required this.isLoading,
    required this.sent,
    required this.onSend,
    this.isDesktop = false,
  });

  @override
  Widget build(BuildContext context) {
    // Desktop: simple Column (already inside SingleChildScrollView)
    // Mobile: Expanded + bottom-pinned link
    if (isDesktop) {
      return _buildFormContent(context);
    }

    return Form(
      key: formKey,
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: _buildFormContent(context),
            ),
          ),
          // ── Back to Login (pinned bottom on mobile) ──
          Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: Center(
              child: GestureDetector(
                onTap: () => context.go('/login'),
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: const Text(
                    'Back to Login',
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: _C.violet,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormContent(BuildContext context) {
    return Form(
      key: isDesktop ? formKey : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Logo ──────────────────────────────────
          SizedBox(height: isDesktop ? 16 : 60),
          Image.asset(
            'assets/images/kallisto_logo.png',
            height: 20,
            fit: BoxFit.contain,
          ),
          SizedBox(height: isDesktop ? 24 : 40),

          // ── Heading ───────────────────────────────
          const Text(
            'Forgot your password?',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Colors.black,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            "Enter your registered email. We'll send\nyou a reset link.",
            style: const TextStyle(
              fontFamily: 'Manrope',
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: _C.labelGray,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 40),

          // ── Success banner ────────────────────
          if (sent) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFEDF7F1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF34A853)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_outline,
                      color: Color(0xFF34A853), size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Reset link sent to ${emailController.text}',
                      style: const TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 13,
                        color: Color(0xFF2E7D52),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],

          // ── Email field ───────────────────────
          AuthTextField(
            label: 'Email',
            hint: 'you@example.com',
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            suffixIcon: const Icon(Icons.email_outlined,
                color: _C.placeholderGray, size: 18),
            validator: (v) {
              if (v == null || v.isEmpty) return 'Please enter your email';
              if (!v.contains('@')) return 'Enter a valid email';
              return null;
            },
          ),
          const SizedBox(height: 32),

          // ── Send button ───────────────────────
          _SendButton(isLoading: isLoading, sent: sent, onSend: onSend),

          // ── Desktop: Back to Login below button ──
          if (isDesktop) ...[
            const SizedBox(height: 200),
            Center(
              child: GestureDetector(
                onTap: () => context.go('/login'),
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: const Text(
                    'Back to Login',
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: _C.violet,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Send / Resend button
// ─────────────────────────────────────────────
class _SendButton extends StatefulWidget {
  final bool isLoading;
  final bool sent;
  final VoidCallback onSend;

  const _SendButton({
    required this.isLoading,
    required this.sent,
    required this.onSend,
  });

  @override
  State<_SendButton> createState() => _SendButtonState();
}

class _SendButtonState extends State<_SendButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: double.infinity,
        height: 48,
        decoration: BoxDecoration(
          color: _hovered ? const Color(0xFF2D2E30) : _C.dark,
          borderRadius: BorderRadius.circular(8),
          boxShadow: _hovered
              ? [
                  BoxShadow(
                    color: _C.dark.withOpacity(0.30),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  )
                ]
              : [],
        ),
        child: TextButton(
          onPressed: widget.isLoading ? null : widget.onSend,
          style: TextButton.styleFrom(
            foregroundColor: _C.btnText,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: widget.isLoading
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 2),
                )
              : Text(
                  widget.sent ? 'Resend Reset Link' : 'Send Reset Link',
                  style: const TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: _C.btnText,
                  ),
                ),
        ),
      ),
    );
  }
}