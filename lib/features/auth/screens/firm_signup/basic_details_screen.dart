import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../widgets/auth_text_field.dart';
import '../../../../core/widgets/animated_action_button.dart';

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
  bool _isSubmitting = false;
  double? _latitude;
  double? _longitude;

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

  // ─── JS interop helpers ─────────────────────────────────────────────────────
  static JSObject _jsObj(Map<String, dynamic> props) {
    final obj = globalContext
        .getProperty<JSFunction>('Object'.toJS)
        .callAsConstructor<JSObject>();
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

  Future<Map<String, double>?> _jsGeocode(String address) async {
    final c = Completer<Map<String, double>?>();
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

  Future<Map<String, double>?> _jsPlaceDetails(String placeId) async {
    final c = Completer<Map<String, double>?>();
    try {
      final doc = globalContext.getProperty<JSObject>('document'.toJS);
      final div = doc.callMethod<JSObject>('createElement'.toJS, 'div'.toJS);
      final svc = _mapsPlacesClass('PlacesService').callAsConstructor<JSObject>(div);
      void cb(JSAny? result, JSAny? status) {
        if (result != null && status != null && (status as JSString).toDart == 'OK') {
          try {
            final loc = (result as JSObject).getProperty<JSObject>('geometry'.toJS)
                         .getProperty<JSObject>('location'.toJS);
            c.complete({
              'lat': loc.callMethod<JSNumber>('lat'.toJS).toDartDouble,
              'lng': loc.callMethod<JSNumber>('lng'.toJS).toDartDouble,
            });
          } catch (_) { c.complete(null); }
        } else { c.complete(null); }
      }
      svc.callMethodVarArgs<JSAny?>('getDetails'.toJS,
          [_jsObj({'placeId': placeId, 'fields': 'geometry'}), cb.toJS]);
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

  // ─── Map Picker Dialog ─────────────────────────────────────────────────────
  Future<void> _openMapPicker() async {
    final TextEditingController searchCtrl = TextEditingController(text: _addressController.text);
    LatLng? markerPos;
    bool mapReady = false;
    GoogleMapController? mapCtrl;
    List<Map<String, String>> suggestions = [];
    bool loadingLocation = true;
    String currentAddress = _addressController.text;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) {
          void updateMarker(LatLng pos) async {
            setS(() { markerPos = pos; loadingLocation = true; });
            mapCtrl?.animateCamera(CameraUpdate.newLatLng(pos));
            final addr = await _jsReverseGeocode(pos.latitude, pos.longitude);
            setS(() { currentAddress = addr ?? ''; searchCtrl.text = currentAddress; loadingLocation = false; });
          }

          void searchAndMove(String text) async {
            setS(() => suggestions = []);
            if (text.length < 3) return;
            final preds = await _jsAutocompletePredictions(text);
            setS(() => suggestions = preds);
          }

          void pickSuggestion(Map<String, String> suggestion) async {
            searchCtrl.text = suggestion['description']!;
            setS(() => suggestions = []);
            Map<String, double>? coords;
            final pid = suggestion['place_id'];
            if (pid != null && pid.isNotEmpty) {
              coords = await _jsPlaceDetails(pid);
            }
            coords ??= await _jsGeocode(suggestion['description']!);
            if (coords != null) {
              updateMarker(LatLng(coords['lat']!, coords['lng']!));
            }
          }

          return AlertDialog(
            contentPadding: EdgeInsets.zero,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            content: SizedBox(
              width: 560,
              height: 540,
              child: Column(
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(Icons.location_on, color: Color(0xFF421D5E)),
                        const SizedBox(width: 8),
                        const Text('Select Office Location', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                        const Spacer(),
                        IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close)),
                      ],
                    ),
                  ),
                  // Search Bar
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        TextField(
                          controller: searchCtrl,
                          onChanged: searchAndMove,
                          decoration: InputDecoration(
                            hintText: 'Search address...',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: loadingLocation ? const SizedBox(width: 20, height: 20, child: Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator(strokeWidth: 2))) : null,
                            filled: true,
                            fillColor: const Color(0xFFF8F8F8),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                          ),
                        ),
                        if (suggestions.isNotEmpty)
                          Container(
                            constraints: const BoxConstraints(maxHeight: 180),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFEEEEEE))),
                            child: ListView.builder(
                              shrinkWrap: true,
                              itemCount: suggestions.length,
                              itemBuilder: (_, i) => ListTile(
                                dense: true,
                                leading: const Icon(Icons.location_on_outlined, size: 16, color: Color(0xFF421D5E)),
                                title: Text(suggestions[i]['description']!, style: const TextStyle(fontSize: 13)),
                                onTap: () => pickSuggestion(suggestions[i]),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Map
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: GoogleMap(
                          initialCameraPosition: CameraPosition(
                            target: markerPos ?? const LatLng(10.8505, 76.2711),
                            zoom: 13,
                          ),
                          markers: markerPos != null ? {Marker(markerId: const MarkerId('office'), position: markerPos!, draggable: true, onDragEnd: updateMarker)} : {},
                          onMapCreated: (c) {
                            mapCtrl = c;
                            setS(() => mapReady = true);
                            if (markerPos == null) {
                              _getCurrentLocation().then((loc) {
                                final latlng = loc ?? const LatLng(10.8505, 76.2711);
                                mapCtrl?.animateCamera(CameraUpdate.newLatLngZoom(latlng, 14));
                                _jsReverseGeocode(latlng.latitude, latlng.longitude).then((addr) {
                                  setS(() {
                                    markerPos = latlng;
                                    currentAddress = addr ?? '${latlng.latitude.toStringAsFixed(4)}, ${latlng.longitude.toStringAsFixed(4)}';
                                    searchCtrl.text = currentAddress;
                                    loadingLocation = false;
                                  });
                                });
                              });
                            }
                          },
                          onTap: updateMarker,
                          myLocationEnabled: true,
                          myLocationButtonEnabled: true,
                          zoomControlsEnabled: false,
                        ),
                      ),
                    ),
                  ),
                  // Confirm
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: markerPos == null ? null : () {
                          setState(() {
                            _latitude = markerPos!.latitude;
                            _longitude = markerPos!.longitude;
                            _addressController.text = currentAddress;
                          });
                          Navigator.pop(ctx);
                        },
                        icon: const Icon(Icons.check_circle_outline),
                        label: const Text('Confirm Location', style: TextStyle(fontWeight: FontWeight.w700)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF421D5E),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ─── Location field widget ─────────────────────────────────────────────────
  Widget _buildLocationField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Office Address', style: TextStyle(fontFamily: 'Manrope', fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black)),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: _openMapPicker,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFFF8F8F8),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: _addressController.text.isNotEmpty ? const Color(0xFF421D5E) : const Color(0xFFE0E0E0)),
            ),
            child: Row(
              children: [
                Icon(Icons.location_on_outlined, size: 18, color: _addressController.text.isNotEmpty ? const Color(0xFF421D5E) : const Color(0xFFAAAAAA)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _addressController.text.isEmpty ? 'Tap to pick office location on map' : _addressController.text,
                    style: TextStyle(
                      fontSize: 13,
                      color: _addressController.text.isEmpty ? const Color(0xFFAAAAAA) : const Color(0xFF1A1A1A),
                      fontFamily: 'Manrope',
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Icon(Icons.map_outlined, size: 18, color: Color(0xFF421D5E)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        _buildMapPreview(),
      ],
    );
  }

  Widget _buildMapPreview() {
    if (_latitude == null || _longitude == null) {
      return const SizedBox.shrink();
    }
    return Container(
      height: 140,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Stack(
          children: [
            IgnorePointer(
              child: GoogleMap(
                key: ValueKey('preview_$_latitude$_longitude'),
                initialCameraPosition: CameraPosition(target: LatLng(_latitude!, _longitude!), zoom: 14),
                markers: {Marker(markerId: const MarkerId('preview'), position: LatLng(_latitude!, _longitude!))},
                zoomControlsEnabled: false,
                myLocationButtonEnabled: false,
              ),
            ),
            Positioned(
              bottom: 8, right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.9), borderRadius: BorderRadius.circular(4)),
                child: Text('${_latitude!.toStringAsFixed(4)}, ${_longitude!.toStringAsFixed(4)}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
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
            child: Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black, size: 20),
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
                    child: Image.asset('assets/images/kallisto_logo.png', height: 20, fit: BoxFit.contain),
                  ),
                Center(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.symmetric(horizontal: isTablet ? 0 : 24, vertical: isTablet ? 60 : 0),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: isDesktop ? 800 : (isTablet ? 480 : double.infinity)),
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
          const Text('Basic Details', style: TextStyle(fontFamily: 'Manrope', fontSize: 24, fontWeight: FontWeight.w800, color: Colors.black)),
          const SizedBox(height: 8),
          const Text('Information about your business operations', style: TextStyle(fontFamily: 'Manrope', fontSize: 15, fontWeight: FontWeight.w400, color: Color(0xFF717182))),
          const SizedBox(height: 32),

          // ── Name & Registration ──────────────────────────────
          if (isDesktop)
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: AuthTextField(label: 'Name', hint: 'Enter your organization name', controller: _nameController)),
              const SizedBox(width: 24),
              Expanded(child: AuthTextField(label: 'Registration Number', hint: 'Enter registration number', controller: _regNumController)),
            ])
          else ...[
            AuthTextField(label: 'Name', hint: 'Enter your organization name', controller: _nameController),
            const SizedBox(height: 20),
            AuthTextField(label: 'Registration Number', hint: 'Enter registration number', controller: _regNumController),
          ],
          const SizedBox(height: 20),

          // ── GST ───────────────────────────────────────────────
          if (isDesktop)
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: AuthTextField(label: 'GST Number', hint: 'Enter your GST number', controller: _gstNumController)),
              const SizedBox(width: 24),
              const Spacer(),
            ])
          else
            AuthTextField(label: 'GST Number', hint: 'Enter your GST number', controller: _gstNumController),
          const SizedBox(height: 20),

          AuthTextField(label: 'PAN Number', hint: 'Enter your organization PAN', controller: _panController),
          const SizedBox(height: 20),

          // ── Phone & Radius ────────────────────────────────────
          if (isDesktop)
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: _buildPhoneField()),
              const SizedBox(width: 24),
              Expanded(child: _buildRadiusDropdown()),
            ])
          else ...[
            _buildPhoneField(),
            const SizedBox(height: 20),
            _buildRadiusDropdown(),
          ],
          const SizedBox(height: 20),

          // ── Office Location (Map Picker) ───────────────────────
          _buildLocationField(),
          const SizedBox(height: 48),

          // ── Continue Button ──────────────────────────────────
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
                    // ── Schema §2A: FIRM profile fields ───────────────────────
                    fullData.addAll({
                      'orgName': _nameController.text.trim(),          // §2A: orgName
                      'fullName': _nameController.text.trim(),         // users top-level
                      'orgType': 'Firm',                               // §2A: orgType
                      'regNo': _regNumController.text.trim(),          // §2A: regNo
                      'gstNo': _gstNumController.text.trim(),          // §2A: gstNo
                      'panNumber': _panController.text.trim(),         // §2A: panNumber
                      'officePhone': _phoneController.text.trim(),     // §2A: officePhone
                      'address': _addressController.text.trim(),       // §2A: address
                      'radius': _serviceRadius,                        // §2A: radius
                      'establishedIn': DateTime.now().year,            // §2A: establishedIn
                      'contactNumber': fullData['contactNumber'] ?? _phoneController.text.trim(),
                    });
                    if (_latitude != null) fullData['latitude'] = _latitude;
                    if (_longitude != null) fullData['longitude'] = _longitude;

                    final result = await auth.registerAndOnboard(fullData);

                    if (!context.mounted) return;
                    setState(() => _isSubmitting = false);
                    if (result['success']) {
                      context.go('/firm-home');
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

  Widget _buildPhoneField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Office Phone Number', style: TextStyle(fontFamily: 'Manrope', fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black)),
        const SizedBox(height: 12),
        Row(
          children: [
            Container(
              height: 52, width: 60,
              decoration: BoxDecoration(color: const Color(0xFFF8F8F8), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFE0E0E0))),
              alignment: Alignment.center,
              child: const Text('+91', style: TextStyle(fontFamily: 'Manrope', fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                style: const TextStyle(fontSize: 13, color: Color(0xFF1A1A1A)),
                decoration: const InputDecoration(hintText: 'Enter your phone number'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRadiusDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Service Radius', style: TextStyle(fontFamily: 'Manrope', fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black)),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: _serviceRadius,
          dropdownColor: Colors.white,
          decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 14)),
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF717182)),
          items: _radiusOptions.map((v) => DropdownMenuItem(value: v, child: Text(v, style: const TextStyle(fontFamily: 'Manrope', fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black)))).toList(),
          onChanged: (v) => setState(() => _serviceRadius = v!),
        ),
      ],
    );
  }
}
