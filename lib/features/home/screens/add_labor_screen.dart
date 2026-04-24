import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import '../screens/labors_screen.dart';
import '../../../core/providers/labor_provider.dart';
import 'package:intl/intl.dart';
import '../../../core/widgets/animated_action_button.dart';

class AddLaborDialog extends StatefulWidget {
  final bool isDesktop;
  final Labor? labor;
  
  const AddLaborDialog({super.key, this.isDesktop = false, this.labor});

  @override
  State<AddLaborDialog> createState() => _AddLaborDialogState();

  static void show(BuildContext context, bool isDesktop, {Labor? labor}) {
    if (isDesktop) {
      showDialog(
        context: context,
        builder: (context) => AddLaborDialog(isDesktop: true, labor: labor),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => AddLaborDialog(labor: labor)),
      );
    }
  }
}

class _AddLaborDialogState extends State<AddLaborDialog> {
  final _skills = ['Carpentry', 'Construction', 'Plumbing', 'Concrete Work', 'Electrical', 'Painting'];
  late Set<String> _selectedSkills;

  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _wageController;
  late TextEditingController _locationController;
  late TextEditingController _radiusController;
  DateTime? _selectedDate;
  double? _latitude;
  double? _longitude;

  @override
  void initState() {
    super.initState();
    _selectedSkills = widget.labor != null ? Set.from(widget.labor!.skills) : {};
    _nameController = TextEditingController(text: widget.labor?.name ?? '');
    _phoneController = TextEditingController(text: widget.labor?.altPhone ?? '');
    _wageController = TextEditingController(text: widget.labor?.rate ?? '');
    _locationController = TextEditingController(text: widget.labor?.location ?? '');
    _radiusController = TextEditingController(text: widget.labor?.radius ?? '');
    
    if (widget.labor?.joinedYear != null) {
      try {
        _selectedDate = DateTime(int.parse(widget.labor!.joinedYear));
      } catch (_) {
        _selectedDate = null;
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _wageController.dispose();
    _locationController.dispose();
    _radiusController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF421D5E),
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  // ── JS interop helpers ───────────────────────────────────────────────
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
            final lat = loc.callMethod<JSNumber>('lat'.toJS).toDartDouble;
            final lng = loc.callMethod<JSNumber>('lng'.toJS).toDartDouble;
            final addr = r.getProperty<JSString>('formatted_address'.toJS).toDart;
            c.complete({'lat': lat, 'lng': lng, 'address': addr});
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

  Future<LatLng?> _getCurrentLocation() async {
    final c = Completer<LatLng?>();
    try {
      final geo = globalContext
          .getProperty<JSObject>('navigator'.toJS)
          .getProperty<JSObject>('geolocation'.toJS);
      void onSuccess(JSObject pos) {
        try {
          final coords = pos.getProperty<JSObject>('coords'.toJS);
          c.complete(LatLng(
            coords.getProperty<JSNumber>('latitude'.toJS).toDartDouble,
            coords.getProperty<JSNumber>('longitude'.toJS).toDartDouble,
          ));
        } catch (_) { c.complete(null); }
      }
      geo.callMethodVarArgs<JSAny?>('getCurrentPosition'.toJS,
          [onSuccess.toJS, ((JSAny? _) => c.complete(null)).toJS]);
    } catch (_) { c.complete(null); }
    return c.future;
  }

  /// Returns place_id + description for precise geocoding on selection.
  Future<List<Map<String, String>>> _jsAutocompletePredictions(String input) async {
    final c = Completer<List<Map<String, String>>>();
    try {
      final svc = _mapsPlacesClass('AutocompleteService').callAsConstructor<JSObject>();
      void cb(JSAny? predictions, JSAny? status) {
        if (predictions != null && status != null && (status as JSString).toDart == 'OK') {
          try {
            final arr = (predictions as JSArray<JSObject>).toDart;
            final list = <Map<String, String>>[];
            for (int i = 0; i < arr.length && i < 5; i++) {
              list.add({
                'description': arr[i].getProperty<JSString>('description'.toJS).toDart,
                'place_id': arr[i].getProperty<JSString>('place_id'.toJS).toDart,
              });
            }
            c.complete(list);
          } catch (_) { c.complete([]); }
        } else { c.complete([]); }
      }
      svc.callMethodVarArgs<JSAny?>('getPlacePredictions'.toJS,
          [_jsObj({'input': input}), cb.toJS]);
    } catch (_) { c.complete([]); }
    return c.future;
  }

  /// Uses PlacesService.getDetails with place_id for precise lat/lng.
  Future<Map<String, dynamic>?> _jsPlaceDetails(String placeId) async {
    final c = Completer<Map<String, dynamic>?>();
    try {
      final doc = globalContext.getProperty<JSObject>('document'.toJS);
      final mapDiv = doc.callMethod<JSObject>('createElement'.toJS, 'div'.toJS);
      final placeSvc = _mapsPlacesClass('PlacesService').callAsConstructor<JSObject>(mapDiv);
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
      placeSvc.callMethodVarArgs<JSAny?>('getDetails'.toJS, [
        _jsObj({'placeId': placeId, 'fields': 'geometry,formatted_address'}),
        cb.toJS,
      ]);
    } catch (_) { c.complete(null); }
    return c.future;
  }

  Future<void> _openMapPicker(BuildContext context) async {
    LatLng? selectedLocation;
    GoogleMapController? mapController;
    TextEditingController searchCtrl = TextEditingController(text: _locationController.text == 'Select on Map' ? '' : _locationController.text);
    bool isSearching = false;
    bool isLoadingLoc = false;
    String tempAddress = "";
    List<Map<String, String>> suggestions = [];

    Future<void> doSearch(String value, void Function(void Function()) setS) async {
      if (value.trim().isEmpty || mapController == null) return;
      setS(() { isSearching = true; suggestions = []; });
      try {
        final r = await _jsGeocode(value.trim());
        if (r != null) {
          final ll = LatLng(r['lat'], r['lng']);
          mapController!.animateCamera(CameraUpdate.newLatLngZoom(ll, 14));
          setS(() { selectedLocation = ll; tempAddress = r['address']; searchCtrl.text = tempAddress; });
        }
      } catch (_) {}
      setS(() => isSearching = false);
    }

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Pick Location on Map', style: TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w700)),
          content: SizedBox(
            width: double.maxFinite,
            height: 560,
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: searchCtrl,
                        decoration: InputDecoration(
                          hintText: 'Search a city or address...',
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          border: const OutlineInputBorder(),
                          prefixIcon: isSearching
                            ? const Padding(padding: EdgeInsets.all(10), child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)))
                            : const Icon(Icons.search, size: 20),
                        ),
                        onChanged: (v) async {
                          if (v.trim().length < 2) { setS(() => suggestions = []); return; }
                          final preds = await _jsAutocompletePredictions(v.trim());
                          setS(() => suggestions = preds);
                        },
                        onSubmitted: (v) => doSearch(v, setS),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Tooltip(
                      message: 'Use my current location',
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0F172A),
                          minimumSize: const Size(44, 44),
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        onPressed: isLoadingLoc ? null : () async {
                          setS(() { isLoadingLoc = true; suggestions = []; });
                          final loc = await _getCurrentLocation();
                          if (loc != null && mapController != null) {
                            mapController!.animateCamera(CameraUpdate.newLatLngZoom(loc, 15));
                            final addr = await _jsReverseGeocode(loc.latitude, loc.longitude);
                            setS(() { selectedLocation = loc; tempAddress = addr ?? '${loc.latitude.toStringAsFixed(4)}, ${loc.longitude.toStringAsFixed(4)}'; searchCtrl.text = tempAddress; });
                          }
                          setS(() => isLoadingLoc = false);
                        },
                        child: isLoadingLoc
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Icon(Icons.my_location, color: Colors.white, size: 20),
                      ),
                    ),
                  ],
                ),
                if (suggestions.isNotEmpty)
                  Container(
                    constraints: const BoxConstraints(maxHeight: 160),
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
                      itemBuilder: (_, i) => InkWell(
                        onTap: () async {
                          final pid = suggestions[i]['place_id'];
                          setS(() { suggestions = []; isSearching = true; });
                          Map<String, dynamic>? r;
                          if (pid != null && pid.isNotEmpty) {
                            r = await _jsPlaceDetails(pid);
                          }
                          r ??= await _jsGeocode(suggestions[i]['description']!);
                          if (r != null && mapController != null) {
                            final ll = LatLng(r['lat'], r['lng']);
                            mapController!.animateCamera(CameraUpdate.newLatLngZoom(ll, 15));
                            setS(() { selectedLocation = ll; tempAddress = r!['address'] ?? suggestions[i]['description']!; searchCtrl.text = tempAddress; });
                          }
                          setS(() => isSearching = false);
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          child: Row(
                            children: [
                              const Icon(Icons.location_on_outlined, size: 16, color: Color(0xFF64748B)),
                              const SizedBox(width: 8),
                              Expanded(child: Text(suggestions[i]['description']!, style: const TextStyle(fontSize: 13, fontFamily: 'Manrope'), maxLines: 2, overflow: TextOverflow.ellipsis)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: GoogleMap(
                      initialCameraPosition: const CameraPosition(target: LatLng(20.5937, 78.9629), zoom: 5),
                      onMapCreated: (controller) async {
                        mapController = controller;
                        setS(() => isLoadingLoc = true);
                        final loc = await _getCurrentLocation();
                        if (loc != null) {
                          mapController!.animateCamera(CameraUpdate.newLatLngZoom(loc, 15));
                          final addr = await _jsReverseGeocode(loc.latitude, loc.longitude);
                          setS(() { selectedLocation = loc; tempAddress = addr ?? '${loc.latitude.toStringAsFixed(4)}, ${loc.longitude.toStringAsFixed(4)}'; searchCtrl.text = tempAddress; });
                        }
                        setS(() => isLoadingLoc = false);
                      },
                      myLocationEnabled: true,
                      myLocationButtonEnabled: false,
                      zoomControlsEnabled: true,
                      onTap: (loc) async {
                        setS(() { selectedLocation = loc; suggestions = []; });
                        final addr = await _jsReverseGeocode(loc.latitude, loc.longitude);
                        setS(() { tempAddress = addr ?? '${loc.latitude.toStringAsFixed(4)}, ${loc.longitude.toStringAsFixed(4)}'; searchCtrl.text = tempAddress; });
                      },
                      markers: selectedLocation != null ? {
                        Marker(
                          markerId: const MarkerId('labor_loc'),
                          position: selectedLocation!,
                          infoWindow: InfoWindow(title: tempAddress.isNotEmpty ? tempAddress : 'Selected Location'),
                        )
                      } : {},
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel', style: TextStyle(fontFamily: 'Manrope'))),
            ElevatedButton(
              onPressed: isSearching ? null : () { if (selectedLocation != null) Navigator.pop(ctx); },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F172A)),
              child: isSearching
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Text('Confirm', style: TextStyle(fontFamily: 'Manrope', color: Colors.white)),
            ),
          ],
        ),
      ),
    );

    if (selectedLocation != null) {
      if (tempAddress.isEmpty) tempAddress = '${selectedLocation!.latitude.toStringAsFixed(5)}, ${selectedLocation!.longitude.toStringAsFixed(5)}';
      setState(() {
        _latitude = selectedLocation!.latitude;
        _longitude = selectedLocation!.longitude;
        _locationController.text = tempAddress;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isWide = widget.isDesktop || MediaQuery.of(context).size.width > 700;
    final bool isEditing = widget.labor != null;

    if (widget.isDesktop) {
      return Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          width: 700,
          constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.9),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(isEditing ? 'Edit Labor' : 'Add Labor', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                    IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
                  ],
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: _buildFormFields(isWide),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: _buildFooterButtons(isEditing),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(isEditing ? 'Edit Labor' : 'Add Labor', style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w800, fontSize: 20)),
        centerTitle: false,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: _buildFormFields(isWide),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: _buildFooterButtons(isEditing),
          ),
        ],
      ),
    );
  }

  Widget _buildFormFields(bool isWide) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Labor Info', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF4A5565))),
        const SizedBox(height: 20),
        if (isWide)
          Row(
            children: [
              Expanded(child: _buildTextField('Name', 'Enter labor name', controller: _nameController)),
              const SizedBox(width: 20),
              Expanded(child: _buildPhoneField(controller: _phoneController)),
            ],
          )
        else ...[
          _buildTextField('Name', 'Enter labor name', controller: _nameController),
          const SizedBox(height: 20),
          _buildPhoneField(controller: _phoneController),
        ],
        const SizedBox(height: 20),
        if (isWide)
          Row(
            children: [
              Expanded(child: _buildDateField(context, 'Working Since')),
              const SizedBox(width: 20),
              Expanded(child: _buildTextField('Wage', 'Enter wage', controller: _wageController)),
            ],
          )
        else ...[
          _buildDateField(context, 'Working Since'),
          const SizedBox(height: 20),
          _buildTextField('Wage', 'Enter wage', controller: _wageController),
        ],
        const SizedBox(height: 20),
        if (isWide)
          Row(
            children: [
              Expanded(child: _buildLocationField()),
              const SizedBox(width: 20),
              Expanded(child: _buildTextField('Service Radius', 'Enter service radius', controller: _radiusController)),
            ],
          )
        else ...[
          _buildLocationField(),
          const SizedBox(height: 20),
          _buildTextField('Service Radius', 'Enter service radius', controller: _radiusController),
        ],
        const SizedBox(height: 20),
        const Text('Services', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF4A5565))),
        const SizedBox(height: 12),
        Container(
          height: 150,
          decoration: BoxDecoration(
            color: const Color(0xFFF8F9FA),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFEDF2F7)),
          ),
          child: ListView.builder(
            padding: EdgeInsets.zero,
            itemCount: _skills.length,
            itemBuilder: (context, index) {
              final skill = _skills[index];
              final isSelected = _selectedSkills.contains(skill);
              return CheckboxListTile(
                value: isSelected,
                onChanged: (v) {
                  setState(() {
                    if (v!) _selectedSkills.add(skill);
                    else _selectedSkills.remove(skill);
                  });
                },
                title: Text(skill, style: const TextStyle(fontSize: 14)),
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: const Color(0xFF421D5E),
                contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                dense: true,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFooterButtons(bool isEditing) {
    return Row(
      children: [
        Expanded(
          child: AnimatedActionButton(
            onPressed: () => Navigator.pop(context),
            label: const Text('Cancel'),
            backgroundColor: const Color(0xFFF1F5F9),
            foregroundColor: const Color(0xFF475569),
            padding: const EdgeInsets.symmetric(vertical: 20),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: AnimatedActionButton(
            onPressed: () async {
              final name = _nameController.text.trim();
              if (name.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Name is required')),
                );
                return;
              }
              final labor = Labor(
                id: widget.labor?.id ?? '',
                name: name,
                phone: _phoneController.text.trim(),
                altPhone: _phoneController.text.trim(),
                location: _locationController.text.trim(),
                radius: _radiusController.text.trim(),
                skills: _selectedSkills.toList(),
                rate: _wageController.text.trim(),
                joinedYear: _selectedDate != null ? _selectedDate!.year.toString() : '',
                imageUrl: '',
                isActive: true,
              );
              final provider = context.read<LaborProvider>();
              bool ok;
              if (isEditing) {
                ok = await provider.updateLabor(labor, lat: _latitude, lng: _longitude);
              } else {
                ok = await provider.addLabor(labor, lat: _latitude, lng: _longitude);
              }
              if (mounted) {
                if (ok) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(isEditing ? 'Labor updated!' : 'Labor added!')),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(provider.error ?? 'Failed to save labor')),
                  );
                }
              }
            },
            label: Text(isEditing ? 'Save Changes' : 'Add Labor'),
            padding: const EdgeInsets.symmetric(vertical: 20),
          ),
        ),
      ],
    );
  }

  Widget _buildTextField(String label, String hint, {TextEditingController? controller}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF4A5565))),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(color: const Color(0xFFF8F9FA), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFEDF2F7))),
          child: TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              border: InputBorder.none,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPhoneField({TextEditingController? controller}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Contact Number', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF4A5565))),
        const SizedBox(height: 8),
        Row(
          children: [
            Container(
              width: 60,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(color: const Color(0xFFF8F9FA), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFEDF2F7))),
              child: const Center(child: Text('+91', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Container(
                decoration: BoxDecoration(color: const Color(0xFFF8F9FA), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFEDF2F7))),
                child: TextField(
                  controller: controller,
                  decoration: const InputDecoration(
                    hintText: 'Enter your phone number',
                    hintStyle: TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    border: InputBorder.none,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDateField(BuildContext context, String label) {
    String dateText = _selectedDate == null ? 'Select Date' : DateFormat('dd/MM/yyyy').format(_selectedDate!);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF4A5565))),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () => _selectDate(context),
          child: Container(
            decoration: BoxDecoration(color: const Color(0xFFF8F9FA), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFEDF2F7))),
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    child: Text(
                      dateText,
                      style: TextStyle(
                        color: _selectedDate == null ? const Color(0xFF94A3B8) : Colors.black,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
                const Icon(Icons.calendar_today_outlined, size: 18, color: Color(0xFF94A3B8)),
                const SizedBox(width: 16),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLocationField() {
    final hasLocation = _locationController.text.isNotEmpty && _locationController.text != 'Select on Map';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Location', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF4A5565))),
        const SizedBox(height: 8),
        InkWell(
          onTap: () => _openMapPicker(context),
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFFF8F9FA),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFEDF2F7)),
            ),
            child: Row(
              children: [
                Icon(Icons.location_on_rounded, color: hasLocation ? const Color(0xFF421D5E) : Colors.blue, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    hasLocation ? _locationController.text : 'Select on Map',
                    style: TextStyle(fontSize: 13, color: hasLocation ? const Color(0xFF1A1A1A) : const Color(0xFF94A3B8)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Icon(Icons.map_rounded, color: Color(0xFF94A3B8), size: 18),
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
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFEDF2F7)),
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
