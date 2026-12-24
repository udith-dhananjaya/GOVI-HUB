import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../widgets/govihub_theme.dart';

import '../l10n/app_localizations.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../services/trust_service.dart';
import '../services/user_profile_service.dart';
import '../widgets/customer_welcome_banner.dart';
import '../widgets/farmer_welcome_banner.dart';
import '../widgets/govihub_ui.dart';
import 'trust_widgets.dart';

Future<bool> confirmGoviHubAction(
  BuildContext context,
  String title,
  String action,
) async {
  final l10n = AppLocalizations.of(context)!;
  return await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          scrollable: true,
          title: Text(title),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(action),
            ),
          ],
        ),
      ) ??
      false;
}

class ProfileLogout extends StatefulWidget {
  const ProfileLogout({super.key, required this.onLogout});

  final Future<void> Function() onLogout;

  @override
  State<ProfileLogout> createState() => _ProfileLogoutState();
}

class _ProfileLogoutState extends State<ProfileLogout> {
  bool _busy = false;

  Future<void> _logout() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _busy = true);
    try {
      if (await confirmGoviHubAction(
            context,
            l10n.confirmLogout,
            l10n.logout,
          ) &&
          mounted) {
        await widget.onLogout();
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.authFailed)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(Icons.logout, color: context.dangerColor),
    title: Text(
      AppLocalizations.of(context)!.logout,
      style: TextStyle(color: context.dangerColor),
    ),
    onTap: _busy ? null : _logout,
  );
}

class OwnProfile extends StatefulWidget {
  const OwnProfile({
    super.key,
    required this.farmer,
    required this.onLogout,
    this.profiles,
    this.reviews,
  });

  final bool farmer;
  final Future<void> Function() onLogout;
  final Stream<UserProfile?>? profiles;
  final Stream<List<FarmerReview>>? reviews;

  @override
  State<OwnProfile> createState() => _OwnProfileState();
}

class _OwnProfileState extends State<OwnProfile> {
  late final _profile =
      widget.profiles ??
      UserProfileService.instance.watch(FirebaseAuth.instance.currentUser!.uid);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final farmer = widget.farmer;
    final role = farmer ? l10n.farmer : l10n.customer;
    return GoviHubScaffold(
      title: farmer ? l10n.farmerProfile : l10n.myProfile,
      body: StreamBuilder<UserProfile?>(
        stream: _profile,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return GoviHubScroll(
              children: [GoviHubNotice(l10n.profileLoadFailed)],
            );
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final profile = snapshot.data;
          if (profile == null) {
            return GoviHubScroll(
              children: [GoviHubNotice(l10n.missingProfile)],
            );
          }
          final name = profile.fullName.trim().isEmpty
              ? role
              : profile.fullName;
          final description = [
            role,
            if (profile.district?.isNotEmpty ?? false) profile.district!,
          ].join(' · ');
          return GoviHubScroll(
            children: [
              if (farmer)
                FarmerWelcomeBanner(greeting: name, description: description)
              else
                CustomerWelcomeBanner(greeting: name, description: description),
              GoviHubButton(
                label: l10n.editProfileTitle,
                icon: Icons.edit_outlined,
                onPressed: () => Navigator.pushNamed(
                  context,
                  farmer
                      ? AppRoutes.editFarmerProfile
                      : AppRoutes.editCustomerProfile,
                  arguments: profile,
                ),
              ),
              if ((profile.email?.isNotEmpty ?? false) ||
                  (profile.phone?.isNotEmpty ?? false))
                GoviHubCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GoviHubHeading(l10n.contactDetails),
                      if (profile.email?.isNotEmpty ?? false)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.email_outlined),
                          title: Text(profile.email!),
                          subtitle: Text(l10n.email),
                        ),
                      if (profile.phone?.isNotEmpty ?? false)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.phone_outlined),
                          title: Text(profile.phone!),
                          subtitle: Text(l10n.phoneNumber),
                        ),
                    ],
                  ),
                ),
              if (farmer)
                FarmerReviews(
                  farmerUid: profile.uid,
                  reviews: widget.reviews,
                  showEntries: false,
                ),
              GoviHubCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    if (farmer)
                      _profileLink(
                        context,
                        l10n.myProducts,
                        Icons.inventory_2_outlined,
                        AppRoutes.myProducts,
                      ),
                    _profileLink(
                      context,
                      farmer ? l10n.purchaseRequests : l10n.myRequests,
                      Icons.shopping_bag_outlined,
                      farmer ? AppRoutes.manageRequests : AppRoutes.myRequests,
                    ),
                    if (farmer)
                      _profileLink(
                        context,
                        l10n.ratingsReviews,
                        Icons.star_outline,
                        AppRoutes.ratingsReviews,
                      ),
                    _profileLink(
                      context,
                      l10n.notifications,
                      Icons.notifications_none,
                      farmer
                          ? AppRoutes.farmerNotifications
                          : AppRoutes.customerNotifications,
                    ),
                    if (!farmer)
                      _profileLink(
                        context,
                        l10n.browseProducts,
                        Icons.store_outlined,
                        AppRoutes.browseProducts,
                      ),
                    if (!farmer)
                      _profileLink(
                        context,
                        l10n.matchProducts,
                        Icons.search,
                        AppRoutes.matchProducts,
                      ),
                    _profileLink(
                      context,
                      l10n.settings,
                      Icons.settings_outlined,
                      AppRoutes.settings,
                    ),
                    _profileLink(
                      context,
                      l10n.helpSupport,
                      Icons.help_outline,
                      AppRoutes.helpSupport,
                    ),
                  ],
                ),
              ),
              GoviHubCard(
                padding: EdgeInsets.zero,
                child: ProfileLogout(onLogout: widget.onLogout),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _profileLink(
    BuildContext context,
    String label,
    IconData icon,
    String route,
  ) => ListTile(
    leading: Icon(icon, color: context.accentColor),
    title: Text(label),
    trailing: const Icon(Icons.chevron_right),
    onTap: () => Navigator.pushNamed(context, route),
  );
}

class EditOwnProfile extends StatefulWidget {
  const EditOwnProfile({
    super.key,
    required this.profile,
    this.description = '',
    this.service,
  });

  final UserProfile profile;
  final String description;
  final UserProfileService? service;

  @override
  State<EditOwnProfile> createState() => _EditOwnProfileState();
}

class _EditOwnProfileState extends State<EditOwnProfile> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.profile.fullName);
  late final _email = TextEditingController(text: widget.profile.email);
  late final _phone = TextEditingController(text: widget.profile.phone);
  late final _district = TextEditingController(text: widget.profile.district);
  late final _description = TextEditingController(text: widget.description);
  bool _busy = false;
  bool _confirming = false;

  bool get _dirty =>
      _name.text != widget.profile.fullName ||
      _phone.text != (widget.profile.phone ?? '') ||
      _email.text != (widget.profile.email ?? '') ||
      _district.text != (widget.profile.district ?? '') ||
      _description.text != widget.description;

  Future<void> _leave() async {
    if (_busy || _confirming) return;
    if (!_dirty) {
      Navigator.pop(context);
      return;
    }
    _confirming = true;
    final l10n = AppLocalizations.of(context)!;
    final leave = await confirmGoviHubAction(
      context,
      l10n.discardProfileChanges,
      l10n.leavePage,
    );
    _confirming = false;
    if (leave && mounted) Navigator.pop(context);
  }

  bool get _farmer => widget.profile.role == UserRole.farmer;

  @override
  void dispose() {
    for (final controller in [_name, _email, _phone, _district, _description]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy || !_form.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _busy = true);
    try {
      await (widget.service ?? UserProfileService.instance).edit(
        widget.profile,
        fullName: _name.text.trim(),
        phone: _phone.text.trim(),
        email: _email.text.trim(),
        district: _district.text.trim(),
        description: _description.text.trim(),
      );
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.savedProfile)));
        Navigator.pop(context);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.authFailed)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    bool readOnly = false,
    int maxLength = 120,
    int lines = 1,
    IconData? icon,
    bool requiredField = false,
    TextInputType? keyboard,
    String? Function(String?)? validate,
  }) => TextFormField(
    controller: controller,
    onChanged: (_) => setState(() {}),
    enabled: !_busy,
    readOnly: readOnly,
    maxLength: maxLength,
    maxLines: lines,
    keyboardType: keyboard,
    validator: validate,
    decoration: goviField(
      context,
      label,
      icon: icon,
      required: requiredField,
    ).copyWith(counterText: ''),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PopScope(
      canPop: !_busy && !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: GoviHubScaffold(
        title: l10n.editProfileTitle,
        body: Form(
          key: _form,
          child: GoviHubScroll(
            children: [
              GoviHubCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    GoviHubHeading(l10n.contactDetails),
                    _field(
                      _name,
                      l10n.fullName,
                      icon: Icons.person_outline,
                      requiredField: true,
                      validate: (value) => (value?.trim().isEmpty ?? true)
                          ? l10n.fillAllFields
                          : null,
                    ),
                    _field(
                      _email,
                      _farmer ? l10n.optionalEmail : l10n.email,
                      icon: Icons.email_outlined,
                      readOnly: !_farmer,
                      keyboard: TextInputType.emailAddress,
                      validate: (value) =>
                          !_farmer ||
                              (value?.trim().isEmpty ?? true) ||
                              isValidEmail(value!)
                          ? null
                          : l10n.validEmail,
                    ),
                    _field(
                      _phone,
                      l10n.phoneNumber,
                      icon: Icons.phone_outlined,
                      readOnly: _farmer,
                      keyboard: TextInputType.phone,
                      validate: (value) =>
                          _farmer ||
                              (value?.trim().isEmpty ?? true) ||
                              normalizeSriLankanMobile(value!) != null
                          ? null
                          : l10n.validMobile,
                    ),
                    _field(
                      _district,
                      l10n.optionalDistrict,
                      icon: Icons.place_outlined,
                    ),
                    if (_farmer)
                      _field(
                        _description,
                        l10n.description,
                        icon: Icons.notes_outlined,
                        lines: 3,
                        maxLength: 500,
                      ),
                  ],
                ),
              ),
              GoviHubButton(onPressed: _save, busy: _busy, label: l10n.save),
              TextButton(
                onPressed: _busy ? null : _leave,
                child: Text(l10n.cancel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
