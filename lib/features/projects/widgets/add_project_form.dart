import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../core/models/project_model.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../../../core/providers/project_provider.dart';
import '../../../core/widgets/animated_action_button.dart';

class AddProjectForm extends StatefulWidget {
  final bool isDialog;
  final bool isEdit;
  final Project? project;
  final VoidCallback? onCancel;
  final VoidCallback? onSubmit;

  const AddProjectForm({
    super.key,
    this.isDialog = false,
    this.isEdit = false,
    this.project,
    this.onCancel,
    this.onSubmit,
  });

  @override
  State<AddProjectForm> createState() => AddProjectFormState();
}

class AddProjectFormState extends State<AddProjectForm> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _budgetController = TextEditingController();
  final _descriptionController = TextEditingController();

  String selectedStatus = 'Active';
  double? _latitude;
  double? _longitude;

  // Upload States
  final List<String> _uploadedImageUrls = [];
  bool _uploadingImage = false;

  String? _uploadedBoqFileName;
  String? _uploadedBoqUrl;
  bool _uploadingBoq = false;

  String? _uploadedGanttFileName;
  String? _uploadedGanttUrl;
  bool _uploadingGantt = false;

  @override
  void initState() {
    super.initState();
    // Pre-populate fields when editing an existing project
    if (widget.isEdit && widget.project != null) {
      final p = widget.project!;
      _titleController.text = p.title;
      _locationController.text = p.location;
      _latitude = p.latitude;
      _longitude = p.longitude;
      _budgetController.text = p.budget > 0 ? p.budget.toStringAsFixed(0) : '';
      _descriptionController.text = p.description;
      selectedStatus = p.status.isNotEmpty ? p.status : 'Active';
      _uploadedImageUrls.addAll(p.imageUrls);
      _uploadedBoqFileName = p.boqFileName;
      _uploadedBoqUrl = p.boqFileUrl;
      _uploadedGanttFileName = p.ganttFileName;
      _uploadedGanttUrl = p.ganttFileUrl;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _budgetController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  // ─── dart:js_interop helpers ──────────────────────────────────────────
  /// Creates a plain JS object and populates it from a Dart map.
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

  // ─── JS interop for map ────────────────────────────────────────────────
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
            final lat = loc.callMethod<JSNumber>('lat'.toJS).toDartDouble;
            final lng = loc.callMethod<JSNumber>('lng'.toJS).toDartDouble;
            c.complete({'lat': lat, 'lng': lng});
          } catch (_) { c.complete(null); }
        } else { c.complete(null); }
      }
      geocoder.callMethodVarArgs<JSAny?>(
        'geocode'.toJS, [_jsObj({'address': address}), cb.toJS]);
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
            final r = (results as JSArray<JSObject>).toDart.first;
            c.complete(r.getProperty<JSString>('formatted_address'.toJS).toDart);
          } catch (_) { c.complete(null); }
        } else { c.complete(null); }
      }
      geocoder.callMethodVarArgs<JSAny?>(
        'geocode'.toJS,
        [_jsObj({'location': {'lat': lat, 'lng': lng}}), cb.toJS]);
    } catch (_) { c.complete(null); }
    return c.future;
  }

  Future<List<Map<String, String>>> _jsPredictions(String input) async {
    final c = Completer<List<Map<String, String>>>();
    try {
      final svc = _mapsPlacesClass('AutocompleteService').callAsConstructor<JSObject>();
      void cb(JSAny? predictions, JSAny? status) {
        if (predictions != null && status != null && (status as JSString).toDart == 'OK') {
          try {
            final arr = (predictions as JSArray<JSObject>).toDart;
            final list = arr.map((p) => {
              'description': p.getProperty<JSString>('description'.toJS).toDart,
              'place_id': p.getProperty<JSString>('place_id'.toJS).toDart,
            }).toList();
            c.complete(list);
          } catch (_) { c.complete([]); }
        } else { c.complete([]); }
      }
      svc.callMethodVarArgs<JSAny?>(
        'getPlacePredictions'.toJS,
        [_jsObj({'input': input, 'componentRestrictions': {'country': 'in'}}), cb.toJS]);
    } catch (_) { c.complete([]); }
    return c.future;
  }

  Future<Map<String, double>?> _jsPlaceDetails(String placeId) async {
    final c = Completer<Map<String, double>?>();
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
            });
          } catch (_) { c.complete(null); }
        } else { c.complete(null); }
      }
      placeSvc.callMethodVarArgs<JSAny?>('getDetails'.toJS, [
        _jsObj({'placeId': placeId, 'fields': 'geometry'}),
        cb.toJS,
      ]);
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
      geo.callMethodVarArgs<JSAny?>('getCurrentPosition'.toJS,
          [onSuccess.toJS, ((JSAny? _) => c.complete(null)).toJS]);
    } catch (_) { c.complete(null); }
    return c.future;
  }

  Future<void> _openMapPicker() async {
    final searchCtrl = TextEditingController(text: _locationController.text);
    LatLng? markerPos;
    GoogleMapController? mapCtrl;
    List<Map<String, String>> suggestions = [];
    bool loading = true;
    String currentAddress = _locationController.text;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) {
          void updateMarker(LatLng pos) async {
            setS(() { markerPos = pos; loading = true; });
            mapCtrl?.animateCamera(CameraUpdate.newLatLng(pos));
            final addr = await _jsReverseGeocode(pos.latitude, pos.longitude);
            setS(() { currentAddress = addr ?? ''; searchCtrl.text = currentAddress; loading = false; });
          }

    if (loading && markerPos == null) {
      if (_latitude != null && _longitude != null) {
        markerPos = LatLng(_latitude!, _longitude!);
        currentAddress = _locationController.text;
        loading = false;
      } else {
        _getCurrentLocation().then((ll) {
          if (ll != null) {
            setS(() { markerPos = ll; });
            mapCtrl?.animateCamera(CameraUpdate.newLatLngZoom(ll, 14));
            _jsReverseGeocode(ll.latitude, ll.longitude).then((addr) {
              setS(() { currentAddress = addr ?? ''; searchCtrl.text = currentAddress; loading = false; });
            });
          } else {
            setS(() { markerPos = const LatLng(10.8505, 76.2711); loading = false; });
          }
        });
      }
    }

          return AlertDialog(
            contentPadding: EdgeInsets.zero,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            content: SizedBox(
              width: 560, height: 540,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(Icons.location_on, color: Color(0xFF421D5E)),
                        const SizedBox(width: 8),
                        const Text('Select Project Location', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                        const Spacer(),
                        IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close)),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        TextField(
                          controller: searchCtrl,
                          onChanged: (v) async {
                            if (v.length < 3) { setS(() => suggestions = []); return; }
                            final preds = await _jsPredictions(v);
                            setS(() => suggestions = preds);
                          },
                          decoration: InputDecoration(
                            hintText: 'Search project location...',
                            prefixIcon: const Icon(Icons.search),
                            filled: true, fillColor: const Color(0xFFF8F8F8),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                          ),
                        ),
                        if (suggestions.isNotEmpty)
                          Container(
                            constraints: const BoxConstraints(maxHeight: 160),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFEEEEEE))),
                            child: ListView.builder(
                              shrinkWrap: true,
                              itemCount: suggestions.length,
                              itemBuilder: (_, i) => ListTile(
                                dense: true,
                                leading: const Icon(Icons.location_on_outlined, size: 16, color: Color(0xFF421D5E)),
                                title: Text(suggestions[i]['description']!, style: const TextStyle(fontSize: 13)),
                                onTap: () async {
                                  final pid = suggestions[i]['place_id'];
                                  final desc = suggestions[i]['description']!;
                                  searchCtrl.text = desc;
                                  setS(() => suggestions = []);
                                  Map<String, double>? coords;
                                  if (pid != null && pid.isNotEmpty) {
                                    coords = await _jsPlaceDetails(pid);
                                  }
                                  coords ??= await _jsGeocode(desc);
                                  if (coords != null) updateMarker(LatLng(coords['lat']!, coords['lng']!));
                                },
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: GoogleMap(
                          initialCameraPosition: CameraPosition(target: markerPos ?? const LatLng(10.8505, 76.2711), zoom: 13),
                          markers: markerPos != null ? {Marker(markerId: const MarkerId('project'), position: markerPos!, draggable: true, onDragEnd: updateMarker)} : {},
                          onMapCreated: (c) { mapCtrl = c; },
                          onTap: updateMarker,
                          myLocationEnabled: true,
                          myLocationButtonEnabled: true,
                          zoomControlsEnabled: false,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: markerPos == null ? null : () {
                          setState(() {
                            _latitude = markerPos!.latitude;
                            _longitude = markerPos!.longitude;
                            _locationController.text = currentAddress;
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

  // ─── File Upload Logic ────────────────────────────────────────────────
  Future<void> _pickAndUploadImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    
    if (pickedFile != null) {
      setState(() => _uploadingImage = true);
      try {
        final storageRef = FirebaseStorage.instance
            .ref()
            .child('project_images')
            .child('${DateTime.now().millisecondsSinceEpoch}_${pickedFile.name}');
        
        final bytes = await pickedFile.readAsBytes();
        await storageRef.putData(bytes, SettableMetadata(contentType: 'image/jpeg'));
        final url = await storageRef.getDownloadURL();
        
        setState(() {
          _uploadedImageUrls.add(url);
          _uploadingImage = false;
        });
      } catch (e) {
        setState(() => _uploadingImage = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to upload image: $e')),
          );
        }
      }
    }
  }

  Future<void> _pickBoqDocument() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      withData: true,
    );
    if (result == null || result.files.single.bytes == null) return;
    final file = result.files.single;
    setState(() => _uploadingBoq = true);
    try {
      final ref = FirebaseStorage.instance
          .ref()
          .child('project_boq')
          .child('${DateTime.now().millisecondsSinceEpoch}_${file.name}');
      await ref.putData(file.bytes!, SettableMetadata(contentType: 'application/pdf'));
      final url = await ref.getDownloadURL();
      setState(() {
        _uploadedBoqFileName = file.name;
        _uploadedBoqUrl = url;
        _uploadingBoq = false;
      });
    } catch (e) {
      setState(() => _uploadingBoq = false);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to upload BoQ: $e')));
    }
  }

  Future<void> _pickGanttChart() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'xlsx', 'xls', 'mpp', 'gan'],
      withData: true,
    );
    if (result == null || result.files.single.bytes == null) return;
    final file = result.files.single;
    setState(() => _uploadingGantt = true);
    try {
      final ref = FirebaseStorage.instance
          .ref()
          .child('project_gantt')
          .child('${DateTime.now().millisecondsSinceEpoch}_${file.name}');
      await ref.putData(file.bytes!, SettableMetadata(contentType: 'application/octet-stream'));
      final url = await ref.getDownloadURL();
      setState(() {
        _uploadedGanttFileName = file.name;
        _uploadedGanttUrl = url;
        _uploadingGantt = false;
      });
    } catch (e) {
      setState(() => _uploadingGantt = false);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to upload Gantt chart: $e')));
    }
  }

  Future<void> submit() async {
    if (_formKey.currentState!.validate()) {
      final projectProvider = Provider.of<ProjectProvider>(context, listen: false);

      final projectData = {
        'title': _titleController.text,
        'location': _locationController.text,
        if (_latitude != null) 'latitude': _latitude,
        if (_longitude != null) 'longitude': _longitude,
        'budget': double.tryParse(_budgetController.text) ?? 0.0,
        'description': _descriptionController.text,
        'status': selectedStatus,
        'imageUrls': _uploadedImageUrls,
        'imageUrl': _uploadedImageUrls.isNotEmpty ? _uploadedImageUrls.first : null,
        if (_uploadedBoqUrl != null) 'boqFileUrl': _uploadedBoqUrl,
        if (_uploadedBoqFileName != null) 'boqFileName': _uploadedBoqFileName,
        if (_uploadedGanttUrl != null) 'ganttFileUrl': _uploadedGanttUrl,
        if (_uploadedGanttFileName != null) 'ganttFileName': _uploadedGanttFileName,
      };

      bool success;
      if (widget.isEdit && widget.project != null) {
        success = await projectProvider.updateProject(widget.project!.id, projectData);
      } else {
        success = await projectProvider.addProject(projectData);
      }
      if (success && mounted) {
        if (widget.onSubmit != null) widget.onSubmit!();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.isDialog) ...[
            _buildSectionHeader('Project Info'),
            const SizedBox(height: 16),
          ],
          
          _buildLabel('Project Title'),
          _buildTextField(
            'Enter project title', 
            controller: _titleController,
            validator: (val) => val == null || val.isEmpty ? 'Title is required' : null,
          ),
          const SizedBox(height: 16),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
          _buildLabel('Location'),
          GestureDetector(
            onTap: _openMapPicker,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                color: const Color(0xFFFDFDFD),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _locationController.text.isNotEmpty ? const Color(0xFF421D5E) : const Color(0xFFF1F5F9)),
              ),
              child: Row(
                children: [
                  Icon(Icons.location_on_outlined, size: 16, color: _locationController.text.isNotEmpty ? const Color(0xFF421D5E) : const Color(0xFF94A3B8)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _locationController.text.isEmpty ? 'Tap to pick on map' : _locationController.text,
                      style: TextStyle(fontSize: 13, color: _locationController.text.isEmpty ? const Color(0xFFCBD5E1) : Colors.black),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Icon(Icons.map_outlined, size: 16, color: Color(0xFF421D5E)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          _buildMapPreview(),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLabel('Budget'),
                    _buildTextField(
                      'Enter budget (e.g. 100000)',
                      controller: _budgetController,
                      keyboardType: TextInputType.number,
                      validator: (val) => val == null || val.isEmpty ? 'Budget is required' : null,
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          _buildLabel('Description'),
          _buildTextField(
            'Enter description', 
            controller: _descriptionController,
            maxLines: 3,
          ),
          
          const SizedBox(height: 20),
          _buildLabel('Status'),
          _buildDropdownField(),
          
          const SizedBox(height: 30),
          _buildLabel('Project Images'),
          _buildUploadArea(
            title: 'Upload Photo',
            subtitle: 'jpeg,jpg,png, up to 50MB',
            onTap: _pickAndUploadImage,
          ),
          if (_uploadingImage)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: LinearProgressIndicator(color: Color(0xFF421D5E)),
            ),
          if (_uploadedImageUrls.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.green, size: 16),
                  const SizedBox(width: 6),
                  Text('${_uploadedImageUrls.length} image${_uploadedImageUrls.length > 1 ? 's' : ''} uploaded ✓',
                      style: const TextStyle(fontSize: 12, color: Colors.green)),
                ],
              ),
            ),

          // Multi-image preview list
          const SizedBox(height: 16),
          SizedBox(
            height: 80,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _uploadedImageUrls.length + 1, // +1 for the "add" tile
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                if (index == _uploadedImageUrls.length) {
                  return GestureDetector(
                    onTap: _uploadingImage ? null : _pickAndUploadImage,
                    child: _buildAddMoreImages(),
                  );
                }
                return _buildImageThumbnail(_uploadedImageUrls[index], onRemove: () {
                  setState(() => _uploadedImageUrls.removeAt(index));
                });
              },
            ),
          ),
          
          const SizedBox(height: 30),
          _buildSectionHeader('Documents (BoQ)'),
          const SizedBox(height: 12),
          _buildUploadArea(
            title: _uploadedBoqFileName ?? 'Upload BoQ documents',
            subtitle: _uploadedBoqFileName != null ? 'File selected' : 'PDF formats, up to 50MB',
            onTap: _pickBoqDocument,
            isUploaded: _uploadedBoqFileName != null,
          ),
          if (_uploadingBoq)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: LinearProgressIndicator(color: Color(0xFF421D5E)),
            ),
          
          const SizedBox(height: 30),
          _buildSectionHeader('Gantt Chart'),
          const SizedBox(height: 12),
          _buildUploadArea(
            title: _uploadedGanttFileName ?? 'Upload Gantt Chart file',
            subtitle: _uploadedGanttFileName != null ? 'File selected' : 'PDF, XLSX, MPP formats, up to 50MB',
            onTap: _pickGanttChart,
            isUploaded: _uploadedGanttFileName != null,
          ),
          if (_uploadingGantt)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: LinearProgressIndicator(color: Color(0xFF421D5E)),
            ),
          
          if (!widget.isDialog) ...[
            const SizedBox(height: 40),
            _buildFooterButtons(),
          ],
        ],
      ),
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

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: Colors.black,
        fontFamily: 'Manrope',
      ),
    );
  }

  Widget _buildLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Color(0xFF64748B),
          fontFamily: 'Manrope',
        ),
      ),
    );
  }

  Widget _buildTextField(String hint, {
    int maxLines = 1, 
    TextEditingController? controller,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      validator: validator,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 13),
        filled: true,
        fillColor: const Color(0xFFFDFDFD),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFF1F5F9)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFF1F5F9)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF421D5E), width: 1.5),
        ),
      ),
    );
  }

  Widget _buildDropdownField() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFFFDFDFD),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedStatus,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF94A3B8)),
          items: ['Active', 'Completed', 'On Hold'].map((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(
                value,
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 13,
                ),
              ),
            );
          }).toList(),
          onChanged: (val) {
            if (val != null) setState(() => selectedStatus = val);
          },
        ),
      ),
    );
  }

  Widget _buildUploadArea({
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isUploaded = false,
  }) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: CustomPaint(
          painter: DashedRectPainter(
            color: isUploaded ? Colors.green : const Color(0xFFCBD5E1),
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 24),
            width: double.infinity,
            decoration: BoxDecoration(
              color: isUploaded ? Colors.green.withOpacity(0.05) : null,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                Icon(
                  isUploaded ? Icons.check_circle_outline : Icons.cloud_upload_outlined,
                  size: 32,
                  color: isUploaded ? Colors.green : const Color(0xFF94A3B8),
                ),
                const SizedBox(height: 8),
                Text(title, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: isUploaded ? Colors.green[800] : Colors.black)),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8))),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: isUploaded ? Colors.green : const Color(0xFFCBD5E1)),
                    color: isUploaded ? Colors.green : Colors.transparent,
                  ),
                  child: Text(
                    isUploaded ? 'Replace File' : 'Browse File',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isUploaded ? Colors.white : const Color(0xFF64748B),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImageThumbnail(String url, {VoidCallback? onRemove}) {
    return Stack(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            image: DecorationImage(image: NetworkImage(url), fit: BoxFit.cover),
          ),
        ),
        Positioned(
          top: 4,
          right: 4,
          child: GestureDetector(
            onTap: onRemove,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
              child: const Icon(Icons.close, size: 12, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAddMoreImages() {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFCBD5E1), style: BorderStyle.solid),
      ),
      child: const Icon(Icons.add, color: Color(0xFF94A3B8)),
    );
  }

  Widget _buildFooterButtons() {
    final isLoading = context.watch<ProjectProvider>().isLoading;
    
    return Row(
      children: [
        Expanded(
          child: AnimatedActionButton(
            onPressed: widget.onCancel,
            label: const Text('Cancel'),
            backgroundColor: const Color(0xFFF1F5F9),
            foregroundColor: const Color(0xFF64748B),
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: AnimatedActionButton(
            onPressed: isLoading ? null : submit,
            label: Text(widget.isEdit ? 'Save Changes' : 'Add Project'),
            isLoading: isLoading,
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
      ],
    );
  }
}

class DashedRectPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double gap;

  DashedRectPainter({this.color = Colors.grey, this.strokeWidth = 1.0, this.gap = 5.0});

  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    Path path = Path();
    path.addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, size.width, size.height), const Radius.circular(8)));

    Path dashPath = Path();
    double dashWidth = 4.0;
    double dashSpace = 4.0;
    double distance = 0.0;

    for (var pathMetric in path.computeMetrics()) {
      while (distance < pathMetric.length) {
        dashPath.addPath(
          pathMetric.extractPath(distance, distance + dashWidth),
          Offset.zero,
        );
        distance += dashWidth + dashSpace;
      }
    }
    canvas.drawPath(dashPath, paint);
  }

  @override
  bool shouldRepaint(DashedRectPainter oldDelegate) => false;
}
