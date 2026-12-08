import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils/localized_names.dart';

/// Renders the bundled markdown documents (PRIVACY_POLICY.md,
/// TERMS_OF_SERVICE.md) with a minimal, dependency-free formatter.
class LegalScreen extends StatelessWidget {
  const LegalScreen({super.key, required this.doc});
  final String doc;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final asset = doc == 'terms' ? 'TERMS_OF_SERVICE.md' : 'PRIVACY_POLICY.md';
    return Scaffold(
      appBar: AppBar(title: Text(doc == 'terms' ? l.terms : l.privacyPolicy)),
      body: FutureBuilder<String>(
        future: rootBundle.loadString(asset),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final text = Theme.of(context).textTheme;
          final lines = snap.data!.split('\n');
          return SelectionArea(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
              itemCount: lines.length,
              itemBuilder: (_, i) {
                final line = lines[i];
                String clean(String s) => s.replaceAll('**', '').replaceAll('`', '');
                if (line.startsWith('# ')) {
                  return Padding(padding: const EdgeInsets.only(top: 12, bottom: 8), child: Text(clean(line.substring(2)), style: text.headlineSmall));
                }
                if (line.startsWith('## ')) {
                  return Padding(padding: const EdgeInsets.only(top: 16, bottom: 6), child: Text(clean(line.substring(3)), style: text.titleLarge));
                }
                if (line.startsWith('### ')) {
                  return Padding(padding: const EdgeInsets.only(top: 12, bottom: 4), child: Text(clean(line.substring(4)), style: text.titleMedium));
                }
                if (line.startsWith('- ') || line.startsWith('* ')) {
                  return Padding(
                    padding: const EdgeInsets.only(left: 8, bottom: 4),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('•  '),
                      Expanded(child: Text(clean(line.substring(2)), style: const TextStyle(height: 1.45))),
                    ]),
                  );
                }
                if (line.trim() == '---') return const Divider(height: 24);
                if (line.trim().isEmpty) return const SizedBox(height: 8);
                return Text(clean(line), style: const TextStyle(height: 1.5));
              },
            ),
          );
        },
      ),
    );
  }
}
