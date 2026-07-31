import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/app_provider.dart';
import 'log_screen.dart';
import 'exercises_screen.dart';
import 'history_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  static const _titles = ['LOG', 'EXERCISES', 'HISTORY'];

  static const _screens = [
    LogScreen(),
    ExercisesScreen(),
    HistoryScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Lift Rack',
          style: TextStyle(
            color: AppColors.accent,
            fontSize: 22,
            fontWeight: FontWeight.w900,
            letterSpacing: 3,
          ),
        ),
        actions: [
          // kg / lbs toggle
          GestureDetector(
            onTap: app.toggleUnit,
            child: Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Row(
                children: [
                  _UnitToggleLabel(label: 'KG', active: app.useKg),
                  const SizedBox(width: 6),
                  Container(
                    width: 1,
                    height: 14,
                    color: AppColors.cardBorder,
                  ),
                  const SizedBox(width: 6),
                  _UnitToggleLabel(label: 'LBS', active: !app.useKg),
                ],
              ),
            ),
          ),
          // Settings / re-open wizard
          PopupMenuButton<String>(
            color: AppColors.surfaceVariant,
            icon: const Icon(Icons.more_vert, color: AppColors.textSecondary),
            onSelected: (val) async {
              if (val == 'wizard') {
                await app.resetOnboarding();
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: 'wizard',
                child: Text('Edit Training Program',
                    style: TextStyle(color: AppColors.textPrimary)),
              ),
            ],
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(36),
          child: Container(
            height: 36,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
            alignment: Alignment.centerLeft,
            child: Text(
              _titles[_currentIndex],
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w800,
                letterSpacing: 2.0,
              ),
            ),
          ),
        ),
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.divider, width: 1)),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (i) => setState(() => _currentIndex = i),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.edit_note),
              label: 'Log',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.fitness_center),
              label: 'Exercises',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.history),
              label: 'History',
            ),
          ],
        ),
      ),
    );
  }
}

class _UnitToggleLabel extends StatelessWidget {
  final String label;
  final bool active;

  const _UnitToggleLabel({required this.label, required this.active});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        color: active ? AppColors.accent : AppColors.textMuted,
        fontSize: 11,
        fontWeight: active ? FontWeight.w800 : FontWeight.w500,
        letterSpacing: 1.0,
      ),
    );
  }
}
