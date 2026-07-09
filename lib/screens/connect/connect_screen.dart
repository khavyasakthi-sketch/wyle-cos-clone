import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/obligation_model.dart';
import '../../navigation/app_router.dart';
import '../../providers/app_state.dart';
import '../../services/buddy_api_service.dart';
import '../buddy/buddy_screen.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Shared palette used by every profile sub-screen
// Gradient matches the login screen exactly.
// ─────────────────────────────────────────────────────────────────────────────
const kProfileBg     = Color(0xFF000D12);   // darkest stop — Scaffold bg
const kProfileCard   = Color(0xFF0A2A38);   // card bg
const kProfileBorder = Color(0xFF1C4A56);   // card border

const kProfileGradient = BoxDecoration(
  gradient: LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF002F3A),
      Color(0xFF001E29),
      Color(0xFF000D12),
    ],
    stops: [0.0, 0.6, 1.0],
  ),
);

// ─────────────────────────────────────────────────────────────────────────────
// Profile Screen — connections hub
// ─────────────────────────────────────────────────────────────────────────────
class ConnectScreen extends ConsumerStatefulWidget {
  const ConnectScreen({super.key});

  @override
  ConsumerState<ConnectScreen> createState() => _ConnectScreenState();
}

class _ConnectScreenState extends ConsumerState<ConnectScreen>
    with SingleTickerProviderStateMixin {

  late AnimationController _enterCtrl;
  late Animation<double>   _fadeAnim;
  late Animation<Offset>   _slideAnim;

  @override
  void initState() {
    super.initState();
    _enterCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 420))
      ..forward();
    _fadeAnim  = CurvedAnimation(parent: _enterCtrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero)
        .animate(CurvedAnimation(parent: _enterCtrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _enterCtrl.dispose();
    super.dispose();
  }

  // ── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final user  = state.user;
    final name        = user?.name ?? 'User';
    final gender      = ref.watch(buddyAvatarGenderProvider);
    final role        = user?.designation ?? '';

    return Scaffold(
      backgroundColor: kProfileBg,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: kProfileGradient,
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnim,
            child: SlideTransition(
              position: _slideAnim,
              child: Column(
                children: [
                  _buildHeader(context),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const ClampingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildUserCard(name, role, gender),
                          const SizedBox(height: 24),

                          // ── Connection category rows ───────────────────────
                          ..._sections.map(_buildRow).toList(),

                          const SizedBox(height: 10),
                          _buildDivider(),
                          const SizedBox(height: 10),

                          // ── Settings rows ──────────────────────────────────
                          _buildSettingsRow(
                            label: 'Daily Briefs',
                            value: 'Schedule & history',
                            onTap: () => context.push(AppRoutes.morningBrief),
                          ),
                          const SizedBox(height: 10),
                          _buildSettingsRow(
                            label: 'Theme',
                            value: 'Dark',
                            onTap: () {},   // TODO: theme toggle
                          ),

                          const SizedBox(height: 24),
                          _buildDivider(),
                          const SizedBox(height: 20),

                          // ── Sign out ───────────────────────────────────────
                          _buildSignOut(context),
                          const SizedBox(height: 10),

                          // ── Delete account ─────────────────────────────────
                          _buildDeleteAccount(context),
                          const SizedBox(height: 8),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Header ─────────────────────────────────────────────────────────────────
  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 16, 14),
      child: Row(
        children: [
          Text('Profile',
              style: GoogleFonts.poppins(
                fontSize: 26, fontWeight: FontWeight.w700, color: Colors.white)),
          const Spacer(),
          GestureDetector(
            onTap: () => context.go(AppRoutes.buddy),
            child: Container(
              width: 34, height: 34,
              decoration: BoxDecoration(
                color: const Color(0xFF1A3530),
                shape: BoxShape.circle,
                border: Border.all(color: kProfileBorder),
              ),
              child: const Icon(Icons.close_rounded, color: Colors.white70, size: 18),
            ),
          ),
        ],
      ),
    );
  }

  // ── Avatar + name ──────────────────────────────────────────────────────────
  Widget _buildUserCard(String name, String role, String gender) {
    final isMale = gender != 'female';
    final assetPath = isMale
        ? 'assets/avatars/buddy_male.png'
        : 'assets/avatars/buddy_female.png';
    return Center(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 80, height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF0A2A38),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF1B998B).withOpacity(0.28),
                  blurRadius: 20, spreadRadius: 2,
                ),
              ],
            ),
            child: ClipOval(
              child: Image.asset(
                assetPath,
                width: 80,
                height: 80,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Center(
                  child: Text(
                    name.isNotEmpty ? name[0].toUpperCase() : 'W',
                    style: GoogleFonts.poppins(
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(name,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                  fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white)),
          const SizedBox(height: 4),
          if (role.isNotEmpty)
            Text(role,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                    fontSize: 13, color: const Color(0xFF7AACB8))),
          const SizedBox(height: 4),
        ],
      ),
    );
  }

  // ── Single category row ────────────────────────────────────────────────────
  Widget _buildRow(_ProfileSection s) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GestureDetector(
        onTap: s.onTap ?? () => _navigate(context, s.label),
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: kProfileCard,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: kProfileBorder),
          ),
          child: Row(
            children: [
              Container(
                width: 42, height: 42,
                decoration: BoxDecoration(
                    color: s.iconBg, borderRadius: BorderRadius.circular(11)),
                child: Center(child: s.icon),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(s.label,
                    style: GoogleFonts.poppins(
                        fontSize: 15, fontWeight: FontWeight.w500,
                        color: Colors.white)),
              ),
              const Icon(Icons.chevron_right_rounded,
                  color: Color(0xFFCB9A2D), size: 22),
            ],
          ),
        ),
      ),
    );
  }

  // ── Settings row (Morning Brief Time / Theme) ──────────────────────────────
  Widget _buildSettingsRow({
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        decoration: BoxDecoration(
          color: kProfileCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: kProfileBorder),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(label,
                  style: GoogleFonts.poppins(
                      fontSize: 15, fontWeight: FontWeight.w500,
                      color: Colors.white)),
            ),
            Text(value,
                style: GoogleFonts.poppins(
                    fontSize: 14, fontWeight: FontWeight.w600,
                    color: const Color(0xFF1B998B))),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right_rounded,
                color: Color(0xFFCB9A2D), size: 20),
          ],
        ),
      ),
    );
  }

  // ── Sign Out ───────────────────────────────────────────────────────────────
  Widget _buildSignOut(BuildContext context) {
    return GestureDetector(
      onTap: () => _confirmSignOut(context),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          color: const Color(0xFF2A0E0E),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF5C1A1A)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.logout_rounded,
                color: Color(0xFFFF6B6B), size: 20),
            const SizedBox(width: 10),
            Text('Sign Out',
                style: GoogleFonts.poppins(
                    fontSize: 15, fontWeight: FontWeight.w600,
                    color: const Color(0xFFFF6B6B))),
          ],
        ),
      ),
    );
  }

  // ── Delete Account ─────────────────────────────────────────────────────────
  Widget _buildDeleteAccount(BuildContext context) {
    return GestureDetector(
      onTap: () => _confirmDeleteAccount(context),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF5C1A1A).withOpacity(0.5)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.delete_forever_rounded,
                color: Color(0xFFFF3B30), size: 18),
            const SizedBox(width: 8),
            Text('Delete Account',
                style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFFFF3B30).withOpacity(0.8))),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
        height: 1, color: kProfileBorder.withOpacity(0.5));
  }

  // ── Actions ────────────────────────────────────────────────────────────────
  void _confirmSignOut(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF132E2A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Sign Out',
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700, color: Colors.white)),
        content: Text('Are you sure you want to sign out?',
            style: GoogleFonts.poppins(color: const Color(0xFF7AACB8))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
                style: GoogleFonts.poppins(color: const Color(0xFF7AACB8))),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              BuddyScreen.resetSessionState();
              await ref.read(appStateProvider.notifier).logout();
              if (mounted) context.go(AppRoutes.login);
            },
            child: Text('Sign Out',
                style: GoogleFonts.poppins(
                    color: const Color(0xFFFF6B6B),
                    fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteAccount(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => _DeleteAccountDialog(
        onConfirm: () async {
          try {
            await ref.read(appStateProvider.notifier).deleteAccount();
            BuddyScreen.resetSessionState();
            if (mounted) context.go(AppRoutes.login);
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: const Color(0xFF3B0A0A),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  content: Text(
                    'Could not delete account. Please try again.',
                    style: GoogleFonts.poppins(
                        fontSize: 13, color: Colors.white),
                  ),
                ),
              );
            }
          }
        },
      ),
    );
  }

  void _navigate(BuildContext context, String label) {
    switch (label) {
      case 'Calendar & Email':
        context.push(AppRoutes.calendarEmail);
      case 'Payments':
        context.push(AppRoutes.profilePayments);
      case 'Government':
        context.push(AppRoutes.profileGovernment);
      case 'Social Accounts':
        context.push(AppRoutes.profileSocial);
      case 'WhatsApp':
        context.push(AppRoutes.profileWhatsapp);
      case 'Commercial Apps':
        context.push(AppRoutes.profileCommercial);
      case 'Devices & Health':
        context.push(AppRoutes.profileDevices);
      case 'Buddy Settings':
        context.push(AppRoutes.profileBuddySettings);
      case 'Automation':
        context.push(AppRoutes.profileAutomation);
      case 'Document Wallet':
        context.push(AppRoutes.documentWallet);
      case 'All Tasks':
        _showAllTasksSheet(context);
    }
  }

  // ── All Tasks bottom sheet ─────────────────────────────────────────────────
  Future<void> _showAllTasksSheet(BuildContext context) async {
    // Kick off API refresh immediately — the sheet will show a spinner until
    // the notifier updates the provider state.
    ref.read(appStateProvider.notifier).loadObligationsFromApi();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AllTasksSheet(parentRef: ref),
    );
  }

  // ── Section data ──────────────────────────────────────────────────────────
  static final List<_ProfileSection> _sections = [
    _ProfileSection(label: 'Calendar & Email',
      iconBg: const Color(0xFF0D3A5C),
      icon: const Icon(Icons.calendar_today_rounded, color: Color(0xFF4FC3F7), size: 22)),
    _ProfileSection(label: 'Payments',
      iconBg: const Color(0xFF0A2E4A),
      icon: const Icon(Icons.credit_card_rounded, color: Color(0xFF29B6F6), size: 22)),
    _ProfileSection(label: 'Government',
      iconBg: const Color(0xFF0D2B4A),
      icon: const Icon(Icons.shield_rounded, color: Color(0xFF5C9DE8), size: 22)),
    _ProfileSection(label: 'Social Accounts',
      iconBg: const Color(0xFF0A2A46),
      icon: const Icon(Icons.language_rounded, color: Color(0xFF42A5F5), size: 22)),
    _ProfileSection(label: 'WhatsApp',
      iconBg: const Color(0xFF0A2E1E),
      icon: const Icon(Icons.chat_rounded, color: Color(0xFF4CAF50), size: 22)),
    _ProfileSection(label: 'Commercial Apps',
      iconBg: const Color(0xFF2E1A08),
      icon: const Icon(Icons.shopping_bag_rounded, color: Color(0xFFFFA726), size: 22)),
    _ProfileSection(label: 'Devices & Health',
      iconBg: const Color(0xFF1E0A38),
      icon: const Icon(Icons.watch_rounded, color: Color(0xFFAB47BC), size: 22)),
    _ProfileSection(label: 'Buddy Settings',
      iconBg: const Color(0xFF1A2A28),
      icon: const Icon(Icons.settings_rounded, color: Color(0xFF90A4AE), size: 22)),
    _ProfileSection(label: 'Automation',
      iconBg: const Color(0xFF0A2A28),
      icon: const Icon(Icons.smart_toy_rounded, color: Color(0xFF26C6DA), size: 22)),
    _ProfileSection(label: 'Document Wallet',
      iconBg: const Color(0xFF1A2E1A),
      icon: const Icon(Icons.drive_file_move_rounded, color: Color(0xFF4CAF50), size: 22)),
    _ProfileSection(label: 'All Tasks',
      iconBg: const Color(0xFF1A2A3A),
      icon: const Icon(Icons.checklist_rounded, color: Color(0xFF64B5F6), size: 22)),
  ];
}

class _ProfileSection {
  final String label;
  final Color  iconBg;
  final Widget icon;
  final VoidCallback? onTap;
  const _ProfileSection({
    required this.label, required this.iconBg, required this.icon, this.onTap});
}

// ─────────────────────────────────────────────────────────────────────────────
// All Tasks bottom sheet
// ─────────────────────────────────────────────────────────────────────────────
class _AllTasksSheet extends ConsumerWidget {
  final WidgetRef parentRef;
  const _AllTasksSheet({required this.parentRef});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final obligations = ref.watch(appStateProvider).obligations;
    final active    = obligations.where((o) => o.status != 'completed').toList();
    final completed = obligations.where((o) => o.status == 'completed').toList();

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (_, scrollCtrl) => Container(
        decoration: const BoxDecoration(
          color: Color(0xFF0A1E28),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // ── Handle + header ─────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 16, 0),
              child: Column(
                children: [
                  Center(
                    child: Container(
                      width: 36, height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2A4A56),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Icon(Icons.checklist_rounded,
                          color: Color(0xFF64B5F6), size: 22),
                      const SizedBox(width: 10),
                      Text('All Tasks',
                          style: GoogleFonts.poppins(
                              fontSize: 18, fontWeight: FontWeight.w700,
                              color: Colors.white)),
                      const Spacer(),
                      // Refresh button
                      GestureDetector(
                        onTap: () => ref.read(appStateProvider.notifier)
                            .loadObligationsFromApi(),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1A3A4A),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.refresh_rounded,
                              color: Color(0xFF64B5F6), size: 18),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Count badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1A3A4A),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${active.length} active',
                          style: GoogleFonts.inter(
                              fontSize: 12, color: const Color(0xFF64B5F6),
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Divider(color: const Color(0xFF1C4A56).withOpacity(0.5),
                      height: 1),
                ],
              ),
            ),

            // ── Task list ───────────────────────────────────────────────────
            Expanded(
              child: obligations.isEmpty
                  ? _buildEmpty()
                  : ListView(
                      controller: scrollCtrl,
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                      children: [
                        if (active.isNotEmpty) ...[
                          _sectionLabel('Active (${active.length})'),
                          const SizedBox(height: 8),
                          ...active.map((o) => _TaskTile(o)),
                          const SizedBox(height: 20),
                        ],
                        if (completed.isNotEmpty) ...[
                          _sectionLabel('Completed (${completed.length})'),
                          const SizedBox(height: 8),
                          ...completed.map((o) => _TaskTile(o)),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) => Text(
        text,
        style: GoogleFonts.inter(
            fontSize: 12, fontWeight: FontWeight.w600,
            color: const Color(0xFF7AACB8),
            letterSpacing: 0.6),
      );

  Widget _buildEmpty() => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.task_alt_rounded,
                color: Color(0xFF2A4A56), size: 56),
            const SizedBox(height: 14),
            Text('No tasks yet',
                style: GoogleFonts.poppins(
                    fontSize: 16, fontWeight: FontWeight.w600,
                    color: const Color(0xFF4A6A7A))),
            const SizedBox(height: 6),
            Text('Tell Buddy about things you need to do',
                style: GoogleFonts.inter(
                    fontSize: 13, color: const Color(0xFF3A5A6A))),
          ],
        ),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// Single task tile  (ConsumerWidget so it can delete via Riverpod)
// ─────────────────────────────────────────────────────────────────────────────
class _TaskTile extends ConsumerWidget {
  final ObligationModel task;
  const _TaskTile(this.task);

  static const _crimson   = Color(0xFFFF3B30);
  static const _cardBg    = Color(0xFF0D2535);
  static const _borderDim = Color(0xFF1C3A4A);

  // ── Delete logic (mirrors buddy_screen._deleteTask) ────────────────────────
  void _delete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => _TaskDeleteDialog(title: task.title),
    );
    if (confirmed != true) return;

    // 1. Optimistic local removal
    ref.read(appStateProvider.notifier).removeObligation(task.id);

    // 2. Backend delete for persisted tasks
    if (task.id.startsWith('buddy_action_')) {
      final backendId =
          int.tryParse(task.id.replaceFirst('buddy_action_', ''));
      if (backendId != null) {
        BuddyApiService.instance
            .deleteActionItem(backendId)
            .catchError((_) {});
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDone    = task.status == 'completed';
    final riskColor = isDone
        ? _borderDim
        : task.risk == 'high'
            ? _crimson
            : task.risk == 'medium'
                ? const Color(0xFFFF9500)
                : const Color(0xFF1B998B);

    final daysLabel = isDone
        ? 'Done'
        : task.daysUntil < 0
            ? 'Overdue ${task.daysUntil.abs()}d'
            : task.daysUntil == 0
                ? 'Today'
                : '${task.daysUntil}d left';

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDone ? _borderDim : riskColor.withOpacity(0.35),
        ),
      ),
      child: Row(
        children: [
          // Emoji
          Text(task.emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 12),

          // Title + notes
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: isDone ? const Color(0xFF5A7A8A) : Colors.white,
                    decoration: isDone
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (task.notes != null && task.notes!.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(task.notes!,
                      style: GoogleFonts.inter(
                          fontSize: 11, color: const Color(0xFF5A8A9A))),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),

          // Days badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: riskColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: riskColor.withOpacity(0.4)),
            ),
            child: Text(
              daysLabel,
              style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: isDone ? const Color(0xFF4A6A7A) : riskColor),
            ),
          ),
          const SizedBox(width: 8),

          // Delete button
          GestureDetector(
            onTap: () => _delete(context, ref),
            child: Container(
              width: 32, height: 32,
              decoration: BoxDecoration(
                color: _crimson.withOpacity(0.10),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _crimson.withOpacity(0.25)),
              ),
              child: const Icon(Icons.delete_outline_rounded,
                  color: _crimson, size: 16),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Delete-task confirmation dialog
// ─────────────────────────────────────────────────────────────────────────────
class _TaskDeleteDialog extends StatelessWidget {
  final String title;
  const _TaskDeleteDialog({required this.title});

  @override
  Widget build(BuildContext context) {
    final short = title.length > 40 ? '${title.substring(0, 38)}…' : title;
    return AlertDialog(
      backgroundColor: const Color(0xFF0A1E28),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      icon: Container(
        width: 52, height: 52,
        decoration: BoxDecoration(
          color: const Color(0xFFFF3B30).withOpacity(0.12),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.delete_outline_rounded,
            color: Color(0xFFFF3B30), size: 26),
      ),
      title: Text('Delete Task?',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
              fontSize: 16, fontWeight: FontWeight.w700,
              color: Colors.white)),
      content: Text(
        '"$short" will be permanently removed.',
        textAlign: TextAlign.center,
        style: GoogleFonts.inter(
            fontSize: 13, color: const Color(0xFF9A9A9A), height: 1.5),
      ),
      actionsAlignment: MainAxisAlignment.center,
      actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      actions: [
        Row(children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context, false),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF9A9A9A),
                side: const BorderSide(color: Color(0xFF1C4A56)),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: Text('Cancel',
                  style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF3B30),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: Text('Delete',
                  style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
            ),
          ),
        ]),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Delete Account confirmation dialog
// Stateful so it can show a loading spinner while the API call is in-flight.
// ─────────────────────────────────────────────────────────────────────────────
class _DeleteAccountDialog extends StatefulWidget {
  final Future<void> Function() onConfirm;
  const _DeleteAccountDialog({required this.onConfirm});

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  bool _deleting = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF1A0808),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      icon: const Icon(Icons.delete_forever_rounded,
          color: Color(0xFFFF3B30), size: 36),
      title: Text(
        'Delete Account',
        textAlign: TextAlign.center,
        style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: Colors.white),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'This will permanently delete all your data and cannot be undone.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
                fontSize: 13,
                color: const Color(0xFFFFB3B3),
                height: 1.5),
          ),
          const SizedBox(height: 10),
          Text(
            'Your chat history, tasks, preferences, calendar sync, and all '
            'connected accounts will be erased forever.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
                fontSize: 12,
                color: const Color(0xFF9A7A7A),
                height: 1.5),
          ),
        ],
      ),
      actionsAlignment: MainAxisAlignment.center,
      actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      actions: _deleting
          ? [
              const SizedBox(
                height: 36,
                child: Center(
                  child: SizedBox(
                    width: 24, height: 24,
                    child: CircularProgressIndicator(
                        color: Color(0xFFFF3B30), strokeWidth: 2.5),
                  ),
                ),
              ),
            ]
          : [
              // Cancel
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(color: Color(0xFF3A3A3A))),
                  ),
                  child: Text('Cancel',
                      style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: const Color(0xFF9CA3AF))),
                ),
              ),
              const SizedBox(height: 10),
              // Confirm delete
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    setState(() => _deleting = true);
                    Navigator.pop(context);
                    await widget.onConfirm();
                  },
                  icon: const Icon(Icons.delete_forever_rounded,
                      size: 16, color: Colors.white),
                  label: Text('Yes, Delete Everything',
                      style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF3B30),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                ),
              ),
            ],
    );
  }
}
