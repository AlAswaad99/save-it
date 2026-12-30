import 'package:flutter/material.dart';
import 'package:save_it/core/theme/app_spacing.dart';
import 'package:save_it/core/theme/app_typography.dart';
import 'package:save_it/core/widgets/save_it_card.dart';

class LegalScreen extends StatelessWidget {
  const LegalScreen({required this.title, required this.document, super.key});

  final String title;
  final String document;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: SaveItCard(child: LegalDocument(text: document)),
        ),
      ),
    );
  }
}

/// The bundled documents use blank lines between paragraphs and "# " for headings.
class LegalDocument extends StatelessWidget {
  const LegalDocument({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final paragraphs = text.split('\n\n');
    return SelectionArea(
      child: ListView.separated(
        itemCount: paragraphs.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (context, index) {
          final paragraph = paragraphs[index];
          if (paragraph.startsWith('# ')) {
            return Semantics(
              header: true,
              child: Text(paragraph.substring(2), style: AppType.headline),
            );
          }
          return Text(paragraph, style: AppType.body);
        },
      ),
    );
  }
}
