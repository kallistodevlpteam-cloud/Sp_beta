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

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  void _initializeControllers() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.user;
    final role = user?.role ?? 'FIRM';

    _controllers['email'] = TextEditingController(text: user?.email ?? 'hello@kallisto.com');
    _controllers['phone'] = TextEditingController(text: '+91 9876543210');

    if (role == 'FIRM') {
      _controllers['orgName'] = TextEditingController(text: 'Kallisto');
      _controllers['regNo'] = TextEditingController(text: 'REG-12456789');
      _controllers['gstNo'] = TextEditingController(text: '29ABCDE1234F2Z5');
      _controllers['officePhone'] = TextEditingController(text: '+91 9876543210');
      _controllers['address'] = TextEditingController(text: 'Technopark Phase 1, Trivandrum, Kerala - 695001');
      _controllers['radius'] = TextEditingController(text: '20 KM');
    } else {
      _controllers['fullName'] = TextEditingController(text: user?.fullName ?? 'Alexa Mathew');
      _controllers['pan'] = TextEditingController(text: 'ABCDE1234F');
      _controllers['address'] = TextEditingController(text: 'Technopark Phase 1, Trivandrum, Kerala - 695001');
      _controllers['city'] = TextEditingController(text: 'Trivandrum');
      _controllers['state'] = TextEditingController(text: 'Kerala');
      _controllers['radius'] = TextEditingController(text: '20 KM');

      if (role == 'LABOUR_CONTRACTOR') {
        _controllers['workers'] = TextEditingController(text: '25');
        _controllers['experience'] = TextEditingController(text: '8');
        _controllers['since'] = TextEditingController(text: '2016');
        _controllers['projects'] = TextEditingController(text: '44');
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

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;
    final role = user?.role ?? 'FIRM';

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth > 800;

        return Scaffold(
          backgroundColor: const Color(0xFFFAFAFA),
          body: SingleChildScrollView(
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
                            _buildProfileHeaderCard(role, isDesktop, user?.email, user?.fullName),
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

  Widget _buildProfileHeaderCard(String role, bool isDesktop, String? email, String? name) {
    final initials = (role == 'FIRM' ? 'K' : 'AM');
    final displayName = role == 'FIRM' ? 'kallisto' : (name ?? 'Alexa Mathew');
    final displayEmail = email ?? 'hello@kallisto.com';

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
                Text(displayName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                Text(displayEmail, style: const TextStyle(fontSize: 13, color: Color(0xFF64748B))),
                const Text('+91 9876543210', style: TextStyle(fontSize: 13, color: Color(0xFF64748B))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildSectionsByRole(String role, bool isDesktop) {
    if (role == 'FIRM') {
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
      // LABOUR_CONTRACTOR / INDIVIDUAL
      return [
        if (role == 'LABOUR_CONTRACTOR') ...[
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
    _buildEditItem('ORGANIZATION NAME', _controllers['orgName']!, isDesktop),
    _buildEditItem('REGISTRATION NUMBER', _controllers['regNo']!, isDesktop),
    _buildEditItem('GST NUMBER', _controllers['gstNo']!, isDesktop),
  ];

  List<Widget> _buildContactFields(bool isDesktop) => [
    _buildEditItem('EMAIL ADDRESS', _controllers['email']!, isDesktop),
    _buildEditItem('OFFICE PHONE NUMBER', _controllers['officePhone']!, isDesktop),
  ];

  List<Widget> _buildBusinessLocationFields(bool isDesktop) => [
    _buildEditItem('OFFICE ADDRESS', _controllers['address']!, isDesktop),
    _buildEditItem('SERVICE RADIUS', _controllers['radius']!, isDesktop),
    const SizedBox(height: 20),
    _buildMapPlaceholder(),
  ];

  List<Widget> _buildPersonalInfoFields(bool isDesktop) => [
    _buildEditItem('FULL NAME', _controllers['fullName']!, isDesktop),
    _buildEditItem('PAN NUMBER', _controllers['pan']!, isDesktop),
    _buildEditItem('EMAIL ADDRESS', _controllers['email']!),
    _buildEditItem('PHONE NUMBER', _controllers['phone']!),
  ];

  List<Widget> _buildAddressInfoFields(bool isDesktop) => [
    _buildEditItem('ADDRESS', _controllers['address']!, isDesktop),
    _buildEditItem('CITY / DISTRICT', _controllers['city']!, isDesktop),
    _buildEditItem('STATE', _controllers['state']!, isDesktop),
    _buildEditItem('SERVICE RADIUS', _controllers['radius']!, isDesktop),
    const SizedBox(height: 20),
    _buildMapPlaceholder(),
  ];

  List<Widget> _buildWorkInfoFields(bool isDesktop) => [
    _buildEditItem('WORKERS AVAILABLE', _controllers['workers']!, isDesktop),
    _buildEditItem('EXPERIENCE', _controllers['experience']!, isDesktop),
    _buildEditItem('WORKING SINCE', _controllers['since']!, isDesktop),
    _buildEditItem('PROJECTS COMPLETED', _controllers['projects']!, isDesktop),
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
    final Widget buttons = Row(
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
            onPressed: () => Navigator.pop(context),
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

    return isDesktop ? buttons : Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: buttons);
  }
}
