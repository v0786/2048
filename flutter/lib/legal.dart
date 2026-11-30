import 'package:material_ui/material_ui.dart';
import 'legal_content.dart';

enum LegalDocument { privacy, terms, deletion }

void openLegal(BuildContext context, LegalDocument document) => Navigator.of(
  context,
).push(MaterialPageRoute<void>(builder: (_) => LegalPage(document: document)));

class LegalPage extends StatelessWidget {
  const LegalPage({super.key, required this.document});
  final LegalDocument document;
  @override
  Widget build(BuildContext context) {
    final source = legalDocuments[document.name]!;
    return Scaffold(
      appBar: AppBar(
        title: Text(switch (document) {
          LegalDocument.privacy => 'Privacy Policy',
          LegalDocument.terms => 'Terms & Conditions',
          LegalDocument.deletion => 'Data Deletion',
        }),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: SelectionArea(
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  for (final block in source.trim().split('\n\n'))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 18),
                      child: Text(
                        block.replaceFirst(RegExp(r'^#{1,2} '), ''),
                        style: TextStyle(
                          fontSize: block.startsWith('# ')
                              ? 28
                              : block.startsWith('## ')
                              ? 21
                              : 16,
                          fontWeight: block.startsWith('#')
                              ? FontWeight.w700
                              : FontWeight.normal,
                          height: 1.6,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
