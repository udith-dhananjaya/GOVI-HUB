import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../widgets/govihub_ui.dart';
import '../services/user_profile_service.dart';
import 'trust_widgets.dart';

class FarmerDetailsScreen extends StatefulWidget {
  const FarmerDetailsScreen({super.key, required this.farmerUid});

  final String farmerUid;

  @override
  State<FarmerDetailsScreen> createState() => _FarmerDetailsScreenState();
}

class _FarmerDetailsScreenState extends State<FarmerDetailsScreen> {
  late final _profile = UserProfileService.instance.watchFarmer(
    widget.farmerUid,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return GoviHubScaffold(
      title: l10n.farmerProfile,
      body: GoviHubScroll(
        children: [
          GoviHubCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                const Icon(
                  Icons.agriculture_outlined,
                  size: 52,
                  color: goviGreen,
                ),
                StreamBuilder<FarmerPublicProfile?>(
                  stream: _profile,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) return Text(l10n.profileLoadFailed);
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const LinearProgressIndicator(color: goviGreen);
                    }
                    final profile = snapshot.data;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 8,
                      children: [
                        GoviHubHeading(
                          profile?.name ?? l10n.farmer,
                          large: true,
                        ),
                        if (profile?.district.isNotEmpty ?? false)
                          Text(
                            profile!.district,
                            style: const TextStyle(
                              fontSize: 16,
                              color: goviMuted,
                            ),
                          ),
                        if (profile?.description.isNotEmpty ?? false)
                          Text(
                            profile!.description,
                            style: const TextStyle(
                              fontSize: 16,
                              color: goviMuted,
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          GoviHubCard(child: FarmerReviews(farmerUid: widget.farmerUid)),
          ReportButton(targetType: 'user', targetId: widget.farmerUid),
        ],
      ),
    );
  }
}
