  import 'package:flutter/material.dart';
  import 'package:intisave/pages/home_page.dart';
  import 'package:intisave/pages/ahorro_compartido.dart';
  import 'package:intisave/pages/billetera_page.dart';
  import 'package:intisave/pages/perfil_page.dart';
  import 'package:intisave/theme/app_colors.dart';

  class NavigationWrapper extends StatefulWidget {
    const NavigationWrapper({super.key});

    @override
    State<NavigationWrapper> createState() => _NavigationWrapperState();
  }

  class _NavigationWrapperState extends State<NavigationWrapper> {
    int _currentIndex = 0;
final List<Widget> _pages = const [
    HomePage(),
    AhorroCompartidoPage(),
    BilleteraPage(),
    PerfilPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: SafeArea(
        child: BottomAppBar(
          color: Colors.white,
          elevation: 10,
          child: SizedBox(
            height: 65, // Altura para íconos + texto
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavIcon(Icons.home, 0, "Inicio"),
                _buildNavIcon(Icons.savings, 1, "Ahorros"),
                _buildNavIcon(Icons.bar_chart, 2, "Billeteras"),
                _buildNavIcon(Icons.person, 3, "Perfil"),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavIcon(IconData icon, int index, String label) {
    final bool isActive = _currentIndex == index;

    return InkWell(
      onTap: () => setState(() => _currentIndex = index),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: isActive ? AppColors.intiGreen : Colors.grey),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: isActive ? AppColors.intiGreen : Colors.grey,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}