import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/auth_provider.dart';
import 'app_drawer.dart';
import 'labour_contractor_drawer.dart';

/// Returns the correct drawer for the authenticated user's role.
///
/// Usage:  `drawer: RoleDrawer.of(context, activeItem: 'Projects')`
/// Sidebar: `RoleDrawer.sidebar(context, activeItem: 'Projects')`
class RoleDrawer {
  RoleDrawer._();

  static bool _isLabourContractor(BuildContext context) {
    final role = context.read<AuthProvider>().user?.role ?? '';
    return role == 'LABOUR_CONTRACTOR' || role == 'sp_contractor';
  }

  static String _homeRoute(BuildContext context) {
    final role = context.read<AuthProvider>().user?.role ?? '';
    if (role == 'FIRM' || role == 'sp_organisation') return '/firm-home';
    if (role == 'LABOUR_CONTRACTOR' || role == 'sp_contractor') return '/labour-contractor-home';
    return '/individual-home';
  }

  /// Mobile drawer (hamburger menu)
  static Widget of(BuildContext context, {required String activeItem}) {
    if (_isLabourContractor(context)) {
      return LabourContractorDrawer(
        activeItem: activeItem,
        homeRoute: _homeRoute(context),
      );
    }
    return AppDrawer(
      activeItem: activeItem,
      homeRoute: _homeRoute(context),
    );
  }

  /// Desktop persistent sidebar
  static Widget sidebar(BuildContext context, {required String activeItem}) {
    if (_isLabourContractor(context)) {
      return LabourContractorDrawer(
        activeItem: activeItem,
        homeRoute: _homeRoute(context),
        isSidebar: true,
      );
    }
    return AppDrawer(
      activeItem: activeItem,
      homeRoute: _homeRoute(context),
      isSidebar: true,
    );
  }
}
