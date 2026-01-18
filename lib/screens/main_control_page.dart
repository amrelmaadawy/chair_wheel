import 'package:flutter/material.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'control_page.dart';      // ✅ صفحة التحكم
import 'dashboard_page.dart';    // صفحة البيانات
import 'report_page.dart';       // صفحة التقارير
import 'settings_page.dart';     // صفحة الإعدادات

class MainControlPage extends StatefulWidget {
  const MainControlPage({super.key});

  @override
  MainControlPageState createState() => MainControlPageState();
}

class MainControlPageState extends State<MainControlPage> {
  int _selectedIndex = 0;
  
  // ✅ كل الصفحات مرتبة
  final List<Widget> _pages = [
    const ControlPage(),      // الفهرس 0 - صفحة التحكم
    const DashboardPage(),    // الفهرس 1 - صفحة البيانات
    const ReportPage(),       // الفهرس 2 - التقارير
     const SettingsPage(),     // الفهرس 3 - الإعدادات
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ✅ الصفحة الحالية حسب الفهرس
      body: _pages[_selectedIndex],
      
      // ✅ شريط التنقل السفلي المنحني
      bottomNavigationBar: CurvedNavigationBar(
        backgroundColor: Colors.transparent,
        color: Colors.blue,
        animationDuration: const Duration(milliseconds: 300),
        items: const [
          Icon(Icons.directions_car, size: 30, color: Colors.white),  // التحكم
          Icon(Icons.monitor_heart, size: 30, color: Colors.white),   // البيانات
          Icon(Icons.assessment, size: 30, color: Colors.white),      // التقارير
          Icon(Icons.settings, size: 30, color: Colors.white),        // الإعدادات
        ],
        index: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
    );
  }
}