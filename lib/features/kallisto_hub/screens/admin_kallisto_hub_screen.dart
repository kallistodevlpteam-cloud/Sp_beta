import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../home/widgets/admin_sidebar.dart';
import '../widgets/add_supplier_dialog.dart';
import '../providers/supplier_provider.dart';
import '../../../core/models/supplier_model.dart';
import 'admin_supplier_detail_screen.dart';
import '../../../core/widgets/app_top_bar.dart';

class AdminKallistoHubScreen extends StatefulWidget {
  const AdminKallistoHubScreen({super.key});

  @override
  State<AdminKallistoHubScreen> createState() => _AdminKallistoHubScreenState();
}

class _AdminKallistoHubScreenState extends State<AdminKallistoHubScreen> {
  String selectedType = 'All';
  int currentPage = 1;
  int itemsPerPage = 10;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  bool _showSuccessMessage = false;
  Timer? _successTimer;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    // Fetch suppliers after first frame so provider is available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SupplierProvider>().fetchSuppliers();
    });
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text.toLowerCase();
      currentPage = 1;
    });
  }


  List<Supplier> _filteredSuppliers(List<Supplier> all) {
    List<Supplier> filtered = all;
    if (selectedType != 'All') {
      filtered = filtered.where((s) => s.primaryType == selectedType).toList();
    }
    if (_searchQuery.isNotEmpty) {
      filtered = filtered
          .where((s) => s.brandName.toLowerCase().contains(_searchQuery))
          .toList();
    }
    return filtered;
  }

  List<Supplier> _paginatedSuppliers(List<Supplier> filtered) {
    final startIndex = (currentPage - 1) * itemsPerPage;
    if (startIndex >= filtered.length) return [];
    final endIndex = startIndex + itemsPerPage;
    return filtered.sublist(
        startIndex, endIndex > filtered.length ? filtered.length : endIndex);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isDesktop = constraints.maxWidth > 1100;

        return Scaffold(
          backgroundColor: const Color(0xFFFAFAFA),
          body: Row(
            children: [
              if (isDesktop) AdminSidebar(activeItem: 'Kallisto Hub', isSidebar: true),
              Expanded(
                child: Consumer<SupplierProvider>(
                  builder: (context, supplierProvider, _) {
                    final filtered = _filteredSuppliers(supplierProvider.suppliers);
                    final paginated = _paginatedSuppliers(filtered);

                    return Stack(
                      children: [
                        Column(
                          children: [
                            AppTopBar(location: 'Kochi, Kerala', isDesktop: isDesktop),
                            Expanded(
                              child: supplierProvider.isLoading
                                  ? const Center(child: CircularProgressIndicator(color: Color(0xFF421D5E)))
                                  : supplierProvider.status == SupplierStatus.error
                                      ? _buildErrorState(supplierProvider)
                                      : SingleChildScrollView(
                                          padding: EdgeInsets.all(isDesktop ? 40 : 20),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              _buildTitle(),
                                              const SizedBox(height: 32),
                                              _buildSearchAndFilters(),
                                              const SizedBox(height: 24),
                                              _buildCategories(),
                                              const SizedBox(height: 24),
                                              _buildTable(paginated),
                                              const SizedBox(height: 24),
                                              _buildPagination(filtered.length),
                                            ],
                                          ),
                                        ),
                            ),
                          ],
                        ),
                        AnimatedPositioned(
                          duration: const Duration(milliseconds: 600),
                          curve: Curves.easeOutBack,
                          top: _showSuccessMessage ? 24 : -100,
                          left: 24,
                          right: 24,
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 1100),
                              child: _buildSuccessMessage(),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildErrorState(SupplierProvider provider) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.wifi_off_outlined, size: 48, color: Color(0xFF94A3B8)),
          const SizedBox(height: 16),
          Text(
            provider.errorMessage ?? 'Failed to load suppliers',
            style: const TextStyle(fontSize: 15, color: Color(0xFF64748B)),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => provider.fetchSuppliers(),
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('Retry'),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF421D5E), foregroundColor: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessMessage() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF9480A1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            child: const Icon(Icons.check, size: 14, color: Color(0xFF9480A1)),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Text(
              'Supplier Created Successfully',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14, fontFamily: 'Manrope'),
            ),
          ),
          IconButton(
            onPressed: () => setState(() => _showSuccessMessage = false),
            icon: const Icon(Icons.close, size: 18, color: Colors.white),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  Widget _buildTitle() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Kallisto Hub',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Color(0xFF1E293B), fontFamily: 'Manrope'),
        ),
        SizedBox(height: 4),
        Text(
          'Manage and onboard materials, brands, and suppliers efficiently',
          style: TextStyle(fontSize: 14, color: Color(0xFF64748B), fontFamily: 'Manrope'),
        ),
      ],
    );
  }

  Widget _buildSearchAndFilters() {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                const Icon(Icons.search, color: Color(0xFF64748B), size: 18),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      hintText: 'Search Supplier...',
                      hintStyle: TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: const Icon(Icons.tune, size: 16, color: Color(0xFF64748B)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),
        ElevatedButton.icon(
          onPressed: () async {
            // Dialog closes immediately and returns the payload
            final payload = await showDialog<Map<String, dynamic>>(
              context: context,
              builder: (context) => const AddSupplierDialog(),
            );

            if (payload == null || !mounted) return;

            // Call API after dialog has already closed
            final success = await context.read<SupplierProvider>().addSupplier(payload);

            if (!mounted) return;

            if (success) {
              setState(() {
                _showSuccessMessage = true;
                _successTimer?.cancel();
                _successTimer = Timer(const Duration(seconds: 4), () {
                  if (mounted) setState(() => _showSuccessMessage = false);
                });
              });
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    context.read<SupplierProvider>().errorMessage ?? 'Failed to add supplier',
                  ),
                  backgroundColor: const Color(0xFFB91C1C),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              );
            }
          },
          icon: const Icon(Icons.add, size: 18, color: Colors.white),
          label: const Text('Add Supplier', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1A1A1A),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
      ],
    );
  }

  Widget _buildCategories() {
    final List<String> categories = ['All', 'Cement', 'Iron', 'Aggregates'];
    return Row(
      children: categories.map((cat) {
        final bool isSelected = selectedType == cat;
        return Padding(
          padding: const EdgeInsets.only(right: 12),
          child: ChoiceChip(
            label: Text(cat),
            selected: isSelected,
            onSelected: (val) {
              if (val) setState(() {
                selectedType = cat;
                currentPage = 1;
              });
            },
            selectedColor: const Color(0xFF421D5E).withOpacity(0.1),
            labelStyle: TextStyle(
              color: isSelected ? const Color(0xFF421D5E) : const Color(0xFF64748B),
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            ),
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            side: BorderSide(color: isSelected ? const Color(0xFF421D5E) : const Color(0xFFE2E8F0)),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTable(List<Supplier> suppliers) {
    if (suppliers.isEmpty) {
      return Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.all(48),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: const Text('No suppliers found.', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 14)),
      );
    }
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          _buildTableHeader(),
          ...suppliers.asMap().entries.map((e) => _buildTableRow(e.key + 1, e.value)),
        ],
      ),
    );
  }

  Widget _buildTableHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: const BoxDecoration(
        color: Color(0xFFFCF9FF),
        borderRadius: BorderRadius.only(topLeft: Radius.circular(12), topRight: Radius.circular(12)),
      ),
      child: Row(
        children: [
          _headerText('SI NO.', 80),
          _headerText('BRAND NAME', 280),
          _headerText('TYPE', 150, align: TextAlign.center),
          const SizedBox(width: 100),
          _headerText('ZONE', 400),
          const Spacer(),
          _headerText('ACTIONS', 80, align: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildTableRow(int index, Supplier supplier) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: const BoxDecoration(border: Border(top: BorderSide(color: Color(0xFFF1F5F9)))),
      child: Row(
        children: [
          _rowText('$index', 80),
          _rowText(supplier.brandName, 280, isBold: true),
          SizedBox(width: 150, child: Center(child: _typeTag(supplier.primaryType))),
          const SizedBox(width: 100),
          SizedBox(
            width: 400,
            child: _zoneInfo(supplier.mainZone, supplier.extraZoneCount),
          ),
          const Spacer(),
          SizedBox(
            width: 80,
            child: InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AdminSupplierDetailScreen(supplier: supplier),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(4),
              child: const Center(
                child: Icon(Icons.visibility_outlined, size: 20, color: Color(0xFF94A3B8)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _headerText(String text, double width, {TextAlign align = TextAlign.left}) {
    return SizedBox(
      width: width,
      child: Text(
        text,
        textAlign: align,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF421D5E), letterSpacing: 0.5),
      ),
    );
  }

  Widget _rowText(String text, double width, {bool isBold = false}) {
    return SizedBox(
      width: width,
      child: Text(
        text,
        style: TextStyle(fontSize: 14, fontWeight: isBold ? FontWeight.w700 : FontWeight.w500, color: const Color(0xFF1E293B)),
      ),
    );
  }

  Widget _typeTag(String type) {
    Color bgColor;
    Color textColor;
    if (type == 'Cement') {
      bgColor = const Color(0xFFEEF2FF);
      textColor = const Color(0xFF4F46E5);
    } else if (type == 'Iron') {
      bgColor = const Color(0xFFECFEFF);
      textColor = const Color(0xFF0891B2);
    } else {
      bgColor = const Color(0xFFFFF7ED);
      textColor = const Color(0xFFEA580C);
    }

    return Container(
      width: 100,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(20)),
      alignment: Alignment.center,
      child: Text(
        type,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: textColor, fontFamily: 'Manrope'),
      ),
    );
  }

  Widget _zoneInfo(String name, int extra) {
    return Row(
      children: [
        const Icon(Icons.pin_drop_outlined, size: 16, color: Color(0xFFB91C1C)),
        const SizedBox(width: 8),
        Text(name, style: const TextStyle(fontSize: 14, color: Color(0xFF1E293B))),
        if (extra > 0) ...[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(4)),
            child: Text('+$extra', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF421D5E))),
          ),
        ],
      ],
    );
  }

  Widget _buildPagination(int totalItems) {
    if (totalItems == 0) return const SizedBox();

    final int maxPage = (totalItems / itemsPerPage).ceil();
    final int startItem = (currentPage - 1) * itemsPerPage + 1;
    final int endItem = currentPage * itemsPerPage > totalItems ? totalItems : currentPage * itemsPerPage;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            const Text('Items per page:', style: TextStyle(fontSize: 13, color: Color(0xFF64748B))),
            const SizedBox(width: 8),
            DropdownButton<int>(
              value: itemsPerPage,
              items: [10, 20, 50].map((v) => DropdownMenuItem(value: v, child: Text('$v'))).toList(),
              onChanged: (v) {
                if (v != null) {
                  setState(() {
                    itemsPerPage = v;
                    currentPage = 1;
                  });
                }
              },
              underline: const SizedBox(),
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF1E293B)),
            ),
          ],
        ),
        Row(
          children: [
            Text('$startItem - $endItem of $totalItems', style: const TextStyle(fontSize: 13, color: Color(0xFF64748B))),
            const SizedBox(width: 16),
            IconButton(
              icon: const Icon(Icons.keyboard_double_arrow_left, size: 18),
              onPressed: currentPage > 1 ? () => setState(() => currentPage = 1) : null,
              color: currentPage > 1 ? const Color(0xFF1E293B) : const Color(0xFF94A3B8),
            ),
            IconButton(
              icon: const Icon(Icons.keyboard_arrow_left, size: 18),
              onPressed: currentPage > 1 ? () => setState(() => currentPage--) : null,
              color: currentPage > 1 ? const Color(0xFF1E293B) : const Color(0xFF94A3B8),
            ),
            IconButton(
              icon: const Icon(Icons.keyboard_arrow_right, size: 18),
              onPressed: currentPage < maxPage ? () => setState(() => currentPage++) : null,
              color: currentPage < maxPage ? const Color(0xFF1E293B) : const Color(0xFF94A3B8),
            ),
            IconButton(
              icon: const Icon(Icons.keyboard_double_arrow_right, size: 18),
              onPressed: currentPage < maxPage ? () => setState(() => currentPage = maxPage) : null,
              color: currentPage < maxPage ? const Color(0xFF1E293B) : const Color(0xFF94A3B8),
            ),
          ],
        ),
      ],
    );
  }
}
