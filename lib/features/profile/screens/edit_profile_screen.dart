import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/firebase/storage_service.dart';
import '../../../core/widgets/animated_action_button.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _controllers = {};
  bool _isSaving = false;
  bool _uploadingAvatar = false;
  String? _newAvatarUrl; // set after Firebase Storage upload

  double? _latitude;
  double? _longitude;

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

    _latitude = (profile?['latitude'] as num?)?.toDouble();
    _longitude = (profile?['longitude'] as num?)?.toDouble();

    _controllers['email'] = TextEditingController(text: user?.email ?? '');
    _controllers['contactNumber'] = TextEditingController(text: profile?['contactNumber'] ?? '');

    if (role == 'FIRM') {
      // §2A FIRM schema keys — names must match _buildFirmBasicFields / _buildBusinessLocationFields
      _controllers['orgName'] = TextEditingController(text: profile?['orgName'] ?? '');
      _controllers['regNo'] = TextEditingController(text: profile?['regNo'] ?? '');
      _controllers['gstNo'] = TextEditingController(text: profile?['gstNo'] ?? '');
      _controllers['panNumber'] = TextEditingController(text: profile?['panNumber'] ?? '');
      _controllers['officePhone'] = TextEditingController(text: profile?['officePhone'] ?? '');
      _controllers['address'] = TextEditingController(text: profile?['address'] ?? '');
      _controllers['radius'] = TextEditingController(text: profile?['radius'] ?? '');
    } else if (role == 'LABOUR_CONTRACTOR') {
      // §2C LABOUR_CONTRACTOR — fullName alias so shared personal-info fields work
      _controllers['fullName'] = TextEditingController(text: profile?['contractorName'] ?? profile?['fullName'] ?? user?.fullName ?? '');
      _controllers['contractorName'] = _controllers['fullName']!;
      _controllers['accNo'] = TextEditingController(text: profile?['accNo'] ?? '');
      _controllers['since'] = TextEditingController(text: (profile?['since'] ?? '').toString());
      _controllers['panNumber'] = TextEditingController(text: profile?['panNumber'] ?? '');
      _controllers['address'] = TextEditingController(text: profile?['location'] ?? profile?['address'] ?? '');
      _controllers['radius'] = TextEditingController(text: profile?['radius'] ?? '');
    } else {
      // §2B INDIVIDUAL schema keys
      _controllers['fullName'] = TextEditingController(text: profile?['fullName'] ?? user?.fullName ?? '');
      _controllers['designation'] = TextEditingController(text: profile?['designation'] ?? '');
      _controllers['experience'] = TextEditingController(text: (profile?['experience'] ?? '').toString());
      _controllers['panNumber'] = TextEditingController(text: profile?['panNumber'] ?? '');
      _controllers['aadhaarNumber'] = TextEditingController(text: profile?['aadhaarNumber'] ?? '');
      _controllers['organisation'] = TextEditingController(text: profile?['organisation'] ?? '');
      _controllers['address'] = TextEditingController(text: profile?['address'] ?? '');
      _controllers['radius'] = TextEditingController(text: profile?['radius'] ?? '');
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
      // Track seen controllers to avoid writing duplicates (e.g. contractorName alias)
      final Set<TextEditingController> seen = {};

      _controllers.forEach((key, controller) {
        if (seen.contains(controller)) return;
        seen.add(controller);
        // Keys that must be stored as int per schema
        if (key == 'experience' || key == 'since' || key == 'establishedIn') {
           updateData[key] = int.tryParse(controller.text) ?? 0;
        } else {
           updateData[key] = controller.text.trim();
        }
      });
      // For LABOUR_CONTRACTOR sync contractorName from fullName
      final role = authProvider.user?.role ?? 'INDIVIDUAL';
      if (role == 'LABOUR_CONTRACTOR' && updateData.containsKey('fullName')) {
        updateData['contractorName'] = updateData['fullName'];
      }

      if (_latitude != null) updateData['latitude'] = _latitude;
      if (_longitude != null) updateData['longitude'] = _longitude;
      if (_newAvatarUrl != null) updateData['avatarUrl'] = _newAvatarUrl;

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
    String name = profile?['fullName'] ?? profile?['orgName'] ?? profile?['contractorName'] ?? 'Member';
    final initials = name.isNotEmpty ? name[0].toUpperCase() : 'U';
    final avatarUrl = _newAvatarUrl ?? profile?['avatarUrl'];

    return Container(
      padding: EdgeInsets.all(isDesktop ? 30 : 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Row(
        children: [
          // ── Avatar with upload button ──────────────────────
          Stack(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: const Color(0xFF3B0B59),
                  borderRadius: BorderRadius.circular(12),
                  image: avatarUrl != null
                      ? DecorationImage(image: NetworkImage(avatarUrl), fit: BoxFit.cover)
                      : null,
                ),
                alignment: Alignment.center,
                child: avatarUrl == null
                    ? Text(initials, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold))
                    : null,
              ),
              // Upload camera button
              Positioned(
                bottom: 0, right: 0,
                child: GestureDetector(
                  onTap: _uploadingAvatar ? null : () async {
                    setState(() => _uploadingAvatar = true);
                    final url = await StorageService.uploadAvatar();
                    if (mounted) {
                      setState(() {
                        _uploadingAvatar = false;
                        if (url != null) _newAvatarUrl = url;
                      });
                      if (url == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Image upload failed or cancelled')),
                        );
                      }
                    }
                  },
                  child: Container(
                    width: 24, height: 24,
                    decoration: BoxDecoration(
                      color: _uploadingAvatar ? Colors.grey : const Color(0xFF3B0B59),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: _uploadingAvatar
                        ? const Padding(padding: EdgeInsets.all(4), child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Icon(Icons.camera_alt, size: 12, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                Text(email ?? 'No email', style: const TextStyle(fontSize: 13, color: Color(0xFF64748B))),
                Text(profile?['contactNumber'] ?? 'No phone', style: const TextStyle(fontSize: 13, color: Color(0xFF64748B))),
                if (_newAvatarUrl != null)
                  const Text('✓ Photo updated', style: TextStyle(fontSize: 11, color: Colors.green)),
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
    _buildEditItem('ORGANIZATION NAME', _controllers['orgName']!, isDesktop),
    _buildEditItem('REGISTRATION NUMBER', _controllers['regNo']!, isDesktop),
    _buildEditItem('GST NUMBER', _controllers['gstNo']!, isDesktop),
  ];

  List<Widget> _buildContactFields(bool isDesktop) => [
    _buildEditItem('EMAIL ADDRESS', _controllers['email']!, isDesktop),
    _buildEditItem('OFFICE PHONE NUMBER', _controllers['contactNumber']!, isDesktop),
  ];

  List<Widget> _buildBusinessLocationFields(bool isDesktop) => [
    _buildEditItem('OFFICE ADDRESS', _controllers['address']!, isDesktop),
    _buildEditItem('SERVICE RADIUS', _controllers['radius']!, isDesktop),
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
    _buildEditItem('ADDRESS', _controllers['address']!, isDesktop),
    _buildEditItem('SERVICE RADIUS', _controllers['radius']!, isDesktop),
    const SizedBox(height: 20),
    _buildMapPlaceholder(),
  ];

  List<Widget> _buildWorkInfoFields(bool isDesktop) => [
    _buildEditItem('ACCOUNT NUMBER', _controllers['accNo']!, isDesktop),
    _buildEditItem('WORKING SINCE (YEAR)', _controllers['since']!, isDesktop),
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

  // ─── JS interop helpers (same pattern as signup screens) ──────────────────
  static JSObject _jsObj(Map<String, dynamic> props) {
    final obj = globalContext.getProperty<JSFunction>('Object'.toJS).callAsConstructor<JSObject>();
    for (final e in props.entries) {
      final v = e.value;
      if (v is String)       { obj.setProperty(e.key.toJS, v.toJS); }
      else if (v is num)     { obj.setProperty(e.key.toJS, v.toDouble().toJS); }
      else if (v is Map)     { obj.setProperty(e.key.toJS, _jsObj(Map<String, dynamic>.from(v))); }
    }
    return obj;
  }

  static JSFunction _mapsClass(String name) => globalContext
      .getProperty<JSObject>('google'.toJS)
      .getProperty<JSObject>('maps'.toJS)
      .getProperty<JSFunction>(name.toJS);

  static JSFunction _mapsPlacesClass(String name) => globalContext
      .getProperty<JSObject>('google'.toJS)
      .getProperty<JSObject>('maps'.toJS)
      .getProperty<JSObject>('places'.toJS)
      .getProperty<JSFunction>(name.toJS);

  Future<Map<String, dynamic>?> _jsGeocode(String address) async {
    final c = Completer<Map<String, dynamic>?>();
    try {
      final geocoder = _mapsClass('Geocoder').callAsConstructor<JSObject>();
      void cb(JSAny? results, JSAny? status) {
        if (results != null && status != null && (status as JSString).toDart == 'OK') {
          try {
            final r = (results as JSArray<JSObject>).toDart.first;
            final loc = r.getProperty<JSObject>('geometry'.toJS)
                         .getProperty<JSObject>('location'.toJS);
            c.complete({
              'lat': loc.callMethod<JSNumber>('lat'.toJS).toDartDouble,
              'lng': loc.callMethod<JSNumber>('lng'.toJS).toDartDouble,
              'address': r.getProperty<JSString>('formatted_address'.toJS).toDart,
            });
          } catch (_) { c.complete(null); }
        } else { c.complete(null); }
      }
      geocoder.callMethodVarArgs<JSAny?>('geocode'.toJS,
          [_jsObj({'address': address}), cb.toJS]);
    } catch (_) { c.complete(null); }
    return c.future;
  }

  Future<String?> _jsReverseGeocode(double lat, double lng) async {
    final c = Completer<String?>();
    try {
      final geocoder = _mapsClass('Geocoder').callAsConstructor<JSObject>();
      void cb(JSAny? results, JSAny? status) {
        if (results != null && status != null && (status as JSString).toDart == 'OK') {
          try {
            c.complete((results as JSArray<JSObject>).toDart.first
                .getProperty<JSString>('formatted_address'.toJS).toDart);
          } catch (_) { c.complete(null); }
        } else { c.complete(null); }
      }
      geocoder.callMethodVarArgs<JSAny?>('geocode'.toJS,
          [_jsObj({'location': {'lat': lat, 'lng': lng}}), cb.toJS]);
    } catch (_) { c.complete(null); }
    return c.future;
  }

  Future<List<Map<String, String>>> _jsAutocompletePredictions(String input) async {
    final c = Completer<List<Map<String, String>>>();
    try {
      final svc = _mapsPlacesClass('AutocompleteService').callAsConstructor<JSObject>();
      void cb(JSAny? predictions, JSAny? status) {
        if (predictions != null && status != null && (status as JSString).toDart == 'OK') {
          try {
            final arr = (predictions as JSArray<JSObject>).toDart;
            c.complete(arr.map((p) => {
              'description': p.getProperty<JSString>('description'.toJS).toDart,
              'place_id': p.getProperty<JSString>('place_id'.toJS).toDart,
            }).toList());
          } catch (_) { c.complete([]); }
        } else { c.complete([]); }
      }
      svc.callMethodVarArgs<JSAny?>('getPlacePredictions'.toJS,
          [_jsObj({'input': input, 'componentRestrictions': {'country': 'in'}}), cb.toJS]);
    } catch (_) { c.complete([]); }
    return c.future;
  }

  Future<Map<String, dynamic>?> _jsPlaceDetails(String placeId) async {
    final c = Completer<Map<String, dynamic>?>();
    try {
      final doc = globalContext.getProperty<JSObject>('document'.toJS);
      final div = doc.callMethod<JSObject>('createElement'.toJS, 'div'.toJS);
      final svc = _mapsPlacesClass('PlacesService').callAsConstructor<JSObject>(div);
      void cb(JSAny? result, JSAny? status) {
        if (result != null && status != null && (status as JSString).toDart == 'OK') {
          try {
            final r = result as JSObject;
            final loc = r.getProperty<JSObject>('geometry'.toJS)
                         .getProperty<JSObject>('location'.toJS);
            c.complete({
              'lat': loc.callMethod<JSNumber>('lat'.toJS).toDartDouble,
              'lng': loc.callMethod<JSNumber>('lng'.toJS).toDartDouble,
              'address': r.getProperty<JSString>('formatted_address'.toJS).toDart,
            });
          } catch (_) { c.complete(null); }
        } else { c.complete(null); }
      }
      svc.callMethodVarArgs<JSAny?>('getDetails'.toJS,
          [_jsObj({'placeId': placeId, 'fields': 'geometry,formatted_address'}), cb.toJS]);
    } catch (_) { c.complete(null); }
    return c.future;
  }

  Future<LatLng?> _getCurrentLocation() async {
    final c = Completer<LatLng?>();
    try {
      final geo = globalContext
          .getProperty<JSObject>('navigator'.toJS)
          .getProperty<JSObject>('geolocation'.toJS);
      void onSuccess(JSAny? pos) {
        try {
          final coords = (pos as JSObject).getProperty<JSObject>('coords'.toJS);
          c.complete(LatLng(
            coords.getProperty<JSNumber>('latitude'.toJS).toDartDouble,
            coords.getProperty<JSNumber>('longitude'.toJS).toDartDouble,
          ));
        } catch (_) { c.complete(null); }
      }
      void onError(JSAny? _) => c.complete(null);
      geo.callMethodVarArgs<JSAny?>('getCurrentPosition'.toJS,
          [onSuccess.toJS, onError.toJS]);
    } catch (_) { c.complete(null); }
    return c.future;
  }

  // ─── Map Picker Dialog (same as signup) ─────────────────────────────────────
  Future<void> _openMapPicker() async {
    LatLng? selectedLocation;
    GoogleMapController? mapController;
    TextEditingController searchController = TextEditingController();
    bool isSearching = false;
    bool isLoadingCurrentLoc = false;
    String tempAddress = _controllers['address']?.text ?? '';
    List<Map<String, String>> suggestions = [];

    // If we already have coordinates, pre-fill
    if (_latitude != null && _longitude != null) {
      selectedLocation = LatLng(_latitude!, _longitude!);
    }

    Future<void> doSearch(String value, void Function(void Function()) setModalState) async {
      if (value.trim().isEmpty || mapController == null) return;
      setModalState(() { isSearching = true; suggestions = []; });
      try {
        final result = await _jsGeocode(value.trim());
        if (result != null) {
          final latLng = LatLng(result['lat'], result['lng']);
          mapController!.animateCamera(CameraUpdate.newLatLngZoom(latLng, 14));
          setModalState(() {
            selectedLocation = latLng;
            tempAddress = result['address'];
            searchController.text = tempAddress;
          });
        }
      } catch (e) { /* silently fail */ }
      setModalState(() => isSearching = false);
    }

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              title: const Text('Pick Location on Map', style: TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w700)),
              content: SizedBox(
                width: double.maxFinite,
                height: 560,
                child: Column(
                  children: [
                    // --- Search Bar ---
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: searchController,
                            decoration: InputDecoration(
                              hintText: 'Search a city or address...',
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                              border: const OutlineInputBorder(),
                              prefixIcon: isSearching
                                ? const Padding(padding: EdgeInsets.all(10), child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)))
                                : const Icon(Icons.search, size: 20),
                            ),
                            onChanged: (value) async {
                              if (value.trim().length < 2) {
                                setModalState(() => suggestions = []);
                                return;
                              }
                              final preds = await _jsAutocompletePredictions(value.trim());
                              setModalState(() => suggestions = preds);
                            },
                            onSubmitted: (v) => doSearch(v, setModalState),
                          ),
                        ),
                        const SizedBox(width: 4),
                        // Current Location Button
                        Tooltip(
                          message: 'Use Current Location',
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1B1C1E),
                              minimumSize: const Size(44, 44),
                              padding: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            onPressed: isLoadingCurrentLoc ? null : () async {
                              setModalState(() { isLoadingCurrentLoc = true; suggestions = []; });
                              final loc = await _getCurrentLocation() ?? const LatLng(10.8505, 76.2711);
                              if (mapController != null) {
                                mapController!.animateCamera(CameraUpdate.newLatLngZoom(loc, 15));
                                final addr = await _jsReverseGeocode(loc.latitude, loc.longitude);
                                setModalState(() {
                                  selectedLocation = loc;
                                  tempAddress = addr ?? "${loc.latitude.toStringAsFixed(4)}, ${loc.longitude.toStringAsFixed(4)}";
                                  searchController.text = tempAddress;
                                });
                              }
                              setModalState(() => isLoadingCurrentLoc = false);
                            },
                            child: isLoadingCurrentLoc
                              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                              : const Icon(Icons.my_location, color: Colors.white, size: 20),
                          ),
                        ),
                      ],
                    ),
                    // --- Suggestion Dropdown ---
                    if (suggestions.isNotEmpty)
                      Container(
                        constraints: const BoxConstraints(maxHeight: 170),
                        margin: const EdgeInsets.only(top: 4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(6),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 8, offset: const Offset(0, 3))],
                        ),
                        child: ListView.separated(
                          padding: EdgeInsets.zero,
                          shrinkWrap: true,
                          itemCount: suggestions.length,
                          separatorBuilder: (_, __) => Divider(height: 1, color: Colors.grey.shade200),
                          itemBuilder: (_, i) {
                            final s = suggestions[i];
                            return InkWell(
                              onTap: () async {
                                final pid = s['place_id'];
                                setModalState(() { suggestions = []; isSearching = true; });
                                Map<String, dynamic>? result;
                                if (pid != null && pid.isNotEmpty) {
                                  result = await _jsPlaceDetails(pid);
                                }
                                result ??= await _jsGeocode(s['description']!);
                                if (result != null && mapController != null) {
                                  final ll = LatLng(result['lat'], result['lng']);
                                  mapController!.animateCamera(CameraUpdate.newLatLngZoom(ll, 15));
                                  setModalState(() {
                                    selectedLocation = ll;
                                    tempAddress = result!['address'] ?? s['description']!;
                                    searchController.text = tempAddress;
                                  });
                                }
                                setModalState(() => isSearching = false);
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                child: Row(
                                  children: [
                                    const Icon(Icons.location_on_outlined, size: 16, color: Color(0xFF64748B)),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(s['description']!,
                                        style: const TextStyle(fontSize: 13, fontFamily: 'Manrope', fontWeight: FontWeight.w500),
                                        maxLines: 2, overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    const SizedBox(height: 8),
                    // --- Map View ---
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: GoogleMap(
                          initialCameraPosition: CameraPosition(
                            target: selectedLocation ?? const LatLng(20.5937, 78.9629),
                            zoom: selectedLocation != null ? 14 : 5,
                          ),
                          onMapCreated: (controller) async {
                            mapController = controller;
                            if (selectedLocation != null) {
                              // Already have a location, just animate to it
                              mapController!.animateCamera(CameraUpdate.newLatLngZoom(selectedLocation!, 14));
                              if (tempAddress.isEmpty) {
                                final addr = await _jsReverseGeocode(selectedLocation!.latitude, selectedLocation!.longitude);
                                setModalState(() {
                                  tempAddress = addr ?? '${selectedLocation!.latitude.toStringAsFixed(4)}, ${selectedLocation!.longitude.toStringAsFixed(4)}';
                                  searchController.text = tempAddress;
                                });
                              } else {
                                searchController.text = tempAddress;
                              }
                            } else {
                              // Try device location first, fall back to Kerala centre
                              final loc = await _getCurrentLocation() ?? const LatLng(10.8505, 76.2711);
                              mapController!.animateCamera(CameraUpdate.newLatLngZoom(loc, 14));
                              final addr = await _jsReverseGeocode(loc.latitude, loc.longitude);
                              setModalState(() {
                                selectedLocation = loc;
                                tempAddress = addr ?? '${loc.latitude.toStringAsFixed(4)}, ${loc.longitude.toStringAsFixed(4)}';
                                searchController.text = tempAddress;
                              });
                            }
                          },
                          myLocationEnabled: true,
                          myLocationButtonEnabled: false,
                          zoomControlsEnabled: true,
                          onTap: (loc) async {
                            setModalState(() { selectedLocation = loc; suggestions = []; });
                            final addr = await _jsReverseGeocode(loc.latitude, loc.longitude);
                            setModalState(() {
                              tempAddress = addr ?? "${loc.latitude.toStringAsFixed(4)}, ${loc.longitude.toStringAsFixed(4)}";
                              searchController.text = tempAddress;
                            });
                          },
                          markers: selectedLocation != null
                              ? {
                                  Marker(
                                    markerId: const MarkerId('picked'),
                                    position: selectedLocation!,
                                    infoWindow: InfoWindow(title: tempAddress.isNotEmpty ? tempAddress : 'Selected Location'),
                                  )
                                }
                              : {},
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel', style: TextStyle(fontFamily: 'Manrope')),
                ),
                ElevatedButton(
                  onPressed: isSearching
                      ? null
                      : () {
                          if (selectedLocation != null) Navigator.pop(context);
                        },
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1B1C1E)),
                  child: isSearching
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('Confirm', style: TextStyle(fontFamily: 'Manrope', color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );

    if (selectedLocation != null) {
      if (tempAddress.isEmpty) {
        tempAddress = "${selectedLocation!.latitude.toStringAsFixed(5)}, ${selectedLocation!.longitude.toStringAsFixed(5)}";
      }
      setState(() {
        _latitude = selectedLocation!.latitude;
        _longitude = selectedLocation!.longitude;
        _controllers['address']?.text = tempAddress;
      });
    }
  }

  Widget _buildMapPlaceholder() {
    final hasLocation = _latitude != null && _longitude != null;
    final target = LatLng(_latitude ?? 20.5937, _longitude ?? 78.9629);

    return Stack(
      children: [
        // ── Map preview — tap anywhere to open picker ──
        GestureDetector(
          onTap: () => _openMapPicker(),
          child: Container(
            height: 250,
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFFFAF5FF),
              borderRadius: BorderRadius.circular(8),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: AbsorbPointer(
                child: GoogleMap(
                  key: ValueKey('preview_$_latitude$_longitude'),
                  initialCameraPosition: CameraPosition(
                    target: target,
                    zoom: hasLocation ? 14 : 4,
                  ),
                  markers: {
                    Marker(
                      markerId: const MarkerId('profile_loc'),
                      position: target,
                    ),
                  },
                  zoomControlsEnabled: false,
                  scrollGesturesEnabled: false,
                  tiltGesturesEnabled: false,
                  rotateGesturesEnabled: false,
                  zoomGesturesEnabled: false,
                  myLocationButtonEnabled: false,
                  myLocationEnabled: false,
                  mapToolbarEnabled: false,
                  liteModeEnabled: false,
                ),
              ),
            ),
          ),
        ),

        // ── Edit Location button overlay ──
        Positioned(
          top: 12,
          right: 12,
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            elevation: 3,
            shadowColor: Colors.black26,
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => _openMapPicker(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.edit_location_alt_outlined, size: 16, color: Color(0xFF3B0B59)),
                    SizedBox(width: 6),
                    Text(
                      'Edit Location',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF3B0B59),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        // ── Coordinates badge ──
        if (hasLocation)
          Positioned(
            bottom: 12,
            left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.92),
                borderRadius: BorderRadius.circular(6),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
              ),
              child: Text(
                '${_latitude!.toStringAsFixed(4)}, ${_longitude!.toStringAsFixed(4)}',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF475569),
                  fontFamily: 'Manrope',
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildActionButtons(bool isDesktop) {
    return Row(
      mainAxisAlignment: isDesktop ? MainAxisAlignment.end : MainAxisAlignment.center,
      children: [
        SizedBox(
          height: 48,
          width: isDesktop ? 140 : 120,
          child: AnimatedActionButton(
            onPressed: () => Navigator.pop(context),
            label: const Text('Cancel'),
            backgroundColor: const Color(0xFFF1F5F9),
            foregroundColor: const Color(0xFF475569),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
        const SizedBox(width: 16),
        SizedBox(
          height: 48,
          width: isDesktop ? 180 : 160,
          child: AnimatedActionButton(
            onPressed: _isSaving ? null : _handleSave,
            label: const Text('Save Changes'),
            isLoading: _isSaving,
            backgroundColor: const Color(0xFF0F172A),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ],
    );
  }
}

