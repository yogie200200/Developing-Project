import 'package:flutter/material.dart';
import 'theme/lab_theme.dart';
import 'widgets/app_drawer.dart';
import 'screens/kadar_air/kadar_air_residu_screen.dart';
import 'screens/shrinkage/shrinkage_screen.dart';
import 'screens/blend_slip/blend_slip_screen.dart';

void main() {
  runApp(const CeramiCalcApp());
}

class CeramiCalcApp extends StatelessWidget {
  const CeramiCalcApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CeramiCalc V1',
      debugShowCheckedModeBanner: false,
      theme: LabTheme.themeData(),
      home: const HomeShell(),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  // Pakai List<Widget> biasa (bukan IndexedStack) karena tiap screen
  // independen dan state-nya tidak perlu dipertahankan saat pindah menu.
  // Kalau nanti kamu mau input tidak hilang saat ganti tab, ganti ke IndexedStack.
  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0:
        return const KadarAirResiduScreen();
      case 1:
        return const ShrinkageScreen();
      case 2:
        return const BlendSlipScreen();
      default:
        return const KadarAirResiduScreen();
    }
  }

  static const _titles = ['Kadar Air', 'Shrinkage', 'Blend Slip'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_selectedIndex]),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      drawer: AppDrawer(
        selectedIndex: _selectedIndex,
        onSelect: (i) => setState(() => _selectedIndex = i),
      ),
      body: _buildBody(),
    );
  }
}