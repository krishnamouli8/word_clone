import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

class StatusBar extends StatelessWidget {
  final int wordCount;
  final int charCount;
  final int pageCount;

  const StatusBar({
    super.key,
    required this.wordCount,
    required this.charCount,
    required this.pageCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey[300]!)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Wrap(
                spacing: 16, // Horizontal gap
                runSpacing: 4, // Vertical gap when wrapped
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _StatItem(icon: LucideIcons.files, label: 'Pages', value: pageCount.toString()),
                  _StatItem(icon: LucideIcons.fileText, label: 'Words', value: wordCount.toString()),
                  _StatItem(icon: LucideIcons.type, label: 'Characters', value: charCount.toString()),
                ],
              ),
            ),
            // Hide footer text on very small screens to save space
            if (MediaQuery.of(context).size.width > 450)
              const Text(
                'Made with ❤️ for Ubuntu',
                style: TextStyle(color: Colors.grey, fontSize: 11),
              ),
          ],
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatItem({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Colors.orange[800]),
        const SizedBox(width: 4),
        Text(
          '$label: ',
          style: const TextStyle(fontSize: 11, color: Colors.grey),
        ),
        Text(
          value,
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.orange[900]),
        ),
      ],
    );
  }
}