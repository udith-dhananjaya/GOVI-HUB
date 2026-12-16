import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.helpSupport),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(Icons.support_agent, size: 90, color: Colors.green),
            const SizedBox(height: 15),

            Text(
              l10n.helpSupport,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            const Text('GoviHub', style: TextStyle(color: Colors.grey)),

            const SizedBox(height: 30),

            _supportCard(Icons.email, l10n.emailSupport, 'support@govihub.com'),

            _supportCard(Icons.phone, l10n.phoneSupport, '+94 77 123 4567'),

            _supportCard(
              Icons.access_time,
              l10n.workingHours,
              'Monday - Friday\n8.00 AM - 5.00 PM',
            ),

            const SizedBox(height: 20),

            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                l10n.faq,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 10),

            _faq(l10n.accountQuestion, l10n.accountAnswer),

            _faq(l10n.contactFarmerQuestion, l10n.contactFarmerAnswer),

            _faq(l10n.onlinePaymentQuestion, l10n.onlinePaymentAnswer),
          ],
        ),
      ),
    );
  }

  Widget _supportCard(IconData icon, String title, String description) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: Colors.green, size: 30),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(description),
      ),
    );
  }

  Widget _faq(String question, String answer) {
    return Card(
      child: ExpansionTile(
        title: Text(
          question,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        children: [
          Padding(padding: const EdgeInsets.all(15), child: Text(answer)),
        ],
      ),
    );
  }
}
