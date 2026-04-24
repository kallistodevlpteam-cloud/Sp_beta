import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../widgets/auth_text_field.dart';
import '../../../../core/widgets/animated_action_button.dart';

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
  
  double? _latitude;
  double? _longitude;
  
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

  Future<void> _openMapPicker(BuildContext context) async {
    LatLng? selectedLocation;
    GoogleMapController? mapController;
    TextEditingController searchController = TextEditingController();
    bool isSearching = false;
    bool isLoadingCurrentLoc = false;
    String tempAddress = "";
    List<Map<String, String>> suggestions = [];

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
                          message: 'Default Center Location',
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
                          initialCameraPosition: const CameraPosition(
                            target: LatLng(20.5937, 78.9629),
                            zoom: 5,
                          ),
                          onMapCreated: (controller) async {
                            mapController = controller;
                            // Try device location first, fall back to Kerala centre
                            final loc = await _getCurrentLocation() ?? const LatLng(10.8505, 76.2711);
                            mapController!.animateCamera(CameraUpdate.newLatLngZoom(loc, 14));
                            final addr = await _jsReverseGeocode(loc.latitude, loc.longitude);
                            setModalState(() {
                              selectedLocation = loc;
                              tempAddress = addr ?? '${loc.latitude.toStringAsFixed(4)}, ${loc.longitude.toStringAsFixed(4)}';
                              searchController.text = tempAddress;
                            });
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
        _locationController.text = tempAddress;
      });
    }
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

  bool _isSubmitting = false;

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
              width: 180,
              height: 52,
              child: AnimatedActionButton(
                onPressed: _isSubmitting ? null : () async {
                  if (_nameController.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please enter your name')),
                    );
                    return;
                  }
                  setState(() => _isSubmitting = true);

                  final auth = Provider.of<AuthProvider>(context, listen: false);

                  final fullData = Map<String, dynamic>.from(widget.signupData);
                  fullData.addAll({
                    'contractorName': _nameController.text.trim(),
                    'fullName': _nameController.text.trim(),
                    'accNo': _accNumController.text.trim(),
                    'since': int.tryParse(_yearController.text) ?? DateTime.now().year,
                    'radius': _serviceRadius,
                    'location': _locationController.text.trim(),
                    'contactNumber': fullData['contactNumber'] ?? '',
                  });
                  if (_latitude != null) fullData['latitude'] = _latitude;
                  if (_longitude != null) fullData['longitude'] = _longitude;

                  debugPrint('[LC Signup] Calling registerAndOnboard with role=${fullData['role']}, email=${fullData['email']}');

                  final result = await auth.registerAndOnboard(fullData);

                  debugPrint('[LC Signup] Result: $result');

                  if (!context.mounted) return;
                  setState(() => _isSubmitting = false);

                  if (result['success'] == true) {
                    debugPrint('[LC Signup] Navigating to /labour-contractor-home');
                    context.go('/labour-contractor-home');
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(result['error'] ?? 'Registration failed. Please try again.')),
                    );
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
            _openMapPicker(context);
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
        border: Border.all(color: const Color(0xFFE0E0E0)),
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
}
