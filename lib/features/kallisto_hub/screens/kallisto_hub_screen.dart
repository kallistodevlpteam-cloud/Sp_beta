import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../home/widgets/app_drawer.dart';
import '../providers/hub_provider.dart';
import '../widgets/boq_list_view.dart';
import '../widgets/orders_list_view.dart';
import 'order_placement_screen.dart';

class KallistoHubScreen extends StatefulWidget {
  final String? initialTab;
  const KallistoHubScreen({super.key, this.initialTab});

  @override
  State<KallistoHubScreen> createState() => _KallistoHubScreenState();
}

class _KallistoHubScreenState extends State<KallistoHubScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  late String _selectedTab;
  String _selectedSubTab = 'BOQ'; // For BOQ Manager sub-tabs
  String _selectedCategory = 'Cement';

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab ?? 'All';
  }

  @override
  Widget build(BuildContext context) {
    final hubProvider = Provider.of<HubProvider>(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth >= 1100;
    final useGrid = screenWidth >= 700;

    if (isDesktop) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Row(
          children: [
            const AppDrawer(activeItem: 'Kallisto Hub', isSidebar: true),
            Expanded(
              child: Column(
                children: [
                   _buildDesktopHeader(hubProvider),
                   Expanded(
                     child: SingleChildScrollView(
                       child: Column(
                         crossAxisAlignment: CrossAxisAlignment.start,
                         children: [
                           _buildMainHubContent(hubProvider, isDesktop, useGrid),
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

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.white,
      drawer: const AppDrawer(activeItem: 'Kallisto Hub', isSidebar: false),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: _buildAppBar(hubProvider),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildMainHubContent(hubProvider, false, false),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMainHubContent(HubProvider hubProvider, bool isDesktop, bool useGrid) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 24.0 : 0.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          if (!isDesktop) _buildHeader(hubProvider),
          const SizedBox(height: 16),
          _buildSearchBar(hubProvider, isDesktop),
          const SizedBox(height: 16),
          _buildTabs(),
          const SizedBox(height: 16),
          if (_selectedTab == 'BOQ Manager') ...[
            _buildBOQSubTabs(isDesktop),
            const SizedBox(height: 24),
            _buildBOQGrid(useGrid),
          ] else if (_selectedTab == 'My Orders') ...[
            const OrdersListView(),
          ] else if (_selectedTab == 'Saved Items') ...[
            _buildSavedProductsList(),
          ] else ...[
            _buildCategories(),
            const SizedBox(height: 16),
            _buildProductsList(useGrid),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildDesktopHeader(HubProvider hubProvider) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFF0F0F0))),
      ),
      child: Row(
        children: [
          const Spacer(),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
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
          ),
          const SizedBox(width: 24),
          Stack(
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
          ),
          const SizedBox(width: 16),
          GestureDetector(
            onTap: () {
              if (mounted) context.push('/profile');
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircleAvatar(
                  radius: 16,
                  backgroundColor: Color(0xFFF3E5F5),
                  backgroundImage: NetworkImage('https://images.unsplash.com/photo-1494790108377-be9c29b29330?q=80&w=150&auto=format&fit=crop'),
                  child: Icon(Icons.person, size: 16, color: Color(0xFF421D5E)),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.keyboard_arrow_down, size: 16, color: Color(0xFF4A5565)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBOQSubTabs(bool isDesktop) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: isDesktop ? 24 : 16),
      height: 48,
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9).withOpacity(0.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(child: _subTabItem('BOQ', isDesktop)),
          Expanded(child: _subTabItem('Existing BOQ', isDesktop)),
        ],
      ),
    );
  }

  Widget _subTabItem(String label, bool isDesktop) {
    final isSelected = _selectedSubTab == label;
    return GestureDetector(
      onTap: () => setState(() => _selectedSubTab = label),
      child: Container(
        margin: const EdgeInsets.all(4),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          boxShadow: isSelected ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))] : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? const Color(0xFF1E1E1E) : const Color(0xFF64748B),
          ),
        ),
      ),
    );
  }

  Widget _buildBOQGrid(bool useGrid) {
    // Mock data for BOQs as per design
    final List<Map<String, dynamic>> boqs = [
      {'id': 'BOQ-2026-001', 'project': 'Skyline Apartment', 'location': 'Trivandrum, Kerala', 'status': 'Ordered', 'image': 'https://images.unsplash.com/photo-1589939705384-5185137a7f0f?q=80&w=2070&auto=format&fit=crop'},
      {'id': 'BOQ-2026-002', 'project': 'Lakeside Villa', 'location': 'Kochi, Kerala', 'status': 'Ordered', 'image': 'https://images.unsplash.com/photo-1589939705384-5185137a7f0f?q=80&w=2070&auto=format&fit=crop'},
      {'id': 'BOQ-2026-003', 'project': 'Green Valley', 'location': 'Calicut, Kerala', 'status': 'Pending', 'image': 'https://images.unsplash.com/photo-1589939705384-5185137a7f0f?q=80&w=2070&auto=format&fit=crop'},
      {'id': 'BOQ-2026-004', 'project': 'Urban Square', 'location': 'Kochi, Kerala', 'status': 'Ordered', 'image': 'https://images.unsplash.com/photo-1589939705384-5185137a7f0f?q=80&w=2070&auto=format&fit=crop'},
      {'id': 'BOQ-2026-005', 'project': 'Skyline Apartment', 'location': 'Trivandrum, Kerala', 'status': 'Ordered', 'image': 'https://images.unsplash.com/photo-1589939705384-5185137a7f0f?q=80&w=2070&auto=format&fit=crop'},
      {'id': 'BOQ-2026-006', 'project': 'Lakeside Villa', 'location': 'Kochi, Kerala', 'status': 'Ordered', 'image': 'https://images.unsplash.com/photo-1589939705384-5185137a7f0f?q=80&w=2070&auto=format&fit=crop'},
    ];

    if (useGrid) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 24,
            mainAxisSpacing: 24,
            mainAxisExtent: 140,
          ),
          itemCount: boqs.length,
          itemBuilder: (context, index) => _buildBOQCard(boqs[index], true),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: boqs.length,
      itemBuilder: (context, index) => _buildBOQCard(boqs[index], false),
    );
  }

  Widget _buildBOQCard(Map<String, dynamic> boq, bool isDesktop) {
    return GestureDetector(
      onTap: () => context.push('/boq-detail', extra: boq),
      child: Container(
        height: 140,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFF0F0F0)),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  bottomLeft: Radius.circular(12)),
              child: Image.network(boq['image'],
                  width: 100, height: 140, fit: BoxFit.cover),
            ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(boq['id'], style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: const Color(0xFFFCF5FF), borderRadius: BorderRadius.circular(6)),
                        child: const Text('Ordered', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF421D5E))),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(boq['project'],
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 14),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, size: 14, color: Color(0xFF64748B)),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          boq['location'],
                          style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text('Phase 1 / 5', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                      Text('0%', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF421D5E))),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: const LinearProgressIndicator(value: 0.05, backgroundColor: Color(0xFFF1F5F9), color: Color(0xFF421D5E), minHeight: 4),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),);
  }

  Widget _buildAppBar(HubProvider hubProvider) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.menu, color: Color(0xFF4A5565)),
              onPressed: () {
                _scaffoldKey.currentState?.openDrawer();
              },
            ),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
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
              ),
            ),
            Stack(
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
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () {
                if (mounted) context.push('/profile');
              },
              child: const CircleAvatar(
                radius: 16,
                backgroundColor: Color(0xFFF3E5F5),
                backgroundImage: NetworkImage('https://images.unsplash.com/photo-1494790108377-be9c29b29330?q=80&w=150&auto=format&fit=crop'),
                child: Icon(Icons.person, size: 16, color: Color(0xFF421D5E)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(HubProvider hubProvider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Kallisto Hub',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E1E1E),
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Material Procurement & BOQ Manager',
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFF757575),
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => context.push('/cart'),
            child: Stack(
              alignment: Alignment.topRight,
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 4, right: 4),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFE0E0E0)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.shopping_cart_outlined, color: Color(0xFF1E1E1E), size: 20),
                ),
                if (hubProvider.cartCount > 0)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${hubProvider.cartCount}',
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600),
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

  Widget _buildSearchBar(HubProvider hubProvider, bool isDesktop) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 24.0 : 16.0),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFF9F9F9),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFF0F0F0)),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  const Icon(Icons.search, color: Color(0xFF9E9E9E), size: 20),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Search Material...',
                        hintStyle: TextStyle(color: Color(0xFF9E9E9E), fontSize: 13, fontFamily: 'Manrope'),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                        fillColor: Colors.transparent,
                        isDense: true,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFEEEEEE)),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.tune, color: Color(0xFF757575), size: 20),
          ),
          if (isDesktop) ...[
            const SizedBox(width: 12),
            ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add Material', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1F1F1F),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                fixedSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                elevation: 0,
              ),
            ),
            const SizedBox(width: 12),
            GestureDetector(
              onTap: () => context.push('/cart'),
              child: Stack(
                alignment: Alignment.topRight,
                children: [
                  Container(
                    height: 48,
                    width: 48,
                    margin: const EdgeInsets.only(top: 4, right: 4),
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFFEEEEEE)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.shopping_cart_outlined, color: Color(0xFF1E1E1E), size: 20),
                  ),
                  if (hubProvider.cartCount > 0)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${hubProvider.cartCount}',
                          style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTabs() {
    final tabs = ['All', 'BOQ Manager', 'My Orders', 'Saved Items'];

    return SizedBox(
      height: 36,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: tabs.length,
        itemBuilder: (context, index) {
          final tab = tabs[index];
          final isSelected = tab == _selectedTab;
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedTab = tab;
              });
            },
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFF3E5F5) : const Color(0xFFF9F9F9),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                tab,
                style: TextStyle(
                  color: isSelected ? const Color(0xFF421D5E) : const Color(0xFF757575),
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  fontSize: 13,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCategories() {
    final categories = [
      {'emoji': '🏗️', 'title': 'Cement'},
      {'emoji': '🧱', 'title': 'Bricks'},
      {'emoji': '🛠️', 'title': 'Tools'},
      {'emoji': '💡', 'title': 'Electrical'},
      {'emoji': '🖌️', 'title': 'Paint'},
      {'emoji': '🚿', 'title': 'Plumbing'},
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Row(
          children: categories.map((cat) {
            return _buildCategoryItem(
              cat['emoji']!,
              cat['title']!,
              _selectedCategory == cat['title'],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildCategoryItem(String emoji, String title, bool isSelected) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedCategory = title;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(right: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected ? const Color(0xFF1E1E1E) : const Color(0xFF757575),
              ),
            ),
            const SizedBox(height: 8),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 2,
              width: isSelected ? 40 : 0,
              color: const Color(0xFF1E1E1E),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSavedProductsList() {
    final hubProvider = Provider.of<HubProvider>(context);
    final savedProducts = hubProvider.savedProducts;

    if (savedProducts.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 60),
          child: Column(
            children: [
              Icon(Icons.bookmark_border, size: 48, color: Color(0xFFEEEEEE)),
              SizedBox(height: 16),
              Text(
                'No saved items yet',
                style: TextStyle(color: Color(0xFF757575), fontSize: 13),
              ),
            ],
          ),
        ),
      );
    }

    final isDesktop = MediaQuery.of(context).size.width >= 1100;
    if (isDesktop) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 24,
            mainAxisSpacing: 24,
            mainAxisExtent: 140,
          ),
          itemCount: savedProducts.length,
          itemBuilder: (context, index) {
            final product = savedProducts[index];
            return _buildProductCard(product.toMap(), true);
          },
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: savedProducts.length,
      itemBuilder: (context, index) {
        final product = savedProducts[index];
        return _buildProductCard(product.toMap(), false);
      },
    );
  }

  Widget _buildProductsList(bool useGrid) {
    // Mock data with category filtering logic
    final allProducts = [
      {
        'id': 'p1',
        'category': 'Cement',
        'image': 'https://images.unsplash.com/photo-1589939705384-5185137a7f0f?q=80&w=2070&auto=format&fit=crop',
        'title': 'Portland Cement',
        'subtitle': 'UltraCem Pro',
        'price': '₹385',
        'delivery': '2-3 days',
        'unit': 'per 50kg bag',
      },
      {
        'id': 'p2',
        'category': 'Tools',
        'image': 'https://images.unsplash.com/photo-1589939705384-5185137a7f0f?q=80&w=2070&auto=format&fit=crop',
        'title': 'TMT Steel Bar',
        'subtitle': 'CorroShield 500D',
        'price': '₹65,000',
        'delivery': '4-5 days',
        'unit': 'per ton',
      },
      {
        'id': 'p3',
        'category': 'Bricks',
        'image': 'https://images.unsplash.com/photo-1589939705384-5185137a7f0f?q=80&w=2070&auto=format&fit=crop',
        'title': 'Red Clay Bricks',
        'subtitle': 'Premium Grade A',
        'price': '₹12',
        'delivery': '1-2 days',
        'unit': 'per brick',
      },
      {
        'id': 'p4',
        'category': 'Tools',
        'image': 'https://images.unsplash.com/photo-1589939705384-5185137a7f0f?q=80&w=2070&auto=format&fit=crop',
        'title': 'Teak Wood Planks',
        'subtitle': 'Burma Teak B1',
        'price': '₹2,450',
        'delivery': '5-7 days',
        'unit': 'per sq ft',
      },
      {
        'id': 'p5',
        'category': 'Cement',
        'image': 'https://images.unsplash.com/photo-1589939705384-5185137a7f0f?q=80&w=2070&auto=format&fit=crop',
        'title': 'River Sand',
        'subtitle': 'Fine Grain (M-Sand)',
        'price': '₹4,500',
        'delivery': '1-2 days',
        'unit': 'per load',
      },
      {
        'id': 'p6',
        'category': 'Bricks',
        'image': 'https://images.unsplash.com/photo-1589939705384-5185137a7f0f?q=80&w=2070&auto=format&fit=crop',
        'title': 'Granite Slabs',
        'subtitle': 'Jet Black Polish',
        'price': '₹140',
        'delivery': '3-4 days',
        'unit': 'per sq ft',
      },
    ];

    final products = allProducts.where((p) => p['category'] == _selectedCategory).toList();

    if (products.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 60),
          child: Column(
            children: [
              const Icon(Icons.inventory_2_outlined, size: 48, color: Color(0xFFEEEEEE)),
              const SizedBox(height: 16),
              Text(
                'No products found in $_selectedCategory',
                style: const TextStyle(color: Color(0xFF757575), fontSize: 13),
              ),
            ],
          ),
        ),
      );
    }

    if (useGrid) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 24,
            mainAxisSpacing: 24,
            mainAxisExtent: 140,
          ),
          itemCount: products.length,
          itemBuilder: (context, index) {
            return _buildProductCard(products[index], true);
          },
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        return _buildProductCard(product, false);
      },
    );
  }

  Widget _buildProductCard(Map<String, String> product, bool isDesktop) {
    final hubProvider = Provider.of<HubProvider>(context);
    final isSaved = hubProvider.isProductSaved(product['id']!);

    if (isDesktop) {
      return GestureDetector(
        onTap: () => context.push('/product-detail', extra: product),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFF0F0F0)),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  bottomLeft: Radius.circular(12),
                ),
                child: Image.network(
                  product['image']!,
                  width: 140,
                  height: 140,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 140,
                    height: 140,
                    color: const Color(0xFFF9F9F9),
                    child: const Icon(Icons.image_not_supported, color: Colors.grey),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              product['title']!,
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Color(0xFF1E1E1E)),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              hubProvider.toggleSaveProduct(Product(
                                id: product['id']!,
                                title: product['title']!,
                                subtitle: product['subtitle']!,
                                price: product['price']!,
                                delivery: product['delivery']!,
                                unit: product['unit']!,
                                image: product['image']!,
                              ));
                            },
                            child: Icon(
                              isSaved ? Icons.bookmark : Icons.bookmark_border,
                              size: 18,
                              color: isSaved ? const Color(0xFF421D5E) : const Color(0xFF94A3B8),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        product['subtitle']!,
                        style: const TextStyle(fontSize: 11, color: Color(0xFF757575)),
                      ),
                      const Spacer(),
                      Text(
                        product['price']!,
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Color(0xFF1E1E1E)),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.local_shipping_outlined, size: 12, color: Color(0xFF757575)),
                          const SizedBox(width: 4),
                          Text(product['delivery']!, style: const TextStyle(fontSize: 10, color: Color(0xFF757575))),
                          const Spacer(),
                          Text(product['unit'] ?? 'per 50kg bag', style: const TextStyle(fontSize: 10, color: Color(0xFF757575))),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: () {
        context.push('/product-detail', extra: product);
      },
      child: Container(
        height: 120,
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFEEEEEE)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                bottomLeft: Radius.circular(12),
              ),
              child: Image.network(
                product['image']!,
                width: 100,
                height: 120, // Adjusted height to match proportions
                fit: BoxFit.cover,
              ),
            ),
            // Product Details
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            product['title']!,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1E1E1E),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () {
                            hubProvider.toggleSaveProduct(Product(
                              id: product['id']!,
                              title: product['title']!,
                              subtitle: product['subtitle']!,
                              price: product['price']!,
                              delivery: product['delivery']!,
                              unit: product['unit']!,
                              image: product['image']!,
                            ));
                          },
                          child: Icon(
                            isSaved ? Icons.bookmark : Icons.bookmark_border,
                            color: isSaved ? const Color(0xFF3B0B59) : const Color(0xFF757575),
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      product['subtitle']!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF757575),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      product['price']!,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF421D5E),
                      ),
                    ),
                    Row(
                      children: [
                        const Text('🚚', style: TextStyle(fontSize: 12)),
                        const SizedBox(width: 4),
                        Text(
                          product['delivery']!,
                          style: const TextStyle(fontSize: 11, color: Color(0xFF757575)),
                        ),
                        const Spacer(),
                        Text(
                          product['unit'] ?? 'per 50kg bag',
                          style: const TextStyle(fontSize: 11, color: Color(0xFF757575)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }


  void _showOrderDialog(BuildContext context, Map<String, dynamic> product) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          width: 500,
          padding: const EdgeInsets.all(32),
          child: OrderPlacementContent(
            product: Map<String, String>.from(product.map((key, value) => MapEntry(key, value.toString()))),
            isDialog: true,
          ),
        ),
      ),
    );
  }
}
