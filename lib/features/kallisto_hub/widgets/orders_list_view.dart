import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/models/order_model.dart';
import '../providers/hub_provider.dart';

class OrdersListView extends StatefulWidget {
  const OrdersListView({super.key});

  @override
  State<OrdersListView> createState() => _OrdersListViewState();
}

class _OrdersListViewState extends State<OrdersListView> {
  String _selectedSubTab = 'Active Orders';

  @override
  Widget build(BuildContext context) {
    final hubProvider = Provider.of<HubProvider>(context);
    final orders = _selectedSubTab == 'Active Orders' 
        ? hubProvider.activeOrders 
        : hubProvider.completedOrders;
    
    final isDesktop = MediaQuery.of(context).size.width >= 1100;

    return Column(
      children: [
        _buildSubTabs(isDesktop),
        const SizedBox(height: 24),
        if (isDesktop)
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 24),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 24,
              mainAxisSpacing: 24,
              mainAxisExtent: 320,
            ),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              return _buildOrderCard(orders[index], true);
            },
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              return _buildOrderCard(orders[index], false);
            },
          ),
      ],
    );
  }

  Widget _buildSubTabs(bool isDesktop) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 24.0 : 16.0),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9).withOpacity(0.5),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Expanded(child: _subTabItem('Active Orders')),
            Expanded(child: _subTabItem('Completed Orders')),
          ],
        ),
      ),
    );
  }

  Widget _subTabItem(String label) {
    final isSelected = _selectedSubTab == label;
    return GestureDetector(
      onTap: () => setState(() => _selectedSubTab = label),
      child: Container(
        margin: const EdgeInsets.all(4),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          boxShadow: isSelected
              ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))]
              : null,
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

  Widget _buildOrderCard(HubOrder order, bool isDesktop) {
    final isDelivered = order.status == 'Delivered';
    
    return Container(
      margin: EdgeInsets.only(bottom: isDesktop ? 0 : 16),
      padding: EdgeInsets.all(isDesktop ? 24 : 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                order.id,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF94A3B8),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isDelivered ? const Color(0xFFFCF5FF) : const Color(0xFFFEF7ED),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  order.status,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: isDelivered ? const Color(0xFF421D5E) : const Color(0xFFEA580C),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            order.projectName,
            style: TextStyle(
              fontSize: isDesktop ? 18 : 16,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF1E1E1E),
            ),
          ),
          const SizedBox(height: 20),
          _buildInfoRow('Order Date :', order.orderDate, isDesktop),
          const SizedBox(height: 10),
          _buildInfoRow(isDelivered ? 'Order Received :' : 'Expected Date :', order.expectedDate, isDesktop),
          const SizedBox(height: 10),
          _buildInfoRow('Total Amount:', order.totalAmount, isDesktop, isBold: true),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.arrow_drop_down, color: Color(0xFF1E1E1E), size: 20),
              const SizedBox(width: 4),
              Text(
                '${order.itemCount} Items',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1E1E1E),
                ),
              ),
            ],
          ),
          if (isDesktop) const Spacer() else const SizedBox(height: 20),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Manual Booking',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF94A3B8),
                ),
              ),
              if (!isDelivered)
                GestureDetector(
                  onTap: () {},
                  child: const Text(
                    'Track Order',
                    style: TextStyle(
                      color: Color(0xFF421D5E),
                      fontWeight: FontWeight.w900,
                      fontSize: 13,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, bool isDesktop, {bool isBold = false}) {
    return Row(
      children: [
        SizedBox(
          width: isDesktop ? 140 : 120,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Color(0xFF64748B),
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isBold ? FontWeight.w900 : FontWeight.w700,
            color: isBold ? const Color(0xFF1E1E1E) : const Color(0xFF1E1E1E),
          ),
        ),
      ],
    );
  }
}
