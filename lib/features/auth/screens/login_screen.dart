import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/social_login_buttons.dart';
import '../widgets/auth_right_panel.dart';
import '../widgets/login_loading_overlay.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/auth_provider.dart';


// ─────────────────────────────────────────────
// Design tokens (from first design)
// ─────────────────────────────────────────────
class _C {
  static const violet       = Color(0xFF3A0148);
  static const dark         = Color(0xFF1B1C1E);
  static const black        = Color(0xFF0C0C0C);
  static const labelGray    = Color(0xFF717182);
  static const placeholderGray = Color(0xFF8B8B8B);
  static const iconColor    = Color(0xFF4A5565);
  static const stroke       = Color(0xFFE7DFDF);
  static const divider      = Color(0xFFDEDCDC);
  static const socialBorder = Color(0xFFEEEEEE);
  static const btnText      = Color(0xFFF8F7F7);
  static const orGray       = Color(0xFF848282);
  static const signupGray   = Color(0xFF4A5565);
}

// ─────────────────────────────────────────────
// Root screen
// ─────────────────────────────────────────────
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey        = GlobalKey<FormState>();
  final _emailCtrl      = TextEditingController();
  final _passwordCtrl   = TextEditingController();
  final _emailFocus     = FocusNode();
  final _passwordFocus  = FocusNode();
  bool _rememberMe  = false;
  bool _isLoading   = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      final authProvider = context.read<AuthProvider>();
      
      final result = await authProvider.login(
        _emailCtrl.text.trim(), 
        _passwordCtrl.text
      );
      
      if (result['success']) {
        if (mounted) {
          final role = authProvider.user?.role ?? 'INDIVIDUAL';
          if (role == 'FIRM') {
            context.go('/firm-home');
          } else {
            context.go('/individual-home');
          }
        }
      } else {
        // Handle Error (Fall back to mock behavior for now )
        if (mounted) {
           ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Login failed: ${result['error']}'),
              backgroundColor: Colors.redAccent,
            ),
          );

          // NOTE: leaving the demo navigation here so app still works 
          final emailStr = _emailCtrl.text.toLowerCase();
          if (emailStr.startsWith('admin@')) {
            authProvider.setMockUser('ADMIN', 'Admin User');
            context.go('/admin-hub');
          } else if (emailStr.contains('firm')) {
            authProvider.setMockUser('FIRM', 'Kallisto Enterprise');
            context.go('/firm-home');
          } else if (emailStr.contains('contractor')) {
            authProvider.setMockUser('LABOUR_CONTRACTOR', 'Alexa Mathew');
            context.go('/labour-contractor-home');
          } else {
            authProvider.setMockUser('INDIVIDUAL', 'Alexa Mathew');
            context.go('/individual-home');
          }
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth > 1024) {
                return _DesktopLayout(
                  formKey: _formKey,
                  emailCtrl: _emailCtrl,
                  passwordCtrl: _passwordCtrl,
                  emailFocus: _emailFocus,
                  passwordFocus: _passwordFocus,
                  rememberMe: _rememberMe,
                  isLoading: _isLoading,
                  onRememberMe: (v) => setState(() => _rememberMe = v ?? false),
                  onLogin: _handleLogin,
                );
              } else if (constraints.maxWidth > 600) {
                return _TabletLayout(
                  formKey: _formKey,
                  emailCtrl: _emailCtrl,
                  passwordCtrl: _passwordCtrl,
                  emailFocus: _emailFocus,
                  passwordFocus: _passwordFocus,
                  rememberMe: _rememberMe,
                  isLoading: _isLoading,
                  onRememberMe: (v) => setState(() => _rememberMe = v ?? false),
                  onLogin: _handleLogin,
                );
              } else {
                return _MobileLayout(
                  formKey: _formKey,
                  emailCtrl: _emailCtrl,
                  passwordCtrl: _passwordCtrl,
                  emailFocus: _emailFocus,
                  passwordFocus: _passwordFocus,
                  rememberMe: _rememberMe,
                  isLoading: _isLoading,
                  onRememberMe: (v) => setState(() => _rememberMe = v ?? false),
                  onLogin: _handleLogin,
                );
              }
            },
          ),
          if (_isLoading)
            const LoginLoadingOverlay(),
        ],
      ),

    );
  }
}

// ─────────────────────────────────────────────
// DESKTOP  – split screen
// ─────────────────────────────────────────────
class _DesktopLayout extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController emailCtrl, passwordCtrl;
  final FocusNode emailFocus, passwordFocus;
  final bool rememberMe, isLoading;
  final ValueChanged<bool?> onRememberMe;
  final VoidCallback onLogin;

  const _DesktopLayout({
    required this.formKey,
    required this.emailCtrl,
    required this.passwordCtrl,
    required this.emailFocus,
    required this.passwordFocus,
    required this.rememberMe,
    required this.isLoading,
    required this.onRememberMe,
    required this.onLogin,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: _LoginForm(
                  formKey: formKey,
                  emailCtrl: emailCtrl,
                  passwordCtrl: passwordCtrl,
                  emailFocus: emailFocus,
                  passwordFocus: passwordFocus,
                  rememberMe: rememberMe,
                  isLoading: isLoading,
                  onRememberMe: onRememberMe,
                  onLogin: onLogin,
                  isDesktop: true,
                ),
              ),
            ),
          ),
        ),
        const Expanded(child: AuthRightPanel()),
      ],
    );
  }
}

// ─────────────────────────────────────────────
// TABLET – centred card
// ─────────────────────────────────────────────
class _TabletLayout extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController emailCtrl, passwordCtrl;
  final FocusNode emailFocus, passwordFocus;
  final bool rememberMe, isLoading;
  final ValueChanged<bool?> onRememberMe;
  final VoidCallback onLogin;

  const _TabletLayout({
    required this.formKey,
    required this.emailCtrl,
    required this.passwordCtrl,
    required this.emailFocus,
    required this.passwordFocus,
    required this.rememberMe,
    required this.isLoading,
    required this.onRememberMe,
    required this.onLogin,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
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
          child: _LoginForm(
            formKey: formKey,
            emailCtrl: emailCtrl,
            passwordCtrl: passwordCtrl,
            emailFocus: emailFocus,
            passwordFocus: passwordFocus,
            rememberMe: rememberMe,
            isLoading: isLoading,
            onRememberMe: onRememberMe,
            onLogin: onLogin,
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// MOBILE – full screen
// ─────────────────────────────────────────────
class _MobileLayout extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController emailCtrl, passwordCtrl;
  final FocusNode emailFocus, passwordFocus;
  final bool rememberMe, isLoading;
  final ValueChanged<bool?> onRememberMe;
  final VoidCallback onLogin;

  const _MobileLayout({
    required this.formKey,
    required this.emailCtrl,
    required this.passwordCtrl,
    required this.emailFocus,
    required this.passwordFocus,
    required this.rememberMe,
    required this.isLoading,
    required this.onRememberMe,
    required this.onLogin,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(17, 16, 17, 32),
      child: _LoginForm(
        formKey: formKey,
        emailCtrl: emailCtrl,
        passwordCtrl: passwordCtrl,
        emailFocus: emailFocus,
        passwordFocus: passwordFocus,
        rememberMe: rememberMe,
        isLoading: isLoading,
        onRememberMe: onRememberMe,
        onLogin: onLogin,
      ),
    );
  }
}

// ─────────────────────────────────────────────
// SHARED FORM
// ─────────────────────────────────────────────
class _LoginForm extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController emailCtrl, passwordCtrl;
  final FocusNode emailFocus, passwordFocus;
  final bool rememberMe, isLoading;
  final ValueChanged<bool?> onRememberMe;
  final VoidCallback onLogin;
  final bool isDesktop;

  const _LoginForm({
    required this.formKey,
    required this.emailCtrl,
    required this.passwordCtrl,
    required this.emailFocus,
    required this.passwordFocus,
    required this.rememberMe,
    required this.isLoading,
    required this.onRememberMe,
    required this.onLogin,
    this.isDesktop = false,
  });

  @override
  Widget build(BuildContext context) {
    return AutofillGroup(
      child: Form(
        key: formKey,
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
              'Login to Account',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: Colors.black,
                height: 0.91,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Join the platform as a service provider',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: _C.labelGray,
                height: 1.71,
              ),
            ),
            const SizedBox(height: 40),

            // ── Email ─────────────────────────────────
            _FieldLabel('Email / Username'),
            const SizedBox(height: 12),
            AuthTextField(
              hint: 'you@example.com',
              controller: emailCtrl,
              focusNode: emailFocus,
              nextFocusNode: passwordFocus,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              suffixIcon: const Icon(
                Icons.mail_outline_rounded,
                color: _C.placeholderGray,
                size: 18,
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Please enter your email';
                return null;
              },
            ),
            const SizedBox(height: 16),

            // ── Password label row ────────────────────
            _FieldLabel('Password'),
            const SizedBox(height: 12),

            // ── Password field ────────────────────────
            _PasswordField(
              controller: passwordCtrl,
              focusNode: passwordFocus,
              onSubmit: onLogin,
            ),
            const SizedBox(height: 12),

            // ── Remember me + Forgot Password row ────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () => onRememberMe(!rememberMe),
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: Checkbox(
                            value: rememberMe,
                            onChanged: onRememberMe,
                            activeColor: _C.iconColor,
                            checkColor: Colors.white,
                            side: const BorderSide(
                              color: Color(0xFFCCCCCC),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'Remember me',
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => context.go('/forgot-password'),
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: const Text(
                      'Forgot Password?',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: _C.violet,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: isDesktop ? 32 : 68),

            // ── Login button ──────────────────────────
            _LoginButton(isLoading: isLoading, onLogin: onLogin),
            SizedBox(height: isDesktop ? 24 : 44),

            // ── OR divider ────────────────────────────
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 1,
                    color: _C.divider,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 7),
                  child: Text(
                    'Or',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      color: _C.orGray,
                      height: 1,
                    ),
                  ),
                ),
                Expanded(
                  child: Container(
                    height: 1,
                    color: _C.divider,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ── Social buttons ────────────────────────
            const SocialLoginButtons(),
            const SizedBox(height: 59),

            // ── Sign up ───────────────────────────────
            Center(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: "Don't have an account?  ",
                      style: const TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: _C.signupGray,
                        height: 1.43,
                      ),
                    ),
                    WidgetSpan(
                      alignment: PlaceholderAlignment.middle,
                      child: GestureDetector(
                      onTap: () => context.push('/signup'),
                        child: MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: const Text(
                            'Signup',
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: _C.violet,
                              height: 1.43,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Field label helper
// ─────────────────────────────────────────────
class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontFamily: 'Manrope',
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: Colors.black,
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Password field
// ─────────────────────────────────────────────
class _PasswordField extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onSubmit;

  const _PasswordField({
    required this.controller,
    required this.focusNode,
    required this.onSubmit,
  });

  @override
  State<_PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<_PasswordField> {
  bool _obscure = true;

  InputDecoration get _decoration => InputDecoration(
        hintText: 'Enter your password',
        hintStyle: const TextStyle(
          fontFamily: 'Manrope',
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: _C.placeholderGray,
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: _C.stroke),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: _C.stroke),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: _C.violet, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Colors.red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Colors.red, width: 1.5),
        ),
        suffixIcon: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: () => setState(() => _obscure = !_obscure),
            child: Icon(
              _obscure
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              color: _C.placeholderGray,
              size: 18,
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      obscureText: _obscure,
      textInputAction: TextInputAction.done,
      onFieldSubmitted: (_) => widget.onSubmit(),
      autofillHints: const [AutofillHints.password],
      style: const TextStyle(
        fontFamily: 'Manrope',
        fontSize: 14,
        color: _C.black,
      ),
      decoration: _decoration,
      validator: (v) {
        if (v == null || v.isEmpty) return 'Please enter your password';
        if (v.length < 6) return 'Password must be at least 6 characters';
        return null;
      },
    );
  }
}

// ─────────────────────────────────────────────
// Login button
// ─────────────────────────────────────────────
class _LoginButton extends StatefulWidget {
  final bool isLoading;
  final VoidCallback onLogin;

  const _LoginButton({required this.isLoading, required this.onLogin});

  @override
  State<_LoginButton> createState() => _LoginButtonState();
}

class _LoginButtonState extends State<_LoginButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit:  (_) => setState(() => _hovered = false),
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
          onPressed: widget.isLoading ? null : widget.onLogin,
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
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : const Text(
                  'Login',
                  style: TextStyle(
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


