import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../services/providers.dart';
import '../models/models.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primary,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildSearchBar(),
            Expanded(child: _buildList()),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 4),
      child: Row(
        children: [
          Text('Chat History', style: GoogleFonts.spaceGrotesk(color: AppTheme.textPrimary, fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -0.8)),
          const Spacer(),
          Consumer<ChatProvider>(
            builder: (_, chat, __) => chat.sessions.isNotEmpty
                ? TextButton(
                    onPressed: _confirmClearAll,
                    child: Text('Clear all', style: GoogleFonts.dmSans(color: AppTheme.error, fontSize: 13, fontWeight: FontWeight.w600)),
                  )
                : const SizedBox(),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 12, 22, 16),
      child: TextField(
        controller: _searchCtrl,
        style: GoogleFonts.dmSans(color: AppTheme.textPrimary, fontSize: 14),
        onChanged: (v) => setState(() => _query = v.toLowerCase()),
        decoration: InputDecoration(
          hintText: 'Search conversations...',
          hintStyle: GoogleFonts.dmSans(color: AppTheme.textMuted, fontSize: 14),
          prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.textMuted, size: 20),
          suffixIcon: _query.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.close_rounded, color: AppTheme.textMuted, size: 18),
                  onPressed: () {
                    _searchCtrl.clear();
                    setState(() => _query = '');
                  },
                )
              : null,
        ),
      ),
    );
  }

  Widget _buildList() {
    return Consumer<ChatProvider>(
      builder: (_, chat, __) {
        final sessions = chat.sessions.where((s) => _query.isEmpty || s.title.toLowerCase().contains(_query)).toList();

        if (sessions.isEmpty) {
          return _buildEmptyState();
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          itemCount: sessions.length,
          itemBuilder: (_, i) => _buildSessionItem(sessions[i], chat),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(shape: BoxShape.circle, color: AppTheme.cardBg, border: Border.all(color: AppTheme.divider)),
            child: const Icon(Icons.history_rounded, color: AppTheme.textMuted, size: 28),
          ),
          const SizedBox(height: 16),
          Text(_query.isEmpty ? 'No conversations yet' : 'No results found',
              style: GoogleFonts.spaceGrotesk(color: AppTheme.textPrimary, fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text(_query.isEmpty ? 'Start a new chat to see it here' : 'Try a different search term',
              style: GoogleFonts.dmSans(color: AppTheme.textSecondary, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildSessionItem(ChatSession session, ChatProvider chat) {
    final lastMsg = session.messages.isNotEmpty ? session.messages.last : null;
    return Dismissible(
      key: Key(session.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: AppTheme.error.withOpacity(0.15),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: AppTheme.error, size: 22),
      ),
      onDismissed: (_) => chat.deleteSession(session.id),
      child: GestureDetector(
        onTap: () => chat.selectSession(session),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.divider),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(shape: BoxShape.circle, color: AppTheme.accentSoft),
                child: const Icon(Icons.chat_bubble_outline_rounded, color: AppTheme.accent, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(session.title, style: GoogleFonts.dmSans(color: AppTheme.textPrimary, fontSize: 14, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
                        ),
                        Text(
                          _formatDate(session.updatedAt),
                          style: GoogleFonts.dmSans(color: AppTheme.textMuted, fontSize: 11),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            lastMsg?.content ?? 'No messages',
                            style: GoogleFonts.dmSans(color: AppTheme.textSecondary, fontSize: 12),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.accentSoft,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${session.messages.length} msgs',
                            style: GoogleFonts.dmSans(color: AppTheme.accent, fontSize: 10, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final now = DateTime.now();
    if (dt.day == now.day) return DateFormat('h:mm a').format(dt);
    if (dt.day == now.day - 1) return 'Yesterday';
    return DateFormat('MMM d').format(dt);
  }

  void _confirmClearAll() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.surfaceElevated,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text('Clear all history?', style: GoogleFonts.spaceGrotesk(color: AppTheme.textPrimary, fontWeight: FontWeight.w700)),
        content: Text('This will permanently delete all your conversations.', style: GoogleFonts.dmSans(color: AppTheme.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: GoogleFonts.dmSans(color: AppTheme.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              final chat = context.read<ChatProvider>();
              for (final s in [...chat.sessions]) {
                chat.deleteSession(s.id);
              }
              Navigator.pop(context);
            },
            child: Text('Delete all', style: GoogleFonts.dmSans(color: AppTheme.error, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}
