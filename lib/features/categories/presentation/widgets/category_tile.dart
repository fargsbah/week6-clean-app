import 'package:flutter/material.dart';

import '../../domain/entities/category.dart';

/// بطاقة عرض قسم واحد مع زرّي تعديل وحذف.
class CategoryTile extends StatelessWidget {
  final Category category;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final bool enabled;

  const CategoryTile({
    super.key,
    required this.category,
    this.onEdit,
    this.onDelete,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: colorScheme.primaryContainer,
          foregroundColor: colorScheme.onPrimaryContainer,
          child: Text(
            category.id.toString(),
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(
          category.name.isEmpty ? 'قسم بدون اسم' : category.name,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: category.createAt != null && category.createAt!.year != 1
            ? Text('أُنشئ في: ${_formatDate(category.createAt!)}')
            : Text('معرّف القسم: ${category.id}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'تعديل',
              icon: const Icon(Icons.edit_outlined),
              onPressed: enabled ? onEdit : null,
            ),
            IconButton(
              tooltip: 'حذف',
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              onPressed: enabled ? onDelete : null,
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final d = date.toLocal();
    final day = d.day.toString().padLeft(2, '0');
    final month = d.month.toString().padLeft(2, '0');
    return '$day/$month/${d.year}';
  }
}
