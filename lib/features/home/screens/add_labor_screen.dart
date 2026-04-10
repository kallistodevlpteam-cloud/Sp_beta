import 'package:flutter/material.dart';
import '../screens/labors_screen.dart';
import 'package:intl/intl.dart';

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
              Expanded(child: _buildTextField('Location', 'Enter location', controller: _locationController)),
              const SizedBox(width: 20),
              Expanded(child: _buildTextField('Service Radius', 'Enter service radius', controller: _radiusController)),
            ],
          )
        else ...[
          _buildTextField('Location', 'Enter location', controller: _locationController),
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
          child: ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF1F5F9),
              foregroundColor: const Color(0xFF475569),
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 20),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0F172A),
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 20),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: Text(isEditing ? 'Save Changes' : 'Add Labor', style: const TextStyle(fontWeight: FontWeight.w700)),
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
}
