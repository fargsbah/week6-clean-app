import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// حوار إضافة / تعديل قسم.
///
/// يرجع الاسم المدخل عند الضغط على حفظ، ويرجع null عند الإلغاء.
class CategoryFormDialog extends StatefulWidget {
  final String? initialName;
  final String title;

  const CategoryFormDialog({
    super.key,
    this.initialName,
    required this.title,
  });

  @override
  State<CategoryFormDialog> createState() => _CategoryFormDialogState();
}

class _CategoryFormDialogState extends State<CategoryFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          maxLength: 100,
          textInputAction: TextInputAction.done,
          decoration: const InputDecoration(
            labelText: 'اسم القسم',
            hintText: 'مثال: قسم الإلكترونيات',
            prefixIcon: Icon(Icons.label_outline),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'من فضلك أدخل اسم القسم';
            }
            if (value.trim().length > 100) {
              return 'اسم القسم طويل جداً (الحد الأقصى 100 حرف)';
            }
            return null;
          },
          onFieldSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back<void>(),
          child: const Text('إلغاء'),
        ),
        ElevatedButton(
          onPressed: _submit,
          child: const Text('حفظ'),
        ),
      ],
    );
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      Get.back<String>(result: _controller.text.trim());
    }
  }
}
