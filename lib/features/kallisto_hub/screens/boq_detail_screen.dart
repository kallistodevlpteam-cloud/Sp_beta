import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/widgets/success_dialog.dart';
import '../../home/widgets/app_drawer.dart';
import 'order_placement_screen.dart';

class BOQDetailScreen extends StatefulWidget {
  final Map<String, dynamic> boq;
  const BOQDetailScreen({super.key, required this.boq});

  @override
  State<BOQDetailScreen> createState() => _BOQDetailScreenState();
}

class _BOQDetailScreenState extends State<BOQDetailScreen> {
  final List<Map<String, String>> items = [
    {'material': 'Cement', 'quantity': '500 bags', 'price': '₹385'},
    {'material': 'Steel TMT', 'quantity': '500 bags', 'price': '₹385'},
    {'material': 'Cement', 'quantity': '500 bags', 'price': '₹385'},
    {'material': 'Cement', 'quantity': '500 bags', 'price': '₹385'},
    {'material': 'Cement', 'quantity': '500 bags', 'price': '₹385'},
  ];

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 1100;

    Widget mainContent = Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: isDesktop ? 24 : 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 24),
                _buildProjectInfo(isDesktop),
                const SizedBox(height: 32),
                _buildStepIndicator(),
                const SizedBox(height: 40),
                _buildMaterialsTable(isDesktop),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
        _buildFooterButtons(isDesktop),
      ],
    );

    if (isDesktop) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Row(
          children: [
            const AppDrawer(activeItem: 'Kallisto Hub', isSidebar: true),
            Expanded(
              child: Column(
                children: [
                   _buildAppBar(true),
                   Expanded(child: mainContent),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: _buildAppBar(false),
      ),
      body: mainContent,
    );
  }

  Widget _buildAppBar(bool isDesktop) {
    if (isDesktop) {
      return Container(
        height: 60,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9))),
        ),
        child: Row(
          children: [
            const Spacer(),
            _buildAppBarLocation(),
            const SizedBox(width: 24),
            _buildAppBarNotifications(),
            const SizedBox(width: 16),
            _buildAppBarAvatar(),
          ],
        ),
      );
    }
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.menu, color: Color(0xFF4A5565)),
              onPressed: () {},
            ),
            Expanded(child: _buildAppBarLocation()),
            _buildAppBarNotifications(),
            const SizedBox(width: 8),
            _buildAppBarAvatar(),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBarLocation() {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.location_on_outlined, color: Color(0xFF421D5E), size: 18),
        SizedBox(width: 4),
        Text(
          'Kochi, Kerala',
          style: TextStyle(
            color: Color(0xFF421D5E),
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
        Icon(Icons.arrow_drop_down, color: Color(0xFF421D5E)),
      ],
    );
  }

  Widget _buildAppBarNotifications() {
    return Stack(
      alignment: Alignment.topRight,
      children: [
        IconButton(
          icon: const Icon(Icons.notifications_none_outlined, color: Color(0xFF4A5565)),
          onPressed: () {},
        ),
        Positioned(
          right: 12,
          top: 12,
          child: Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: Colors.red,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAppBarAvatar() {
    return const CircleAvatar(
      radius: 16,
      backgroundImage: NetworkImage('https://images.unsplash.com/photo-1494790108377-be9c29b29330?q=80&w=150&auto=format&fit=crop'),
    );
  }

  Widget _buildProjectInfo(bool isDesktop) {
    return Row(
      children: [
        if (!isDesktop) ...[
          IconButton(
            icon: const Icon(Icons.arrow_back_ios, size: 18),
            onPressed: () => context.pop(),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          const SizedBox(width: 16),
        ],
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.boq['project'],
              style: TextStyle(
                fontSize: isDesktop ? 22 : 18,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF1E1E1E),
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.location_on_outlined, size: 14, color: Color(0xFF64748B)),
                const SizedBox(width: 4),
                Text(
                  widget.boq['location'],
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStepIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (index) {
        final stepNum = index + 1;
        final isCompleted = stepNum == 1; // From mockup
        return Row(
          children: [
            Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isCompleted ? const Color(0xFF421D5E) : Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFEEEEEE)),
              ),
              child: Text(
                '$stepNum',
                style: TextStyle(
                  color: isCompleted ? Colors.white : const Color(0xFF757575),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (index < 4)
              Container(
                width: 30,
                height: 1,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFEEEEEE),
                  border: Border.all(color: const Color(0xFFEEEEEE)),
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
          ],
        );
      }),
    );
  }

  Widget _buildMaterialsTable(bool isDesktop) {
    return Column(
      children: [
        // Header
        Row(
          children: [
            const Expanded(flex: 3, child: Text('MATERIAL', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF64748B), letterSpacing: 0.5))),
            const Expanded(flex: 2, child: Center(child: Text('QUANTITY', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF64748B), letterSpacing: 0.5)))),
            Expanded(flex: 2, child: Align(alignment: Alignment.centerRight, child: Text('UNIT PRICE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF64748B), letterSpacing: 0.5)))),
          ],
        ),
        const SizedBox(height: 16),
        const Divider(height: 1, color: Color(0xFFF1F5F9)),
        const SizedBox(height: 8),
        // Rows
        ...items.map((item) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Row(
            children: [
              Expanded(flex: 3, child: Text(item['material']!, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1E1E1E)))),
              Expanded(flex: 2, child: Center(child: Text(item['quantity']!, style: const TextStyle(fontSize: 14, color: Color(0xFF475569), fontWeight: FontWeight.w500)))),
              Expanded(flex: 2, child: Align(alignment: Alignment.centerRight, child: Text(item['price']!, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF1E1E1E))))),
            ],
          ),
        )).toList(),
      ],
    );
  }


  Widget _buildFooterButtons(bool isDesktop) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFF1F5F9))),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              const Text(
                'Total Value: ',
                style: TextStyle(fontSize: 14, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
              ),
              Text(
                widget.boq['total'] ?? '₹18,75,000',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF1E1E1E)),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: () {
                SuccessDialog.show(
                  context,
                  orderId: '#ORD-2026-5829',
                  onViewOrder: () => context.go('/kallisto-hub?tab=My Orders'),
                  onGoHome: () => context.go('/kallisto-hub'),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E1E1E),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                elevation: 0,
              ),
              child: const Text('Order Now', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: () => context.pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF1F5F9),
                foregroundColor: const Color(0xFF1E1E1E),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                elevation: 0,
              ),
              child: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
            ),
          ),
        ],
      ),
    );
  }

  void _openOrderDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.35),
      builder: (_) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        child: ConstrainedBox(
          constraints:
              const BoxConstraints(maxWidth: 460, maxHeight: 620),
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: OrderPlacementContent(
              product: {
                'title': widget.boq['project'] ?? 'Project',
                'subtitle': widget.boq['id'] ?? 'BOQ',
                'price': '₹18,75,000',
              },
              isDialog: true,
            ),
          ),
        ),
      ),
    );
  }
}
