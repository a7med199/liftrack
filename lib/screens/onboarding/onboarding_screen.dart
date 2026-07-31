import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../models/program.dart';
import '../../providers/app_provider.dart';
import 'step1_frequency.dart';
import 'step2_split.dart';
import 'step3_week_builder.dart';
import 'step4_exercises.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentStep = 0;

  // Wizard state
  int _daysPerWeek = 4;
  String _primarySplit = TrainingSplit.pushPullLegs;
  String? _secondarySplit;
  bool _combineSecondSplit = false;
  List<ProgramDay> _days = [];

  void _nextStep() {
    if (_currentStep < 3) {
      setState(() => _currentStep++);
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _onFrequencySet(int days) {
    setState(() => _daysPerWeek = days);
    _nextStep();
  }

  void _onSplitSet(String primary, String? secondary, bool combine) {
    setState(() {
      _primarySplit = primary;
      _secondarySplit = secondary;
      _combineSecondSplit = combine;
      _days = _buildInitialDays();
    });
    _nextStep();
  }

  void _onWeekBuilt(List<ProgramDay> days) {
    setState(() => _days = days);
    _nextStep();
  }

  void _onExercisesAssigned(List<ProgramDay> days) async {
    final program = UserProgram(
      daysPerWeek: _daysPerWeek,
      primarySplit: _primarySplit,
      secondarySplit: _secondarySplit,
      days: days,
      createdAt: DateTime.now(),
    );
    await context.read<AppProvider>().saveProgram(program);
  }

  void _skipOnboarding() async {
    await context.read<AppProvider>().clearProgram();
  }

  List<ProgramDay> _buildInitialDays() {
    final primaryTypes = TrainingSplit.dayTypesFor(_primarySplit);
    final secondaryTypes =
        _combineSecondSplit && _secondarySplit != null
            ? TrainingSplit.dayTypesFor(_secondarySplit!)
            : <String>[];

    final allTypes = [...primaryTypes];
    if (secondaryTypes.isNotEmpty) allTypes.addAll(secondaryTypes);

    final days = <ProgramDay>[];
    for (int i = 0; i < _daysPerWeek; i++) {
      final typeIndex = i % allTypes.length;
      final type = allTypes[typeIndex];
      final isSecondary = typeIndex >= primaryTypes.length;
      final split = isSecondary ? _secondarySplit! : _primarySplit;
      days.add(ProgramDay(
        dayNumber: i + 1,
        dayType: type,
        split: split,
      ));
    }
    return days;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildProgressBar(),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  Step1Frequency(
                    initialDays: _daysPerWeek,
                    onNext: _onFrequencySet,
                    onSkip: _skipOnboarding,
                  ),
                  Step2Split(
                    daysPerWeek: _daysPerWeek,
                    initialPrimary: _primarySplit,
                    initialSecondary: _secondarySplit,
                    initialCombine: _combineSecondSplit,
                    onNext: _onSplitSet,
                    onBack: _prevStep,
                  ),
                  Step3WeekBuilder(
                    days: _days,
                    primarySplit: _primarySplit,
                    secondarySplit: _secondarySplit,
                    onNext: _onWeekBuilt,
                    onBack: _prevStep,
                  ),
                  Step4Exercises(
                    days: _days,
                    onFinish: _onExercisesAssigned,
                    onBack: _prevStep,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          const Text(
            'Lift Rack',
            style: TextStyle(
              color: AppColors.accent,
              fontSize: 22,
              fontWeight: FontWeight.w900,
              letterSpacing: 3,
            ),
          ),
          const Spacer(),
          if (_currentStep == 0)
            TextButton(
              onPressed: _skipOnboarding,
              child: const Text(
                'SKIP',
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                  letterSpacing: 1.5,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
      child: Row(
        children: List.generate(4, (i) {
          return Expanded(
            child: Container(
              height: 3,
              margin: EdgeInsets.only(right: i < 3 ? 4 : 0),
              decoration: BoxDecoration(
                color: i <= _currentStep
                    ? AppColors.accent
                    : AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          );
        }),
      ),
    );
  }
}
