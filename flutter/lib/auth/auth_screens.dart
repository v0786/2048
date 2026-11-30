import 'package:material_ui/material_ui.dart';
import 'auth_service.dart';
import '../legal.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key, required this.auth});
  final GameAuth auth;
  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  bool accepted = false;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(28),
            children: [
              const Icon(
                Icons.auto_awesome,
                size: 54,
                color: Color(0xff65d9be),
              ),
              const SizedBox(height: 20),
              const Text(
                'LUMEN TILES',
                textAlign: TextAlign.center,
                style: TextStyle(letterSpacing: 4),
              ),
              const Text(
                '2048',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 76, fontWeight: FontWeight.w900),
              ),
              const Text('Your next bright move.', textAlign: TextAlign.center),
              const SizedBox(height: 28),
              const Text(
                'Sign in securely with Google or Facebook. We never ask for your provider password.',
              ),
              const SizedBox(height: 16),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: accepted,
                onChanged: widget.auth.busy
                    ? null
                    : (v) => setState(() => accepted = v ?? false),
                title: const Text(
                  'I agree to the Terms & Conditions and have read the Privacy Policy.',
                ),
              ),
              Wrap(
                alignment: WrapAlignment.center,
                children: [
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
                    child: const Text('Data deletion'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              for (final p in ['Google', 'Facebook'])
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: OutlinedButton(
                    onPressed:
                        !accepted || !widget.auth.configured || widget.auth.busy
                        ? null
                        : () => widget.auth.signIn(
                            p.toLowerCase(),
                            acceptedTerms: accepted,
                          ),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Text('Continue with $p'),
                    ),
                  ),
                ),
              if (widget.auth.busy)
                const Center(child: CircularProgressIndicator()),
              if (widget.auth.error != null)
                Text(widget.auth.error!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              const Text(
                'Only basic identity details are requested. Gameplay stays on this device; sign-in does not sync progress.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class AccountScreen extends StatelessWidget {
  const AccountScreen({
    super.key,
    required this.auth,
    required this.clearLocal,
  });
  final GameAuth auth;
  final Future<void> Function() clearLocal;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: auth,
    builder: (context, _) => Scaffold(
      appBar: AppBar(title: const Text('Your account')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(auth.email ?? 'Signed in', style: const TextStyle(fontSize: 20)),
          Text('Sign-in provider: ${auth.provider ?? 'social account'}'),
          const SizedBox(height: 24),
          OutlinedButton(
            onPressed: auth.busy
                ? null
                : () async {
                    await auth.signOut();
                  },
            child: const Text('Sign out'),
          ),
          const Text(
            'Signing out keeps this account’s local progress on this device.',
          ),
          const SizedBox(height: 24),
          TextButton(
            onPressed: auth.busy
                ? null
                : () async {
                    final yes = await showDialog<bool>(
                      context: context,
                      builder: (c) => AlertDialog(
                        title: const Text('Delete your game account?'),
                        content: const Text(
                          'This permanently deletes your game sign-in account and removes this account’s local game progress from this device. It does not delete your Google or Facebook account, cancel store purchases or erase other devices. Sign in again first if requested.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(c, false),
                            child: const Text('Cancel'),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.pop(c, true),
                            child: const Text('Delete account'),
                          ),
                        ],
                      ),
                    );
                    if (yes == true) {
                      var deleted = false;
                      try {
                        await auth.deleteAccount();
                        deleted = true;
                        await clearLocal();
                      } catch (_) {
                        if (deleted && context.mounted) {
                          await showDialog<void>(
                            context: context,
                            builder: (c) => AlertDialog(
                              title: const Text('Account deleted'),
                              content: const Text(
                                'Some local progress could not be erased. Clear this app’s data in your device settings to finish removing local copies.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(c),
                                  child: const Text('OK'),
                                ),
                              ],
                            ),
                          );
                        }
                      } finally {
                        if (deleted) await auth.signOut();
                      }
                    }
                  },
            child: const Text('Delete account & local progress'),
          ),
          if (auth.error != null) Text(auth.error!),
          TextButton(
            onPressed: () => openLegal(context, LegalDocument.deletion),
            child: const Text('How data deletion works'),
          ),
          TextButton(
            onPressed: () => openLegal(context, LegalDocument.privacy),
            child: const Text('Privacy Policy'),
          ),
          TextButton(
            onPressed: () => openLegal(context, LegalDocument.terms),
            child: const Text('Terms & Conditions'),
          ),
        ],
      ),
    ),
  );
}
