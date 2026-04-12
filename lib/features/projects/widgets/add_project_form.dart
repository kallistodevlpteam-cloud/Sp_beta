import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/project_provider.dart';

class AddProjectForm extends StatefulWidget {
  final bool isDialog;
  final bool isEdit;
  final VoidCallback? onCancel;
  final VoidCallback? onSubmit;

  const AddProjectForm({
    super.key,
    this.isDialog = false,
    this.isEdit = false,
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
  final List<String> dummyImages = [
    'https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?q=80&w=2070&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1497366216548-37526070297c?q=80&w=2070&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1497366811353-6870744d04b2?q=80&w=2070&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1545324418-cc1a3fa10c00?q=80&w=1935&auto=format&fit=crop',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _budgetController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (_formKey.currentState!.validate()) {
      final projectProvider = Provider.of<ProjectProvider>(context, listen: false);
      
      final projectData = {
        'title': _titleController.text,
        'location': _locationController.text,
        'budget': double.tryParse(_budgetController.text) ?? 0.0,
        'description': _descriptionController.text,
        'status': selectedStatus,
        'imageUrl': dummyImages[0], // Using first dummy image for now
      };

      bool success = await projectProvider.addProject(projectData);
      if (success && mounted) {
        if (widget.onSubmit != null) {
          widget.onSubmit!();
        }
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
                    _buildTextField(
                      'Enter location',
                      controller: _locationController,
                      validator: (val) => val == null || val.isEmpty ? 'Location is required' : null,
                    ),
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
          _buildUploadArea('Upload Photo', 'jpeg,jpg,png and PDF formats, up to 50MB'),
          
          // Image Preview List (Only on Tablet/Desktop)
          if (MediaQuery.of(context).size.width > 600) ...[
            const SizedBox(height: 16),
            SizedBox(
              height: 80,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: dummyImages.length + 1,
                separatorBuilder: (context, index) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                   if (index == dummyImages.length) {
                     return _buildAddMoreImages();
                   }
                   return _buildImageThumbnail(dummyImages[index]);
                },
              ),
            ),
          ],
          
          const SizedBox(height: 30),
          _buildSectionHeader('Documents (BoQ)'),
          const SizedBox(height: 12),
          _buildUploadArea('Upload BoQ documents', 'jpeg,jpg,png and PDF formats, up to 50MB'),
          
          const SizedBox(height: 30),
          _buildSectionHeader('Gantt Chart'),
          const SizedBox(height: 12),
          _buildUploadArea('Upload Gantt Chart file', 'PDF, XLSX, XLS, MPP, GAN formats, up to 50MB'),
          
          if (!widget.isDialog) ...[
            const SizedBox(height: 40),
            _buildFooterButtons(),
          ],
        ],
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

  Widget _buildUploadArea(String title, String subtitle) {
    return CustomPaint(
      painter: DashedRectPainter(color: const Color(0xFFCBD5E1)),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 24),
        width: double.infinity,
        child: Column(
          children: [
            const Icon(Icons.cloud_upload_outlined, size: 32, color: Color(0xFF94A3B8)),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
            const SizedBox(height: 2),
            Text(subtitle, style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8))),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFCBD5E1)),
              ),
              child: const Text(
                'Browse File',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF64748B)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageThumbnail(String url) {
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
          child: Container(
            padding: const EdgeInsets.all(2),
            decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
            child: const Icon(Icons.close, size: 12, color: Colors.white),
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
          child: ElevatedButton(
            onPressed: widget.onCancel,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF1F5F9),
              foregroundColor: const Color(0xFF64748B),
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton(
            onPressed: isLoading ? null : submit,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: isLoading 
              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
              : Text(widget.isEdit ? 'Save Changes' : 'Add Project', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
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
