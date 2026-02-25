import 'package:flutter/material.dart';
import '../models/click_config.dart';
import '../theme/app_theme.dart';

/// A clock-style time input widget with individual spinners for h:m:s:ms
class TimePickerInput extends StatefulWidget {
  final String label;
  final IconData? icon;
  final int valueMs;
  final ValueChanged<int> onChanged;
  final bool enabled;
  final int maxHours;

  const TimePickerInput({
    super.key,
    required this.label,
    this.icon,
    required this.valueMs,
    required this.onChanged,
    this.enabled = true,
    this.maxHours = 24,
  });

  @override
  State<TimePickerInput> createState() => _TimePickerInputState();
}

class _TimePickerInputState extends State<TimePickerInput> {
  late TimeParts _parts;

  @override
  void initState() {
    super.initState();
    _parts = TimeParts.fromMs(widget.valueMs);
  }

  @override
  void didUpdateWidget(TimePickerInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.valueMs != widget.valueMs) {
      _parts = TimeParts.fromMs(widget.valueMs);
    }
  }

  void _updatePart({
    int? hours,
    int? minutes,
    int? seconds,
    int? milliseconds,
  }) {
    if (!widget.enabled) return;
    final newParts = TimeParts(
      hours: hours ?? _parts.hours,
      minutes: minutes ?? _parts.minutes,
      seconds: seconds ?? _parts.seconds,
      milliseconds: milliseconds ?? _parts.milliseconds,
    );
    widget.onChanged(newParts.toMs());
  }

  @override
  Widget build(BuildContext context) {
    final opacity = widget.enabled ? 1.0 : 0.5;

    return Opacity(
      opacity: opacity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Label
          Row(
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, color: AppTheme.accentCyan, size: 16),
                const SizedBox(width: 6),
              ],
              Text(
                widget.label,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.5,
                ),
              ),
              const Spacer(),
              // Total ms display
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppTheme.accentCyan.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  widget.valueMs == 0 ? '∞' : _parts.toDisplayString(),
                  style: const TextStyle(
                    color: AppTheme.accentCyan,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Time spinners row
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            decoration: BoxDecoration(
              color: AppTheme.primaryDark.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.glassBorder),
            ),
            child: Row(
              children: [
                _TimeUnitSpinner(
                  label: 'H',
                  value: _parts.hours,
                  min: 0,
                  max: widget.maxHours,
                  enabled: widget.enabled,
                  color: AppTheme.accentBlue,
                  onChanged: (v) => _updatePart(hours: v),
                ),
                _buildSeparator(':'),
                _TimeUnitSpinner(
                  label: 'M',
                  value: _parts.minutes,
                  min: 0,
                  max: 59,
                  enabled: widget.enabled,
                  color: AppTheme.accentCyan,
                  onChanged: (v) => _updatePart(minutes: v),
                ),
                _buildSeparator(':'),
                _TimeUnitSpinner(
                  label: 'S',
                  value: _parts.seconds,
                  min: 0,
                  max: 59,
                  enabled: widget.enabled,
                  color: AppTheme.accentGreen,
                  onChanged: (v) => _updatePart(seconds: v),
                ),
                _buildSeparator('.'),
                _TimeUnitSpinner(
                  label: 'MS',
                  value: _parts.milliseconds,
                  min: 0,
                  max: 999,
                  step: 50,
                  enabled: widget.enabled,
                  color: AppTheme.accentOrange,
                  width: 58,
                  onChanged: (v) => _updatePart(milliseconds: v),
                ),
              ],
            ),
          ),
          // Quick preset buttons
          const SizedBox(height: 8),
          _buildQuickPresets(),
        ],
      ),
    );
  }

  Widget _buildSeparator(String char) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Text(
        char,
        style: TextStyle(
          color: AppTheme.textMuted.withValues(alpha: 0.6),
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildQuickPresets() {
    final presets = <_QuickPreset>[
      _QuickPreset('0', 0),
      _QuickPreset('1s', 1000),
      _QuickPreset('3s', 3000),
      _QuickPreset('5s', 5000),
      _QuickPreset('10s', 10000),
      _QuickPreset('30s', 30000),
      _QuickPreset('1m', 60000),
      _QuickPreset('5m', 300000),
    ];

    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: presets.map((preset) {
        final isSelected = widget.valueMs == preset.ms;
        return GestureDetector(
          onTap: widget.enabled ? () => widget.onChanged(preset.ms) : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppTheme.accentCyan.withValues(alpha: 0.2)
                  : AppTheme.primaryDark.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: isSelected
                    ? AppTheme.accentCyan.withValues(alpha: 0.5)
                    : AppTheme.glassBorder,
              ),
            ),
            child: Text(
              preset.label,
              style: TextStyle(
                color: isSelected ? AppTheme.accentCyan : AppTheme.textMuted,
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _QuickPreset {
  final String label;
  final int ms;
  const _QuickPreset(this.label, this.ms);
}

/// Individual time unit spinner (hours, minutes, seconds, or milliseconds)
class _TimeUnitSpinner extends StatelessWidget {
  final String label;
  final int value;
  final int min;
  final int max;
  final int step;
  final bool enabled;
  final Color color;
  final double width;
  final ValueChanged<int> onChanged;

  const _TimeUnitSpinner({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    this.step = 1,
    this.enabled = true,
    required this.color,
    this.width = 44,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: label == 'MS' ? 2 : 1,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Up button
          _SpinnerButton(
            icon: Icons.keyboard_arrow_up_rounded,
            color: color,
            enabled: enabled && value < max,
            onTap: () =>
                onChanged(((value + step) > max) ? max : (value + step)),
          ),
          const SizedBox(height: 2),
          // Value display
          Container(
            width: width,
            padding: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: color.withValues(alpha: 0.2)),
            ),
            child: Column(
              children: [
                Text(
                  label == 'MS'
                      ? value.toString().padLeft(3, '0')
                      : value.toString().padLeft(2, '0'),
                  style: TextStyle(
                    color: color,
                    fontSize: label == 'MS' ? 16 : 20,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: TextStyle(
                    color: color.withValues(alpha: 0.6),
                    fontSize: 8,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 2),
          // Down button
          _SpinnerButton(
            icon: Icons.keyboard_arrow_down_rounded,
            color: color,
            enabled: enabled && value > min,
            onTap: () =>
                onChanged(((value - step) < min) ? min : (value - step)),
          ),
        ],
      ),
    );
  }
}

class _SpinnerButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final bool enabled;
  final VoidCallback onTap;

  const _SpinnerButton({
    required this.icon,
    required this.color,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 1),
          child: Icon(
            icon,
            color: enabled ? color : AppTheme.textMuted.withValues(alpha: 0.3),
            size: 20,
          ),
        ),
      ),
    );
  }
}
