import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

class InteractiveMeasurementInput extends StatefulWidget {
  final String label;
  final String unit;
  final double? lastValue;
  final ValueChanged<double> onChanged;
  final double min;
  final double max;
  final IconData icon;

  const InteractiveMeasurementInput({
    super.key,
    required this.label,
    required this.unit,
    this.lastValue,
    required this.onChanged,
    this.min = 0,
    this.max = 200,
    required this.icon,
  });

  @override
  State<InteractiveMeasurementInput> createState() => _InteractiveMeasurementInputState();
}

class _InteractiveMeasurementInputState extends State<InteractiveMeasurementInput> {
  late TextEditingController _controller;
  double _currentValue = 0;

  @override
  void initState() {
    super.initState();
    _currentValue = widget.lastValue ?? 0;
    _controller = TextEditingController(
      text: _currentValue > 0 ? _currentValue.toStringAsFixed(1) : '',
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleSliderChange(double value) {
    setState(() {
      _currentValue = value;
      _controller.text = value.toStringAsFixed(1);
    });
    widget.onChanged(value);
  }

  void _handleTextChange(String value) {
    final parsed = double.tryParse(value);
    if (parsed != null) {
      setState(() {
        _currentValue = parsed.clamp(widget.min, widget.max);
      });
      widget.onChanged(_currentValue);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final difference = widget.lastValue != null ? _currentValue - widget.lastValue! : 0.0;
    // Context dependent, but let's just show change

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.05),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.deepPurple.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(widget.icon, size: 16, color: AppTheme.deepPurple),
              ),
              const SizedBox(width: 12),
              Text(
                widget.label,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppTheme.textPrimary : AppTheme.lightText,
                ),
              ),
              const Spacer(),
              if (widget.lastValue != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'Last: ${widget.lastValue!.toStringAsFixed(1)} ${widget.unit}',
                    style: TextStyle(
                      fontSize: 10,
                      color: isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary,
                    ),
                  ),
                ),
            ],
          ),
          
          const SizedBox(height: 16),

          // Input & Difference
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  onChanged: _handleTextChange,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                  ],
                  decoration: InputDecoration(
                    suffixText: widget.unit,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    filled: true,
                    fillColor: isDark ? Colors.black.withValues(alpha: 0.2) : Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppTheme.textPrimary : AppTheme.lightText,
                  ),
                ),
              ),
              if (difference != 0) ...[
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: (difference > 0 ? AppTheme.softMint : AppTheme.energeticCoral).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        difference > 0 ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                        size: 14,
                        color: difference > 0 ? AppTheme.softMint : AppTheme.energeticCoral,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        difference.abs().toStringAsFixed(1),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: difference > 0 ? AppTheme.softMint : AppTheme.energeticCoral,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),

          const SizedBox(height: 8),

          // Slider
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppTheme.deepPurple,
              inactiveTrackColor: AppTheme.deepPurple.withValues(alpha: 0.2),
              thumbColor: Colors.white,
              overlayColor: AppTheme.deepPurple.withValues(alpha: 0.1),
              trackHeight: 4,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8, elevation: 4),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
            ),
            child: Slider(
              value: _currentValue.clamp(widget.min, widget.max),
              min: widget.min,
              max: widget.max,
              onChanged: _handleSliderChange,
            ),
          ),
        ],
      ),
    );
  }
}
