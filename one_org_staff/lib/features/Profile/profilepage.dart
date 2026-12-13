import 'package:flutter/material.dart';

import 'package:one_org_staff/app/language_controller.dart';
import 'package:one_org_staff/app/tab_back.dart';
import 'package:one_org_staff/app/theme.dart';
import 'package:one_org_staff/app/theme_controller.dart';

import 'package:one_org_staff/features/auth/domain/auth_repository.dart';
import 'package:one_org_staff/features/Profile/google_link_section.dart';
import 'package:one_org_staff/features/Profile/passkeys_section.dart';
import 'package:one_org_staff/features/drill/drill_dnd_tile.dart';
import 'package:one_org_staff/features/Profile/sessions_section.dart';
import 'package:one_org_staff/features/Profile/theme_packs_section.dart';
import 'package:one_org_staff/features/branches/application/branch_controller.dart';
import 'package:one_org_staff/features/branches/presentation/branch_switcher.dart';

import 'package:one_org_staff/l10n/generated/app_localizations.dart';
import 'package:one_org_staff/shared/editable_avatar.dart';
import 'package:one_org_staff/shared/app_toast.dart';
import 'package:one_org_staff/shared/selected_tick.dart';

/// What Profile shows: the list itself, or one of the screens it opens.
enum ProfileView { list, security, system, suggestions }

final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
final _phonePattern = RegExp(r'^\+?[\d\s()-]{7,20}$');

/// Profile, laid out like the web's phone Settings (`MobileView.jsx`): a
/// profile card, then grouped rows. Password, System and Suggestions open as
/// their own screen with a back arrow.
class ProfilePage extends StatefulWidget {
  const ProfilePage({
    super.key,
    required this.themeController,
    this.languageController,
    required this.loadProfile,
    required this.updatePassword,
    required this.uploadProfilePicture,
    required this.removeProfilePicture,
    this.loadContact,
    this.saveContact,
    this.sendSuggestion,
    this.passkeys,
    this.google,
    this.branchController,
    this.onLogout,
    this.onStartTour,
    this.bottomBarEditor,
    this.sessions,
  });

  final ThemeController themeController;
  final LanguageController? languageController;
  final Future<AppUserProfile> Function() loadProfile;
  final Future<String> Function({
    required String currentPassword,
    required String newPassword,
  })
  updatePassword;
  final Future<String?> Function({
    required int userId,
    required List<int> bytes,
    required String filename,
  })
  uploadProfilePicture;
  final Future<String?> Function({required int userId}) removeProfilePicture;

  /// `/settings/profile`. Without it the rows show what `/users/me` sent and
  /// can't be edited.
  final Future<ProfileContact> Function()? loadContact;
  final Future<ProfileContact> Function({
    required String email,
    required String phone,
  })?
  saveContact;
  final Future<void> Function({
    required String message,
    required bool anonymous,
  })?
  sendSuggestion;

  /// Without it there is no Passkeys row.
  final ProfilePasskeys? passkeys;

  /// Link or remove a Google account; null when this build has no Google
  /// client IDs.
  final ProfileGoogle? google;

  /// Shown on the card when the person works at more than one branch.
  final BranchController? branchController;
  final VoidCallback? onLogout;

  /// Shows the product tour again, from the start.
  final VoidCallback? onStartTour;

  /// Preferences → Bottom bar. Null hides the section.
  final Widget? bottomBarEditor;

  /// Security → Sessions. Null hides the section.
  final ProfileSessions? sessions;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  late Future<AppUserProfile> _profileFuture;
  ProfileView _view = ProfileView.list;
  bool _isUpdatingPassword = false;

  ProfileContact? _contact;
  bool _resolvingContact = false;

  @override
  void initState() {
    super.initState();
    _profileFuture = widget.loadProfile();
    _resolveContact();
  }

  @override
  void didUpdateWidget(covariant ProfilePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.loadProfile != widget.loadProfile) {
      _profileFuture = widget.loadProfile();
    }
  }

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  bool get _isDarkMode => widget.themeController.isDark;

  Future<void> _resolveContact() async {
    final load = widget.loadContact;
    if (load == null) return;
    setState(() => _resolvingContact = true);
    try {
      final contact = await load();
      if (mounted) setState(() => _contact = contact);
    } catch (_) {
      // Fall back to what /users/me sent.
    } finally {
      if (mounted) setState(() => _resolvingContact = false);
    }
  }

  void _reloadProfile() {
    setState(() {
      _profileFuture = widget.loadProfile();
    });
  }

  /// Swaps in the new avatar without a round trip, so the change is visible
  /// straight away.
  void _applyAvatar(AppUserProfile profile, String? url) {
    setState(() {
      _profileFuture = Future.value(profile.copyWithProfileImageUrl(url));
    });
  }

  void _toast(String message, [ToastKind kind = ToastKind.error]) =>
      showToast(context, message, kind: kind);

  void _open(ProfileView view) => setState(() => _view = view);

  Future<void> _handlePasswordUpdate() async {
    if (_isUpdatingPassword) {
      return;
    }

    final currentPassword = _currentPasswordController.text;
    final newPassword = _newPasswordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (currentPassword.isEmpty ||
        newPassword.isEmpty ||
        confirmPassword.isEmpty) {
      _toast('Fill in all password fields before updating.', ToastKind.warning);
      return;
    }

    if (newPassword.length < 6) {
      _toast(
        'New password must be at least 6 characters long.',
        ToastKind.warning,
      );
      return;
    }

    if (newPassword == currentPassword) {
      _toast(
        'New password must be different from current password.',
        ToastKind.warning,
      );
      return;
    }

    if (newPassword != confirmPassword) {
      _toast('New password and confirmation do not match.', ToastKind.warning);
      return;
    }

    setState(() {
      _isUpdatingPassword = true;
    });

    try {
      final message = await widget.updatePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );

      if (!mounted) {
        return;
      }

      _currentPasswordController.clear();
      _newPasswordController.clear();
      _confirmPasswordController.clear();
      FocusScope.of(context).unfocus();
      _toast(message, ToastKind.success);
    } on AuthFailure catch (error) {
      if (!mounted) {
        return;
      }
      _toast(error.message);
    } catch (_) {
      if (!mounted) {
        return;
      }
      _toast('Unable to update the password right now.');
    } finally {
      if (mounted) {
        setState(() {
          _isUpdatingPassword = false;
        });
      }
    }
  }

  Future<void> _editContact({
    required String email,
    required String phone,
    required bool editPhone,
  }) async {
    final save = widget.saveContact;
    if (save == null) return;
    final saved = await showModalBottomSheet<ProfileContact>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _EditContactSheet(
        email: email,
        phone: phone,
        editPhone: editPhone,
        save: save,
      ),
    );
    if (saved != null && mounted) {
      setState(() => _contact = saved);
      _toast(
        AppLocalizations.of(context).profileContactSaved,
        ToastKind.success,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return TabBackHandler(
      // The system back gesture leaves a sub-screen before it leaves Profile.
      onBack: () {
        if (_view == ProfileView.list) return false;
        _open(ProfileView.list);
        return true;
      },
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
        child: FutureBuilder<AppUserProfile>(
          future: _profileFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const SizedBox(
                height: 280,
                child: Center(child: CircularProgressIndicator()),
              );
            }

            if (snapshot.hasError || !snapshot.hasData) {
              return _ProfileLoadError(
                message: snapshot.error is AuthFailure
                    ? (snapshot.error as AuthFailure).message
                    : 'Unable to load the profile right now.',
                onRetry: _reloadProfile,
              );
            }

            final profile = snapshot.data!;
            final l = AppLocalizations.of(context);
            return switch (_view) {
              ProfileView.list => _buildList(profile),
              // Password, passkeys and Google together, like the web's Security.
              ProfileView.security => _SubScreen(
                title: l.profileSecurity,
                onBack: () => _open(ProfileView.list),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildPasswordSection(),
                    if (widget.passkeys != null) ...[
                      const SizedBox(height: 24),
                      Text(
                        l.profilePasskeys,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      PasskeysSection(passkeys: widget.passkeys!),
                    ],
                    if (widget.google != null) ...[
                      const SizedBox(height: 24),
                      Text(
                        l.googleSection,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 12),
                      GoogleLinkSection(google: widget.google!),
                    ],
                    if (widget.sessions != null) ...[
                      const SizedBox(height: 24),
                      Text(
                        l.sessionsTitle,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      SessionsSection(sessions: widget.sessions!),
                    ],
                  ],
                ),
              ),
              ProfileView.system => _SubScreen(
                title: l.profileSystem,
                onBack: () => _open(ProfileView.list),
                child: _buildSystemSection(),
              ),
              ProfileView.suggestions => _SubScreen(
                title: l.profileSuggestions,
                onBack: () => _open(ProfileView.list),
                child: _SuggestionsForm(send: widget.sendSuggestion),
              ),
            };
          },
        ),
      ),
    );
  }

  Widget _buildList(AppUserProfile profile) {
    final l = AppLocalizations.of(context);
    final muted = appColorsOf(context).mutedText;

    String fromProfile(String value) =>
        value == 'Not specified' ? '' : value.trim();
    final email = _contact?.email ?? fromProfile(profile.email);
    final phone = _contact?.phone ?? fromProfile(profile.phone);
    String shown(String value) =>
        _resolvingContact ? '…' : (value.isEmpty ? l.profileNotSet : value);

    final canEdit = widget.saveContact != null;
    final pencil = Icon(Icons.edit_outlined, size: 18, color: muted);
    // What a complete profile has, in the web's order. Empty until the
    // contact is known, so the red "!" never flashes on load.
    final known = widget.loadContact == null || _contact != null;
    final gaps = !known
        ? const <String>[]
        : [
            if ((profile.profileImageUrl ?? '').isEmpty) 'photo',
            if (phone.isEmpty) 'phone',
            if (email.isEmpty) 'email',
          ];
    Widget? flagged(String gap) => gaps.contains(gap)
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const _AttentionBadge(),
              if (canEdit) ...[const SizedBox(width: 8), pencil],
            ],
          )
        : (canEdit ? pencil : null);
    final chevron = Icon(Icons.chevron_right_rounded, size: 22, color: muted);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ProfileCard(
          profile: profile,
          isDarkMode: _isDarkMode,
          branchController: widget.branchController,
          uploadProfilePicture: widget.uploadProfilePicture,
          removeProfilePicture: widget.removeProfilePicture,
          onAvatarChanged: (url) => _applyAvatar(profile, url),
          onError: _toast,
        ),
        if (gaps.isNotEmpty)
          _ProfileNudge(
            gaps: gaps,
            onFix: (gap) => gap == 'photo'
                ? _toast(l.profileNudgePhotoHint, ToastKind.info)
                : canEdit
                ? _editContact(
                    email: email,
                    phone: phone,
                    editPhone: gap == 'phone',
                  )
                : null,
          ),
        _Group(
          label: l.profileAccount,
          children: [
            _Item(
              icon: Icons.mail_outline_rounded,
              title: l.profileEmail,
              subtitle: shown(email),
              trailing: flagged('email'),
              onTap: canEdit
                  ? () => _editContact(
                      email: email,
                      phone: phone,
                      editPhone: false,
                    )
                  : null,
            ),
            _Item(
              icon: Icons.phone_outlined,
              title: l.profilePhone,
              subtitle: shown(phone),
              trailing: flagged('phone'),
              onTap: canEdit
                  ? () => _editContact(
                      email: email,
                      phone: phone,
                      editPhone: true,
                    )
                  : null,
            ),
            _Item(
              key: const ValueKey('profile-security'),
              icon: Icons.shield_outlined,
              title: l.profileSecurity,
              subtitle: widget.passkeys != null
                  ? l.profileSecurityHint
                  : l.profilePassword,
              trailing: chevron,
              onTap: () => _open(ProfileView.security),
            ),
          ],
        ),
        _Group(
          label: l.profileApp,
          children: [
            _Item(
              icon: Icons.palette_outlined,
              title: l.profileSystem,
              subtitle: l.profileSystemHint,
              trailing: chevron,
              onTap: () => _open(ProfileView.system),
            ),
            if (widget.sendSuggestion != null)
              _Item(
                icon: Icons.lightbulb_outline_rounded,
                title: l.profileSuggestions,
                trailing: chevron,
                onTap: () => _open(ProfileView.suggestions),
              ),
            if (widget.onStartTour != null)
              _Item(
                key: const ValueKey('profile-tour'),
                icon: Icons.tour_outlined,
                title: l.tourReplay,
                trailing: chevron,
                onTap: widget.onStartTour,
              ),
          ],
        ),
        if (widget.onLogout != null) ...[
          const SizedBox(height: 12),
          _Group(
            children: [
              _Item(
                icon: Icons.logout_rounded,
                title: l.profileLogOut,
                danger: true,
                onTap: widget.onLogout,
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildPasswordSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _currentPasswordController,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'Current password',
            labelStyle: TextStyle(color: Colors.grey),
            prefixIcon: Icon(Icons.lock_outline_rounded),
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _newPasswordController,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'New password',
            labelStyle: TextStyle(color: Colors.grey),
            prefixIcon: Icon(Icons.key_rounded),
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _confirmPasswordController,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'Confirm new password',
            labelStyle: TextStyle(color: Colors.grey),
            prefixIcon: Icon(Icons.verified_user_rounded),
          ),
        ),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _isUpdatingPassword ? null : _handlePasswordUpdate,
            icon: _isUpdatingPassword
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2.2),
                  )
                : const Icon(Icons.password_rounded),
            label: Text(
              _isUpdatingPassword ? 'Updating password...' : 'Update password',
            ),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
      ],
    );
  }

  /// Preferences, in the web's order: language first (it makes the rest
  /// readable), the colour, light or dark and the dark shade, then themes.
  Widget _buildSystemSection() {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final theme = widget.themeController;
    final packColors = theme.activePack != null && !theme.packOptions.ownColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.prefsDescription,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: colors.mutedText),
        ),
        const SizedBox(height: 16),
        if (widget.languageController != null) ...[
          _SettingsSection(
            title: l.language,
            mutedColor: colors.mutedText,
            child: _LanguagePicker(controller: widget.languageController!),
          ),
          const SizedBox(height: 24),
        ],
        _SettingsSection(
          title: l.prefsAppearance,
          description: l.prefsAppearanceHint,
          mutedColor: colors.mutedText,
          child: _AccentPicker(
            // While a theme's colours are on, no plain colour is the one.
            selected: packColors ? null : theme.accent,
            onSelected: theme.setAccent,
          ),
        ),
        const SizedBox(height: 24),
        _SettingsSection(
          title: l.prefsTheme,
          description: l.prefsThemeHint,
          mutedColor: colors.mutedText,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<ThemeMode>(
                key: const ValueKey('prefs-mode'),
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: ThemeMode.light,
                    icon: const Icon(Icons.light_mode_outlined, size: 18),
                    label: Text(l.prefsLight),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    icon: const Icon(Icons.dark_mode_outlined, size: 18),
                    label: Text(l.prefsDark),
                  ),
                ],
                selected: {_isDarkMode ? ThemeMode.dark : ThemeMode.light},
                onSelectionChanged: (v) => theme.setThemeMode(v.first),
              ),
              const SizedBox(height: 12),
              Text(
                l.prefsDarkShade,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: colors.mutedText),
              ),
              const SizedBox(height: 6),
              _DarkVariantPicker(
                selected: theme.darkVariant,
                onSelected: theme.setDarkVariant,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _SettingsSection(
          title: l.prefsThemes,
          description: l.prefsThemesHint,
          mutedColor: colors.mutedText,
          child: ThemePacksSection(controller: theme),
        ),
        const DrillDndTile(),
        if (widget.bottomBarEditor != null) ...[
          const SizedBox(height: 24),
          _SettingsSection(
            title: l.phoneBarTitle,
            description: l.phoneBarHint,
            mutedColor: colors.mutedText,
            child: widget.bottomBarEditor!,
          ),
        ],
      ],
    );
  }
}

/// A sub-screen: a back arrow and title, then its body.
class _SubScreen extends StatelessWidget {
  const _SubScreen({
    required this.title,
    required this.onBack,
    required this.child,
  });

  final String title;
  final VoidCallback onBack;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            IconButton(
              onPressed: onBack,
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              icon: const Icon(Icons.arrow_back_rounded),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: child,
        ),
      ],
    );
  }
}

/// The card at the top: photo, name, @username and roles, then the branch.
class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.profile,
    required this.isDarkMode,
    required this.branchController,
    required this.uploadProfilePicture,
    required this.removeProfilePicture,
    required this.onAvatarChanged,
    required this.onError,
  });

  final AppUserProfile profile;
  final bool isDarkMode;
  final BranchController? branchController;
  final Future<String?> Function({
    required int userId,
    required List<int> bytes,
    required String filename,
  })
  uploadProfilePicture;
  final Future<String?> Function({required int userId}) removeProfilePicture;
  final ValueChanged<String?> onAvatarChanged;
  final ValueChanged<String> onError;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = appColorsOf(context);
    final branches = branchController;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              EditableAvatar(
                fullName: profile.fullName,
                imageUrl: profile.profileImageUrl,
                ownerId: profile.id,
                isDarkMode: isDarkMode,
                radius: 30,
                uploadPicture:
                    ({required ownerId, required bytes, required filename}) =>
                        uploadProfilePicture(
                          userId: ownerId,
                          bytes: bytes,
                          filename: filename,
                        ),
                removePicture: ({required ownerId}) =>
                    removeProfilePicture(userId: ownerId),
                onChanged: onAvatarChanged,
                onError: onError,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.fullName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (profile.username != null)
                      Text(
                        '@${profile.username}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 13,
                          color: colors.mutedText,
                        ),
                      ),
                    if (profile.roles.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: [
                          for (final role in profile.roles)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: colors.softBg,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                role,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colors.softText,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (branches != null)
            ListenableBuilder(
              listenable: branches,
              builder: (context, _) {
                final branch = branches.activeBranch;
                if (!branches.canSwitch || branch == null) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Material(
                    color: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: colors.line),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => BranchSwitcher.pick(context, branches),
                      child: SizedBox(
                        height: 44,
                        child: Row(
                          children: [
                            const SizedBox(width: 12),
                            Icon(
                              Icons.apartment_rounded,
                              size: 18,
                              color: colors.accent.solid,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                branch.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.expand_more_rounded,
                              size: 18,
                              color: colors.mutedText,
                            ),
                            const SizedBox(width: 10),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

/// A labelled block of rows on one rounded surface, like the web's `Group`.
class _Group extends StatelessWidget {
  const _Group({this.label, required this.children});

  final String? label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final gap = colors.page;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (label != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text(
              label!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: colors.softText,
              ),
            ),
          ),
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: colors.line),
          ),
          child: Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) Divider(height: 2, thickness: 2, color: gap),
                children[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// One row: leading icon, title with optional subtitle, trailing icon.
/// A small red "!" for a missing profile detail.
class _AttentionBadge extends StatelessWidget {
  const _AttentionBadge();

  @override
  Widget build(BuildContext context) => Container(
    width: 18,
    height: 18,
    alignment: Alignment.center,
    decoration: const BoxDecoration(
      color: Color(0xFFEF4444),
      shape: BoxShape.circle,
    ),
    child: const Text(
      '!',
      style: TextStyle(
        color: Colors.white,
        fontSize: 12,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}

/// "Complete your profile:" and a link per missing detail.
class _ProfileNudge extends StatelessWidget {
  const _ProfileNudge({required this.gaps, required this.onFix});

  final List<String> gaps;
  final ValueChanged<String> onFix;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    const red = Color(0xFFB91C1C);
    String label(String gap) => switch (gap) {
      'photo' => l.profileNudgePhoto,
      'phone' => l.profileNudgePhone,
      _ => l.profileNudgeEmail,
    };
    return Container(
      key: const ValueKey('profile-nudge'),
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0x14EF4444),
        border: Border.all(color: const Color(0x40EF4444)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 2,
        children: [
          const _AttentionBadge(),
          Text(
            l.profileNudgeTitle,
            style: const TextStyle(color: red, fontWeight: FontWeight.w600),
          ),
          for (final gap in gaps)
            InkWell(
              onTap: () => onFix(gap),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  label(gap),
                  style: const TextStyle(
                    color: red,
                    decoration: TextDecoration.underline,
                    decorationColor: red,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = appColorsOf(context);
    final error = theme.colorScheme.error;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Icon(icon, size: 20, color: danger ? error : colors.mutedText),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontSize: 15,
                        color: danger ? error : null,
                        fontWeight: danger ? FontWeight.w600 : null,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 13,
                          color: colors.mutedText,
                        ),
                      ),
                  ],
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: 8), trailing!],
            ],
          ),
        ),
      ),
    );
  }
}

/// One of email or phone, whichever pencil was tapped; the other is sent
/// back unchanged. Pops with what the server saved.
class _EditContactSheet extends StatefulWidget {
  const _EditContactSheet({
    required this.email,
    required this.phone,
    required this.editPhone,
    required this.save,
  });

  final String email;
  final String phone;
  final bool editPhone;
  final Future<ProfileContact> Function({
    required String email,
    required String phone,
  })
  save;

  @override
  State<_EditContactSheet> createState() => _EditContactSheetState();
}

class _EditContactSheetState extends State<_EditContactSheet> {
  late final _email = TextEditingController(text: widget.email);
  late final _phone = TextEditingController(text: widget.phone);
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l = AppLocalizations.of(context);
    final email = _email.text.trim();
    final phone = _phone.text.trim();
    if (!widget.editPhone &&
        email.isNotEmpty &&
        !_emailPattern.hasMatch(email)) {
      setState(() => _error = l.profileInvalidEmail);
      return;
    }
    if (widget.editPhone &&
        phone.isNotEmpty &&
        !_phonePattern.hasMatch(phone)) {
      setState(() => _error = l.profileInvalidPhone);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final saved = await widget.save(email: email, phone: phone);
      if (mounted) Navigator.pop(context, saved);
    } on AuthFailure catch (failure) {
      if (mounted) setState(() => _error = failure.message);
    } catch (_) {
      if (mounted) setState(() => _error = l.profileContactFailed);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.editPhone ? l.profilePhone : l.profileEmail,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            if (widget.editPhone)
              TextField(
                controller: _phone,
                autofocus: true,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: l.profilePhone,
                  prefixIcon: const Icon(Icons.phone_outlined),
                ),
              )
            else
              TextField(
                controller: _email,
                autofocus: true,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: l.profileEmail,
                  prefixIcon: const Icon(Icons.mail_outline_rounded),
                ),
              ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(
                _error!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _saving ? null : () => Navigator.pop(context),
                    child: Text(l.cancel),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _saving ? null : _submit,
                    child: _saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l.save),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The web's Help page: a suggestion box that goes to the school's Telegram
/// group through the bot.
class _SuggestionsForm extends StatefulWidget {
  const _SuggestionsForm({required this.send});

  final Future<void> Function({
    required String message,
    required bool anonymous,
  })?
  send;

  @override
  State<_SuggestionsForm> createState() => _SuggestionsFormState();
}

class _SuggestionsFormState extends State<_SuggestionsForm> {
  final _message = TextEditingController();
  bool _anonymous = false;
  bool _sending = false;
  bool _sent = false;

  @override
  void initState() {
    super.initState();
    _message.addListener(() {
      if (_sent) _sent = false;
      setState(() {});
    });
  }

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  bool get _canSend =>
      widget.send != null && _message.text.trim().length >= 3 && !_sending;

  Future<void> _submit() async {
    if (!_canSend) return;
    final l = AppLocalizations.of(context);
    setState(() => _sending = true);
    try {
      await widget.send!(message: _message.text.trim(), anonymous: _anonymous);
      _message.clear();
      if (!mounted) return;
      FocusScope.of(context).unfocus();
      setState(() => _sent = true);
      showToast(context, l.suggestionsSent, kind: ToastKind.success);
    } catch (error) {
      if (!mounted) return;
      showToast(
        context,
        error is AuthFailure ? error.message : l.suggestionsFailed,
        kind: ToastKind.error,
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = appColorsOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l.suggestionsLead,
          style: theme.textTheme.bodySmall?.copyWith(color: colors.mutedText),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: colors.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.lightbulb_outline_rounded,
                    size: 18,
                    color: colors.softText,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    l.suggestionsPrompt,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _message,
                minLines: 5,
                maxLines: 8,
                maxLength: 3000,
                decoration: InputDecoration(
                  hintText: l.suggestionsHint,
                  counterText: '',
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Checkbox(
                    value: _anonymous,
                    onChanged: (value) =>
                        setState(() => _anonymous = value ?? false),
                  ),
                  GestureDetector(
                    onTap: () => setState(() => _anonymous = !_anonymous),
                    child: Text(l.suggestionsAnonymous),
                  ),
                  const Spacer(),
                  FilledButton.icon(
                    onPressed: _canSend ? _submit : null,
                    icon: _sending
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(
                            _sent ? Icons.check_rounded : Icons.send_rounded,
                            size: 18,
                          ),
                    label: Text(
                      _sent ? l.suggestionsSentButton : l.suggestionsSend,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A titled block within the System settings, matching the web's `Section`.
class _SettingsSection extends StatelessWidget {
  const _SettingsSection({
    required this.title,
    this.description,
    required this.mutedColor,
    required this.child,
  });

  final String title;
  final String? description;
  final Color mutedColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: mutedColor,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 4),
        if (description != null)
          Text(
            description!,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: mutedColor),
          ),
        const SizedBox(height: 14),
        child,
      ],
    );
  }
}

class _LanguagePicker extends StatelessWidget {
  const _LanguagePicker({required this.controller});

  final LanguageController controller;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<String>(
        showSelectedIcon: false,
        segments: [
          for (final option in LanguageController.options.entries)
            ButtonSegment(value: option.key, label: Text(option.value)),
        ],
        selected: {controller.code},
        onSelectionChanged: (picked) => controller.setLanguage(picked.first),
      ),
    );
  }
}

/// The row of accent swatches. The selected one is ticked, the rest dimmed, and its
/// label is spelled out beside the row so the choice is readable, not just
/// colour-coded.
class _AccentPicker extends StatelessWidget {
  const _AccentPicker({required this.selected, required this.onSelected});

  final AppAccent? selected;
  final ValueChanged<AppAccent> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final accent in kAccents)
              Semantics(
                label: accent.label,
                selected: accent.key == selected?.key,
                button: true,
                child: GestureDetector(
                  onTap: () => onSelected(accent),
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 150),
                    opacity: accent.key == selected?.key ? 1 : 0.4,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        gradient: accent.gradient,
                        shape: BoxShape.circle,
                      ),
                      child: accent.key == selected?.key
                          ? const Icon(
                              Icons.check_rounded,
                              size: 22,
                              color: Colors.white,
                            )
                          : null,
                    ),
                  ),
                ),
              ),
          ],
        ),
        if (selected != null) ...[
          const SizedBox(height: 14),
          Text(
            selected!.label,
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ],
    );
  }
}

/// Dark-flavor picker. Each option is a miniature of the app in that shade —
/// three identical dark squares would tell the user nothing.
class _DarkVariantPicker extends StatelessWidget {
  const _DarkVariantPicker({required this.selected, required this.onSelected});

  final AppDarkVariant selected;
  final ValueChanged<AppDarkVariant> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final variant in kDarkVariants)
          Semantics(
            label: variant.label,
            selected: variant.key == selected.key,
            button: true,
            child: GestureDetector(
              onTap: () => onSelected(variant),
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 150),
                opacity: variant.key == selected.key ? 1 : 0.45,
                child: Container(
                  width: 118,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: colors.line),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            height: 62,
                            width: double.infinity,
                            color: variant.background,
                            padding: const EdgeInsets.all(8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Container(
                                  width: 14,
                                  decoration: BoxDecoration(
                                    color: variant.card,
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        height: 6,
                                        width: 46,
                                        decoration: BoxDecoration(
                                          color: variant.line,
                                          borderRadius: BorderRadius.circular(
                                            999,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Expanded(
                                        child: Container(
                                          width: double.infinity,
                                          decoration: BoxDecoration(
                                            color: variant.card,
                                            borderRadius: BorderRadius.circular(
                                              3,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: double.infinity,
                            color: colors.card,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            child: Text(
                              variant.label,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                      if (variant.key == selected.key)
                        const Positioned(
                          right: 6,
                          top: 6,
                          child: SelectedTick(),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ProfileLoadError extends StatelessWidget {
  const _ProfileLoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 280,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded, size: 40),
            const SizedBox(height: 14),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
