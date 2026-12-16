import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

class RoleSelectionScreen extends StatelessWidget {
  final VoidCallback onFarmer;
  final VoidCallback onCustomer;
  final VoidCallback onLogin;

  const RoleSelectionScreen({
    super.key,
    required this.onFarmer,
    required this.onCustomer,
    required this.onLogin,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F3),
      appBar: AppBar(
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        title: Text(l10n.chooseRole),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.eco, size: 80, color: Colors.green),

              const SizedBox(height: 20),

              Text(
                l10n.chooseRole,
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 35),

              _roleCard(
                icon: Icons.agriculture,
                title: l10n.farmer,
                description: l10n.farmerDashboard,
                onTap: onFarmer,
              ),

              const SizedBox(height: 20),

              _roleCard(
                icon: Icons.shopping_basket,
                title: l10n.customer,
                description: l10n.customerDashboard,
                onTap: onCustomer,
              ),
              const SizedBox(height: 12),
              TextButton(onPressed: onLogin, child: Text(l10n.login)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _roleCard({
    required IconData icon,
    required String title,
    required String description,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Row(
            children: [
              Icon(icon, size: 48, color: Colors.green),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(description),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios),
            ],
          ),
        ),
      ),
    );
  }
}
