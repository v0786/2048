import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../main.dart';
import '../controller.dart';
import '../storage.dart';
import '../legal.dart';
import '../legal_content.dart';
import 'auth_service.dart';
import 'auth_screens.dart';

class SessionApp extends StatefulWidget {
  const SessionApp({
    super.key,
    required this.base,
    required this.auth,
    required this.preferences,
  });
  final AppController base;
  final GameAuth auth;
  final SharedPreferences preferences;
  @override
  State<SessionApp> createState() => _SessionAppState();
}

class _SessionAppState extends State<SessionApp> {
  String? current;
  AppController? scoped;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.auth,
    builder: (context, _) {
      final uid = widget.auth.userId;
      if (uid != current) {
        current = uid;
        scoped = uid == null
            ? null
            : AppController(
                GameStore(widget.preferences, namespace: 'account.$uid.'),
                ads: widget.base.ads,
                purchases: widget.base.purchases,
              );
        if (uid != null && widget.auth.acceptedTermsThisAttempt) {
          widget.preferences.setString(
            'account.$uid.legalVersion',
            legalVersion,
          );
        }
      }
      final accepted =
          uid != null &&
          widget.preferences.getString('account.$uid.legalVersion') ==
              legalVersion;
      return LumenApp(
        key: ValueKey('${uid ?? 'signed-out'}.$accepted'),
        controller: scoped ?? widget.base,
        auth: widget.auth,
        entry: uid == null
            ? SignInScreen(auth: widget.auth)
            : !accepted
            ? _Consent(
                onDecline: widget.auth.signOut,
                onAccept: () async {
                  await widget.preferences.setString(
                    'account.$uid.legalVersion',
                    legalVersion,
                  );
                  if (mounted) setState(() {});
                },
              )
            : null,
      );
    },
  );
}

class _Consent extends StatefulWidget {
  const _Consent({required this.onAccept, required this.onDecline});
  final Future<void> Function() onAccept;
  final Future<void> Function() onDecline;
  @override
  State<_Consent> createState() => _ConsentState();
}

class _ConsentState extends State<_Consent> {
  bool checked = false;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Before you play')),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text('Review your game account policies.'),
        TextButton(
          onPressed: () => openLegal(context, LegalDocument.privacy),
          child: const Text('Privacy Policy'),
        ),
        TextButton(
          onPressed: () => openLegal(context, LegalDocument.terms),
          child: const Text('Terms & Conditions'),
        ),
        TextButton(
          onPressed: () => openLegal(context, LegalDocument.deletion),
          child: const Text('Data Deletion Instructions'),
        ),
        CheckboxListTile(
          value: checked,
          onChanged: (v) => setState(() => checked = v ?? false),
          title: const Text(
            'I agree to the Terms & Conditions and have read the Privacy Policy.',
          ),
        ),
        FilledButton(
          onPressed: checked ? widget.onAccept : null,
          child: const Text('Continue to game'),
        ),
        TextButton(
          onPressed: widget.onDecline,
          child: const Text('Decline and sign out'),
        ),
      ],
    ),
  );
}
