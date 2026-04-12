import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/portfolio_project_model.dart';
import '../providers/portfolio_provider.dart';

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

  final List<String> _uploadedFiles = []; // Start empty!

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

  void _mockPickImage() {
    setState(() {
      // simulate adding an image
      _uploadedFiles.add('https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?auto=format&fit=crop&q=80&w=800');
    });
  }

  void _handleSave() {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a project name')),
      );
      return;
    }

    final newProject = PortfolioProject(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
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
      imageUrl: _uploadedFiles.isNotEmpty ? _uploadedFiles.first : 'https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?auto=format&fit=crop&q=80&w=800',
      isPremium: false,
    );

    Provider.of<PortfolioProvider>(context, listen: false).addProject(newProject);
    context.pop();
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
                  TextButton(
                    onPressed: () => context.pop(),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      backgroundColor: const Color(0xFFF1F5F9),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text('Cancel', style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton(
                    onPressed: _handleSave,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      backgroundColor: Colors.black,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text('Add Project', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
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
        if (_uploadedFiles.isNotEmpty) ...[
          const SizedBox(height: 24),
          _buildThumbnailList(),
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
              'Project Photos (Optional)',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF1E293B)),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.info_outline, size: 14, color: Color(0xFF94A3B8)),
            const SizedBox(width: 4),
            Text(
              'Recommended',
              style: TextStyle(fontSize: 11, color: Colors.grey[600]),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 32),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFE2E8F0), width: 1, style: BorderStyle.solid),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              const Icon(Icons.cloud_upload_outlined, size: 32, color: Color(0xFF94A3B8)),
              const SizedBox(height: 12),
              const Text(
                'Upload Photo',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              const Text(
                'jpeg, jpg, png and PDF formats, up to 50MB',
                style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: _mockPickImage,
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFE2E8F0)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
                child: const Text('Browse File', style: TextStyle(color: Color(0xFF0F172A), fontSize: 13, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildThumbnailList() {
    return SizedBox(
      height: 70,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _uploadedFiles.length,
        itemBuilder: (context, index) {
          return Container(
            margin: const EdgeInsets.only(right: 12),
            width: 70,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              image: DecorationImage(image: NetworkImage(_uploadedFiles[index]), fit: BoxFit.cover),
            ),
            child: Stack(
              children: [
                Positioned(
                  top: 4,
                  right: 4,
                  child: GestureDetector(
                    onTap: () => setState(() => _uploadedFiles.removeAt(index)),
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                      child: const Icon(Icons.close, size: 10, color: Colors.black),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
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
            child: TextButton(
              onPressed: () => context.pop(),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: const Color(0xFFF1F5F9),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Cancel', style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w700)),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton(
              onPressed: _handleSave,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Add Project', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }
}
