import 'package:flutter/material.dart';

import '../models/event_item.dart';

/// Bottom sheet untuk memilih kategori seminar.
class FilterBottomSheet extends StatelessWidget {
  const FilterBottomSheet({super.key, required this.selected});

  final String selected;

  /// Menampilkan sheet dan mengembalikan kategori yang dipilih
  /// (null jika ditutup tanpa memilih).
  static Future<String?> show(BuildContext context, String selected) {
    return showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (_) => FilterBottomSheet(selected: selected),
    );
  }

  @override
  Widget build(BuildContext context) {
    final options = ['Semua', ...eventCategories];

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Filter Kategori',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final category in options)
                  ChoiceChip(
                    label: Text(category),
                    selected: category == selected,
                    onSelected: (_) => Navigator.of(context).pop(category),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
