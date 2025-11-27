import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

class EditProfileDialog {
  static Future<String?> showTextDialog({
    required BuildContext context,
    required String title,
    required String currentValue,
    String? hint,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
  }) async {
    final controller = TextEditingController(text: currentValue);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? AppTheme.surfaceDark : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          title,
          style: TextStyle(
            color: isDark ? AppTheme.textPrimary : AppTheme.lightText,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade100,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.deepPurple, width: 2),
            ),
          ),
          style: TextStyle(
            color: isDark ? AppTheme.textPrimary : AppTheme.lightText,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(color: isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.deepPurple,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  static Future<String?> showDropdownDialog({
    required BuildContext context,
    required String title,
    required String currentValue,
    required List<String> options,
  }) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    String? selectedValue = currentValue.isNotEmpty && options.contains(currentValue) 
        ? currentValue 
        : null;

    return showDialog<String>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: isDark ? AppTheme.surfaceDark : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            title,
            style: TextStyle(
              color: isDark ? AppTheme.textPrimary : AppTheme.lightText,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: options.map((option) {
              final isSelected = selectedValue == option;
              return InkWell(
                onTap: () {
                  setState(() => selectedValue = option);
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppTheme.deepPurple.withValues(alpha: 0.2)
                        : (isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade100),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? AppTheme.deepPurple : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                        color: isSelected ? AppTheme.deepPurple : (isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        option,
                        style: TextStyle(
                          color: isSelected
                              ? AppTheme.deepPurple
                              : (isDark ? AppTheme.textPrimary : AppTheme.lightText),
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: TextStyle(color: isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary),
              ),
            ),
            ElevatedButton(
              onPressed: selectedValue != null ? () => Navigator.pop(context, selectedValue) : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.deepPurple,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  static Future<DateTime?> showDateDialog({
    required BuildContext context,
    required String title,
    DateTime? currentDate,
  }) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return showDatePicker(
      context: context,
      initialDate: currentDate ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.dark(
              primary: AppTheme.deepPurple,
              onPrimary: Colors.white,
              surface: isDark ? AppTheme.surfaceDark : Colors.white,
              onSurface: isDark ? AppTheme.textPrimary : AppTheme.lightText,
            ),
          ),
          child: child!,
        );
      },
    );
  }

  static Future<double?> showNumberDialog({
    required BuildContext context,
    required String title,
    required double? currentValue,
    String? hint,
    String? suffix,
    double? min,
    double? max,
  }) async {
    final controller = TextEditingController(
      text: currentValue?.toStringAsFixed(1) ?? '',
    );
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? AppTheme.surfaceDark : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          title,
          style: TextStyle(
            color: isDark ? AppTheme.textPrimary : AppTheme.lightText,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
          ],
          decoration: InputDecoration(
            hintText: hint,
            suffixText: suffix,
            filled: true,
            fillColor: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade100,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.deepPurple, width: 2),
            ),
          ),
          style: TextStyle(
            color: isDark ? AppTheme.textPrimary : AppTheme.lightText,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(color: isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              final value = double.tryParse(controller.text);
              if (value != null) {
                if ((min == null || value >= min) && (max == null || value <= max)) {
                  Navigator.pop(context, value);
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.deepPurple,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
