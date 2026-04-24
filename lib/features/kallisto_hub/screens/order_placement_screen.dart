import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/project_provider.dart';
import '../../../core/models/project_model.dart';
import '../../../core/models/order_model.dart'; // HubOrder
import '../../../core/widgets/success_dialog.dart';
import '../providers/hub_provider.dart';

class OrderPlacementScreen extends StatefulWidget {
  final Map<String, String> product;

  const OrderPlacementScreen({super.key, required this.product});

  @override
  State<OrderPlacementScreen> createState() => _OrderPlacementScreenState();
}

class _OrderPlacementScreenState extends State<OrderPlacementScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Place Order',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: OrderPlacementContent(product: widget.product, isDialog: false),
      ),
    );
  }
}

class OrderPlacementContent extends StatefulWidget {
  final Map<String, String> product;
  final bool isDialog;

  const OrderPlacementContent({super.key, required this.product, this.isDialog = false});

  @override
  State<OrderPlacementContent> createState() => _OrderPlacementContentState();
}

class _OrderPlacementContentState extends State<OrderPlacementContent> {
  String? _selectedProjectId;

  @override
  Widget build(BuildContext context) {
    final projectProvider = Provider.of<ProjectProvider>(context);
    final projects = projectProvider.projects;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.isDialog) 
          Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Book Material',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, size: 20),
                ),
              ],
            ),
          ),
        Flexible(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Select Project', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: Color(0xFF64748B))),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      hint: const Text('Select Project'),
                      value: _selectedProjectId,
                      items: projects.map((project) {
                        return DropdownMenuItem<String>(
                          value: project.id,
                          child: Text(project.title),
                        );
                      }).toList(),
                      onChanged: (value) => setState(() => _selectedProjectId = value),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Text('Delivery Schedule', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: Color(0xFF64748B))),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.radio_button_checked, color: Color(0xFF421D5E), size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text('Standard Delivery', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                            Text('2-3 business days', style: TextStyle(color: Colors.grey, fontSize: 12)),
                          ],
                        ),
                      ),
                      TextButton(onPressed: () {}, child: const Text('Change', style: TextStyle(color: Color(0xFF421D5E)))),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFCF5FF),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFF3E5F5)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Material Summary', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      const SizedBox(height: 16),
                      _row('Material:', widget.product['title'] ?? ''),
                      const SizedBox(height: 10),
                      _row('Brand:', widget.product['subtitle'] ?? 'StrongSteel'),
                      const SizedBox(height: 10),
                      _row('Unit Price:', widget.product['price'] ?? ''),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: _selectedProjectId == null ? null : () => _onConfirm(context, projects),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1E1E1E),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Confirm Order', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFFE2E8F0)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Cancel', style: TextStyle(color: Colors.black)),
          ),
        ),
      ],
    );
  }

  Widget _row(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, color: Color(0xFF64748B))),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
      ],
    );
  }

  void _onConfirm(BuildContext context, List<Project> projects) {
    final selectedProject = projects.firstWhere((p) => p.id == _selectedProjectId);
    final hubProvider = Provider.of<HubProvider>(context, listen: false);
    
    hubProvider.addOrder(HubOrder(
      id: 'ORD-2026-5829',
      projectName: selectedProject.title,
      orderDate: '13/07/2026',
      expectedDate: '15/07/2026',
      totalAmount: '₹7,700',
      itemCount: 20,
      status: 'Processing',
      isManualBooking: false,
    ));

    final navigator = Navigator.of(context);
    if (widget.isDialog) {
      navigator.pop();
    }
    
    // Use the navigator's context to ensure we have a valid context after the dialog pops
    if (navigator.context.mounted) {
      _showHighFidelitySuccess(navigator.context);
    }
  }

  void _showHighFidelitySuccess(BuildContext context) {
    SuccessDialog.show(
      context,
      orderId: '#ORD-2026-5829',
      onViewOrder: () => context.go('/kallisto-hub?tab=My Orders'),
      onGoHome: () => context.go('/kallisto-hub'),
    );
  }
}
