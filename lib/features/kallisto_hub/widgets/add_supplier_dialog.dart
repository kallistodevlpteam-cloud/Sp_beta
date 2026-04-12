import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AddSupplierDialog extends StatefulWidget {
  const AddSupplierDialog({super.key});

  @override
  State<AddSupplierDialog> createState() => _AddSupplierDialogState();
}

class _AddSupplierDialogState extends State<AddSupplierDialog> {
  int currentStep = 1;
  Map<String, String?> fieldErrors = {};

  List<Map<String, dynamic>> addedProducts = [
    {'id': 1, 'type': 'Cement', 'grade': '53', 'subType': 'OPC', 'price': ''}
  ];
  List<String> selectedSubZones = [];
  String selectedMainZone = '';
  String supplierType = 'Select Type';

  // Step 1 — Basic Details controllers
  final _brandCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _regNoCtrl = TextEditingController();
  final _licenseCtrl = TextEditingController();
  final _repCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();

  // Step 2 — Account Details controllers
  final _bankCtrl = TextEditingController();
  final _branchCtrl = TextEditingController();
  final _accNoCtrl = TextEditingController();
  final _ifscCtrl = TextEditingController();
  final _holderCtrl = TextEditingController();

  // Step 3 — Product price controllers (one per product row)
  final List<TextEditingController> _priceControllers = [
    TextEditingController(),
  ];

  @override
  void initState() {
    super.initState();
    _brandCtrl.addListener(() => _clearError('brand'));
    _contactCtrl.addListener(() => _clearError('contact'));
    _emailCtrl.addListener(() => _clearError('email'));
    _regNoCtrl.addListener(() => _clearError('regNo'));
    _licenseCtrl.addListener(() => _clearError('license'));
    _repCtrl.addListener(() => _clearError('repName'));
    _addressCtrl.addListener(() => _clearError('address'));
    _bankCtrl.addListener(() => _clearError('bank'));
    _branchCtrl.addListener(() => _clearError('branch'));
    _accNoCtrl.addListener(() => _clearError('accNo'));
    _ifscCtrl.addListener(() => _clearError('ifsc'));
    _holderCtrl.addListener(() => _clearError('holder'));
  }

  void _clearError(String fieldKey) {
    if (fieldErrors[fieldKey] != null) {
      setState(() => fieldErrors[fieldKey] = null);
    }
  }

  @override
  void dispose() {
    _brandCtrl.dispose(); _contactCtrl.dispose(); _emailCtrl.dispose();
    _regNoCtrl.dispose(); _licenseCtrl.dispose(); _repCtrl.dispose();
    _addressCtrl.dispose();
    _bankCtrl.dispose(); _branchCtrl.dispose(); _accNoCtrl.dispose();
    _ifscCtrl.dispose(); _holderCtrl.dispose();
    for (final c in _priceControllers) c.dispose();
    super.dispose();
  }

  void _submitSupplier() {
    // Build complete payload from all 3 steps
    final payload = <String, dynamic>{
      'supplierType': supplierType,
      'brandName': _brandCtrl.text.trim(),
      'contactNumber': _contactCtrl.text.trim(),
      'email': _emailCtrl.text.trim(),
      'registrationNumber': _regNoCtrl.text.trim(),
      'tradeLicense': _licenseCtrl.text.trim(),
      'representativeName': _repCtrl.text.trim(),
      'officeAddress': _addressCtrl.text.trim(),
      'mainZone': selectedMainZone,
      'subZones': List<String>.from(selectedSubZones),
      'account': {
        'bankName': _bankCtrl.text.trim(),
        'branch': _branchCtrl.text.trim(),
        'accountNumber': _accNoCtrl.text.trim(),
        'ifscCode': _ifscCtrl.text.trim(),
        'accountHolderName': _holderCtrl.text.trim(),
      },
      'products': addedProducts.asMap().entries.map((e) {
        final product = e.value;
        final priceText = e.key < _priceControllers.length
            ? _priceControllers[e.key].text.trim()
            : '';
        return {
          'type': product['type'],
          if (product['grade'] != null) 'grade': product['grade'],
          'subType': product['subType'] ?? '',
          'price': double.tryParse(priceText) ?? 0.0,
        };
      }).toList(),
    };

    // Close the dialog immediately — parent handles API call + feedback
    Navigator.pop(context, payload);
  }


  void _addProduct() {
    final types = ['Cement', 'Iron', 'Aggregates'];
    setState(() {
      addedProducts.add({
        'id': addedProducts.length + 1,
        'type': types[addedProducts.length % 3],
        'price': '',
      });
      _priceControllers.add(TextEditingController());
    });
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontWeight: FontWeight.w600)),
        backgroundColor: const Color(0xFFB91C1C),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  bool _validateCurrentStep() {
    bool isValid = true;
    Map<String, String?> newErrors = {};

    if (currentStep == 1) {
      if (supplierType == 'Select Type') {
        newErrors['type'] = 'Please select a type';
        isValid = false;
      }
      if (_brandCtrl.text.trim().isEmpty) {
        newErrors['brand'] = 'Brand name is required';
        isValid = false;
      }
      if (selectedMainZone.isEmpty || selectedZone == 'Select Zone') {
        newErrors['zone'] = 'Please select a zone';
        isValid = false;
      }
      final contact = _contactCtrl.text.trim();
      if (contact.isEmpty) {
        newErrors['contact'] = 'Contact is required';
        isValid = false;
      } else if (contact.length != 10) {
        newErrors['contact'] = 'Enter 10 digits';
        isValid = false;
      }
      if (_addressCtrl.text.trim().isEmpty) {
        newErrors['address'] = 'Address is required';
        isValid = false;
      }
      final email = _emailCtrl.text.trim();
      if (email.isEmpty) {
        newErrors['email'] = 'Email is required';
        isValid = false;
      } else if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
        newErrors['email'] = 'Invalid email';
        isValid = false;
      }
      if (_regNoCtrl.text.trim().isEmpty) {
        newErrors['regNo'] = 'Required';
        isValid = false;
      }
      if (_licenseCtrl.text.trim().isEmpty) {
        newErrors['license'] = 'Required';
        isValid = false;
      }
      if (_repCtrl.text.trim().isEmpty) {
        newErrors['repName'] = 'Required';
        isValid = false;
      }
    } else if (currentStep == 2) {
      if (_bankCtrl.text.trim().isEmpty) {
        newErrors['bank'] = 'Bank is required';
        isValid = false;
      }
      if (_branchCtrl.text.trim().isEmpty) {
        newErrors['branch'] = 'Branch is required';
        isValid = false;
      }
      if (_accNoCtrl.text.trim().isEmpty) {
        newErrors['accNo'] = 'Account No required';
        isValid = false;
      }
      final ifsc = _ifscCtrl.text.trim();
      if (ifsc.isEmpty) {
        newErrors['ifsc'] = 'IFSC required';
        isValid = false;
      } else if (ifsc.length != 11) {
        newErrors['ifsc'] = 'Must be 11 chars';
        isValid = false;
      }
      if (_holderCtrl.text.trim().isEmpty) {
        newErrors['holder'] = 'Holder name required';
        isValid = false;
      }
    } else if (currentStep == 3) {
      for (int i = 0; i < addedProducts.length; i++) {
        final price = _priceControllers[i].text.trim();
        if (price.isEmpty || double.tryParse(price) == null || double.parse(price) <= 0) {
          newErrors['price_$i'] = 'Invalid price';
          isValid = false;
        }
      }
    }

    setState(() => fieldErrors = newErrors);
    return isValid;
  }

  void _removeProduct(int index) {
    setState(() {
      addedProducts.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Container(
        width: 800,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(),
            const Divider(height: 1),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    _buildStepper(),
                    const SizedBox(height: 40),
                    if (currentStep == 1) _buildBasicDetailsForm(),
                    if (currentStep == 2) _buildAccountDetailsForm(),
                    if (currentStep == 3) _buildProductDetailsForm(),
                  ],
                ),
              ),
            ),
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildProductDetailsForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(color: const Color(0xFFFBF4FF), borderRadius: BorderRadius.circular(8)),
          child: const Text('Product Details', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF1E293B), fontFamily: 'Manrope')),
        ),
        const SizedBox(height: 24),
        ...addedProducts.asMap().entries.map((entry) => _buildProductCard(entry.key, entry.value)),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: _addProduct,
          icon: const Icon(Icons.add, size: 18, color: Color(0xFF1E293B)),
          label: const Text('Add Product', style: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.w700, fontFamily: 'Manrope')),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(double.infinity, 50),
            side: const BorderSide(color: Color(0xFFE2E8F0)),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
      ],
    );
  }

  Widget _buildProductTypeSelector(int index, String currentType) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Product Type',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF475569), fontFamily: 'Manrope'),
        ),
        const SizedBox(height: 8),
        PopupMenuButton<String>(
          onSelected: (String value) {
            setState(() {
              addedProducts[index]['type'] = value;
            });
          },
          offset: const Offset(0, 50),
          itemBuilder: (context) => ['Cement', 'Iron', 'Aggregates'].map((String type) {
            return PopupMenuItem<String>(
              value: type,
              child: Text(type, style: const TextStyle(fontFamily: 'Manrope', fontSize: 13)),
            );
          }).toList(),
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(currentType, style: const TextStyle(fontSize: 13, color: Color(0xFF1E293B), fontFamily: 'Manrope')),
                const Icon(Icons.keyboard_arrow_down, size: 20, color: Color(0xFF64748B)),
              ],
            ),
          ),
        ),
      ],
    );
  }
  Widget _buildProductCard(int index, Map<String, dynamic> product) {
    String type = product['type'];
    bool isIron = type == 'Iron';
    bool isAggregates = type == 'Aggregates';
    bool isCement = type == 'Cement';

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9).withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Product ${index + 1}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF1E293B), fontFamily: 'Manrope')),
              TextButton.icon(
                onPressed: () => _removeProduct(index),
                icon: const Icon(Icons.delete_outline, size: 18, color: Color(0xFFB91C1C)),
                label: const Text('Remove', style: TextStyle(color: Color(0xFFB91C1C), fontSize: 13, fontWeight: FontWeight.w600, fontFamily: 'Manrope')),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildProductTypeSelector(index, type),
          const SizedBox(height: 24),
          // Sub-table header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(color: const Color(0xFF9480A1), borderRadius: BorderRadius.circular(8)),
            child: Row(
              children: [
                if (!isAggregates) Expanded(child: _subHeaderText('GRADE')),
                Expanded(child: _subHeaderText('TYPE' + (isIron ? '/DIAMETER' : ''))),
                Expanded(child: _subHeaderText(isIron ? 'PRICE (PER KG)' : 'UNIT PRICE')),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Sub-table row
          Row(
            children: [
              if (!isAggregates) ...[
                Expanded(child: _subFieldSelector(index, 'grade', product['grade'] ?? (isCement ? '53 Grade' : 'FE500'), _getGradeOptions(type))),
                const SizedBox(width: 8),
              ],
              Expanded(child: _subFieldSelector(index, 'subType', product['subType'] ?? (isCement ? 'OPC' : (isIron ? '12 mm' : '20mm')), _getTypeOptions(type))),
              const SizedBox(width: 8),
              Expanded(child: _subPriceField(index)),
            ],
          ),
        ],
      ),
    );
  }

  List<String> _getGradeOptions(String type) {
    if (type == 'Cement') return ['33', '43', '53'];
    if (type == 'Iron') return ['FE500', 'FE550'];
    return [];
  }

  List<String> _getTypeOptions(String type) {
    if (type == 'Cement') return ['OPC', 'PPC', 'WC'];
    if (type == 'Iron') return ['6mm', '8mm', '12mm', '16mm'];
    if (type == 'Aggregates') return ['20mm', 'P-Sand', 'M-sand'];
    return [];
  }

  Widget _subFieldSelector(int productIndex, String field, String currentVal, List<String> options) {
    return PopupMenuButton<String>(
      onSelected: (String value) {
        setState(() {
          addedProducts[productIndex][field] = value;
        });
      },
      itemBuilder: (context) => options.map((String opt) {
        return PopupMenuItem<String>(
          value: opt,
          child: Text(opt, style: const TextStyle(fontFamily: 'Manrope', fontSize: 13)),
        );
      }).toList(),
      child: _subField(currentVal, isDropdown: true),
    );
  }

  Widget _subHeaderText(String text) {
    return Text(text, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white, fontFamily: 'Manrope', letterSpacing: 0.5));
  }

  Widget _subField(String text, {bool isDropdown = false}) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFE2E8F0))),
      child: isDropdown
          ? Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(text, style: const TextStyle(fontSize: 12, color: Color(0xFF1E293B), fontFamily: 'Manrope')),
                const Icon(Icons.keyboard_arrow_down, size: 18, color: Color(0xFF64748B)),
              ],
            )
          : TextField(
              keyboardType: TextInputType.text,
              style: const TextStyle(fontSize: 12, color: Color(0xFF1E293B), fontFamily: 'Manrope'),
              decoration: InputDecoration(
                hintText: text,
                hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8), fontFamily: 'Manrope'),
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
    );
  }

  /// Price sub-field with a dedicated controller per product row
  Widget _subPriceField(int productIndex) {
    // Grow the list if needed when new products are added
    while (_priceControllers.length <= productIndex) {
      _priceControllers.add(TextEditingController()..addListener(() => _clearError('price_$productIndex')));
    }
    
    final String? error = fieldErrors['price_$productIndex'];
    final bool hasError = error != null;

    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: hasError ? const Color(0xFFB91C1C) : const Color(0xFFE2E8F0)),
      ),
      child: TextField(
        controller: _priceControllers[productIndex],
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
        style: const TextStyle(fontSize: 12, color: Color(0xFF1E293B), fontFamily: 'Manrope'),
        decoration: InputDecoration(
          hintText: hasError ? error : 'Enter price',
          hintStyle: TextStyle(fontSize: 12, color: hasError ? const Color(0xFFB91C1C) : const Color(0xFF94A3B8), fontFamily: 'Manrope'),
          border: InputBorder.none,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }

  Widget _buildAccountDetailsForm() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _buildField('Bank Name', 'Enter bank name', fieldKey: 'bank', controller: _bankCtrl)),
            const SizedBox(width: 24),
            Expanded(child: _buildField('Branch Name', 'Enter branch name', fieldKey: 'branch', controller: _branchCtrl)),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: _buildField(
                'Account Number',
                'Enter account number',
                fieldKey: 'accNo',
                controller: _accNoCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
            ),
            const SizedBox(width: 24),
            Expanded(
              child: _buildField(
                'IFSC Code',
                'Enter IFSC Code',
                fieldKey: 'ifsc',
                controller: _ifscCtrl,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(11),
                  TextInputFormatter.withFunction((oldValue, newValue) => newValue.copyWith(text: newValue.text.toUpperCase())),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        _buildField('Account Holder Name', 'Enter account holder name', fieldKey: 'holder', controller: _holderCtrl),
      ],
    );
  }

  Widget _buildProductDetailsPlaceholder() {
    return const Center(child: Text('Product Details (Coming Soon)', style: TextStyle(fontFamily: 'Manrope', color: Color(0xFF64748B))));
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Add Supplier',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1E293B),
              fontFamily: 'Manrope',
            ),
          ),
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close, color: Color(0xFF64748B), size: 20),
          ),
        ],
      ),
    );
  }

  Widget _buildStepper() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          // Connecting Lines
          Positioned(
            top: 20, // Center of 40px circle
            left: 100,
            right: 100,
            child: Row(
              children: [
                Expanded(child: Container(height: 1.5, color: currentStep >= 1 ? const Color(0xFF421D5E) : const Color(0xFFE2E8F0))),
                const SizedBox(width: 40), // Space for center circle
                Expanded(child: Container(height: 1.5, color: currentStep >= 2 ? const Color(0xFF421D5E) : const Color(0xFFE2E8F0))),
              ],
            ),
          ),
          // Circles and Labels
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _stepItem(1, 'Basic Details'),
              _stepItem(2, 'Account Details'),
              _stepItem(3, 'Product Details'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stepItem(int step, String label) {
    final bool isPast = step < currentStep;
    final bool isCurrent = step == currentStep;
    final bool isFuture = step > currentStep;

    return SizedBox(
      width: 120, // Fixed width for centering
      child: Column(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: (isPast || isCurrent) ? const Color(0xFF421D5E) : Colors.white,
              border: Border.all(
                color: (isPast || isCurrent) ? const Color(0xFF421D5E) : const Color(0xFFCBD5E1),
                width: 1.5,
              ),
            ),
            child: (isPast || isCurrent)
                ? const Icon(Icons.check, size: 20, color: Colors.white)
                : Center(
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFFCBD5E1),
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            style: TextStyle(
              fontSize: 15,
              fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
              color: isCurrent ? Colors.black : const Color(0xFF94A3B8),
              fontFamily: 'Manrope',
            ),
          ),
        ],
      ),
    );
  }

  bool isZoneOpen = false;
  String selectedZone = 'Select Zone';

  Widget _buildBasicDetailsForm() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Type', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF475569), fontFamily: 'Manrope')),
                  const SizedBox(height: 8),
                  PopupMenuButton<String>(
                    onSelected: (val) {
                      setState(() {
                        supplierType = val;
                        _clearError('type');
                      });
                    },
                    itemBuilder: (ctx) => ['Distributor', 'Shop'].map((e) => PopupMenuItem(value: e, child: Text(e, style: const TextStyle(fontSize: 13, fontFamily: 'Manrope')))).toList(),
                    child: Container(
                      height: 48,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: fieldErrors['type'] != null ? const Color(0xFFB91C1C) : const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(supplierType, style: TextStyle(color: supplierType == 'Select Type' ? const Color(0xFF94A3B8) : const Color(0xFF1E293B), fontSize: 13)),
                          if (fieldErrors['type'] != null)
                            Text(fieldErrors['type']!, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFFB91C1C)))
                          else
                            const Icon(Icons.keyboard_arrow_down, size: 20, color: Color(0xFF64748B)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 24),
            Expanded(child: _buildField('Brand Name', 'Enter brand name', fieldKey: 'brand', controller: _brandCtrl)),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Zone', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF475569), fontFamily: 'Manrope')),
                      if (fieldErrors['zone'] != null)
                        Text(fieldErrors['zone']!, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFFB91C1C), fontFamily: 'Manrope')),
                    ],
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        isZoneOpen = !isZoneOpen;
                        if (isZoneOpen) _clearError('zone');
                      });
                    },
                    child: Container(
                      height: 48,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: fieldErrors['zone'] != null ? const Color(0xFFB91C1C) : const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(selectedZone, style: TextStyle(color: selectedZone == 'Select Zone' ? const Color(0xFF94A3B8) : const Color(0xFF1E293B), fontSize: 13)),
                          Icon(isZoneOpen ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, size: 20, color: fieldErrors['zone'] != null ? const Color(0xFFB91C1C) : const Color(0xFF64748B)),
                        ],
                      ),
                    ),
                  ),
                  if (isZoneOpen) _buildZoneDropdown(),
                ],
              ),
            ),
            const SizedBox(width: 24),
            Expanded(
              child: _buildField(
                'Contact Number',
                'Mobile Number',
                fieldKey: 'contact',
                prefix: '+91',
                controller: _contactCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)],
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        _buildField('Office Address', 'Enter address', fieldKey: 'address', isTextArea: true, controller: _addressCtrl),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(child: _buildField('Email Address', 'Enter email address', fieldKey: 'email', controller: _emailCtrl)),
            const SizedBox(width: 24),
            Expanded(child: _buildField('Registration Number', 'Enter registration number', fieldKey: 'regNo', controller: _regNoCtrl)),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(child: _buildField('Trade Licence', 'Enter trade licence', fieldKey: 'license', controller: _licenseCtrl)),
            const SizedBox(width: 24),
            Expanded(child: _buildField('Representative Name', 'Enter representative name', fieldKey: 'repName', controller: _repCtrl)),
          ],
        ),
      ],
    );
  }

  Widget _buildZoneDropdown() {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          // Search Bar
          Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFF1F5F9)),
            ),
            child: const Row(
              children: [
                Icon(Icons.search, size: 16, color: Color(0xFF94A3B8)),
                SizedBox(width: 8),
                Expanded(child: TextField(decoration: InputDecoration(hintText: 'Search zones...', hintStyle: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)), border: InputBorder.none))),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Zones List
          SizedBox(
            height: 200,
            child: ListView(
              children: [
                _buildZoneParent('Trivandrum'),
                if (selectedMainZone == 'Trivandrum') ...[
                  _buildZoneChild('Attingal'),
                  _buildZoneChild('Kazhakootam'),
                  _buildZoneChild('Neyyatinkara'),
                ],
                const SizedBox(height: 8),
                _buildZoneParent('Kollam'),
                if (selectedMainZone == 'Kollam') ...[
                  _buildZoneChild('Chathannoor'),
                  _buildZoneChild('Kottarakkara'),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildZoneParent(String name) {
    return InkWell(
      onTap: () {
        setState(() {
          selectedMainZone = name;
          selectedSubZones.clear();
          selectedZone = name;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(color: const Color(0xFFFBF4FF), borderRadius: BorderRadius.circular(6)),
        child: Row(
          children: [
            const Icon(Icons.pin_drop_outlined, size: 16, color: Color(0xFFB91C1C)),
            const SizedBox(width: 12),
            Text(name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF1E293B))),
          ],
        ),
      ),
    );
  }

  Widget _buildZoneChild(String name) {
    bool isSelected = selectedSubZones.contains(name);
    return InkWell(
      onTap: () {
        setState(() {
          if (isSelected) {
            selectedSubZones.remove(name);
          } else {
            selectedSubZones.add(name);
          }
          selectedZone = selectedMainZone + (selectedSubZones.isEmpty ? '' : ' + ${selectedSubZones.length}');
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          children: [
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF421D5E) : Colors.white,
                border: Border.all(color: isSelected ? const Color(0xFF421D5E) : const Color(0xFFCBD5E1)),
                borderRadius: BorderRadius.circular(4),
              ),
              child: isSelected ? const Icon(Icons.check, size: 14, color: Colors.white) : null,
            ),
            const SizedBox(width: 12),
            Text(name, style: const TextStyle(fontSize: 13, color: Color(0xFF1E293B))),
          ],
        ),
      ),
    );
  }

  Widget _buildField(String label, String hint, {
    required String fieldKey,
    bool isDropdown = false,
    bool isTextArea = false,
    String? prefix,
    String? value,
    TextEditingController? controller,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
  }) {
    final String? error = fieldErrors[fieldKey];
    final bool hasError = error != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF475569), fontFamily: 'Manrope'),
            ),
            if (hasError)
              Text(
                error,
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFFB91C1C), fontFamily: 'Manrope'),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          height: isTextArea ? 100 : 48,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: hasError ? const Color(0xFFB91C1C) : const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              if (prefix != null) ...[
                Text(prefix, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF1E293B))),
                const VerticalDivider(width: 24, indent: 12, endIndent: 12),
              ],
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType: keyboardType,
                  inputFormatters: inputFormatters,
                  maxLines: isTextArea ? 4 : 1,
                  decoration: InputDecoration(
                    hintText: value ?? hint,
                    hintStyle: TextStyle(color: value != null ? const Color(0xFF1E293B) : const Color(0xFF94A3B8), fontSize: 13),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                    contentPadding: isTextArea ? const EdgeInsets.only(top: 12) : EdgeInsets.zero,
                  ),
                ),
              ),
              if (isDropdown) Icon(Icons.keyboard_arrow_down, size: 20, color: hasError ? const Color(0xFFB91C1C) : const Color(0xFF64748B)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFooter() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (currentStep > 1)
            ElevatedButton(
              onPressed: () => setState(() => currentStep--),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF1F5F9),
                foregroundColor: const Color(0xFF1E293B),
                padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                elevation: 0,
              ),
              child: const Text('Back', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
            )
          else
            const SizedBox(),
          ElevatedButton(
            onPressed: () {
              if (_validateCurrentStep()) {
                if (currentStep < 3) {
                  setState(() => currentStep++);
                } else {
                  _submitSupplier();
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1A1A1A),
              padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              minimumSize: const Size(160, 48),
            ),
            child: Text(
              currentStep == 3 ? 'Add Supplier' : 'Next',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}
