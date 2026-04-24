import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/portfolio_project_model.dart';
import '../providers/portfolio_provider.dart';

class EditPortfolioProjectScreen extends StatefulWidget {
  final PortfolioProject project;
  const EditPortfolioProjectScreen({super.key, required this.project});

  @override
  State<EditPortfolioProjectScreen> createState() => _EditPortfolioProjectScreenState();
}

class _EditPortfolioProjectScreenState extends State<EditPortfolioProjectScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _overviewController;
  late final TextEditingController _typeController;
  late final TextEditingController _clientController;
  late final TextEditingController _locationController;
  late final TextEditingController _budgetController;

  DateTime? _startDate;
  DateTime? _endDate;
  late List<String> _uploadedFiles;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.project;
    _nameController = TextEditingController(text: p.title);
    _overviewController = TextEditingController(text: p.description);
    _typeController = TextEditingController(text: p.type);
    _clientController = TextEditingController(text: p.client);
    _locationController = TextEditingController(text: p.location);
    _budgetController = TextEditingController(text: p.budget);
    _uploadedFiles = p.imageUrl.isNotEmpty ? [p.imageUrl] : [];

    if (p.startDate != null) {
      try { _startDate = DateFormat('dd MMM yyyy').parse(p.startDate!); } catch (_) {}
    }
    if (p.endDate != null) {
      try { _endDate = DateFormat('dd MMM yyyy').parse(p.endDate!); } catch (_) {}
    }
  }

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
      _uploadedFiles.add('https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?auto=format&fit=crop&q=80&w=800');
    });
  }

  Future<void> _handleSave() async {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a project name')),
      );
      return;
    }
    setState(() => _isSaving = true);

    final updated = PortfolioProject(
      id: widget.project.id,
      title: _nameController.text.trim(),
      description: _overviewController.text.isEmpty ? widget.project.description : _overviewController.text,
      type: _typeController.text.isEmpty ? widget.project.type : _typeController.text,
      location: _locationController.text.isEmpty ? widget.project.location : _locationController.text,
      client: _clientController.text.isEmpty ? widget.project.client : _clientController.text,
      budget: _budgetController.text.isEmpty ? widget.project.budget : _budgetController.text,
      completionYear: _endDate != null ? DateFormat('yyyy').format(_endDate!) : widget.project.completionYear,
      startDate: _startDate != null ? DateFormat('dd MMM yyyy').format(_startDate!) : widget.project.startDate,
      endDate: _endDate != null ? DateFormat('dd MMM yyyy').format(_endDate!) : widget.project.endDate,
      tags: widget.project.tags,
      imageUrl: _uploadedFiles.isNotEmpty ? _uploadedFiles.first : widget.project.imageUrl,
      isPremium: widget.project.isPremium,
    );

    final ok = await Provider.of<PortfolioProvider>(context, listen: false).updateProject(updated);
    if (mounted) {
      setState(() => _isSaving = false);
      if (ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Project updated successfully!'), backgroundColor: Colors.green),
        );
        context.pop();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to update project'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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
          'Edit Project',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.w800, fontSize: 20),
        ),
        centerTitle: false,
      ),
      bottomNavigationBar: SafeArea(child: _buildBottomActions()),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Edit Portfolio Project',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
              ),
              const SizedBox(height: 24),
              _buildFormContent(),
            ],
          ),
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
      ],
    );
  }

  Widget _fieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF475569))),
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
          if (_endDate != null && _endDate!.isBefore(_startDate!)) _endDate = null;
        } else {
          _endDate = picked;
          if (_startDate != null && _endDate!.isBefore(_startDate!)) _startDate = null;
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
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  Widget _buildUploadSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Project Photos (Optional)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF1E293B))),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 32),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              const Icon(Icons.cloud_upload_outlined, size: 32, color: Color(0xFF94A3B8)),
              const SizedBox(height: 12),
              const Text('Upload Photo', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              const Text('jpeg, jpg, png and PDF formats, up to 50MB', style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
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
                  top: 4, right: 4,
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
              onPressed: _isSaving ? null : () => context.pop(),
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
              onPressed: _isSaving ? null : _handleSave,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: _isSaving
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text('Save Changes', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }
}
