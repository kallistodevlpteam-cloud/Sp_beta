import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/auth_provider.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _controllers = {};
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  void _initializeControllers() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.user;
    final profile = authProvider.profileData;
    final role = user?.role ?? 'INDIVIDUAL';

    _controllers['email'] = TextEditingController(text: user?.email ?? '');
    _controllers['contactNumber'] = TextEditingController(text: profile?['contactNumber'] ?? '');

    if (role == 'FIRM' || role == 'sp_organisation') {
      _controllers['organisationName'] = TextEditingController(text: profile?['organisationName'] ?? '');
      _controllers['registrationNumber'] = TextEditingController(text: profile?['registrationNumber'] ?? '');
      _controllers['gstNumber'] = TextEditingController(text: profile?['gstNumber'] ?? '');
      _controllers['officeAddress'] = TextEditingController(text: profile?['officeAddress'] ?? '');
      _controllers['serviceRadius'] = TextEditingController(text: profile?['serviceRadius'] ?? '');
    } else {
      _controllers['fullName'] = TextEditingController(text: profile?['fullName'] ?? profile?['individualName'] ?? user?.fullName ?? '');
      _controllers['panNumber'] = TextEditingController(text: profile?['panNumber'] ?? '');
      _controllers['officeAddress'] = TextEditingController(text: profile?['officeAddress'] ?? profile?['location'] ?? '');
      _controllers['serviceRadius'] = TextEditingController(text: profile?['serviceRadius'] ?? '');

      if (role == 'LABOUR_CONTRACTOR' || role == 'sp_contractor') {
        _controllers['contractorName'] = TextEditingController(text: profile?['contractorName'] ?? '');
        _controllers['yearOfExperience'] = TextEditingController(text: (profile?['yearOfExperience'] ?? '').toString());
        _controllers['workingSince'] = TextEditingController(text: (profile?['workingSince'] ?? '').toString());
      }
    }
  }

  @override
  void dispose() {
    for (var controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isSaving = true);
      
      final authProvider = context.read<AuthProvider>();
      final Map<String, dynamic> updateData = {};
      
      _controllers.forEach((key, controller) {
        if (key == 'yearOfExperience' || key == 'workingSince') {
           updateData[key] = int.tryParse(controller.text) ?? 0;
        } else {
           updateData[key] = controller.text.trim();
        }
      });

      final result = await authProvider.updateProfile(updateData);
      
      if (mounted) {
        setState(() => _isSaving = false);
        if (result['success']) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profile updated successfully!'), backgroundColor: Colors.green),
          );
          Navigator.pop(context);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to update: ${result['error']}'), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;
    final role = user?.role ?? 'INDIVIDUAL';

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth > 800;

        return Scaffold(
          backgroundColor: const Color(0xFFFAFAFA),
          body: Stack(
            children: [
              SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isDesktop) _buildDesktopTopBar(),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: isDesktop ? 60 : 20, 
                        vertical: isDesktop ? 40 : 20
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1200),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (!isDesktop) _buildMobileHeader(context),
                                if (isDesktop) ...[
                                  InkWell(
                                    onTap: () => Navigator.pop(context),
                                    child: const Icon(Icons.arrow_back, color: Color(0xFF94A3B8), size: 24),
                                  ),
                                  const SizedBox(height: 32),
                                ],
                                _buildProfileHeaderCard(role, isDesktop, user?.email, authProvider.profileData),
                                const SizedBox(height: 24),
                                ..._buildSectionsByRole(role, isDesktop),
                                const SizedBox(height: 48),
                                _buildActionButtons(isDesktop),
                                const SizedBox(height: 60),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (_isSaving)
                Container(
                  color: Colors.black12,
                  child: const Center(child: CircularProgressIndicator(color: Color(0xFF3B0B59))),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDesktopTopBar() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9)))),
      child: Image.asset('assets/images/kallisto_logo.png', height: 18, alignment: Alignment.centerLeft),
    );
  }

  Widget _buildMobileHeader(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 18),
        onPressed: () => Navigator.pop(context),
      ),
      title: const Text('Edit Profile', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w800, fontSize: 16)),
    );
  }

  Widget _buildProfileHeaderCard(String role, bool isDesktop, String? email, Map<String, dynamic>? profile) {
    String name = profile?['fullName'] ?? profile?['organisationName'] ?? profile?['contractorName'] ?? 'Member';
    final initials = name.isNotEmpty ? name[0].toUpperCase() : 'U';

    return Container(
      padding: EdgeInsets.all(isDesktop ? 30 : 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(color: const Color(0xFF3B0B59), borderRadius: BorderRadius.circular(12)),
            alignment: Alignment.center,
            child: Text(initials, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                Text(email ?? 'No email', style: const TextStyle(fontSize: 13, color: Color(0xFF64748B))),
                Text(profile?['contactNumber'] ?? 'No phone', style: const TextStyle(fontSize: 13, color: Color(0xFF64748B))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildSectionsByRole(String role, bool isDesktop) {
    if (role == 'FIRM' || role == 'sp_organisation') {
      return [
        if (isDesktop)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildSectionBox(Icons.library_books_outlined, 'Basic information', _buildFirmBasicFields(isDesktop))),
              const SizedBox(width: 24),
              Expanded(child: _buildSectionBox(Icons.contact_mail_outlined, 'Contact Details', _buildContactFields(isDesktop))),
            ],
          )
        else ...[
          _buildSectionBox(Icons.library_books_outlined, 'Basic information', _buildFirmBasicFields(isDesktop)),
          const SizedBox(height: 24),
          _buildSectionBox(Icons.contact_mail_outlined, 'Contact Details', _buildContactFields(isDesktop)),
        ],
        const SizedBox(height: 24),
        _buildSectionBox(Icons.location_on_outlined, 'Business Location', _buildBusinessLocationFields(isDesktop)),
      ];
    } else {
      return [
        if (role == 'LABOUR_CONTRACTOR' || role == 'sp_contractor') ...[
          _buildSectionBox(Icons.work_outline, 'Work Information', _buildWorkInfoFields(isDesktop)),
          const SizedBox(height: 24),
        ],
        if (isDesktop)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildSectionBox(Icons.person_outline, 'Personal Information', _buildPersonalInfoFields(isDesktop))),
              const SizedBox(width: 24),
              Expanded(child: _buildSectionBox(Icons.location_on_outlined, 'Address Information', _buildAddressInfoFields(isDesktop))),
            ],
          )
        else ...[
          _buildSectionBox(Icons.person_outline, 'Personal Information', _buildPersonalInfoFields(isDesktop)),
          const SizedBox(height: 24),
          _buildSectionBox(Icons.location_on_outlined, 'Address Information', _buildAddressInfoFields(isDesktop)),
        ],
      ];
    }
  }

  Widget _buildSectionBox(IconData icon, String title, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFF1F5F9))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: const Color(0xFF64748B)),
              const SizedBox(width: 8),
              Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 30),
          ...children,
        ],
      ),
    );
  }

  List<Widget> _buildFirmBasicFields(bool isDesktop) => [
    _buildEditItem('ORGANIZATION NAME', _controllers['organisationName']!, isDesktop),
    _buildEditItem('REGISTRATION NUMBER', _controllers['registrationNumber']!, isDesktop),
    _buildEditItem('GST NUMBER', _controllers['gstNumber']!, isDesktop),
  ];

  List<Widget> _buildContactFields(bool isDesktop) => [
    _buildEditItem('EMAIL ADDRESS', _controllers['email']!, isDesktop),
    _buildEditItem('OFFICE PHONE NUMBER', _controllers['contactNumber']!, isDesktop),
  ];

  List<Widget> _buildBusinessLocationFields(bool isDesktop) => [
    _buildEditItem('OFFICE ADDRESS', _controllers['officeAddress']!, isDesktop),
    _buildEditItem('SERVICE RADIUS', _controllers['serviceRadius']!, isDesktop),
    const SizedBox(height: 20),
    _buildMapPlaceholder(),
  ];

  List<Widget> _buildPersonalInfoFields(bool isDesktop) => [
    _buildEditItem('FULL NAME', _controllers['fullName']!, isDesktop),
    _buildEditItem('PAN NUMBER', _controllers['panNumber']!, isDesktop),
    _buildEditItem('EMAIL ADDRESS', _controllers['email']!),
    _buildEditItem('PHONE NUMBER', _controllers['contactNumber']!),
  ];

  List<Widget> _buildAddressInfoFields(bool isDesktop) => [
    _buildEditItem('ADDRESS', _controllers['officeAddress']!, isDesktop),
    _buildEditItem('SERVICE RADIUS', _controllers['serviceRadius']!, isDesktop),
    const SizedBox(height: 20),
    _buildMapPlaceholder(),
  ];

  List<Widget> _buildWorkInfoFields(bool isDesktop) => [
    _buildEditItem('EXPERIENCE (YEARS)', _controllers['yearOfExperience']!, isDesktop),
    _buildEditItem('WORKING SINCE (YEAR)', _controllers['workingSince']!, isDesktop),
  ];

  Widget _buildEditItem(String label, TextEditingController controller, [bool isDesktop = true]) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 9, color: Color(0xFF94A3B8), fontWeight: FontWeight.w700, letterSpacing: 0.5)),
          const SizedBox(height: 6),
          Container(
            height: 40,
            decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(6)),
            child: TextFormField(
              controller: controller,
              style: const TextStyle(fontSize: 13, color: Colors.black, fontWeight: FontWeight.w500),
              decoration: const InputDecoration(
                isDense: true,
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapPlaceholder() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24),
      decoration: BoxDecoration(color: const Color(0xFFFAF5FF), borderRadius: BorderRadius.circular(8)),
      child: Column(
        children: [
          const Icon(Icons.location_on, color: Colors.blue, size: 24),
          const SizedBox(height: 8),
          const Text('Service Area Map Preview', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
          Text('Interactive map visualization', style: TextStyle(fontSize: 10, color: Colors.grey[500])),
        ],
      ),
    );
  }

  Widget _buildActionButtons(bool isDesktop) {
    return Row(
      mainAxisAlignment: isDesktop ? MainAxisAlignment.end : MainAxisAlignment.center,
      children: [
        SizedBox(
          height: 48,
          width: isDesktop ? 140 : 120,
          child: ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF1F5F9),
              foregroundColor: const Color(0xFF475569),
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
        ),
        const SizedBox(width: 16),
        SizedBox(
          height: 48,
          width: isDesktop ? 180 : 160,
          child: ElevatedButton(
            onPressed: _isSaving ? null : _handleSave,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0F172A),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Save Changes', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ),
      ],
    );
  }
}
