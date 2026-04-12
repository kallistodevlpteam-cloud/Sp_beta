import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/auth_right_panel.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  
  final _emailFocus = FocusNode();
  final _nameFocus = FocusNode();
  final _phoneFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmPasswordFocus = FocusNode();

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailFocus.dispose();
    _nameFocus.dispose();
    _phoneFocus.dispose();
    _passwordFocus.dispose();
    _confirmPasswordFocus.dispose();
    super.dispose();
  }

  void _handleSignup() {
    if (_formKey.currentState!.validate()) {
      context.push(
        '/signup-selection',
        extra: {
          'email': _emailCtrl.text.trim(),
          'password': _passwordCtrl.text.trim(),
          'confirmPassword': _confirmPasswordCtrl.text.trim(),
          'fullName': _nameCtrl.text.trim(),
          'contactNumber': _phoneCtrl.text.trim(),
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth > 1024) {
            return Row(
              children: [
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 24),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 400),
                        child: _SignupForm(
                          formKey: _formKey,
                          emailCtrl: _emailCtrl,
                          nameCtrl: _nameCtrl,
                          phoneCtrl: _phoneCtrl,
                          passwordCtrl: _passwordCtrl,
                          confirmPasswordCtrl: _confirmPasswordCtrl,
                          emailFocus: _emailFocus,
                          nameFocus: _nameFocus,
                          phoneFocus: _phoneFocus,
                          passwordFocus: _passwordFocus,
                          confirmPasswordFocus: _confirmPasswordFocus,
                          onSignup: _handleSignup,
                          isDesktop: true,
                        ),
                      ),
                    ),
                  ),
                ),
                const Expanded(child: AuthRightPanel()),
              ],
            );
          } else {
            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: _SignupForm(
                    formKey: _formKey,
                    emailCtrl: _emailCtrl,
                    nameCtrl: _nameCtrl,
                    phoneCtrl: _phoneCtrl,
                    passwordCtrl: _passwordCtrl,
                    confirmPasswordCtrl: _confirmPasswordCtrl,
                    emailFocus: _emailFocus,
                    nameFocus: _nameFocus,
                    phoneFocus: _phoneFocus,
                    passwordFocus: _passwordFocus,
                    confirmPasswordFocus: _confirmPasswordFocus,
                    onSignup: _handleSignup,
                  ),
                ),
              ),
            );
          }
        },
      ),
    );
  }
}

class _SignupForm extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController emailCtrl, nameCtrl, phoneCtrl, passwordCtrl, confirmPasswordCtrl;
  final FocusNode emailFocus, nameFocus, phoneFocus, passwordFocus, confirmPasswordFocus;
  final VoidCallback onSignup;
  final bool isDesktop;

  const _SignupForm({
    required this.formKey,
    required this.emailCtrl,
    required this.nameCtrl,
    required this.phoneCtrl,
    required this.passwordCtrl,
    required this.confirmPasswordCtrl,
    required this.emailFocus,
    required this.nameFocus,
    required this.phoneFocus,
    required this.passwordFocus,
    required this.confirmPasswordFocus,
    required this.onSignup,
    this.isDesktop = false,
  });

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: isDesktop ? 16 : 40),
          Image.asset(
            'assets/images/kallisto_logo.png',
            height: 20,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 32),
          const Text(
            'Create Account',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Join the platform as a service provider',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 15,
              fontWeight: FontWeight.w400,
              color: Color(0xFF717182),
            ),
          ),
          const SizedBox(height: 40),
          
          AuthTextField(
            label: 'Full Name',
            hint: 'Enter your full name',
            controller: nameCtrl,
            focusNode: nameFocus,
            nextFocusNode: emailFocus,
            validator: (v) => (v == null || v.isEmpty) ? 'Please enter your name' : null,
          ),
          const SizedBox(height: 20),

          AuthTextField(
            label: 'Email Address',
            hint: 'you@example.com',
            controller: emailCtrl,
            focusNode: emailFocus,
            nextFocusNode: phoneFocus,
            keyboardType: TextInputType.emailAddress,
            validator: (v) {
              if (v == null || v.isEmpty) return 'Please enter your email';
              if (!v.contains('@')) return 'Please enter a valid email';
              return null;
            },
          ),
          const SizedBox(height: 20),

          AuthTextField(
            label: 'Contact Number',
            hint: 'Enter your phone number',
            controller: phoneCtrl,
            focusNode: phoneFocus,
            nextFocusNode: passwordFocus,
            keyboardType: TextInputType.phone,
            validator: (v) {
              if (v == null || v.isEmpty) return 'Please enter your contact number';
              if (v.length < 10) return 'Invalid phone number';
              return null;
            },
          ),
          const SizedBox(height: 20),
          const SizedBox(height: 20),
          
          AuthTextField(
            label: 'Password',
            hint: 'Enter your password',
            controller: passwordCtrl,
            isPassword: true,
            focusNode: passwordFocus,
            nextFocusNode: confirmPasswordFocus,
            validator: (v) {
              if (v == null || v.isEmpty) return 'Please enter your password';
              if (v.length < 6) return 'Password must be at least 6 characters';
              return null;
            },
          ),
          const SizedBox(height: 20),
          
          AuthTextField(
            label: 'Confirm Password',
            hint: 'Re-enter your password',
            controller: confirmPasswordCtrl,
            isPassword: true,
            focusNode: confirmPasswordFocus,
            textInputAction: TextInputAction.done,
            validator: (v) {
              if (v == null || v.isEmpty) return 'Please confirm your password';
              if (v != passwordCtrl.text) return 'Passwords do not match';
              return null;
            },
          ),
          const SizedBox(height: 48),
          
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: onSignup,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1B1C1E),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Continue',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          
          Center(
            child: GestureDetector(
              onTap: () => context.pop(),
              child: const Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: "Already have an account? ",
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: Color(0xFF4A5565),
                      ),
                    ),
                    TextSpan(
                      text: 'Login',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF3A0148),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
