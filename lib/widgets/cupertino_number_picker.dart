import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// iOS-style number picker for weight and reps selection
class CupertinoNumberPicker extends StatefulWidget {
  final String title;
  final double initialValue;
  final double minValue;
  final double maxValue;
  final double step;
  final String suffix;
  final ValueChanged<double> onChanged;

  const CupertinoNumberPicker({
    super.key,
    required this.title,
    required this.initialValue,
    required this.minValue,
    required this.maxValue,
    required this.step,
    required this.suffix,
    required this.onChanged,
  });

  @override
  State<CupertinoNumberPicker> createState() => _CupertinoNumberPickerState();
}

class _CupertinoNumberPickerState extends State<CupertinoNumberPicker> {
  late FixedExtentScrollController _scrollController;
  late double _selectedValue;

  @override
  void initState() {
    super.initState();
    _selectedValue = widget.initialValue;
    
    // Calculate initial index
    final initialIndex = ((widget.initialValue - widget.minValue) / widget.step).round();
    _scrollController = FixedExtentScrollController(initialItem: initialIndex);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  List<double> _generateValues() {
    List<double> values = [];
    for (double i = widget.minValue; i <= widget.maxValue; i += widget.step) {
      values.add(i);
    }
    return values;
  }

  @override
  Widget build(BuildContext context) {
    final values = _generateValues();

    return Container(
      height: 300,
      decoration: const BoxDecoration(
        color: Color(0xFF1E293B),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0xFF334155), width: 0.5),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: () {
                    widget.onChanged(_selectedValue);
                    Navigator.pop(context);
                  },
                  child: const Text(
                    'Done',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF7C3AED),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Picker
          Expanded(
            child: CupertinoPicker(
              scrollController: _scrollController,
              itemExtent: 44,
              diameterRatio: 1.5,
              squeeze: 1.1,
              useMagnifier: true,
              magnification: 1.15,
              backgroundColor: const Color(0xFF1E293B),
              onSelectedItemChanged: (index) {
                HapticFeedback.selectionClick();
                setState(() {
                  _selectedValue = values[index];
                });
                // Update value immediately as user scrolls
                widget.onChanged(_selectedValue);
              },
              children: values.map((value) {
                // Format value based on step
                String displayValue;
                if (widget.step >= 1) {
                  displayValue = value.toInt().toString();
                } else {
                  displayValue = value.toStringAsFixed(1);
                }

                return Center(
                  child: Text(
                    '$displayValue ${widget.suffix}',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

/// Helper function to show the picker modal
Future<double?> showNumberPicker({
  required BuildContext context,
  required String title,
  required double initialValue,
  required double minValue,
  required double maxValue,
  required double step,
  required String suffix,
}) async {
  double? selectedValue;

  await showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (context) => CupertinoNumberPicker(
      title: title,
      initialValue: initialValue,
      minValue: minValue,
      maxValue: maxValue,
      step: step,
      suffix: suffix,
      onChanged: (value) {
        selectedValue = value;
      },
    ),
  );

  return selectedValue;
}
