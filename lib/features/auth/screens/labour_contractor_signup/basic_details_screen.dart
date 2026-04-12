import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../widgets/auth_text_field.dart';

class LabourContractorBasicDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> signupData;
  const LabourContractorBasicDetailsScreen({super.key, required this.signupData});

  @override
  State<LabourContractorBasicDetailsScreen> createState() => _LabourContractorBasicDetailsScreenState();
}

class _LabourContractorBasicDetailsScreenState extends State<LabourContractorBasicDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  
  final _nameController = TextEditingController();
  final _accNumController = TextEditingController();
  final _yearController = TextEditingController();
  final _locationController = TextEditingController(text: 'Select on Map');
  
  String _serviceRadius = 'Below 10 KM';
  final List<String> _radiusOptions = [
    'Below 10 KM', 
    'Below 20 KM', 
    '30 KM', 
    '40 KM', 
    '50 KM', 
    '60 KM', 
    'Up to All Kerala'
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _accNumController.dispose();
    _yearController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _selectYear(BuildContext context) async {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Select Year"),
          content: SizedBox(
            width: 300,
            height: 300,
            child: YearPicker(
              firstDate: DateTime(DateTime.now().year - 50),
              lastDate: DateTime.now(),
              selectedDate: DateTime.now(),
              onChanged: (DateTime dateTime) {
                setState(() {
                  _yearController.text = dateTime.year.toString();
                });
                Navigator.pop(context);
              },
            ),
          ),
        );
      },
    );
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

          // ── Name & Account Number Row ──────────────────
          if (isDesktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AuthTextField(
                    label: 'Name',
                    hint: 'Enter your name',
                    controller: _nameController,
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: AuthTextField(
                    label: 'Account Number',
                    hint: 'Enter account number',
                    controller: _accNumController,
                  ),
                ),
              ],
            )
          else ...[
            AuthTextField(
              label: 'Name',
              hint: 'Enter your name',
              controller: _nameController,
            ),
            const SizedBox(height: 20),
            AuthTextField(
              label: 'Account Number',
              hint: 'Enter account number',
              controller: _accNumController,
            ),
          ],
          const SizedBox(height: 20),

          // ── Working Since Year & Service Radius Row ──────────────────
          if (isDesktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _buildYearPickerField(),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: _buildServiceRadiusDropdown(),
                ),
              ],
            )
          else ...[
            _buildYearPickerField(),
            const SizedBox(height: 20),
            _buildServiceRadiusDropdown(),
          ],
          const SizedBox(height: 20),

          // ── Location Picker ────────────────────
          _buildLocationPickerField(),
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
                      'contractorName': _nameController.text.trim(),
                      'contactNumber': fullData['contactNumber'] ?? '9000000000',
                      'accountNumber': _accNumController.text.trim(),
                      'workingSince': int.tryParse(_yearController.text) ?? 2020,
                      'serviceRadius': _serviceRadius,
                      'location': _locationController.text.trim(),
                    });

                    final result = await auth.registerAndOnboard(fullData);

                    if (!context.mounted) return;

                    if (result['success']) {
                      context.pushReplacement('/labour-contractor-home');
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

  Widget _buildYearPickerField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Working since year',
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: () => _selectYear(context),
          child: AbsorbPointer(
            child: AuthTextField(
              hint: 'Select year',
              controller: _yearController,
              suffixIcon: const Icon(Icons.calendar_today_rounded, size: 18),
            ),
          ),
        ),
      ],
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

  Widget _buildLocationPickerField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Location',
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 12),
        InkWell(
          onTap: () {
            // TODO: Open Map Picker
          },
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFFF8F8F8),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE0E0E0)),
            ),
            child: Row(
              children: [
                const Icon(Icons.location_on_rounded, color: Colors.blue, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _locationController.text,
                    style: const TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 14,
                      color: Color(0xFF1B1C1E),
                    ),
                  ),
                ),
                const Icon(Icons.map_rounded, color: Color(0xFF717182), size: 18),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
