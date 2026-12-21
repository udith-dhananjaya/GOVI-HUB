import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../services/user_profile_service.dart';
import '../widgets/govihub_ui.dart';
import 'trust_widgets.dart';

class OwnProfile extends StatefulWidget {
  const OwnProfile({super.key, required this.farmer, required this.onLogout});

  final bool farmer;
  final Future<void> Function() onLogout;

  @override
  State<OwnProfile> createState() => _OwnProfileState();
}

class _OwnProfileState extends State<OwnProfile> {
  late final _uid = FirebaseAuth.instance.currentUser!.uid;
  late final _profile = UserProfileService.instance.watch(_uid);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F3),
      appBar: AppBar(
        title: Text(widget.farmer ? l10n.farmerProfile : l10n.profile),
        actions: [
          IconButton(
            tooltip: l10n.settings,
            onPressed: () => Navigator.pushNamed(context, AppRoutes.settings),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: StreamBuilder<UserProfile?>(
        stream: _profile,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text(l10n.profileLoadFailed));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final profile = snapshot.data;
          if (profile == null) return Center(child: Text(l10n.missingProfile));
          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              const CircleAvatar(
                radius: 42,
                backgroundColor: Color(0xFFE7F3E8),
                child: Icon(Icons.person, size: 42),
              ),
              const SizedBox(height: 10),
              Text(
                profile.fullName,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              if (profile.email?.isNotEmpty ?? false)
                ListTile(
                  leading: const Icon(Icons.email_outlined),
                  title: Text(profile.email!),
                ),
              if (profile.phone?.isNotEmpty ?? false)
                ListTile(
                  leading: const Icon(Icons.phone_outlined),
                  title: Text(profile.phone!),
                ),
              if (profile.district?.isNotEmpty ?? false)
                ListTile(
                  leading: const Icon(Icons.location_on_outlined),
                  title: Text(profile.district!),
                ),
              if (widget.farmer)
                FarmerReviews(farmerUid: _uid, showEntries: false),
              FilledButton.icon(
                onPressed: () => Navigator.pushNamed(
                  context,
                  widget.farmer
                      ? AppRoutes.editFarmerProfile
                      : AppRoutes.editCustomerProfile,
                  arguments: profile,
                ),
                icon: const Icon(Icons.edit_outlined),
                label: Text(l10n.edit),
              ),
              if (widget.farmer)
                TextButton(
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.ratingsReviews),
                  child: Text(l10n.ratingsReviews),
                ),
              OutlinedButton.icon(
                onPressed: widget.onLogout,
                icon: const Icon(Icons.logout),
                label: Text(l10n.logout),
              ),
            ],
          );
        },
      ),
    );
  }
}

class EditOwnProfile extends StatefulWidget {
  const EditOwnProfile({
    super.key,
    required this.profile,
    this.description = '',
  });

  final UserProfile profile;
  final String description;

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
      await UserProfileService.instance.edit(
        widget.profile,
        fullName: _name.text.trim(),
        phone: _phone.text.trim(),
        email: _email.text.trim(),
        district: _district.text.trim(),
        description: _description.text.trim(),
      );
      if (mounted) Navigator.pop(context);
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
    enabled: !_busy,
    readOnly: readOnly,
    maxLength: maxLength,
    maxLines: lines,
    keyboardType: keyboard,
    validator: validate,
    decoration: goviField(
      label,
      icon: icon,
      required: requiredField,
    ).copyWith(counterText: ''),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PopScope(
      canPop: !_busy,
      child: GoviHubScaffold(
        title: l10n.edit,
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
            ],
          ),
        ),
      ),
    );
  }
}
