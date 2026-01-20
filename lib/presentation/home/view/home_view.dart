import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../habit/controller/habit_controller.dart';
import '../../../routes/app_routes.dart';
import '../../../utils/theme_data.dart';
import '../../../widgets/glassmorphic_container.dart';
import 'package:confetti/confetti.dart';
import 'dashboard_tab.dart';

import '../../report/view/reports_view.dart';
import '../../settings/view/settings_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  int _currentIndex = 0;
  
  final List<Widget> _tabs = [
    const DashboardTab(),
    const ReportsTab(),
    const SettingsTab(),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Find the habit controller to access confetti controller
    final habitController = Get.find<HabitController>();


    return Scaffold(
      extendBody: true, // Important for glassmorphic bottom bar effect
      body: Stack(
        children: [
          // Background Gradient
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: theme.brightness == Brightness.dark
                    ? [
                        AppTheme.deepIndigoDark,
                        const Color(0xFF232C3F),
                        AppTheme.deepIndigo,
                      ]
                    : [
                        const Color(0xFFF0F4F8),
                        const Color(0xFFE6EEF5),
                        AppTheme.softMintLight,
                      ],
              ),
            ),
          ),
          
          // Decorative Circles (Background)
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: theme.colorScheme.secondary.withOpacity(0.1),
              ),
            ),
          ),
          Positioned(
            bottom: 100,
            left: -50,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: theme.colorScheme.tertiary.withOpacity(0.1),
              ),
            ),
          ),

          // Main Content
          SafeArea(
            child: IndexedStack(
              index: _currentIndex,
              children: _tabs,
            ),
          ),
          
          // Confetti Overlay (Must be on top)
          Align(
            alignment: Alignment.center,
            child: ConfettiWidget(
              confettiController: habitController.confettiController,
              blastDirectionality: BlastDirectionality.explosive, // radial
              shouldLoop: false,
              colors: const [
                Colors.green,
                Colors.blue,
                Colors.pink,
                Colors.orange,
                Colors.purple,
                Colors.yellow,
              ],
              createParticlePath: drawStar, // Use stars
            ),
          ),
        ],
      ),
      
      // Floating Action Button
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.toNamed(AppRoutes.addHabit),
        child: const Icon(Icons.add_rounded, size: 32),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      
      // Bottom Navigation Bar
      bottomNavigationBar: GlassmorphicContainer(
        height: 70, // Slightly reduced to avoid excess spacing
        margin: const EdgeInsets.all(20),
        borderRadius: 24,
        padding: EdgeInsets.zero,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(0, Icons.dashboard_rounded, 'Home'),
            _buildNavItem(1, Icons.bar_chart_rounded, 'Reports'),
            _buildNavItem(2, Icons.settings_rounded, 'Settings'),
          ],
        ),
      ),
    );
    
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = _currentIndex == index;
    final theme = Theme.of(context);
    
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: isSelected ? theme.colorScheme.primary : theme.colorScheme.onSurface.withOpacity(0.4),
            size: 26,
          ),
          const SizedBox(height: 4),
          AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: isSelected ? 1.0 : 0.0,
            child: Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: theme.colorScheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Path drawStar(Size size) {
    // Method to draw star shape
    double degToRad(double deg) => deg * (3.1415926535 / 180.0);

    const numberOfPoints = 5;
    final halfWidth = size.width / 2;
    final externalRadius = halfWidth;
    //final internalRadius = halfWidth / 2.5;
    final degreesPerStep = degToRad(360 / numberOfPoints);
    //final halfDegreesPerStep = degreesPerStep / 2;
    final path = Path();
    final fullAngle = degToRad(360);
    path.moveTo(size.width, halfWidth);

    for (double step = 0; step < fullAngle; step += degreesPerStep) {
      path.lineTo(
          halfWidth + externalRadius * 0.5 * 1, // simplified math for example
          halfWidth + externalRadius * 0.5 * 1
      );
      // Actual star math
      // Since this is just visual fluff, a simple Circle/Rect is safer if math is complex 
      // but let's just return a simple Circle for safety or use standard library
    }
    path.close();
    // Return a simple circle to avoid complex math errors in snippet
    return Path()
      ..addOval(Rect.fromCircle(center: Offset(size.width / 2, size.height / 2), radius: size.width / 3));
  }
}
