import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../services/providers.dart';
import 'landing_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primary,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: Consumer<AuthProvider>(
            builder: (_, auth, __) {
              final user = auth.currentUser;
              return Column(
                children: [
                  const SizedBox(height: 24),
                  _buildHeader(),
                  const SizedBox(height: 28),
                  _buildAvatarSection(user?.name ?? 'User', user?.email ?? ''),
                  const SizedBox(height: 28),
                  _buildSection('Account', [
                    _SettingItem(icon: Icons.person_outline_rounded, label: 'Edit Profile', onTap: () {}),
                    _SettingItem(icon: Icons.email_outlined, label: user?.email ?? 'Email', subtitle: 'Tap to change', onTap: () {}),
                    _SettingItem(icon: Icons.lock_outline_rounded, label: 'Change Password', onTap: () {}),
                  ]),
                  const SizedBox(height: 20),
                  _buildSection('Preferences', [
                    _SettingItem(icon: Icons.notifications_outlined, label: 'Notifications', trailing: _toggle(true), onTap: () {}),
                    _SettingItem(icon: Icons.dark_mode_outlined, label: 'Dark Mode', trailing: _toggle(true), onTap: () {}),
                    _SettingItem(icon: Icons.language_outlined, label: 'Language', subtitle: 'English', onTap: () {}),
                  ]),
                  const SizedBox(height: 20),
                  _buildSection('AI Settings', [
                    _SettingItem(icon: Icons.tune_rounded, label: 'Response Style', subtitle: 'Balanced', onTap: () {}),
                    _SettingItem(icon: Icons.memory_rounded, label: 'Chat Memory', trailing: _toggle(true), onTap: () {}),
                    _SettingItem(icon: Icons.speed_rounded, label: 'Response Speed', subtitle: 'Fast', onTap: () {}),
                  ]),
                  const SizedBox(height: 20),
                  _buildSection('Support', [
                    _SettingItem(icon: Icons.help_outline_rounded, label: 'Help & FAQ', onTap: () {}),
                    _SettingItem(icon: Icons.privacy_tip_outlined, label: 'Privacy Policy', onTap: () {}),
                    _SettingItem(icon: Icons.info_outline_rounded, label: 'About', subtitle: 'Version 1.0.0', onTap: () {}),
                  ]),
                  const SizedBox(height: 20),
                  _buildLogoutButton(context),
                  const SizedBox(height: 32),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Text('Profile', style: GoogleFonts.spaceGrotesk(color: AppTheme.textPrimary, fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -0.8)),
        const Spacer(),
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(color: AppTheme.cardBg, borderRadius: BorderRadius.circular(11), border: Border.all(color: AppTheme.divider)),
          child: const Icon(Icons.settings_outlined, color: AppTheme.textSecondary, size: 18),
        ),
      ],
    );
  }

  Widget _buildAvatarSection(String name, String email) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.divider),
      ),
      child: Row(
        children: [
          Stack(
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppTheme.accentGradient,
                  boxShadow: [BoxShadow(color: AppTheme.accent.withOpacity(0.4), blurRadius: 16)],
                ),
                child: Center(
                  child: Text(
                    name.isNotEmpty ? name[0].toUpperCase() : 'U',
                    style: GoogleFonts.spaceGrotesk(color: AppTheme.primary, fontSize: 26, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              Positioned(
                bottom: 2,
                right: 2,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.success,
                    border: Border.all(color: AppTheme.cardBg, width: 2),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: GoogleFonts.spaceGrotesk(color: AppTheme.textPrimary, fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(email, style: GoogleFonts.dmSans(color: AppTheme.textSecondary, fontSize: 13)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.accentSoft,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('Pro Member', style: GoogleFonts.dmSans(color: AppTheme.accent, fontSize: 11, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ),
          const Icon(Icons.edit_outlined, color: AppTheme.textMuted, size: 18),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Text(title, style: GoogleFonts.spaceGrotesk(color: AppTheme.textSecondary, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.8)),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.divider),
          ),
          child: Column(
            children: items.asMap().entries.map((e) {
              final isLast = e.key == items.length - 1;
              return Column(
                children: [
                  e.value,
                  if (!isLast) const Divider(color: AppTheme.divider, height: 1, indent: 52),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _toggle(bool value) {
    return Switch(
      value: value,
      onChanged: (_) {},
      activeColor: AppTheme.accent,
      activeTrackColor: AppTheme.accentSoft,
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () => _confirmLogout(context),
        icon: const Icon(Icons.logout_rounded, color: AppTheme.error, size: 18),
        label: Text('Sign Out', style: GoogleFonts.dmSans(color: AppTheme.error, fontSize: 15, fontWeight: FontWeight.w600)),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: AppTheme.error, width: 1),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.surfaceElevated,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text('Sign out?', style: GoogleFonts.spaceGrotesk(color: AppTheme.textPrimary, fontWeight: FontWeight.w700)),
        content: Text('You will be returned to the landing page.', style: GoogleFonts.dmSans(color: AppTheme.textSecondary)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel', style: GoogleFonts.dmSans(color: AppTheme.textSecondary))),
          TextButton(
            onPressed: () {
              context.read<AuthProvider>().logout();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LandingScreen()),
                (_) => false,
              );
            },
            child: Text('Sign Out', style: GoogleFonts.dmSans(color: AppTheme.error, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

class _SettingItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback onTap;

  const _SettingItem({required this.icon, required this.label, this.subtitle, this.trailing, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(color: AppTheme.accentSoft, borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: AppTheme.accent, size: 18),
      ),
      title: Text(label, style: GoogleFonts.dmSans(color: AppTheme.textPrimary, fontSize: 14, fontWeight: FontWeight.w500)),
      subtitle: subtitle != null ? Text(subtitle!, style: GoogleFonts.dmSans(color: AppTheme.textMuted, fontSize: 12)) : null,
      trailing: trailing ?? const Icon(Icons.chevron_right_rounded, color: AppTheme.textMuted, size: 20),
      onTap: onTap,
    );
  }
}
