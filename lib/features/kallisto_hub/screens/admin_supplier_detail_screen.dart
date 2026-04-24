import 'package:flutter/material.dart';
import '../../home/widgets/admin_sidebar.dart';
import '../../../core/models/supplier_model.dart';
import '../../../core/widgets/app_top_bar.dart';

class AdminSupplierDetailScreen extends StatelessWidget {
  final Supplier supplier;

  const AdminSupplierDetailScreen({super.key, required this.supplier});

  @override
  Widget build(BuildContext context) {
    bool isDesktop = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Row(
        children: [
          if (isDesktop) AdminSidebar(activeItem: 'Kallisto Hub', isSidebar: true),
          Expanded(
            child: Column(
              children: [
                AppTopBar(location: 'Kochi, Kerala'),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 32),
                    child: Column(
                      children: [
                        _buildHeader(context),
                        const SizedBox(height: 32),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 2,
                              child: Column(
                                children: [
                                  _buildDetailSection('Basic Details', _basicDetails()),
                                  const SizedBox(height: 24),
                                  _buildDetailSection('Account Details', _accountDetails()),
                                ],
                              ),
                            ),
                            const SizedBox(width: 32),
                            Expanded(
                              flex: 1,
                              child: _buildProductsSection(),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),
                        _buildActivityLog(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back, size: 20),
            style: IconButton.styleFrom(
              backgroundColor: const Color(0xFFF8FAFC),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      supplier.brandName,
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Color(0xFF1E293B), fontFamily: 'Manrope'),
                    ),
                    const SizedBox(width: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(color: const Color(0xFFFBF4FF), borderRadius: BorderRadius.circular(6)),
                      child: Row(
                        children: [
                          const Icon(Icons.pin_drop_outlined, size: 14, color: Color(0xFFB91C1C)),
                          const SizedBox(width: 6),
                          Text(supplier.zoneLabel, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF421D5E))),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _contactInfo(Icons.phone_outlined, supplier.contactNumber),
                    const SizedBox(width: 24),
                    _contactInfo(Icons.email_outlined, supplier.email),
                  ],
                ),
              ],
            ),
          ),
          IconButton(onPressed: () {}, icon: const Icon(Icons.more_vert, color: Color(0xFF64748B))),
        ],
      ),
    );
  }

  Widget _contactInfo(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: const Color(0xFF64748B)),
        const SizedBox(width: 8),
        Text(text, style: const TextStyle(fontSize: 13, color: Color(0xFF64748B), fontFamily: 'Manrope')),
      ],
    );
  }

  Widget _buildDetailSection(String title, List<Widget> items) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF1E293B), fontFamily: 'Manrope')),
          const SizedBox(height: 32),
          ...items,
        ],
      ),
    );
  }

  List<Widget> _basicDetails() => [
        _detailRow('Type', supplier.supplierType),
        _detailRow('Brand Name', supplier.brandName),
        _detailRow('Contact number', supplier.contactNumber),
        _detailRow('Email', supplier.email),
        _detailRow('Registration Number', supplier.registrationNumber),
        _detailRow('Trade License', supplier.tradeLicense),
        _detailRow('Representative Name', supplier.representativeName),
        _detailRow('Office Address', supplier.officeAddress, isLast: true),
      ];

  List<Widget> _accountDetails() {
    final account = supplier.account;
    if (account == null) {
      return [const Text('No account details added', style: TextStyle(fontSize: 14, color: Color(0xFF64748B)))];
    }
    return [
      _detailRow('Bank Name', account.bankName),
      _detailRow('Branch', account.branch),
      _detailRow('Account Number', account.accountNumber),
      _detailRow('IFSC Code', account.ifscCode),
      _detailRow('Account Holder Name', account.accountHolderName, isLast: true),
    ];
  }

  Widget _detailRow(String label, String value, {bool isLast = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 14, color: Color(0xFF64748B), fontFamily: 'Manrope')),
          Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1E293B), fontFamily: 'Manrope'),
          ),
        ],
      ),
    );
  }

  Widget _buildProductsSection() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Products', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF1E293B), fontFamily: 'Manrope')),
          const SizedBox(height: 32),
          SizedBox(
            height: 400,
            child: ListView.separated(
              itemCount: supplier.products.length,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final product = supplier.products[index];
                return _productCard(
                  product.type,
                  '${product.grade != null ? '${product.grade} Grade • ' : ''}${product.subType}',
                  '₹${product.price}',
                  product.type == 'Iron' ? '/ kg' : '/ unit',
                  [supplier.mainZone, ...supplier.subZones],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _productCard(String type, String name, String price, String unit, List<String> zones) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: const Color(0xFFEEF2FF), borderRadius: BorderRadius.circular(6)),
            child: Text(type, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF4338CA))),
          ),
          const SizedBox(height: 12),
          Text(name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF1E293B))),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(price, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF1E293B))),
              Text(' $unit', style: const TextStyle(fontSize: 13, color: Color(0xFF64748B))),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: zones
                .map((z) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(6)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.pin_drop_outlined, size: 12, color: Color(0xFF64748B)),
                          const SizedBox(width: 6),
                          Text(z, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                        ],
                      ),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityLog() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Activity Log', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF1E293B), fontFamily: 'Manrope')),
          const SizedBox(height: 32),
          _logItem('Basic details updated (Contact Number)', 'Feb 1, 2026, 10:00 AM', const Color(0xFF421D5E)),
          _logItem('Added product: Cement - 53 Grade • OPC (₹420)', 'Feb 1, 2026, 10:00 AM', const Color(0xFFF59E0B)),
          _logItem('Added product: Steel - FE500 • 12mm (₹65/kg)', 'Feb 1, 2026, 10:00 AM', const Color(0xFF421D5E)),
          _logItem('Added new zone: Attingal', 'Feb 1, 2026, 10:00 AM', const Color(0xFFF59E0B)),
        ],
      ),
    );
  }

  Widget _logItem(String title, String subtitle, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 4),
            width: 8,
            height: 8,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1E293B))),
              const SizedBox(height: 4),
              Text(subtitle, style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
            ],
          ),
        ],
      ),
    );
  }
}
