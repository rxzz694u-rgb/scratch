import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:confetti/confetti.dart';
import '../../services/providers.dart';
import '../../models/couple.dart';
import '../../theme/app_theme.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/midnight_countdown.dart';
import '../../widgets/scratch_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late final ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 2));
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appUser = ref.watch(currentAppUserProvider).value;
    final couple = ref.watch(currentCoupleProvider).value;
    final cardAsync = ref.watch(todayCardProvider);
    final activityAsync = ref.watch(todayActivityProvider);
    final theme = AppTheme.byId(couple?.theme ?? 'romantic_pink');

    if (appUser == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (couple == null) {
      return _NoCoupleLinkedView(theme: theme);
    }

    final isPartnerA = couple.partnerAUid == appUser.uid;

    return Scaffold(
      backgroundColor: theme.background,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [theme.gradient.first.withOpacity(0.25), theme.background],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                children: [
                  _Header(
                    displayName: appUser.displayName,
                    lovePoints: appUser.lovePoints,
                    theme: theme,
                  ),
                  const SizedBox(height: 20),
                  _StreakAndCountdownRow(couple: couple, theme: theme),
                  const SizedBox(height: 24),
                  Text(
                    'Today\'s Scratch Card',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: theme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  cardAsync.when(
                    data: (card) {
                      if (card == null) {
                        return const _CardSkeleton();
                      }
                      final myDone = isPartnerA
                          ? card.partnerAScratched
                          : card.partnerBScratched;
                      final partnerDone = isPartnerA
                          ? card.partnerBScratched
                          : card.partnerAScratched;

                      return Column(
                        children: [
                          activityAsync.when(
                            data: (activity) => SizedBox(
                              height: 260,
                              child: ScratchCard(
                                foilGradient: theme.gradient,
                                onRevealed: () {
                                  if (!myDone) {
                                    ref
                                        .read(dailyCardServiceProvider)
                                        .markScratched(
                                          coupleId: couple.coupleId,
                                          uid: appUser.uid,
                                        );
                                    _confettiController.play();
                                  }
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: theme.cardSurface,
                                    borderRadius: BorderRadius.circular(28),
                                  ),
                                  padding: const EdgeInsets.all(24),
                                  child: Center(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.favorite,
                                            color: theme.primary, size: 32),
                                        const SizedBox(height: 12),
                                        Text(
                                          activity?.title ?? 'Loading…',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 22,
                                            fontWeight: FontWeight.w700,
                                            color: theme.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          activity?.description ?? '',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: theme.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            loading: () => const _CardSkeleton(),
                            error: (e, _) => Text('Couldn\'t load today\'s '
                                'activity. $e'),
                          ),
                          const SizedBox(height: 16),
                          _PartnerStatusPill(
                            myDone: myDone,
                            partnerDone: partnerDone,
                            theme: theme,
                          ),
                        ],
                      );
                    },
                    loading: () => const _CardSkeleton(),
                    error: (e, _) =>
                        Text('Something went wrong loading today\'s card.'),
                  ),
                ],
              ),
              Align(
                alignment: Alignment.topCenter,
                child: ConfettiWidget(
                  confettiController: _confettiController,
                  blastDirectionality: BlastDirectionality.explosive,
                  numberOfParticles: 24,
                  gravity: 0.3,
                  colors: [theme.primary, theme.secondary, Colors.white],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String displayName;
  final int lovePoints;
  final AppTheme theme;

  const _Header({
    required this.displayName,
    required this.lovePoints,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hi, $displayName 👋',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: theme.textPrimary,
              ),
            ),
            Text(
              'Reveal today\'s moment together.',
              style: TextStyle(fontSize: 13, color: theme.textSecondary),
            ),
          ],
        ),
        GlassCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          tint: theme.primary,
          child: Row(
            children: [
              const Icon(Icons.favorite, color: Colors.white, size: 16),
              const SizedBox(width: 6),
              Text(
                '$lovePoints',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StreakAndCountdownRow extends StatelessWidget {
  final Couple couple;
  final AppTheme theme;

  const _StreakAndCountdownRow({required this.couple, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: GlassCard(
            tint: theme.primary,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '🔥 ${couple.currentStreak}-day streak',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: theme.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Longest: ${couple.longestStreak} days',
                  style: TextStyle(fontSize: 12, color: theme.textSecondary),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: GlassCard(
            tint: theme.secondary,
            child: MidnightCountdown(
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: theme.textPrimary,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PartnerStatusPill extends StatelessWidget {
  final bool myDone;
  final bool partnerDone;
  final AppTheme theme;

  const _PartnerStatusPill({
    required this.myDone,
    required this.partnerDone,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final bothDone = myDone && partnerDone;
    final label = bothDone
        ? 'You both completed today\'s card! 💕'
        : myDone
            ? 'Waiting for your partner to scratch theirs…'
            : partnerDone
                ? 'Your partner is done — your turn!'
                : 'Scratch the card to reveal today\'s moment.';

    return GlassCard(
      tint: bothDone ? theme.primary : theme.secondary,
      child: Row(
        children: [
          Icon(
            bothDone ? Icons.celebration : Icons.hourglass_bottom,
            color: theme.textPrimary,
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(color: theme.textPrimary, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _CardSkeleton extends StatelessWidget {
  const _CardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 260,
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(0.15),
        borderRadius: BorderRadius.circular(28),
      ),
      child: const Center(child: CircularProgressIndicator()),
    );
  }
}

class _NoCoupleLinkedView extends StatelessWidget {
  final AppTheme theme;
  const _NoCoupleLinkedView({required this.theme});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: theme.background,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.favorite_border, size: 56, color: theme.primary),
              const SizedBox(height: 16),
              Text(
                'Link with your partner to start scratching daily cards together.',
                textAlign: TextAlign.center,
                style: TextStyle(color: theme.textPrimary, fontSize: 16),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  // Navigate to the couple-linking screen (built separately).
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.primary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: const Text(
                  'Link with partner',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
