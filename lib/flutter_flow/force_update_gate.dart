import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '/backend/schema/app_config_record.dart';
import '/flutter_flow/internationalization.dart';

/// Wraps the app and shows a non-dismissible "update required" dialog when
/// the installed build number is below the `min_version_code` configured in
/// the `app_config/settings` Firestore document. This lets a mandatory
/// update be triggered remotely without shipping a new app version just to
/// change the check itself.
class ForceUpdateGate extends StatefulWidget {
  const ForceUpdateGate({super.key, required this.child});

  final Widget child;

  @override
  State<ForceUpdateGate> createState() => _ForceUpdateGateState();
}

class _ForceUpdateGateState extends State<ForceUpdateGate> {
  bool _dialogShown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkForUpdate());
  }

  Future<void> _checkForUpdate() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final currentBuild = int.tryParse(packageInfo.buildNumber) ?? 0;

      final configDoc = await AppConfigRecord.getDocumentOnce(
        AppConfigRecord.collection.doc('settings'),
      );

      if (!configDoc.hasMinVersionCode()) return;
      if (currentBuild >= configDoc.minVersionCode) return;

      final storeUrl = configDoc.hasStoreUrl() && configDoc.storeUrl.isNotEmpty
          ? configDoc.storeUrl
          : 'https://play.google.com/store/apps/details?id=com.mycompany.furbanit';

      _showForceUpdateDialog(storeUrl);
    } catch (_) {
      // If the config can't be read (offline, missing doc, etc.), don't
      // block access to the app.
    }
  }

  void _showForceUpdateDialog(String storeUrl) {
    if (_dialogShown || !mounted) return;
    _dialogShown = true;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => PopScope(
        canPop: false,
        child: AlertDialog(
          icon: const Icon(Icons.system_update, color: Color(0xFF2D6A4F), size: 32),
          title: Text(
            FFLocalizations.of(dialogContext).getText('force_update_title'),
            textAlign: TextAlign.center,
          ),
          content: Text(
            FFLocalizations.of(dialogContext).getText('force_update_message'),
            textAlign: TextAlign.center,
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2D6A4F),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () async {
                  final uri = Uri.parse(storeUrl);
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                },
                child: Text(
                  FFLocalizations.of(dialogContext).getText('force_update_button'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
