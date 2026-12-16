import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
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
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F3),
      appBar: AppBar(title: Text(l10n.farmerProfile)),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const CircleAvatar(
            radius: 42,
            backgroundColor: Color(0xFFE7F3E8),
            child: Icon(Icons.agriculture, size: 42),
          ),
          StreamBuilder<FarmerPublicProfile?>(
            stream: _profile,
            builder: (context, snapshot) {
              if (snapshot.hasError) return Text(l10n.profileLoadFailed);
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const LinearProgressIndicator();
              }
              final profile = snapshot.data;
              return Column(
                children: [
                  Text(
                    profile?.name ?? l10n.farmer,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  if (profile?.district.isNotEmpty ?? false)
                    Text(profile!.district),
                  if (profile?.description.isNotEmpty ?? false)
                    Text(profile!.description),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          FarmerReviews(farmerUid: widget.farmerUid),
          ReportButton(targetType: 'user', targetId: widget.farmerUid),
        ],
      ),
    );
  }
}
