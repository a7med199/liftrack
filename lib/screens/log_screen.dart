import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/exercise.dart';
import '../models/workout_session.dart';
import '../models/program.dart';
import '../providers/app_provider.dart';
import '../widgets/plate_button.dart';
import '../widgets/set_pill.dart';
import '../widgets/muscle_group_chip.dart';

class LogScreen extends StatefulWidget {
  const LogScreen({super.key});

  @override
  State<LogScreen> createState() => _LogScreenState();
}

class _LogScreenState extends State<LogScreen> {
  int? _selectedDayIndex;
  String? _selectedMuscleFilter;
  bool _browseAll = false;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final program = app.program;

    if (program != null && !_browseAll) {
      return _buildProgramView(app, program);
    }
    return _buildBrowseView(app);
  }

  // -------------------- PROGRAM VIEW --------------------

  Widget _buildProgramView(AppProvider app, UserProgram program) {
    final days = program.days;
    final selDay = _selectedDayIndex ?? 0;
    final day = days[selDay.clamp(0, days.length - 1)];
    final muscles = day.muscleGroups;

    // Get exercise objects for this day
    final Map<String, List<Exercise>> exercisesByMuscle = {};
    for (final muscle in muscles) {
      final ids = day.exerciseIdsByMuscle[muscle] ?? [];
      exercisesByMuscle[muscle] = ids
          .map((id) => app.exerciseById(id))
          .whereType<Exercise>()
          .toList();
    }

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Day chips
              SizedBox(
                height: 52,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  itemCount: days.length + 1,
                  itemBuilder: (context, i) {
                    if (i == days.length) {
                      return Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: GestureDetector(
                          onTap: () => setState(() => _browseAll = true),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceVariant,
                              borderRadius: BorderRadius.circular(8),
                              border:
                                  Border.all(color: AppColors.cardBorder),
                            ),
                            child: const Text(
                              'BROWSE ALL',
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ),
                        ),
                      );
                    }
                    final d = days[i];
                    final isSelected =
                        (_selectedDayIndex ?? 0) == i;
                    return Padding(
                      padding: EdgeInsets.only(
                          left: i == 0 ? 16 : 6, right: 0),
                      child: GestureDetector(
                        onTap: () =>
                            setState(() => _selectedDayIndex = i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.accent
                                : AppColors.surface,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.accent
                                  : AppColors.cardBorder,
                            ),
                          ),
                          child: Text(
                            'D${d.dayNumber} · ${d.dayType}'.toUpperCase(),
                            style: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.textSecondary,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, mi) {
              final muscle = muscles[mi];
              final exs = exercisesByMuscle[muscle] ?? [];
              return _buildMuscleSection(app, muscle, exs);
            },
            childCount: muscles.length,
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 32)),
      ],
    );
  }

  // -------------------- BROWSE VIEW --------------------

  Widget _buildBrowseView(AppProvider app) {
    final exsByMuscle = app.exercisesByMuscle;
    final muscles = MuscleGroup.all
        .where((m) => exsByMuscle.containsKey(m))
        .toList();

    List<Exercise> displayExercises;
    if (_searchQuery.isNotEmpty) {
      displayExercises = app.exercises
          .where((e) =>
              e.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              e.muscleGroup
                  .toLowerCase()
                  .contains(_searchQuery.toLowerCase()))
          .toList();
    } else if (_selectedMuscleFilter != null) {
      displayExercises =
          exsByMuscle[_selectedMuscleFilter] ?? [];
    } else {
      displayExercises = [];
    }

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  children: [
                    if (app.program != null)
                      GestureDetector(
                        onTap: () =>
                            setState(() => _browseAll = false),
                        child: const Row(
                          children: [
                            Icon(Icons.arrow_back_ios,
                                size: 14, color: AppColors.accent),
                            Text(
                              'MY PROGRAM',
                              style: TextStyle(
                                color: AppColors.accent,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.0,
                              ),
                            ),
                            SizedBox(width: 12),
                          ],
                        ),
                      ),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        onChanged: (v) =>
                            setState(() => _searchQuery = v),
                        style: const TextStyle(
                            color: AppColors.textPrimary),
                        decoration: InputDecoration(
                          hintText: 'Search exercises...',
                          prefixIcon: const Icon(Icons.search,
                              color: AppColors.textMuted, size: 20),
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 10),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? GestureDetector(
                                  onTap: () {
                                    _searchController.clear();
                                    setState(() => _searchQuery = '');
                                  },
                                  child: const Icon(Icons.close,
                                      color: AppColors.textMuted,
                                      size: 18),
                                )
                              : null,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (_searchQuery.isEmpty) ...[
                SizedBox(
                  height: 44,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: muscles.length,
                    itemBuilder: (context, i) {
                      final m = muscles[i];
                      return Padding(
                        padding: const EdgeInsets.only(left: 4),
                        child: MuscleGroupChip(
                          label: m,
                          selected: _selectedMuscleFilter == m,
                          onTap: () => setState(() {
                            _selectedMuscleFilter =
                                _selectedMuscleFilter == m ? null : m;
                          }),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ],
          ),
        ),
        if (displayExercises.isNotEmpty)
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, i) {
                final ex = displayExercises[i];
                return _buildExerciseRowTile(app, ex);
              },
              childCount: displayExercises.length,
            ),
          )
        else
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.fitness_center,
                      size: 48, color: AppColors.textMuted),
                  const SizedBox(height: 16),
                  Text(
                    _searchQuery.isNotEmpty
                        ? 'No exercises found.'
                        : 'Select a muscle group\nor search by name.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 15),
                  ),
                ],
              ),
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 32)),
      ],
    );
  }

  // -------------------- SHARED EXERCISE TILE --------------------

  Widget _buildExerciseRowTile(AppProvider app, Exercise ex) {
    return InkWell(
      onTap: () => _openLogCard(context, app, ex),
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.fitness_center,
                  color: AppColors.accent, size: 18),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(ex.name,
                      style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 14)),
                  Text(ex.muscleGroup,
                      style: const TextStyle(
                          color: AppColors.textMuted, fontSize: 12)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right,
                color: AppColors.textMuted, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildMuscleSection(
      AppProvider app, String muscle, List<Exercise> exercises) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(muscle.toUpperCase(), style: AppTheme.sectionHeader),
          ),
          ...exercises.map((ex) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _buildExerciseRowTile(app, ex),
              )),
        ],
      ),
    );
  }

  // -------------------- LOG CARD BOTTOM SHEET --------------------

  void _openLogCard(
      BuildContext context, AppProvider app, Exercise exercise) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ChangeNotifierProvider.value(
        value: app,
        child: _LogCardSheet(exercise: exercise),
      ),
    );
  }
}

class _LogCardSheet extends StatefulWidget {
  final Exercise exercise;

  const _LogCardSheet({required this.exercise});

  @override
  State<_LogCardSheet> createState() => _LogCardSheetState();
}

class _LogCardSheetState extends State<_LogCardSheet> {
  WorkoutSession? _lastSession;
  bool _loadingLast = true;

  final List<Map<String, dynamic>> _sets = [];
  final TextEditingController _weightCtrl = TextEditingController();
  final TextEditingController _repsCtrl = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadLastSession();
  }

  @override
  void dispose() {
    _weightCtrl.dispose();
    _repsCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadLastSession() async {
    final app = context.read<AppProvider>();
    final session = await app.getLastSession(widget.exercise.id);
    if (mounted) {
      setState(() {
        _lastSession = session;
        _loadingLast = false;
        // Pre-fill with last session weight
        if (session?.topSet != null) {
          final w = app.formatWeight(session!.topSet!.weight);
          _weightCtrl.text = w;
          _repsCtrl.text = session.topSet!.reps.toString();
        }
      });
    }
  }

  void _addSet() {
    final weight = double.tryParse(_weightCtrl.text);
    final reps = int.tryParse(_repsCtrl.text);
    if (weight == null || reps == null || reps <= 0) return;
    setState(() {
      _sets.add({'weight': weight, 'reps': reps});
    });
  }

  Future<void> _saveSession() async {
    if (_sets.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one set before saving.')),
      );
      return;
    }
    setState(() => _saving = true);
    final app = context.read<AppProvider>();
    final isPR = await app.saveSession(
      exerciseId: widget.exercise.id,
      exerciseName: widget.exercise.name,
      muscleGroup: widget.exercise.muscleGroup,
      sets: _sets,
    );
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    if (isPR) {
      messenger.showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.emoji_events,
                  color: Colors.amber, size: 20),
              const SizedBox(width: 10),
              Text(
                'NEW PR — ${widget.exercise.name}!',
                style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700),
              ),
            ],
          ),
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final unit = app.unitLabel;
    final insets = MediaQuery.of(context).viewInsets;

    return Container(
      margin: const EdgeInsets.only(top: 80),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Padding(
        padding: EdgeInsets.only(bottom: insets.bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.cardBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Exercise title
                  Text(
                    widget.exercise.name.toUpperCase(),
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                    ),
                  ),
                  Text(
                    widget.exercise.muscleGroup,
                    style: const TextStyle(
                        color: AppColors.textMuted, fontSize: 13),
                  ),
                  const SizedBox(height: 12),

                  // Last session reference
                  if (!_loadingLast && _lastSession != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.history,
                              size: 14, color: AppColors.textMuted),
                          const SizedBox(width: 8),
                          const Text(
                            'LAST TIME: ',
                            style: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.0,
                            ),
                          ),
                          Text(
                            _lastSession!.sets.map((s) {
                              final w = app.formatWeight(s.weight);
                              return '$w$unit × ${s.reps}';
                            }).join(', '),
                            style: AppTheme.mono(
                              color: AppColors.textPrimary,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 16),

                  // Input row
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _weightCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          style: AppTheme.mono(
                              color: AppColors.textPrimary, fontSize: 20),
                          decoration: InputDecoration(
                            labelText: unit.toUpperCase(),
                            suffixText: unit,
                            suffixStyle: const TextStyle(
                                color: AppColors.textMuted),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _repsCtrl,
                          keyboardType: TextInputType.number,
                          style: AppTheme.mono(
                              color: AppColors.textPrimary, fontSize: 20),
                          decoration: const InputDecoration(
                            labelText: 'REPS',
                            suffixText: 'reps',
                            suffixStyle:
                                TextStyle(color: AppColors.textMuted),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      PlateButton(onPressed: _addSet, size: 56),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Set pills
                  if (_sets.isNotEmpty) ...[
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _sets.asMap().entries.map((e) {
                        return SetPill(
                          setNumber: e.key + 1,
                          weight: e.value['weight'] as double,
                          reps: e.value['reps'] as int,
                          unit: unit,
                          onDelete: () =>
                              setState(() => _sets.removeAt(e.key)),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                  ] else
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: const Text(
                        'No sets yet — tap the red plate to add a set.',
                        style: TextStyle(
                            color: AppColors.textMuted, fontSize: 13),
                      ),
                    ),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _saving ? null : _saveSession,
                      child: Text(
                          _saving ? 'SAVING...' : 'SAVE SESSION'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
