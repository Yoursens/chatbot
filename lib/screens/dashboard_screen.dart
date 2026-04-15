import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../services/providers.dart';
import '../models/models.dart';
import 'chat_screen.dart';
import 'profile_screen.dart';
import 'history_screen.dart';
import 'landing_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    _HomeTab(),
    HistoryScreen(),
    ChatScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primary,
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.secondary,
        border: Border(top: BorderSide(color: AppTheme.divider)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, -4))],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _navItem(0, Icons.home_outlined, Icons.home_rounded, 'Home'),
              _navItem(1, Icons.history_outlined, Icons.history_rounded, 'History'),
              _chatButton(),
              _navItem(3, Icons.person_outline_rounded, Icons.person_rounded, 'Profile'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(int index, IconData icon, IconData activeIcon, String label) {
    final isActive = _currentIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? AppTheme.accent.withOpacity(0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(isActive ? activeIcon : icon, color: isActive ? AppTheme.accent : AppTheme.textMuted, size: 22),
            const SizedBox(height: 3),
            Text(label, style: GoogleFonts.dmSans(color: isActive ? AppTheme.accent : AppTheme.textMuted, fontSize: 10, fontWeight: isActive ? FontWeight.w700 : FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  Widget _chatButton() {
    return GestureDetector(
      onTap: () {
        context.read<ChatProvider>().createNewSession();
        setState(() => _currentIndex = 2);
      },
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: AppTheme.accentGradient,
          boxShadow: [BoxShadow(color: AppTheme.accent.withOpacity(0.45), blurRadius: 14, offset: const Offset(0, 4))],
        ),
        child: const Icon(Icons.add_rounded, color: AppTheme.primary, size: 26),
      ),
    );
  }
}

class _HomeTab extends StatelessWidget {
  const _HomeTab();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primary,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              _buildGreeting(context),
              const SizedBox(height: 28),
              _buildStatsRow(),
              const SizedBox(height: 28),
              _buildStartChatCard(context),
              const SizedBox(height: 28),
              _buildRecentChats(context),
              const SizedBox(height: 28),
              _buildCapabilities(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGreeting(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final hour = DateTime.now().hour;
    final greeting = hour < 12 ? 'Good morning' : hour < 17 ? 'Good afternoon' : 'Good evening';
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$greeting,',
                style: GoogleFonts.dmSans(color: AppTheme.textSecondary, fontSize: 14),
              ),
              Text(
                auth.currentUser?.name ?? 'User',
                style: GoogleFonts.spaceGrotesk(color: AppTheme.textPrimary, fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: -0.8),
              ),
            ],
          ),
        ),
        _buildAvatar(auth.currentUser),
      ],
    );
  }

  Widget _buildAvatar(User? user) {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppTheme.accentGradient,
        border: Border.all(color: AppTheme.accent.withOpacity(0.5), width: 2),
      ),
      child: Center(
        child: Text(
          user?.name.isNotEmpty == true ? user!.name[0].toUpperCase() : 'U',
          style: GoogleFonts.spaceGrotesk(color: AppTheme.primary, fontSize: 18, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  Widget _buildStatsRow() {
    return Consumer<ChatProvider>(
      builder: (_, chat, __) {
        final totalMsgs = chat.sessions.fold<int>(0, (sum, s) => sum + s.messages.length);
        return Row(
          children: [
            _statCard('Chats', chat.sessions.length.toString(), Icons.chat_bubble_outline_rounded),
            const SizedBox(width: 12),
            _statCard('Messages', totalMsgs.toString(), Icons.message_outlined),
            const SizedBox(width: 12),
            _statCard('Today', _todayChats(chat.sessions).toString(), Icons.today_outlined),
          ],
        );
      },
    );
  }

  int _todayChats(List<ChatSession> sessions) {
    final now = DateTime.now();
    return sessions.where((s) => s.createdAt.day == now.day && s.createdAt.month == now.month).length;
  }

  Widget _statCard(String label, String value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: AppTheme.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.divider),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppTheme.accent, size: 20),
            const SizedBox(height: 10),
            Text(value, style: GoogleFonts.spaceGrotesk(color: AppTheme.textPrimary, fontSize: 22, fontWeight: FontWeight.w700)),
            Text(label, style: GoogleFonts.dmSans(color: AppTheme.textSecondary, fontSize: 11)),
          ],
        ),
      ),
    );
  }

  Widget _buildStartChatCard(BuildContext context) {
    return GestureDetector(
      onTap: () {
        context.read<ChatProvider>().createNewSession();
        // Navigate to chat via parent dashboard
        final dashState = context.findAncestorStateOfType<_DashboardScreenState>();
        dashState?.setState(() => dashState._currentIndex = 2);
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          gradient: AppTheme.accentGradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: AppTheme.accent.withOpacity(0.35), blurRadius: 20, offset: const Offset(0, 6))],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Start a new chat', style: GoogleFonts.spaceGrotesk(color: AppTheme.primary, fontSize: 18, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text('Tap to begin a conversation', style: GoogleFonts.dmSans(color: AppTheme.primary.withOpacity(0.7), fontSize: 13)),
                ],
              ),
            ),
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.primary.withOpacity(0.2),
              ),
              child: const Icon(Icons.arrow_forward_rounded, color: AppTheme.primary, size: 20),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentChats(BuildContext context) {
    return Consumer<ChatProvider>(
      builder: (_, chat, __) {
        if (chat.sessions.isEmpty) return const SizedBox();
        final recent = chat.sessions.take(3).toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Recent Chats', style: GoogleFonts.spaceGrotesk(color: AppTheme.textPrimary, fontSize: 17, fontWeight: FontWeight.w700)),
                TextButton(
                  onPressed: () {
                    final dashState = context.findAncestorStateOfType<_DashboardScreenState>();
                    dashState?.setState(() => dashState._currentIndex = 1);
                  },
                  child: Text('See all', style: GoogleFonts.dmSans(color: AppTheme.accent, fontSize: 13, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...recent.map((s) => _recentChatItem(context, s, chat)),
          ],
        );
      },
    );
  }

  Widget _recentChatItem(BuildContext context, ChatSession session, ChatProvider chat) {
    final lastMsg = session.messages.isNotEmpty ? session.messages.last.content : 'No messages yet';
    return GestureDetector(
      onTap: () {
        chat.selectSession(session);
        final dashState = context.findAncestorStateOfType<_DashboardScreenState>();
        dashState?.setState(() => dashState._currentIndex = 2);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.divider),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.accentSoft,
              ),
              child: const Icon(Icons.chat_bubble_outline_rounded, color: AppTheme.accent, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(session.title, style: GoogleFonts.dmSans(color: AppTheme.textPrimary, fontSize: 14, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text(lastMsg, style: GoogleFonts.dmSans(color: AppTheme.textSecondary, fontSize: 12), overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            Text(
              DateFormat('MMM d').format(session.updatedAt),
              style: GoogleFonts.dmSans(color: AppTheme.textMuted, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCapabilities() {
    final caps = [
      (Icons.edit_note_rounded, 'Write & Edit', 'Essays, emails, code'),
      (Icons.translate_rounded, 'Translate', '100+ languages'),
      (Icons.calculate_outlined, 'Analyze', 'Data & insights'),
      (Icons.code_rounded, 'Code', 'Any language'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Capabilities', style: GoogleFonts.spaceGrotesk(color: AppTheme.textPrimary, fontSize: 17, fontWeight: FontWeight.w700)),
        const SizedBox(height: 14),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.6,
          children: caps.map((c) => _capCard(c.$1, c.$2, c.$3)).toList(),
        ),
      ],
    );
  }

  Widget _capCard(IconData icon, String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: AppTheme.accent, size: 22),
          const SizedBox(height: 8),
          Text(title, style: GoogleFonts.dmSans(color: AppTheme.textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
          Text(subtitle, style: GoogleFonts.dmSans(color: AppTheme.textSecondary, fontSize: 11)),
        ],
      ),
    );
  }
}
