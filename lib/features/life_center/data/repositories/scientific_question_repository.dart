import '../../domain/models/scoring/scientific_questions.dart';

class ScientificQuestionRepository {
  static final Map<String, ScientificQuestionSet> _questionSets = {
    'cfpb': _cfpbSet,
    'swls': _swlsSet,
    'panas': _panasSet,
    'bscs': _bscsSet,
    'perma': _permaSet,
    'vlq': _vlqSet,
    // energy is often manual/health input, but we can have questions too
  };

  static ScientificQuestionSet getSet(String key) {
    return _questionSets[key] ?? _emptySet;
  }

  static const _emptySet = ScientificQuestionSet(
    id: 'empty',
    title: 'Unknown',
    subtitle: '',
    description: '',
    questions: [],
  );

  // ─── 1. CFPB Financial Well-Being ───────────────────────────────────────────
  static const _cfpbSet = ScientificQuestionSet(
    id: 'cfpb',
    title: 'Financial Freedom',
    subtitle: 'CFPB Financial Well-Being Scale',
    description: '10 questions to measure your perceived financial security and freedom of choice.',
    questions: [
      ScientificQuestion(
        id: 'cfpb_1',
        scale: 'cfpb',
        question: 'I could handle a major unexpected expense.',
        options: ['Not at all', 'Slightly', 'Moderately', 'Mostly', 'Completely'],
        reverseScored: false,
      ),
      ScientificQuestion(
        id: 'cfpb_2',
        scale: 'cfpb',
        question: 'I am securing my financial future.',
        options: ['Never', 'Rarely', 'Sometimes', 'Often', 'Always'],
        reverseScored: false,
      ),
      ScientificQuestion(
        id: 'cfpb_3',
        scale: 'cfpb',
        question: 'I am just getting by financially.',
        options: ['Never', 'Rarely', 'Sometimes', 'Often', 'Always'],
        reverseScored: true,
      ),
      ScientificQuestion(
        id: 'cfpb_4',
        scale: 'cfpb',
        question: 'I am concerned that the money I have will not last.',
        options: ['Never', 'Rarely', 'Sometimes', 'Often', 'Always'],
        reverseScored: true,
      ),
      ScientificQuestion(
        id: 'cfpb_5',
        scale: 'cfpb',
        question: 'Giving a gift for a wedding or birthday would put a strain on my finances.',
        options: ['Not at all', 'Slightly', 'Moderately', 'Mostly', 'Completely'],
        reverseScored: true,
      ),
      ScientificQuestion(
        id: 'cfpb_6',
        scale: 'cfpb',
        question: 'I have money left over at the end of the month.',
        options: ['Never', 'Rarely', 'Sometimes', 'Often', 'Always'],
        reverseScored: false,
      ),
      ScientificQuestion(
        id: 'cfpb_7',
        scale: 'cfpb',
        question: 'I am behind with my finances.',
        options: ['Never', 'Rarely', 'Sometimes', 'Often', 'Always'],
        reverseScored: true,
      ),
      ScientificQuestion(
        id: 'cfpb_8',
        scale: 'cfpb',
        question: 'My finances control my life.',
        options: ['Never', 'Rarely', 'Sometimes', 'Often', 'Always'],
        reverseScored: true,
      ),
      ScientificQuestion(
        id: 'cfpb_9',
        scale: 'cfpb',
        question: 'I feel confident in my ability to manage money.',
        options: ['Not at all', 'Slightly', 'Moderately', 'Mostly', 'Completely'],
        reverseScored: false,
      ),
      ScientificQuestion(
        id: 'cfpb_10',
        scale: 'cfpb',
        question: 'Because of my money situation, I feel like I will never have the things I want in life.',
        options: ['Never', 'Rarely', 'Sometimes', 'Often', 'Always'],
        reverseScored: true,
      ),
    ],
  );

  // ─── 2. SWLS Satisfaction With Life Scale ───────────────────────────────────
  static const _swlsSet = ScientificQuestionSet(
    id: 'swls',
    title: 'Life Satisfaction',
    subtitle: 'SWLS (Satisfaction With Life Scale)',
    description: 'Measures your global cognitive judgment of satisfaction with your life.',
    questions: [
      ScientificQuestion(
        id: 'swls_1',
        scale: 'swls',
        question: 'In most ways my life is close to my ideal.',
        options: ['1 Strongly disagree', '2', '3', '4', '5', '6', '7 Strongly agree'],
        minScore: 1,
        maxScore: 7,
      ),
      ScientificQuestion(
        id: 'swls_2',
        scale: 'swls',
        question: 'The conditions of my life are excellent.',
        options: ['1', '2', '3', '4', '5', '6', '7'],
        minScore: 1,
        maxScore: 7,
      ),
      ScientificQuestion(
        id: 'swls_3',
        scale: 'swls',
        question: 'I am satisfied with my life.',
        options: ['1', '2', '3', '4', '5', '6', '7'],
        minScore: 1,
        maxScore: 7,
      ),
      ScientificQuestion(
        id: 'swls_4',
        scale: 'swls',
        question: 'So far I have gotten the important things I want in life.',
        options: ['1', '2', '3', '4', '5', '6', '7'],
        minScore: 1,
        maxScore: 7,
      ),
      ScientificQuestion(
        id: 'swls_5',
        scale: 'swls',
        question: 'If I could live my life over, I would change almost nothing.',
        options: ['1', '2', '3', '4', '5', '6', '7'],
        minScore: 1,
        maxScore: 7,
      ),
    ],
  );

  // ─── 3. PANAS (Positive & Negative Affect) ──────────────────────────────────
  static const _panasSet = ScientificQuestionSet(
    id: 'panas',
    title: 'Mood & Affect',
    subtitle: 'PANAS Short Form',
    description: 'To what extent have you felt this way during the past week?',
    questions: [
      // Positive Items
      ScientificQuestion(id: 'panas_pa_1', scale: 'panas_pa', question: 'Interested', options: ['1 Very slightly', '2', '3', '4', '5 Extremely'], minScore: 1, maxScore: 5),
      ScientificQuestion(id: 'panas_pa_2', scale: 'panas_pa', question: 'Excited', options: ['1', '2', '3', '4', '5'], minScore: 1, maxScore: 5),
      ScientificQuestion(id: 'panas_pa_3', scale: 'panas_pa', question: 'Strong', options: ['1', '2', '3', '4', '5'], minScore: 1, maxScore: 5),
      ScientificQuestion(id: 'panas_pa_4', scale: 'panas_pa', question: 'Enthusiastic', options: ['1', '2', '3', '4', '5'], minScore: 1, maxScore: 5),
      ScientificQuestion(id: 'panas_pa_5', scale: 'panas_pa', question: 'Proud', options: ['1', '2', '3', '4', '5'], minScore: 1, maxScore: 5),
      ScientificQuestion(id: 'panas_pa_6', scale: 'panas_pa', question: 'Alert', options: ['1', '2', '3', '4', '5'], minScore: 1, maxScore: 5),
      ScientificQuestion(id: 'panas_pa_7', scale: 'panas_pa', question: 'Inspired', options: ['1', '2', '3', '4', '5'], minScore: 1, maxScore: 5),
      ScientificQuestion(id: 'panas_pa_8', scale: 'panas_pa', question: 'Determined', options: ['1', '2', '3', '4', '5'], minScore: 1, maxScore: 5),
      ScientificQuestion(id: 'panas_pa_9', scale: 'panas_pa', question: 'Attentive', options: ['1', '2', '3', '4', '5'], minScore: 1, maxScore: 5),
      ScientificQuestion(id: 'panas_pa_10', scale: 'panas_pa', question: 'Active', options: ['1', '2', '3', '4', '5'], minScore: 1, maxScore: 5),
      
      // Negative Items
      ScientificQuestion(id: 'panas_na_1', scale: 'panas_na', question: 'Distressed', options: ['1', '2', '3', '4', '5'], minScore: 1, maxScore: 5),
      ScientificQuestion(id: 'panas_na_2', scale: 'panas_na', question: 'Upset', options: ['1', '2', '3', '4', '5'], minScore: 1, maxScore: 5),
      ScientificQuestion(id: 'panas_na_3', scale: 'panas_na', question: 'Guilty', options: ['1', '2', '3', '4', '5'], minScore: 1, maxScore: 5),
      ScientificQuestion(id: 'panas_na_4', scale: 'panas_na', question: 'Scared', options: ['1', '2', '3', '4', '5'], minScore: 1, maxScore: 5),
      ScientificQuestion(id: 'panas_na_5', scale: 'panas_na', question: 'Hostile', options: ['1', '2', '3', '4', '5'], minScore: 1, maxScore: 5),
      ScientificQuestion(id: 'panas_na_6', scale: 'panas_na', question: 'Irritable', options: ['1', '2', '3', '4', '5'], minScore: 1, maxScore: 5),
      ScientificQuestion(id: 'panas_na_7', scale: 'panas_na', question: 'Ashamed', options: ['1', '2', '3', '4', '5'], minScore: 1, maxScore: 5),
      ScientificQuestion(id: 'panas_na_8', scale: 'panas_na', question: 'Nervous', options: ['1', '2', '3', '4', '5'], minScore: 1, maxScore: 5),
      ScientificQuestion(id: 'panas_na_9', scale: 'panas_na', question: 'Jittery', options: ['1', '2', '3', '4', '5'], minScore: 1, maxScore: 5),
      ScientificQuestion(id: 'panas_na_10', scale: 'panas_na', question: 'Afraid', options: ['1', '2', '3', '4', '5'], minScore: 1, maxScore: 5),
    ],
  );

  // ─── 4. BSCS Brief Self-Control Scale ───────────────────────────────────────
  static const _bscsSet = ScientificQuestionSet(
    id: 'bscs',
    title: 'Self-Control',
    subtitle: 'Brief Self-Control Scale (BSCS)',
    description: 'Assess your ability to override impulses and regulate behavior. (1=Not at all, 5=Very much)',
    questions: [
      ScientificQuestion(id: 'bscs_1', scale: 'bscs', question: 'I am good at resisting temptation.', options: ['1 Not at all', '2', '3', '4', '5 Very much'], reverseScored: false),
      ScientificQuestion(id: 'bscs_2', scale: 'bscs', question: 'I have a hard time breaking bad habits.', options: ['1', '2', '3', '4', '5'], reverseScored: true),
      ScientificQuestion(id: 'bscs_3', scale: 'bscs', question: 'I am lazy.', options: ['1', '2', '3', '4', '5'], reverseScored: true),
      ScientificQuestion(id: 'bscs_4', scale: 'bscs', question: 'I say inappropriate things.', options: ['1', '2', '3', '4', '5'], reverseScored: true),
      ScientificQuestion(id: 'bscs_5', scale: 'bscs', question: 'I do certain things that are bad for me, if they are fun.', options: ['1', '2', '3', '4', '5'], reverseScored: true),
      ScientificQuestion(id: 'bscs_6', scale: 'bscs', question: 'I refuse things that are bad for me.', options: ['1', '2', '3', '4', '5'], reverseScored: false),
      ScientificQuestion(id: 'bscs_7', scale: 'bscs', question: 'I wish I had more self-discipline.', options: ['1', '2', '3', '4', '5'], reverseScored: true),
      ScientificQuestion(id: 'bscs_8', scale: 'bscs', question: 'People would say that I have iron self-discipline.', options: ['1', '2', '3', '4', '5'], reverseScored: false),
      ScientificQuestion(id: 'bscs_9', scale: 'bscs', question: 'Pleasure and fun sometimes keep me from getting work done.', options: ['1', '2', '3', '4', '5'], reverseScored: true),
      ScientificQuestion(id: 'bscs_10', scale: 'bscs', question: 'I have trouble concentrating.', options: ['1', '2', '3', '4', '5'], reverseScored: true),
      ScientificQuestion(id: 'bscs_11', scale: 'bscs', question: 'I am able to work effectively toward long-term goals.', options: ['1', '2', '3', '4', '5'], reverseScored: false),
      ScientificQuestion(id: 'bscs_12', scale: 'bscs', question: 'Sometimes I can\'t stop myself from doing something, even if I know it is wrong.', options: ['1', '2', '3', '4', '5'], reverseScored: true),
      ScientificQuestion(id: 'bscs_13', scale: 'bscs', question: 'I often act without thinking through all the alternatives.', options: ['1', '2', '3', '4', '5'], reverseScored: true),
    ],
  );

  // ─── 5. PERMA Profiler (Mini) ───────────────────────────────────────────────
  static const _permaSet = ScientificQuestionSet(
    id: 'perma',
    title: 'Growth & Meaning',
    subtitle: 'PERMA-Profiler Mini',
    description: 'Engagement, Relationships, Meaning, and Accomplishment metrics. (0-10)',
    questions: [
      ScientificQuestion(id: 'perma_e_1', scale: 'perma', question: 'How often do you become absorbed in what you are doing?', options: ['0 Never', '1', '2', '3', '4', '5', '6', '7', '8', '9', '10 Always'], minScore: 0, maxScore: 10),
      ScientificQuestion(id: 'perma_e_2', scale: 'perma', question: 'To what extent do you feel excited and interested in things?', options: ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9', '10'], minScore: 0, maxScore: 10),
      ScientificQuestion(id: 'perma_r_1', scale: 'perma', question: 'To what extent do you receive help and support from others when you need it?', options: ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9', '10'], minScore: 0, maxScore: 10),
      ScientificQuestion(id: 'perma_m_1', scale: 'perma', question: 'To what extent do you lead a purposeful and meaningful life?', options: ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9', '10'], minScore: 0, maxScore: 10),
      ScientificQuestion(id: 'perma_a_1', scale: 'perma', question: 'How much of the time do you feel you are making progress towards accomplishing your goals?', options: ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9', '10'], minScore: 0, maxScore: 10),
    ],
  );

  // ─── 6. VLQ Lite ────────────────────────────────────────────────────────────
  // We'll use a fixed set of common domains for simplicity in MVP
  static const _vlqSet = ScientificQuestionSet(
    id: 'vlq',
    title: 'Alignment',
    subtitle: 'Valued Living Questionnaire (VLQ)',
    description: 'Rate Importance (1-10) and Consistency (1-10) for key life domains.',
    questions: [
      // Family
      ScientificQuestion(id: 'vlq_family_imp', scale: 'vlq', question: 'Family: Importance', options: ['1 Low', '2', '3', '4', '5', '6', '7', '8', '9', '10 High'], minScore: 1, maxScore: 10),
      ScientificQuestion(id: 'vlq_family_con', scale: 'vlq', question: 'Family: Consistency (Past Month)', options: ['1 Low', '2', '3', '4', '5', '6', '7', '8', '9', '10 High'], minScore: 1, maxScore: 10),
      
      // Work/Career
      ScientificQuestion(id: 'vlq_work_imp', scale: 'vlq', question: 'Work/Career: Importance', options: ['1', '2', '3', '4', '5', '6', '7', '8', '9', '10'], minScore: 1, maxScore: 10),
      ScientificQuestion(id: 'vlq_work_con', scale: 'vlq', question: 'Work/Career: Consistency', options: ['1', '2', '3', '4', '5', '6', '7', '8', '9', '10'], minScore: 1, maxScore: 10),

      // Health
      ScientificQuestion(id: 'vlq_health_imp', scale: 'vlq', question: 'Physical Health: Importance', options: ['1', '2', '3', '4', '5', '6', '7', '8', '9', '10'], minScore: 1, maxScore: 10),
      ScientificQuestion(id: 'vlq_health_con', scale: 'vlq', question: 'Physical Health: Consistency', options: ['1', '2', '3', '4', '5', '6', '7', '8', '9', '10'], minScore: 1, maxScore: 10),
      
      // Education/Learning
      ScientificQuestion(id: 'vlq_edu_imp', scale: 'vlq', question: 'Education/Learning: Importance', options: ['1', '2', '3', '4', '5', '6', '7', '8', '9', '10'], minScore: 1, maxScore: 10),
      ScientificQuestion(id: 'vlq_edu_con', scale: 'vlq', question: 'Education/Learning: Consistency', options: ['1', '2', '3', '4', '5', '6', '7', '8', '9', '10'], minScore: 1, maxScore: 10),
    ],
  );
}
