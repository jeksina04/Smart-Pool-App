import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/presentation/screen/technician/menu/technician_menu_screen.dart';
import 'package:flutter_skeleton/presentation/screen/technician/today_route/widgets/technician_bottom_nav.dart';
import 'package:flutter_skeleton/presentation/service/navigation.dart';

import 'widgets/work_orders_page_body.dart';

/// Technician Screen: "Work orders - Open / Done"
class WorkOrdersScreen extends StatefulWidget {
  final String? customerName;

  const WorkOrdersScreen({
    super.key,
    this.customerName,
  });

  @override
  State<WorkOrdersScreen> createState() => _WorkOrdersScreenState();
}

class _WorkOrdersScreenState extends State<WorkOrdersScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _currentBottomNavIndex = 3; // 'More' tab active

  void _openDrawer() {
    _scaffoldKey.currentState?.openDrawer();
  }

  void _closeDrawer() {
    if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
      _scaffoldKey.currentState?.closeDrawer();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFFF7FAFC),
      drawerEnableOpenDragGesture: true,
      drawer: Drawer(
        width: 290.w,
        child: TechnicianMenuScreen(
          onClose: _closeDrawer,
          onNavigateToTab: (index) {
            _closeDrawer();
            Navigator.of(context).pushNamedAndRemoveUntil(
              Routes.todayRoute,
              (route) => false,
              arguments: index,
            );
          },
        ),
      ),
      bottomNavigationBar: TechnicianBottomNav(
        currentIndex: _currentBottomNavIndex,
        onTap: (index) {
          if (index == 3) {
            setState(() => _currentBottomNavIndex = 3);
          } else {
            Navigator.of(context).pushNamedAndRemoveUntil(
              Routes.todayRoute,
              (route) => false,
              arguments: index,
            );
          }
        },
      ),
      body: SafeArea(
        child: WorkOrdersPageBody(
          onMenuTap: _openDrawer,
          onBack: Navigator.of(context).canPop()
              ? () => Navigator.of(context).pop()
              : null,
          customerName: widget.customerName,
        ),
      ),
    );
  }
}
