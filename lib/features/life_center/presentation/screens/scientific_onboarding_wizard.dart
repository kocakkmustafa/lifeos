import 'package:flutter/material.dart';
import '../../../home/presentation/widgets/glass_container.dart';
import 'package:lifeos/features/life_center/data/repositories/scientific_question_repository.dart';
import 'package:lifeos/features/life_center/presentation/widgets/v3/questionnaire_view.dart';
import 'package:lifeos/features/life_center/domain/models/scoring/scientific_questions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/life_center/data/repositories/local/hive_scientific_profile_repository.dart';
import 'package:lifeos/features/life_center/domain/models/scientific/scientific_domain_models.dart';

class ScientificOnboardingWizard extends ConsumerStatefulWidget {
  const ScientificOnboardingWizard({super.key});

  @override
  ConsumerState<ScientificOnboardingWizard> createState() => _ScientificOnboardingWizardState();
}

class _ScientificOnboardingWizardState extends ConsumerState<ScientificOnboardingWizard> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  
  // Local cache of answers to render UI instantly
  final Map<String, dynamic> _answers = {};

  @override
  void initState() {
    super.initState();
    // Load existing answers? 
    // For now starts fresh or we could load from repo.
    // _loadExistingAnswers();
  }

  final int _totalSteps = 7; // Intro + 6 Modules

  void _nextPage() {
    if (_currentPage < _totalSteps - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      Navigator.of(context).pop(); // Finish
    }
  }

  void _skipStep() {
    // TODO: Mark current step as skipped in logic
    _nextPage();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1115),
      body: Stack(
        children: [
          // Background Gradient
          Positioned.fill(
             child: Container(
               decoration: const BoxDecoration(
                 gradient: RadialGradient(
                   center: Alignment.center,
                   radius: 1.0,
                   colors: [Color(0xFF2E1065), Color(0xFF0F1115)],
                 ),
               ),
             ),
          ),
          
          SafeArea(
            child: Column(
              children: [
                // Header Progress
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                  child: LinearProgressIndicator(
                    value: (_currentPage) / (_totalSteps - 1),
                    backgroundColor: Colors.white10,
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.purpleAccent),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),

                Expanded(
                  child: PageView(
                    controller: _pageController,
                    physics: const NeverScrollableScrollPhysics(), // Force button nav
                    onPageChanged: (page) => setState(() => _currentPage = page),
                    children: [
                      _buildIntroStep(),
                      _buildQuestionnaireStep(questionSetId: 'cfpb'),
                      _buildQuestionnaireStep(questionSetId: 'swls'), // Combined PANAS next step? Or distinct?
                      _buildQuestionnaireStep(questionSetId: 'panas'),
                      _buildQuestionnaireStep(questionSetId: 'bscs'),
                      _buildQuestionnaireStep(questionSetId: 'perma'),
                      _buildQuestionnaireStep(questionSetId: 'vlq'),
                      _buildEnergyStep(),
                      _buildEnergyStep(),
                    ],
                  ),
                ),
                
                // Navigation Buttons (Bottom)
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (_currentPage > 0)
                        TextButton(
                          onPressed: _skipStep,
                          child: Text(
                            'Skip for now',
                            style: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
                          ),
                        )
                      else
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text(
                            'Skip All',
                            style: TextStyle(color: Colors.white.withValues(alpha: 0.3)),
                          ),
                        ),

                      ElevatedButton(
                        onPressed: _nextPage,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purpleAccent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        ),
                        child: Text(_currentPage == 0 ? 'Start Calibration' : (_currentPage == _totalSteps - 1 ? 'Finish' : 'Next')),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIntroStep() {
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.science, color: Colors.purpleAccent, size: 64),
          const SizedBox(height: 32),
          const Text(
            'Build Your Identity Model',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            'Your Life Center is powered by validated scientific frameworks used in psychology, finance, and health research.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 16,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 48),
          // Validated chips
          Wrap(
            spacing: 8,
            children: [
              _buildBadge('CFPB'),
              _buildBadge('SWLS'),
              _buildBadge('BSCS'),
              _buildBadge('PERMA'),
              _buildBadge('WHO'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Text(
        text,
        style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 12),
      ),
    );
  }

  Widget _buildQuestionnaireStep({
    required String questionSetId,
  }) {
    final questionSet = ScientificQuestionRepository.getSet(questionSetId);
    
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 100.0), 
        child: QuestionnaireView(
          questionSet: questionSet,
          currentAnswers: _answers,
          onAnswerChanged: (answer) {
             setState(() {
               _answers[answer.questionId] = answer.value;
             });
             // Persist immediately (Single answer mapped to list)
             ref.read(scientificProfileRepositoryProvider).saveAnswers([
               ScientificAnswer(
                 questionId: answer.questionId,
                 value: answer.value,
                 answeredAt: answer.answeredAt,
               )
             ]);
          },
        ),
      ),
    );
  }

  Widget _buildEnergyStep() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const Icon(Icons.bolt, color: Colors.yellowAccent, size: 48),
            const SizedBox(height: 24),
            const Text(
               'Energy Calibration', 
               style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
               textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
               'Measure your physical capacity foundation.',
               style: TextStyle(color: Colors.white54),
               textAlign: TextAlign.center,
            ),
            const SizedBox(height: 48),

            // Sleep Duration Input
            GlassContainer(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Average Nightly Sleep', style: TextStyle(color: Colors.white, fontSize: 16)),
                    const SizedBox(height: 8),
                    Slider(
                      value: (_answers['sleep_hours'] as num?)?.toDouble() ?? 7.0,
                      min: 3.0,
                      max: 12.0,
                      divisions: 18, // 0.5 increments
                      label: '${(_answers['sleep_hours'] as num?)?.toDouble() ?? 7.0} hours',
                      activeColor: Colors.purpleAccent,
                      onChanged: (val) {
                        setState(() {
                          _answers['sleep_hours'] = val;
                        });
                        ref.read(scientificProfileRepositoryProvider).saveAnswers([
                          ScientificAnswer(
                            questionId: 'sleep_hours',
                            value: val,
                            answeredAt: DateTime.now(),
                          )
                        ]);
                      },
                    ),
                    Text(
                      '${(_answers['sleep_hours'] as num?)?.toDouble() ?? 7.0} hours / night',
                      style: const TextStyle(color: Colors.purpleAccent, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),

            // Exercise Minutes Input
            GlassContainer(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Weekly Exercise Minutes', style: TextStyle(color: Colors.white, fontSize: 16)),
                    const SizedBox(height: 4),
                    const Text('Moderate to Vigorous activity', style: TextStyle(color: Colors.white30, fontSize: 12)),
                    const SizedBox(height: 16),
                    Slider(
                      value: (_answers['exercise_min'] as num?)?.toDouble() ?? 60.0,
                      min: 0.0,
                      max: 600.0,
                      divisions: 60, // 10 min increments
                      label: '${(_answers['exercise_min'] as num?)?.toInt() ?? 60} min',
                      activeColor: Colors.greenAccent,
                      onChanged: (val) {
                        setState(() {
                          _answers['exercise_min'] = val.toInt();
                        });
                        ref.read(scientificProfileRepositoryProvider).saveAnswers([
                          ScientificAnswer(
                            questionId: 'exercise_min',
                            value: val.toInt(),
                            answeredAt: DateTime.now(),
                          )
                        ]);
                      },
                    ),
                     Text(
                      '${(_answers['exercise_min'] as num?)?.toInt() ?? 60} mins / week',
                      style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }
}
