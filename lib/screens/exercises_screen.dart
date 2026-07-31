import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../theme/app_theme.dart';
import '../models/exercise.dart';
import '../models/workout_session.dart';
import '../providers/app_provider.dart';
import '../widgets/muscle_group_chip.dart';

class ExercisesScreen extends StatefulWidget {
  const ExercisesScreen({super.key});

  @override
  State<ExercisesScreen> createState() => _ExercisesScreenState();
}

class _ExercisesScreenState extends State<ExercisesScreen> {
  String? _expandedMuscle;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final exsByMuscle = app.exercisesByMuscle;
    final latestByExercise = app.latestSessionByExercise;
    final muscles = MuscleGroup.all
        .where((m) => exsByMuscle.containsKey(m))
        .toList();

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${app.exercises.length} EXERCISES',
                  style: AppTheme.sectionHeader,
                ),
                GestureDetector(
                  onTap: () => _showAddExerciseSheet(context, app),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.add, color: Colors.white, size: 14),
                        SizedBox(width: 4),
                        Text(
                          'CUSTOM',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, i) {
              final muscle = muscles[i];
              final exercises = exsByMuscle[muscle] ?? [];
              final isExpanded = _expandedMuscle == muscle;
              return _buildMuscleCategory(context, app, muscle, exercises,
                  isExpanded, latestByExercise);
            },
            childCount: muscles.length,
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 32)),
      ],
    );
  }

  Widget _buildMuscleCategory(
      BuildContext context,
      AppProvider app,
      String muscle,
      List<Exercise> exercises,
      bool isExpanded,
      Map<String, WorkoutSession> latestByExercise) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => setState(() {
              _expandedMuscle = isExpanded ? null : muscle;
            }),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: isExpanded
                    ? const BorderRadius.vertical(top: Radius.circular(12))
                    : BorderRadius.circular(12),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          muscle.toUpperCase(),
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.0,
                          ),
                        ),
                        Text(
                          '${exercises.length} exercises',
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AnimatedRotation(
                    turns: isExpanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: const Icon(Icons.keyboard_arrow_down,
                        color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded)
            Container(
              decoration: const BoxDecoration(
                color: AppColors.surface,
                borderRadius:
                    BorderRadius.vertical(bottom: Radius.circular(12)),
                border: Border(
                  left: BorderSide(color: AppColors.cardBorder),
                  right: BorderSide(color: AppColors.cardBorder),
                  bottom: BorderSide(color: AppColors.cardBorder),
                ),
              ),
              child: Column(
                children: exercises
                    .map((ex) => _buildExerciseTile(
                        context, app, ex, latestByExercise))
                    .toList(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildExerciseTile(BuildContext context, AppProvider app,
      Exercise exercise, Map<String, WorkoutSession> latestByExercise) {
    // Find the top set from the most recent session
    final topSet = latestByExercise[exercise.id]?.topSet;

    return InkWell(
      onTap: () => _openExerciseDetail(context, app, exercise),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: AppColors.divider, width: 1),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        exercise.name,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      if (exercise.isCustom) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 5, vertical: 1),
                          decoration: BoxDecoration(
                            color: AppColors.accent.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(3),
                          ),
                          child: const Text(
                            'CUSTOM',
                            style: TextStyle(
                              color: AppColors.accent,
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (topSet != null)
                    Text(
                      '${app.formatWeight(topSet.weight)}${app.unitLabel} × ${topSet.reps}',
                      style: AppTheme.mono(
                        color: AppColors.textMuted,
                        fontSize: 12,
                      ),
                    )
                  else
                    const Text(
                      'No sessions yet',
                      style: TextStyle(
                          color: AppColors.textMuted, fontSize: 12),
                    ),
                ],
              ),
            ),
            if (exercise.isCustom)
              GestureDetector(
                onTap: () => _confirmDeleteExercise(context, app, exercise),
                child: const Padding(
                  padding: EdgeInsets.all(8),
                  child: Icon(Icons.delete_outline,
                      color: AppColors.textMuted, size: 18),
                ),
              ),
            const Icon(Icons.chevron_right,
                color: AppColors.textMuted, size: 18),
          ],
        ),
      ),
    );
  }

  void _openExerciseDetail(
      BuildContext context, AppProvider app, Exercise exercise) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: app,
          child: ExerciseDetailScreen(exercise: exercise),
        ),
      ),
    );
  }

  void _showAddExerciseSheet(BuildContext context, AppProvider app) {
    final nameCtrl = TextEditingController();
    String selectedMuscle = MuscleGroup.chest;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final insets = MediaQuery.of(ctx).viewInsets;
          return Container(
            padding: EdgeInsets.only(bottom: insets.bottom + 24),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              borderRadius:
                  BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.cardBorder,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'ADD CUSTOM EXERCISE',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: nameCtrl,
                    autofocus: true,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration:
                        const InputDecoration(labelText: 'Exercise Name'),
                  ),
                  const SizedBox(height: 16),
                  const Text('MUSCLE GROUP', style: TextStyle(
                    color: AppColors.textMuted, fontSize: 11,
                    fontWeight: FontWeight.w700, letterSpacing: 1.2,
                  )),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: MuscleGroup.all.map((m) {
                      return MuscleGroupChip(
                        label: m,
                        selected: selectedMuscle == m,
                        onTap: () => setModalState(
                            () => selectedMuscle = m),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (nameCtrl.text.trim().isEmpty) return;
                        await app.addCustomExercise(
                            nameCtrl.text.trim(), selectedMuscle);
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                      child: const Text('ADD EXERCISE'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _confirmDeleteExercise(
      BuildContext context, AppProvider app, Exercise exercise) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Delete Exercise?'),
        content: Text(
          'Remove "${exercise.name}" from your library?',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await app.deleteCustomExercise(exercise.id);
            },
            child: const Text('DELETE',
                style: TextStyle(color: AppColors.accent)),
          ),
        ],
      ),
    );
  }
}

// ----- EXERCISE DETAIL SCREEN -----

class ExerciseDetailScreen extends StatefulWidget {
  final Exercise exercise;
  const ExerciseDetailScreen({super.key, required this.exercise});

  @override
  State<ExerciseDetailScreen> createState() => _ExerciseDetailScreenState();
}

class _ExerciseDetailScreenState extends State<ExerciseDetailScreen> {
  List<WorkoutSession> _sessions = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final app = context.read<AppProvider>();
    final sessions =
        await app.getExerciseSessions(widget.exercise.id);
    if (mounted) {
      setState(() {
        _sessions = sessions.take(8).toList().reversed.toList();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(widget.exercise.name.toUpperCase()),
        titleTextStyle: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.5,
        ),
        leading: const BackButton(color: AppColors.accent),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.accent))
          : _buildBody(app),
    );
  }

  Widget _buildBody(AppProvider app) {
    if (_sessions.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
             Icon(Icons.bar_chart,
                size: 56, color: AppColors.textMuted),
             SizedBox(height: 16),
             Text(
              'No history yet.',
              style: TextStyle(
                  color: AppColors.textSecondary, fontSize: 18,
                  fontWeight: FontWeight.w700),
            ),
             SizedBox(height: 8),
             Text(
              'Log some sessions to see\nyour progress here.',
              textAlign: TextAlign.center,
              style:
                  TextStyle(color: AppColors.textMuted, fontSize: 14),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${widget.exercise.muscleGroup.toUpperCase()} · TOP SET PROGRESS',
            style: AppTheme.sectionHeader,
          ),
          const SizedBox(height: 16),
          _buildChart(app),
          const SizedBox(height: 24),
          Text('RECENT SESSIONS', style: AppTheme.sectionHeader),
          const SizedBox(height: 12),
          ..._sessions.reversed.map((s) => _buildSessionCard(app, s)),
        ],
      ),
    );
  }

  Widget _buildChart(AppProvider app) {
    final maxW = _sessions
        .map((s) => s.maxWeight)
        .fold(0.0, (a, b) => a > b ? a : b);

    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: BarChart(
        BarChartData(
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final i = value.toInt();
                  if (i < 0 || i >= _sessions.length) {
                    return const SizedBox.shrink();
                  }
                  return Text(
                    '${i + 1}',
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 10,
                    ),
                  );
                },
              ),
            ),
          ),
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                final w = app.formatWeight(rod.toY);
                return BarTooltipItem(
                  '$w${app.unitLabel}',
                  AppTheme.mono(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                );
              },
            ),
          ),
          barGroups: _sessions.asMap().entries.map((e) {
            final w = app.convertWeight(e.value.maxWeight);
            return BarChartGroupData(
              x: e.key,
              barRods: [
                BarChartRodData(
                  toY: w,
                  color: AppColors.accent,
                  width: 18,
                  borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(4)),
                  backDrawRodData: BackgroundBarChartRodData(
                    show: true,
                    toY: app.convertWeight(maxW) * 1.1,
                    color: AppColors.surfaceVariant,
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildSessionCard(AppProvider app, WorkoutSession session) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _formatDate(session.date),
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  session.sets.map((s) {
                    final w = app.formatWeight(s.weight);
                    return '$w${app.unitLabel} × ${s.reps}';
                  }).join('  ·  '),
                  style: AppTheme.mono(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text(
                'TOP',
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
              ),
              Text(
                '${app.formatWeight(session.maxWeight)}${app.unitLabel}',
                style: AppTheme.mono(
                  color: AppColors.accent,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final sessionDay = DateTime(date.year, date.month, date.day);
    final diff = today.difference(sessionDay).inDays;
    if (diff == 0) return 'TODAY';
    if (diff == 1) return 'YESTERDAY';
    return '${date.day} ${_months[date.month - 1]} ${date.year}';
  }

  static const _months = [
    'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
    'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'
  ];
}
