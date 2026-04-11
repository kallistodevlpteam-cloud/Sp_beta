import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../home/widgets/app_drawer.dart';
import '../providers/hub_provider.dart';
import 'order_placement_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final Map<String, String> product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  String _selectedType = 'OPC';
  String _selectedGrade = '43';
  int _quantity = 20;

  static const _purple = Color(0xFF421D5E);
  static const _textMuted = Color(0xFF64748B);
  static const _textPrimary = Color(0xFF1E1E1E);
  static const _pinkBg = Color(0xFFFDF2F8);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 900;
        return isDesktop ? _buildDesktop(context) : _buildMobile(context);
      },
    );
  }

  // ══════════════════════════════ DESKTOP ══════════════════════════════════

  Widget _buildDesktop(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Row(
        children: [
          const AppDrawer(activeItem: 'Kallisto Hub', isSidebar: true),
          Expanded(
            child: Column(
              children: [
                _buildDesktopTopBar(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildDesktopHeader(context),
                        const SizedBox(height: 24),
                        _buildBannerImage(),
                        const SizedBox(height: 32),
                        _buildSpecifications(),
                        const SizedBox(height: 32),
                        _buildMaterialSummary(),
                        const SizedBox(height: 24),
                        _buildDeliveryInfo(),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
                _buildBottomActions(context, isDesktop: true),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopTopBar() {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFF0F0F0))),
      ),
      child: Row(
        children: [
          const Spacer(),
          _locationChip(),
          const SizedBox(width: 20),
          _notificationIcon(),
          const SizedBox(width: 8),
          _avatarButton(),
          const SizedBox(width: 4),
          const Icon(Icons.keyboard_arrow_down, size: 16, color: Color(0xFF4A5565)),
        ],
      ),
    );
  }

  Widget _buildDesktopHeader(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        IconButton(
          icon: const Icon(Icons.arrow_back, color: _textPrimary),
          onPressed: () => context.pop(),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.product['title'] ?? 'Portland Cement',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: _textPrimary),
            ),
            Text(
              widget.product['subtitle'] ?? 'UltraCem Pro',
              style: const TextStyle(fontSize: 13, color: Color(0xFF757575)),
            ),
          ],
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFF8F9FA),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.more_vert, color: _textMuted, size: 18),
        ),
      ],
    );
  }

  // ══════════════════════════════ MOBILE ═══════════════════════════════════

  Widget _buildMobile(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      drawer: const AppDrawer(activeItem: 'Kallisto Hub', isSidebar: false),
      body: SafeArea(
        child: Column(
          children: [
            Builder(builder: (ctx) => _buildMobileTopBar(ctx)),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildMobileHeader(context),
                    const SizedBox(height: 16),
                    _buildBannerImage(),
                    const SizedBox(height: 24),
                    _buildSpecifications(),
                    const SizedBox(height: 24),
                    _buildMaterialSummary(),
                    const SizedBox(height: 16),
                    _buildDeliveryInfo(),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
            _buildBottomActions(context, isDesktop: false),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileTopBar(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFF0F0F0))),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Scaffold.of(context).openDrawer(),
            child: const Icon(Icons.menu, color: Color(0xFF4A5565), size: 22),
          ),
          const Spacer(),
          _locationChip(),
          const SizedBox(width: 12),
          _notificationIcon(),
          const SizedBox(width: 8),
          _avatarButton(),
        ],
      ),
    );
  }

  Widget _buildMobileHeader(BuildContext context) {
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.arrow_back, color: _textPrimary, size: 20),
          onPressed: () => context.pop(),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.product['title'] ?? 'Portland Cement',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _textPrimary),
            ),
            Text(
              widget.product['subtitle'] ?? 'UltraCem Pro',
              style: const TextStyle(fontSize: 12, color: _textMuted),
            ),
          ],
        ),
      ],
    );
  }

  // ═════════════════════════════ COMPONENTS ════════════════════════════════

  Widget _buildBannerImage() {
    return Container(
      width: double.infinity,
      height: 220,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        image: DecorationImage(
          image: NetworkImage(widget.product['image'] ?? 'https://images.unsplash.com/photo-1518709268805-4e9042af9f23?q=80&w=1000&auto=format&fit=crop'),
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _buildSpecifications() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Specifications',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _textPrimary),
        ),
        const SizedBox(height: 12),
        const Text(
          'High-strength Portland cement offering excellent durability, fast setting, and reliable performance for RCC and general construction.',
          style: TextStyle(fontSize: 13, color: _textMuted, height: 1.5),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            _buildTab('OPC', _selectedType == 'OPC', () => setState(() => _selectedType = 'OPC')),
            const SizedBox(width: 12),
            _buildTab('PPC', _selectedType == 'PPC', () => setState(() => _selectedType = 'PPC')),
            const SizedBox(width: 12),
            _buildTab('WC', _selectedType == 'WC', () => setState(() => _selectedType = 'WC')),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _buildTab('33', _selectedGrade == '33', () => setState(() => _selectedGrade = '33')),
            const SizedBox(width: 12),
            _buildTab('43', _selectedGrade == '43', () => setState(() => _selectedGrade = '43')),
            const SizedBox(width: 12),
            _buildTab('53', _selectedGrade == '53', () => setState(() => _selectedGrade = '53')),
          ],
        ),
      ],
    );
  }

  Widget _buildTab(String label, bool isSelected, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? _purple : Colors.white,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: isSelected ? _purple : const Color(0xFFE2E8F0)),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF4A5565),
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildMaterialSummary() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _pinkBg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Material Summary',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: _textPrimary),
          ),
          const SizedBox(height: 16),
          _summaryRow('Material:', widget.product['title'] ?? 'Portland cement'),
          _summaryRow('Brand:', widget.product['subtitle'] ?? 'UltraCem Pro'),
          _summaryRow('Type:', '$_selectedType$_selectedGrade'),
          _summaryRow('Unit Price:', widget.product['price'] ?? '₹42,50,000'),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(label, style: const TextStyle(color: _textMuted, fontSize: 13)),
          ),
          const Spacer(),
          Text(value, style: const TextStyle(color: _textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildDeliveryInfo() {
    return Row(
      children: [
        const Icon(Icons.local_shipping_outlined, color: Colors.orange, size: 18),
        const SizedBox(width: 8),
        Text(widget.product['delivery'] ?? '2-3 days', style: const TextStyle(fontSize: 12, color: _textMuted)),
        const Spacer(),
        Text('per ${widget.product['unit'] ?? '50kg bag'}', style: const TextStyle(fontSize: 12, color: _textMuted)),
      ],
    );
  }

  Widget _buildBottomActions(BuildContext context, {required bool isDesktop}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 40 : 16, vertical: 20),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFF1F5F9))),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              InkWell(
                onTap: () {
                  final hubProvider = context.read<HubProvider>();
                  final productObj = Product(
                    id: widget.product['id'] ?? 'cement-01',
                    title: widget.product['title'] ?? 'Portland Cement',
                    subtitle: widget.product['subtitle'] ?? 'UltraCem Pro',
                    price: widget.product['price'] ?? '₹42,50,000',
                    delivery: widget.product['delivery'] ?? '2-3 days',
                    unit: widget.product['unit'] ?? '50kg bag',
                    image: widget.product['image'] ?? '',
                  );
                  hubProvider.addToCart(productObj, _quantity);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Added $_quantity to cart'),
                      backgroundColor: const Color(0xFF421D5E),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.shopping_cart_outlined, color: _textPrimary, size: 20),
                ),
              ),
              const Spacer(),
              _buildQuantitySelector(),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () => isDesktop
                  ? _openOrderDialog(context)
                  : context.push('/order-placement', extra: widget.product),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1F1F1F),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                elevation: 0,
              ),
              child: const Text('Order Now', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () => context.pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF1F5F9), // Light gray background
                foregroundColor: _textPrimary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                elevation: 0,
              ),
              child: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuantitySelector() {
    return Row(
      children: [
        _qtyBtn('-', () => setState(() { if (_quantity > 1) _quantity--; })),
        const SizedBox(width: 8),
        Container(
          width: 58,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFE2E8F0)),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text('$_quantity', style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14, color: _textPrimary)),
        ),
        const SizedBox(width: 8),
        _qtyBtn('+', () => setState(() => _quantity++)),
      ],
    );
  }

  Widget _qtyBtn(String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFE2E8F0)),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
      ),
    );
  }

  // Helper widgets copied from original to maintain top bar items
  Widget _locationChip() => Row(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(Icons.location_on_outlined, color: _purple, size: 15),
          SizedBox(width: 4),
          Text('Kochi, Kerala', style: TextStyle(color: _purple, fontWeight: FontWeight.w600, fontSize: 13)),
          Icon(Icons.arrow_drop_down, color: _purple, size: 18),
        ],
      );

  Widget _notificationIcon() => Stack(
        alignment: Alignment.topRight,
        children: [
          IconButton(
            icon: const Icon(Icons.notifications_none_outlined, color: Color(0xFF4A5565)),
            onPressed: () {},
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          ),
          Positioned(
            right: 8,
            top: 8,
            child: Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
            ),
          ),
        ],
      );

  Widget _avatarButton() => GestureDetector(
        onTap: () => context.push('/profile'),
        child: const CircleAvatar(
          radius: 16,
          backgroundColor: Color(0xFFF3E5F5),
          backgroundImage: NetworkImage(
            'https://images.unsplash.com/photo-1494790108377-be9c29b29330?q=80&w=150&auto=format&fit=crop',
          ),
        ),
      );

  void _openOrderDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.35),
      builder: (_) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460, maxHeight: 620),
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: OrderPlacementContent(
              product: widget.product,
              isDialog: true,
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Reusable table header label ─────────────────────────────────────────────
class _TableHeader extends StatelessWidget {
  final String text;
  const _TableHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.bold,
        color: Color(0xFF64748B),
        letterSpacing: 0.4,
      ),
    );
  }
}