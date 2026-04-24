import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/portfolio_project_model.dart';
import '../providers/portfolio_provider.dart';
import '../../../core/widgets/animated_action_button.dart';

class AddPortfolioProjectScreen extends StatefulWidget {
  final bool isDialog;
  const AddPortfolioProjectScreen({super.key, this.isDialog = false});

  @override
  State<AddPortfolioProjectScreen> createState() => _AddPortfolioProjectScreenState();
}

class _AddPortfolioProjectScreenState extends State<AddPortfolioProjectScreen> {
  final _nameController = TextEditingController();
  final _overviewController = TextEditingController();
  final _typeController = TextEditingController();
  final _clientController = TextEditingController();
  final _locationController = TextEditingController();
  final _budgetController = TextEditingController();

  DateTime? _startDate;
  DateTime? _endDate;

  // Each entry: { 'url': String?, 'uploading': bool, 'progress': double }
  final List<Map<String, dynamic>> _images = [];
  bool get _isUploading => _images.any((img) => img['uploading'] == true);

  @override
  void dispose() {
    _nameController.dispose();
    _overviewController.dispose();
    _typeController.dispose();
    _clientController.dispose();
    _locationController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    final picker = ImagePicker();
    final picked = await picker.pickMultiImage(imageQuality: 80);
    if (picked.isEmpty) return;

    for (final file in picked) {
      final index = _images.length;
      setState(() => _images.add({'url': null, 'uploading': true, 'progress': 0.0}));

      try {
        final bytes = await file.readAsBytes();
        final ext = file.name.split('.').last;
        final ref = FirebaseStorage.instance
            .ref('portfolio_images/${DateTime.now().millisecondsSinceEpoch}_$index.$ext');

        final task = ref.putData(bytes, SettableMetadata(contentType: 'image/$ext'));
        task.snapshotEvents.listen((snap) {
          if (!mounted) return;
          setState(() => _images[index]['progress'] =
              snap.bytesTransferred / snap.totalBytes);
        });

        final snap = await task;
        final downloadUrl = await snap.ref.getDownloadURL();
        if (mounted) {
          setState(() {
            _images[index]['url'] = downloadUrl;
            _images[index]['uploading'] = false;
          });
        }
      } catch (_) {
        if (mounted) setState(() => _images.removeAt(index));
      }
    }
  }

  Future<void> _handleSave() async {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a project name')),
      );
      return;
    }
    if (_isUploading) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please wait for images to finish uploading...')),
      );
      return;
    }

    final uploadedUrls = _images
        .where((img) => img['url'] != null)
        .map((img) => img['url'] as String)
        .toList();

    final newProject = PortfolioProject(
      id: '',
      title: _nameController.text,
      description: _overviewController.text.isEmpty ? 'New project added to portfolio.' : _overviewController.text,
      type: _typeController.text.isEmpty ? 'General' : _typeController.text,
      location: _locationController.text.isEmpty ? 'Kochi, Kerala' : _locationController.text,
      client: _clientController.text.isEmpty ? 'Confidential' : _clientController.text,
      budget: _budgetController.text.isEmpty ? '₹0' : _budgetController.text,
      completionYear: _endDate != null ? DateFormat('yyyy').format(_endDate!) : '2024',
      startDate: _startDate != null ? DateFormat('dd MMM yyyy').format(_startDate!) : null,
      endDate: _endDate != null ? DateFormat('dd MMM yyyy').format(_endDate!) : null,
      tags: ['New', 'Architectural'],
      imageUrl: uploadedUrls.isNotEmpty
          ? uploadedUrls.first
          : 'https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?auto=format&fit=crop&q=80&w=800',
      isPremium: false,
    );

    await Provider.of<PortfolioProvider>(context, listen: false).addProject(newProject);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isDialog) {
      return _buildDialogVersion();
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Create Project',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.w800, fontSize: 20),
        ),
        centerTitle: false,
      ),
      bottomNavigationBar: SafeArea(child: _buildBottomActions()),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Add Past Project',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Minimum 3 projects required',
                      style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                    ),
                    const SizedBox(height: 24),
                    _buildFormContent(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDialogVersion() {
    return Material(
      color: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Add Project', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
                  IconButton(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.close, color: Color(0xFF94A3B8)),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0xFFF1F5F9)),
            // Content
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Add Past Project', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF1E293B))),
                    const SizedBox(height: 4),
                    const Text('Minimum 3 projects required', style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
                    const SizedBox(height: 24),
                    _buildFormContent(),
                  ],
                ),
              ),
            ),
            const Divider(height: 1, color: Color(0xFFF1F5F9)),
            // Bottom Actions (Right Aligned)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  AnimatedActionButton(
                    onPressed: () => context.pop(),
                    label: const Text('Cancel'),
                    backgroundColor: const Color(0xFFF1F5F9),
                    foregroundColor: const Color(0xFF64748B),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  ),
                  const SizedBox(width: 16),
                  AnimatedActionButton(
                    onPressed: _handleSave,
                    label: const Text('Add Project'),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildInputField(_nameController, 'Enter project name'),
        const SizedBox(height: 16),
        _buildInputField(_overviewController, 'Enter project overview', maxLines: 3),
        const SizedBox(height: 16),
        _buildInputField(_typeController, 'Enter project type'),
        const SizedBox(height: 16),
        _buildInputField(_clientController, 'Enter client name'),
        const SizedBox(height: 16),
        _buildInputField(_locationController, 'Enter project location'),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _fieldLabel('Start Date'),
                  _buildDatePickerField(true),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _fieldLabel('End Date'),
                  _buildDatePickerField(false),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildInputField(_budgetController, 'Enter total Budget'),
        const SizedBox(height: 24),
        _buildUploadSection(),
        if (_images.isNotEmpty) ...[
          const SizedBox(height: 16),
          _buildThumbnailGrid(),
        ],
        const SizedBox(height: 24),
        _buildAddAnotherButton(),
        const SizedBox(height: 32),
        _optionalLabel('Awards (optional)'),
        const SizedBox(height: 12),
        _buildInputField(TextEditingController(), 'List any awards received'),
        const SizedBox(height: 24),
        _optionalLabel('Certification (optional)'),
        const SizedBox(height: 12),
        _buildInputField(TextEditingController(), 'List any certification received'),
        const SizedBox(height: 24),
        _optionalLabel('Major Clients (optional)'),
        const SizedBox(height: 12),
        _buildInputField(TextEditingController(), 'List major clients'),
      ],
    );
  }

  Widget _fieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: Color(0xFF475569),
          fontFamily: 'Manrope',
        ),
      ),
    );
  }

  Widget _buildDatePickerField(bool isStart) {
    final date = isStart ? _startDate : _endDate;
    final formattedDate = date != null ? DateFormat('dd/MM/yyyy').format(date) : 'Select Date';

    return GestureDetector(
      onTap: () => _selectDate(isStart),
      child: Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              formattedDate,
              style: TextStyle(
                color: date != null ? const Color(0xFF1E293B) : const Color(0xFF94A3B8),
                fontSize: 13,
                fontWeight: date != null ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
            const Icon(Icons.calendar_today_outlined, size: 18, color: Color(0xFF94A3B8)),
          ],
        ),
      ),
    );
  }

  Future<void> _selectDate(bool isStart) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: (isStart ? _startDate : _endDate) ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF421D5E),
              onPrimary: Colors.white,
              onSurface: Color(0xFF1E293B),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
          if (_endDate != null && _endDate!.isBefore(_startDate!)) {
            _endDate = null;
          }
        } else {
          _endDate = picked;
          if (_startDate != null && _endDate!.isBefore(_startDate!)) {
            _startDate = null;
          }
        }
      });
    }
  }

  Widget _buildInputField(TextEditingController controller, String hint, {int maxLines = 1}) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  Widget _buildUploadSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Project Photos',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF1E293B)),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFF3E8FF),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text('Multiple', style: TextStyle(fontSize: 10, color: Color(0xFF581C87), fontWeight: FontWeight.w700)),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text('Select up to 10 photos to showcase your project',
            style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
        const SizedBox(height: 16),
        GestureDetector(
          onTap: _images.length >= 10 ? null : _pickImages,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 28),
            decoration: BoxDecoration(
              border: Border.all(
                color: _images.length >= 10
                    ? const Color(0xFFE2E8F0)
                    : const Color(0xFF421D5E).withOpacity(0.4),
                width: 1.5,
                style: BorderStyle.solid,
              ),
              borderRadius: BorderRadius.circular(12),
              color: _images.length >= 10
                  ? const Color(0xFFF8FAFC)
                  : const Color(0xFFFAF5FF),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.add_photo_alternate_outlined,
                  size: 36,
                  color: _images.length >= 10
                      ? const Color(0xFF94A3B8)
                      : const Color(0xFF421D5E),
                ),
                const SizedBox(height: 10),
                Text(
                  _images.length >= 10 ? 'Maximum 10 photos reached' : 'Tap to select photos',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: _images.length >= 10
                        ? const Color(0xFF94A3B8)
                        : const Color(0xFF421D5E),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_images.length}/10 photos • JPEG, PNG supported',
                  style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildThumbnailGrid() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${_images.where((i) => i['url'] != null).length} of ${_images.length} uploaded',
              style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w600),
            ),
            if (_images.isNotEmpty)
              GestureDetector(
                onTap: () => setState(() => _images.clear()),
                child: const Text('Clear all',
                    style: TextStyle(fontSize: 12, color: Color(0xFFEF4444), fontWeight: FontWeight.w600)),
              ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _images.length,
            itemBuilder: (context, index) {
              final img = _images[index];
              final isUploading = img['uploading'] == true;
              final progress = (img['progress'] as double?) ?? 0.0;
              final url = img['url'] as String?;

              return Container(
                margin: const EdgeInsets.only(right: 10),
                width: 100,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                  color: const Color(0xFFF8FAFC),
                ),
                clipBehavior: Clip.hardEdge,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Image / placeholder
                    if (url != null)
                      Image.network(url, fit: BoxFit.cover)
                    else
                      const Center(
                        child: Icon(Icons.image_outlined, color: Color(0xFFCBD5E1), size: 32),
                      ),

                    // Upload overlay
                    if (isUploading)
                      Container(
                        color: Colors.black.withOpacity(0.5),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 36,
                                height: 36,
                                child: CircularProgressIndicator(
                                  value: progress > 0 ? progress : null,
                                  strokeWidth: 3,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${(progress * 100).toStringAsFixed(0)}%',
                                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),
                      ),

                    // Delete button (only when uploaded)
                    if (!isUploading)
                      Positioned(
                        top: 4,
                        right: 4,
                        child: GestureDetector(
                          onTap: () => setState(() => _images.removeAt(index)),
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.6),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.close, size: 12, color: Colors.white),
                          ),
                        ),
                      ),

                    // First image badge
                    if (index == 0 && url != null)
                      Positioned(
                        bottom: 4,
                        left: 4,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFF421D5E),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text('Cover', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700)),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAddAnotherButton() {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () {},
        icon: const Icon(Icons.add, size: 18, color: Color(0xFF0F172A)),
        label: const Text('Add Another Project', style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w700)),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.all(16),
          side: const BorderSide(color: Color(0xFFE2E8F0)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  Widget _optionalLabel(String label) {
    return Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF1E293B)));
  }

  Widget _buildBottomActions() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFF1F5F9))),
      ),
      child: Row(
        children: [
          Expanded(
            child: AnimatedActionButton(
              onPressed: () => context.pop(),
              label: const Text('Cancel'),
              backgroundColor: const Color(0xFFF1F5F9),
              foregroundColor: const Color(0xFF64748B),
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: AnimatedActionButton(
              onPressed: _handleSave,
              label: const Text('Add Project'),
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ],
      ),
    );
  }
}
