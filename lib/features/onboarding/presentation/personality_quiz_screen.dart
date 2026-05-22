import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/loading_overlay.dart';
import '../../../shared/widgets/progress_bar.dart';
import '../providers/onboarding_provider.dart';
import '../../auth/providers/auth_provider.dart';

class PersonalityQuizScreen extends ConsumerStatefulWidget {
  const PersonalityQuizScreen({super.key});
  @override
  ConsumerState<PersonalityQuizScreen> createState() => _State();
}

class _QuizAnswer {
  String? selfAnswer;
  bool wantPartnerSame = false;
  bool isFlexible = false;
}

class _State extends ConsumerState<PersonalityQuizScreen> {
  int _cur = 0;
  bool _loading = false;
  final _pc = PageController();
  final List<_QuizAnswer> _ans = List.generate(8, (_) => _QuizAnswer());

  static const _qs = [
    {'dim': 'energy', 'q': 'Your ideal Friday night is...', 'a': 'Out with people, the more the better', 'ad': 'Energized by social settings and new connections.', 'ai': Icons.celebration_outlined, 'av': 'E', 'b': 'Home, recharging', 'bd': 'Maybe one close friend, preferring quiet comfort.', 'bi': Icons.weekend_outlined, 'bv': 'I'},
    {'dim': 'energy', 'q': 'When you meet someone new, you...', 'a': 'Jump right into conversation', 'ad': 'Love learning about new people.', 'ai': Icons.chat_outlined, 'av': 'E', 'b': 'Warm up slowly', 'bd': 'Prefer to observe first, then share once comfortable.', 'bi': Icons.visibility_outlined, 'bv': 'I'},
    {'dim': 'information', 'q': 'When making plans, you prefer...', 'a': 'Clear details and structure', 'ad': 'Knowing exactly what, where, and when.', 'ai': Icons.checklist_outlined, 'av': 'S', 'b': 'Going with the flow', 'bd': 'The destination matters less than the journey.', 'bi': Icons.explore_outlined, 'bv': 'N'},
    {'dim': 'information', 'q': 'You tend to focus more on...', 'a': "What's happening right now", 'ad': 'Practical, present-moment awareness.', 'ai': Icons.today_outlined, 'av': 'S', 'b': 'What could be possible', 'bd': 'Future possibilities and deeper meanings.', 'bi': Icons.auto_awesome_outlined, 'bv': 'N'},
    {'dim': 'decisions', 'q': 'In a disagreement, you prioritize...', 'a': 'Being fair and logical', 'ad': 'Finding the objectively right answer.', 'ai': Icons.balance_outlined, 'av': 'T', 'b': 'Being kind and harmonious', 'bd': "People's feelings matter more than being right.", 'bi': Icons.favorite_outline, 'bv': 'F'},
    {'dim': 'decisions', 'q': 'When a friend needs advice, you...', 'a': 'Give honest, direct feedback', 'ad': 'Truth is the most helpful thing.', 'ai': Icons.straighten_outlined, 'av': 'T', 'b': 'Listen and validate first', 'bd': 'Understanding their feelings before problem-solving.', 'bi': Icons.hearing_outlined, 'bv': 'F'},
    {'dim': 'structure', 'q': 'Your workspace is usually...', 'a': 'Organized and tidy', 'ad': 'Everything has its place.', 'ai': Icons.grid_view_outlined, 'av': 'J', 'b': 'Creative chaos', 'bd': 'You know where everything is in your own system.', 'bi': Icons.auto_fix_high_outlined, 'bv': 'P'},
    {'dim': 'structure', 'q': 'Deadlines make you feel...', 'a': 'Motivated — I plan ahead', 'ad': 'You finish early and feel relieved.', 'ai': Icons.event_available_outlined, 'av': 'J', 'b': 'Energized by the rush', 'bd': 'You do your best work under pressure.', 'bi': Icons.bolt_outlined, 'bv': 'P'},
  ];

  String _calcType() {
    final v = <String, Map<String, int>>{'energy': {'E': 0, 'I': 0}, 'information': {'S': 0, 'N': 0}, 'decisions': {'T': 0, 'F': 0}, 'structure': {'J': 0, 'P': 0}};
    for (int i = 0; i < _qs.length; i++) {
      final d = _qs[i]['dim'] as String;
      final a = _ans[i].selfAnswer;
      if (a != null) v[d]![a] = (v[d]![a] ?? 0) + 1;
    }
    String t = '';
    v.forEach((_, m) { final e = m.entries.toList()..sort((a, b) => b.value.compareTo(a.value)); t += e.first.key; });
    return t;
  }

  Future<void> _save() async {
    for (int i = 0; i < _ans.length; i++) {
      if (_ans[i].selfAnswer == null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Please answer question ${i + 1}')));
        _pc.animateToPage(i, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
        return;
      }
    }
    setState(() => _loading = true);
    try {
      final uid = ref.read(currentUserProvider)?.id;
      if (uid == null) throw Exception('Not authenticated');
      final repo = ref.read(profileRepositoryProvider);
      final rows = <Map<String, dynamic>>[];
      for (int i = 0; i < _qs.length; i++) {
        rows.add({'dimension': _qs[i]['dim'], 'self_answer': _ans[i].selfAnswer, 'partner_preference_answer': _ans[i].wantPartnerSame ? _ans[i].selfAnswer : null, 'is_flexible': _ans[i].isFlexible});
      }
      await repo.savePersonalityAnswers(uid, rows);
      await repo.updateProfile(uid, {'personality_type': _calcType()});
      if (mounted) context.go('/onboarding/hobbies');
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _select(int qi, String val) {
    setState(() => _ans[qi].selfAnswer = val);
    Future.delayed(const Duration(milliseconds: 400), () {
      if (qi < _qs.length - 1) _pc.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
    });
  }

  @override
  void dispose() { _pc.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: LoadingOverlay(
        isLoading: _loading,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(children: [
                  GestureDetector(onTap: () => context.go('/onboarding/relationship-goal'), child: const Icon(Icons.arrow_back)),
                  const SizedBox(width: 16),
                  const Expanded(child: ProgressBar(currentStep: 4, totalSteps: 8)),
                ]),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pc,
                  onPageChanged: (i) => setState(() => _cur = i),
                  itemCount: _qs.length,
                  itemBuilder: (ctx, i) {
                    final q = _qs[i]; final a = _ans[i];
                    return SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(children: [
                        const SizedBox(height: 24),
                        Text('QUESTION ${i + 1} OF ${_qs.length}', style: AppTypography.labelBold.copyWith(color: AppColors.primary)),
                        const SizedBox(height: 12),
                        Text(q['q'] as String, style: AppTypography.headlineXl, textAlign: TextAlign.center),
                        const SizedBox(height: 32),
                        _OptCard(title: q['a'] as String, desc: q['ad'] as String, icon: q['ai'] as IconData, isSel: a.selfAnswer == q['av'], wantSame: a.selfAnswer == q['av'] && a.wantPartnerSame, onTap: () => _select(i, q['av'] as String), onPartner: () { if (a.selfAnswer == q['av']) setState(() { a.wantPartnerSame = !a.wantPartnerSame; a.isFlexible = false; }); }),
                        const SizedBox(height: 16),
                        _OptCard(title: q['b'] as String, desc: q['bd'] as String, icon: q['bi'] as IconData, isSel: a.selfAnswer == q['bv'], wantSame: a.selfAnswer == q['bv'] && a.wantPartnerSame, onTap: () => _select(i, q['bv'] as String), onPartner: () { if (a.selfAnswer == q['bv']) setState(() { a.wantPartnerSame = !a.wantPartnerSame; a.isFlexible = false; }); }),
                        const SizedBox(height: 20),
                        GestureDetector(
                          onTap: () => setState(() { a.isFlexible = !a.isFlexible; if (a.isFlexible) a.wantPartnerSame = false; }),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                            decoration: BoxDecoration(color: a.isFlexible ? AppColors.primaryFixed : AppColors.surfaceContainerLowest, borderRadius: BorderRadius.circular(50), border: Border.all(color: a.isFlexible ? AppColors.primary : AppColors.outlineVariant.withValues(alpha: 0.5))),
                            child: Text("I'm fine with a 50/50 split in a partner", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: a.isFlexible ? AppColors.primary : AppColors.onSurfaceVariant)),
                          ),
                        ),
                      ]),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                child: Column(children: [
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(_qs.length, (i) => AnimatedContainer(duration: const Duration(milliseconds: 200), width: i == _cur ? 24 : 8, height: 8, margin: const EdgeInsets.symmetric(horizontal: 3), decoration: BoxDecoration(color: i == _cur ? AppColors.primary : AppColors.surfaceContainerHigh, borderRadius: BorderRadius.circular(4))))),
                  const SizedBox(height: 20),
                  if (_cur == _qs.length - 1) AppButton(label: 'Save & Continue', onPressed: _save),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OptCard extends StatelessWidget {
  final String title, desc;
  final IconData icon;
  final bool isSel, wantSame;
  final VoidCallback onTap, onPartner;
  const _OptCard({required this.title, required this.desc, required this.icon, required this.isSel, required this.wantSame, required this.onTap, required this.onPartner});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: AppColors.surfaceContainerLowest, borderRadius: BorderRadius.circular(16), border: Border.all(color: isSel ? AppColors.primary : AppColors.outlineVariant.withValues(alpha: 0.3), width: isSel ? 2 : 1)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(desc, style: TextStyle(fontSize: 14, color: AppColors.onSurfaceVariant)),
            ])),
            const SizedBox(width: 12),
            Container(width: 48, height: 48, decoration: BoxDecoration(color: isSel ? AppColors.primaryFixed : AppColors.surfaceContainerLow, borderRadius: BorderRadius.circular(12)), child: Icon(icon, size: 24, color: isSel ? AppColors.primary : AppColors.onSurfaceVariant)),
          ]),
          if (isSel) ...[
            const SizedBox(height: 16), const Divider(height: 1), const SizedBox(height: 12),
            GestureDetector(onTap: onPartner, child: Row(children: [
              Container(width: 22, height: 22, decoration: BoxDecoration(color: wantSame ? AppColors.primary : Colors.transparent, borderRadius: BorderRadius.circular(4), border: Border.all(color: wantSame ? AppColors.primary : AppColors.outline, width: 1.5)), child: wantSame ? const Icon(Icons.check, size: 16, color: AppColors.onPrimary) : null),
              const SizedBox(width: 12),
              Text('I want a partner who feels the same', style: TextStyle(fontSize: 14, color: AppColors.onSurfaceVariant)),
            ])),
          ],
        ]),
      ),
    );
  }
}
