import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../widgets/auth_text_field.dart';

class BasicDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> signupData;
  const BasicDetailsScreen({super.key, required this.signupData});

  @override
  State<BasicDetailsScreen> createState() => _BasicDetailsScreenState();
}

class _BasicDetailsScreenState extends State<BasicDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  
  final _nameController = TextEditingController();
  final _regNumController = TextEditingController();
  final _gstNumController = TextEditingController();
  final _panController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  
  String _serviceRadius = '0-20 KM';
  final List<String> _radiusOptions = ['0-20 KM', '20-50 KM', '50-100 KM', '100+ KM', 'All India'];

  @override
  void dispose() {
    _nameController.dispose();
    _regNumController.dispose();
    _gstNumController.dispose();
    _panController.dispose();
    _phoneController.dispose();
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

          // ── Name & Registration Row ──────────────────
          if (isDesktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AuthTextField(
                    label: 'Name',
                    hint: 'Enter your organization name',
                    controller: _nameController,
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: AuthTextField(
                    label: 'Registration Number',
                    hint: 'Enter registration number',
                    controller: _regNumController,
                  ),
                ),
              ],
            )
          else ...[
            AuthTextField(
              label: 'Name',
              hint: 'Enter your organization name',
              controller: _nameController,
            ),
            const SizedBox(height: 20),
            AuthTextField(
              label: 'Registration Number',
              hint: 'Enter registration number',
              controller: _regNumController,
            ),
          ],
          const SizedBox(height: 20),

          // ── GST & Email Row ──────────────────
          if (isDesktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AuthTextField(
                    label: 'GST Number',
                    hint: 'Enter your GST number',
                    controller: _gstNumController,
                  ),
                ),
                const SizedBox(width: 24),
                const Spacer(),
              ],
            )
          else
            AuthTextField(
              label: 'GST Number',
              hint: 'Enter your GST number',
              controller: _gstNumController,
            ),
          const SizedBox(height: 20),

          AuthTextField(
            label: 'PAN Number',
            hint: 'Enter your organization PAN',
            controller: _panController,
          ),
          const SizedBox(height: 20),

          // ── Phone & Radius Row ────────────────────
          if (isDesktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Office Phone Number',
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Container(
                            height: 52,
                            width: 60,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8F8F8),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFFE0E0E0)),
                            ),
                            alignment: Alignment.center,
                            child: const Text(
                              '+91',
                              style: TextStyle(
                                fontFamily: 'Manrope',
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.black,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _phoneController,
                              keyboardType: TextInputType.phone,
                              style: const TextStyle(fontSize: 13, color: Color(0xFF1A1A1A)),
                              decoration: const InputDecoration(
                                hintText: 'Enter your phone number',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: Column(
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
                  ),
                ),
              ],
            )
          else ...[
            const Text(
              'Office Phone Number',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Container(
                  height: 52,
                  width: 60,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F8F8),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE0E0E0)),
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    '+91',
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.black,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    style: const TextStyle(fontSize: 13, color: Color(0xFF1A1A1A)),
                    decoration: const InputDecoration(
                      hintText: 'Enter your phone number',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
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
          const SizedBox(height: 20),

          // ── Office Address ────────────────────
          AuthTextField(
            label: 'Office Address',
            hint: 'Enter office address',
            controller: _addressController,
          ),
          const SizedBox(height: 48),

          // ── Continue Button ──────────────────
          Align(
            alignment: Alignment.bottomRight,
            child: SizedBox(
              width: 160,
              height: 52,
              child: ElevatedButton(
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    final auth = Provider.of<AuthProvider>(context, listen: false);
                    
                    final fullData = Map<String, dynamic>.from(widget.signupData);
                    fullData.addAll({
                      'organisationName': _nameController.text.trim(),
                      'organisationType': 'Firm', 
                      'registrationNumber': _regNumController.text.trim(),
                      'gstNumber': _gstNumController.text.trim(),
                      'contactNumber': fullData['contactNumber'] ?? _phoneController.text.trim(),
                      'serviceRadius': _serviceRadius,
                      'officeAddress': _addressController.text.trim(),
                      'yearOfEstablishment': 2024,
                      'panNumber': _panController.text.trim(),
                    });

                    final result = await auth.registerAndOnboard(fullData);

                    if (!context.mounted) return;

                    if (result['success']) {
                      context.go('/firm-home');
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(result['error'] ?? 'Registration failed')),
                      );
                    }
                  }
                },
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
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
