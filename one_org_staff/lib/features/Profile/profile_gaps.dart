import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';

/// What a complete staff profile has, in the order the nudge lists them.
/// Same rule as the web's `useProfileGaps`.
enum ProfileGap { photo, phone, email }

/// The missing details. `/users/me` sends "Not specified" for an empty
/// email / phone, which counts as missing.
List<ProfileGap> profileGapsOf({
  required String? imageUrl,
  required String email,
  required String phone,
}) {
  bool blank(String v) => v.trim().isEmpty || v.trim() == 'Not specified';
  return [
    if (imageUrl == null || imageUrl.trim().isEmpty) ProfileGap.photo,
    if (blank(phone)) ProfileGap.phone,
    if (blank(email)) ProfileGap.email,
  ];
}

String profileGapLabel(AppLocalizations l, ProfileGap gap) => switch (gap) {
  ProfileGap.photo => l.profileNudgePhoto,
  ProfileGap.phone => l.profileNudgePhone,
  ProfileGap.email => l.profileNudgeEmail,
};

const attentionRed = Color(0xFFEF4444);

/// Small red "!" marking something that needs the user's attention.
class AttentionBadge extends StatelessWidget {
  const AttentionBadge({super.key, this.size = 16, this.ringColor});

  final double size;

  /// A ring in the background colour, for a badge sitting on an icon.
  final Color? ringColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: attentionRed,
        shape: BoxShape.circle,
        border: ringColor == null
            ? null
            : Border.all(color: ringColor!, width: 2),
      ),
      child: Text(
        '!',
        style: TextStyle(
          color: Colors.white,
          fontSize: size * 0.68,
          height: 1,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

/// One-line "Complete your profile" nudge: a red "!" and a link per missing
/// detail. Nothing once the profile is complete.
class ProfileNudge extends StatelessWidget {
  const ProfileNudge({super.key, required this.gaps, required this.onFix});

  final List<ProfileGap> gaps;
  final ValueChanged<ProfileGap> onFix;

  @override
  Widget build(BuildContext context) {
    if (gaps.isEmpty) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final fg = dark ? const Color(0xFFFCA5A5) : const Color(0xFFB91C1C);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: attentionRed.withValues(alpha: dark ? 0.16 : 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: attentionRed.withValues(alpha: 0.3)),
      ),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 4,
        children: [
          const AttentionBadge(),
          Text(
            l.profileNudgeTitle,
            style: TextStyle(
              color: fg,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          for (final gap in gaps)
            GestureDetector(
              onTap: () => onFix(gap),
              child: Text(
                profileGapLabel(l, gap),
                style: TextStyle(
                  color: fg,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  decoration: TextDecoration.underline,
                  decorationColor: fg,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
