import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

class CreditsPage extends StatelessWidget {
  const CreditsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Picture credits')),
      body: FutureBuilder<String>(
        future: rootBundle.loadString('assets/images/credits.json'),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const SizedBox();
          final credits = jsonDecode(snapshot.data!) as List<dynamic>;
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: credits.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return const Padding(
                  padding: EdgeInsets.all(8),
                  child: Text(
                    'Pictures from Wikimedia Commons, resized (some cropped).',
                  ),
                );
              }
              final c = credits[index - 1] as Map<String, dynamic>;
              return ListTile(
                title: Text(c['title'] as String),
                subtitle: SelectableText(
                  '${c['author']} · ${c['license']}\n${c['url']}',
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class CreditsButton extends StatelessWidget {
  const CreditsButton({super.key});

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const CreditsPage()),
      ),
      child: const Text('Picture credits | تصاویر کا حوالہ'),
    );
  }
}
