import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/providers.dart';
import '../../theme/app_theme.dart';
import '../../widgets/glass_card.dart';

class CoupleLinkScreen extends ConsumerStatefulWidget {
  const CoupleLinkScreen({super.key});

  @override
  ConsumerState<CoupleLinkScreen> createState() => _CoupleLinkScreenState();
}

class _CoupleLinkScreenState extends ConsumerState<CoupleLinkScreen> {
  final _codeController = TextEditingController();
  String? _myInviteCode;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _createInvite() async {
    final appUser = ref.read(currentAppUserProvider).value;
    if (appUser == null) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final couple = await ref
          .read(coupleServiceProvider)
          .createCoupleAndInvite(uid: appUser.uid);
      setState(() => _myInviteCode = couple.inviteCode);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _joinInvite() async {
    final appUser = ref.read(currentAppUserProvider).value;
    if (appUser == null || _codeController.text.trim().isEmpty) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ref.read(coupleServiceProvider).joinWithInviteCode(
            uid: appUser.uid,
            inviteCode: _codeController.text.trim(),
          );
      // currentCoupleProvider will pick up the change automatically since
      // it streams off of the user's coupleId.
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const theme = AppTheme.romanticPink;

    return Scaffold(
      backgroundColor: theme.background,
      appBar: AppBar(title: const Text('Link with your partner')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: ListView(
          children: [
            Text(
              'Invite your partner',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: theme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Generate a code and send it to your partner so they can join.',
              style: TextStyle(color: theme.textSecondary),
            ),
            const SizedBox(height: 16),
            if (_myInviteCode != null)
              GlassCard(
                tint: theme.primary,
                child: Column(
                  children: [
                    const Text('Your invite code'),
                    const SizedBox(height: 8),
                    Text(
                      _myInviteCode!,
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 4,
                      ),
                    ),
                  ],
                ),
              )
            else
              ElevatedButton(
                onPressed: _loading ? null : _createInvite,
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text(
                  'Generate invite code',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            const SizedBox(height: 32),
            Row(
              children: const [
                Expanded(child: Divider()),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text('OR'),
                ),
                Expanded(child: Divider()),
              ],
            ),
            const SizedBox(height: 32),
            Text(
              'Have a code from your partner?',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: theme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _codeController,
              textCapitalization: TextCapitalization.characters,
              maxLength: 6,
              decoration: InputDecoration(
                hintText: 'Enter 6-character code',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loading ? null : _joinInvite,
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.secondary,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: Text(
                'Join with code',
                style: TextStyle(color: theme.textPrimary),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(_error!, style: const TextStyle(color: Colors.red)),
            ],
            if (_loading) ...[
              const SizedBox(height: 16),
              const Center(child: CircularProgressIndicator()),
            ],
          ],
        ),
      ),
    );
  }
}
