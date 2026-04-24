import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../home/widgets/role_drawer.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../providers/hub_provider.dart';
import 'order_placement_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final Map<String, String> product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen>
    with SingleTickerProviderStateMixin {
  String _selectedType = 'OPC';
  String _selectedGrade = '43';
  int _quantity = 20;

  late AnimationController _entryCtrl;

  @override
  void initState() {
    super.initState();
    _entryCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 700))..forward();
  }

  @override
  void dispose() {
    _entryCtrl.dispose();
    super.dispose();
  }

  Widget _fadeSlide(Widget child, {double delay = 0, double distance = 20}) {
    final begin = delay.clamp(0.0, 0.85);
    final end = (begin + 0.4).clamp(0.0, 1.0);
    final curve = CurvedAnimation(parent: _entryCtrl, curve: Interval(begin, end, curve: Curves.easeOutCubic));
    return AnimatedBuilder(
      animation: curve,
      builder: (_, ch) => Opacity(
        opacity: curve.value,
        child: Transform.translate(offset: Offset(0, distance * (1 - curve.value)), child: ch),
      ),
      child: child,
    );
  }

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
          RoleDrawer.sidebar(context, activeItem: 'Kallisto Hub'),
          Expanded(
            child: Column(
              children: [
                const AppTopBar(location: 'Kochi, Kerala', isDesktop: true),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _fadeSlide(_buildDesktopHeader(context), delay: 0.0),
                        const SizedBox(height: 24),
                        _fadeSlide(_buildBannerImage(), delay: 0.1),
                        const SizedBox(height: 32),
                        _fadeSlide(_buildSpecifications(), delay: 0.25),
                        const SizedBox(height: 32),
                        _fadeSlide(_buildMaterialSummary(), delay: 0.4),
                        const SizedBox(height: 24),
                        _fadeSlide(_buildDeliveryInfo(), delay: 0.5),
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
      drawer: RoleDrawer.of(context, activeItem: 'Kallisto Hub'),
      body: SafeArea(
        child: Column(
          children: [
            AppTopBar(
                location: 'Kochi, Kerala',
                isDesktop: false,
                onMenuPressed: () => Scaffold.of(context).openDrawer(),
              ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fadeSlide(_buildMobileHeader(context), delay: 0.0),
                    const SizedBox(height: 16),
                    _fadeSlide(_buildBannerImage(), delay: 0.1),
                    const SizedBox(height: 24),
                    _fadeSlide(_buildSpecifications(), delay: 0.25),
                    const SizedBox(height: 24),
                    _fadeSlide(_buildMaterialSummary(), delay: 0.4),
                    const SizedBox(height: 16),
                    _fadeSlide(_buildDeliveryInfo(), delay: 0.5),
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