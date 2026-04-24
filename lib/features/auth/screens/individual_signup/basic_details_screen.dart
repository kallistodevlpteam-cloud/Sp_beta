import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../widgets/auth_text_field.dart';
import '../../../../core/widgets/animated_action_button.dart';

class IndividualBasicDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> signupData;
  const IndividualBasicDetailsScreen({super.key, required this.signupData});

  @override
  State<IndividualBasicDetailsScreen> createState() => _IndividualBasicDetailsScreenState();
}

class _IndividualBasicDetailsScreenState extends State<IndividualBasicDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  
  final _panController = TextEditingController();
  final _aadhaarController = TextEditingController();
  final _organisationController = TextEditingController();
  final _addressController = TextEditingController();
  
  String _serviceRadius = '0-20 KM';
  final List<String> _radiusOptions = ['0-20 KM', '20-50 KM', '50-100 KM', '100+ KM', 'All Kerala'];
  bool _isSubmitting = false;

  @override
  void dispose() {
    _panController.dispose();
    _aadhaarController.dispose();
    _organisationController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leadingWidth: 50,
        leading: GestureDetector(
          onTap: () => context.pop(),
          child: const Center(
            child: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Colors.black,
              size: 20,
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth > 1024;
            final isTablet = constraints.maxWidth > 600;
            
            return Stack(
              children: [
                if (isTablet)
                  Positioned(
                    top: 20,
                    left: 24,
                    child: Image.asset(
                      'assets/images/kallisto_logo.png',
                      height: 20,
                      fit: BoxFit.contain,
                    ),
                  ),
                Center(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.symmetric(
                      horizontal: isTablet ? 0 : 24,
                      vertical: isTablet ? 60 : 0,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: isDesktop ? 800 : (isTablet ? 480 : double.infinity),
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: isTablet ? 40 : 0),
                        child: _buildForm(isDesktop),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildForm(bool isDesktop) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          const Text(
            'Basic Details',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Information about your business operations',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 15,
              fontWeight: FontWeight.w400,
              color: Color(0xFF717182),
            ),
          ),
          const SizedBox(height: 32),

          // ── PAN & Email Row ────────────────────────
          if (isDesktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AuthTextField(
                    label: 'PAN Number',
                    hint: 'Enter your PAN number',
                    controller: _panController,
                  ),
                ),
                const SizedBox(width: 24),
                const Spacer(),
              ],
            )
          else
            AuthTextField(
              label: 'PAN Number',
              hint: 'Enter your PAN number',
              controller: _panController,
            ),
          const SizedBox(height: 20),

          AuthTextField(
            label: 'Aadhaar Number',
            hint: 'Enter 12-digit Aadhaar number',
            controller: _aadhaarController,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 20),

          AuthTextField(
            label: 'Current Organisation',
            hint: 'Enter your current firm/company',
            controller: _organisationController,
          ),
          const SizedBox(height: 20),

          // ── Address ───────────────────────────
          AuthTextField(
            label: 'Address',
            hint: 'Enter office address',
            controller: _addressController,
          ),
          const SizedBox(height: 20),

          // ── Service Radius ────────────────────
          if (isDesktop)
            Row(
              children: [
                Expanded(child: _buildServiceRadiusDropdown()),
                const SizedBox(width: 24),
                const Spacer(),
              ],
            )
          else
            _buildServiceRadiusDropdown(),
          const SizedBox(height: 48),

          // ── Continue Button ──────────────────
          Align(
            alignment: Alignment.bottomRight,
            child: SizedBox(
              width: 180,
              height: 52,
              child: AnimatedActionButton(
                onPressed: _isSubmitting ? null : () async {
                  if (_formKey.currentState!.validate()) {
                    setState(() => _isSubmitting = true);
                    final auth = Provider.of<AuthProvider>(context, listen: false);

                    final fullData = Map<String, dynamic>.from(widget.signupData);
                    // ── Schema §2B: INDIVIDUAL profile fields ─────────────────
                    fullData.addAll({
                      'fullName': fullData['fullName'] ?? '',          // users top-level (from signup step 1)
                      'designation': 'Professional',                   // §2B: designation
                      'experience': 0,                                 // §2B: experience (int)
                      'panNumber': _panController.text.trim(),         // §2B: panNumber
                      'aadhaarNumber': _aadhaarController.text.trim(), // §2B: aadhaarNumber
                      'organisation': _organisationController.text.trim(), // §2B: organisation
                      'address': _addressController.text.trim(),       // §2B: address
                      'radius': _serviceRadius,                        // §2B: radius
                    });

                    final result = await auth.registerAndOnboard(fullData);

                    if (!context.mounted) return;
                    setState(() => _isSubmitting = false);

                    if (result['success']) {
                      context.go('/individual-home');
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(result['error'] ?? 'Registration failed')),
                      );
                    }
                  }
                },
                isLoading: _isSubmitting,
                label: const Text('Continue'),
                backgroundColor: const Color(0xFF1B1C1E),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildServiceRadiusDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Service Radius',
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: _serviceRadius,
          dropdownColor: Colors.white,
          decoration: const InputDecoration(
            contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          ),
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF717182)),
          items: _radiusOptions.map((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(
                value,
                style: const TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
              ),
            );
          }).toList(),
          onChanged: (newValue) {
            setState(() {
              _serviceRadius = newValue!;
            });
          },
        ),
      ],
    );
  }
}
