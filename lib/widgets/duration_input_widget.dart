import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// A widget for inputting duration in minutes and seconds
/// Supports minimum duration validation and prevents 0-duration exploits
class DurationInputWidget extends StatefulWidget {
  final int? initialDurationInSeconds;
  final ValueChanged<int> onDurationChanged;
  final String? Function(int?)? validator;
  final int minimumDurationInSeconds;
  final bool enabled;

  const DurationInputWidget({
    super.key,
    this.initialDurationInSeconds,
    required this.onDurationChanged,
    this.validator,
    this.minimumDurationInSeconds = 30, // Default 30 seconds minimum
    this.enabled = true,
  });

  @override
  State<DurationInputWidget> createState() => _DurationInputWidgetState();
}

class _DurationInputWidgetState extends State<DurationInputWidget> {
  late TextEditingController _minutesController;
  late TextEditingController _secondsController;
  
  int get _totalSeconds {
    final minutes = int.tryParse(_minutesController.text) ?? 0;
    final seconds = int.tryParse(_secondsController.text) ?? 0;
    return (minutes * 60) + seconds;
  }

  @override
  void initState() {
    super.initState();
    
    final initialDuration = widget.initialDurationInSeconds ?? 0;
    final minutes = initialDuration ~/ 60;
    final seconds = initialDuration % 60;
    
    _minutesController = TextEditingController(
      text: minutes > 0 ? minutes.toString() : '',
    );
    _secondsController = TextEditingController(
      text: seconds > 0 ? seconds.toString() : '',
    );
    
    // Add listeners to update parent when values change
    _minutesController.addListener(_onDurationChanged);
    _secondsController.addListener(_onDurationChanged);
  }

  @override
  void dispose() {
    _minutesController.dispose();
    _secondsController.dispose();
    super.dispose();
  }

  void _onDurationChanged() {
    final totalSeconds = _totalSeconds;
    widget.onDurationChanged(totalSeconds);
  }

  String? _validateDuration() {
    final totalSeconds = _totalSeconds;
    
    if (totalSeconds == 0) {
      return 'Duration cannot be empty';
    }
    
    if (totalSeconds < widget.minimumDurationInSeconds) {
      final minMinutes = widget.minimumDurationInSeconds ~/ 60;
      final minSeconds = widget.minimumDurationInSeconds % 60;
      
      if (minMinutes > 0 && minSeconds > 0) {
        return 'Minimum duration: ${minMinutes}m ${minSeconds}s';
      } else if (minMinutes > 0) {
        return 'Minimum duration: $minMinutes minute${minMinutes != 1 ? 's' : ''}';
      } else {
        return 'Minimum duration: $minSeconds second${minSeconds != 1 ? 's' : ''}';
      }
    }
    
    // Call custom validator if provided
    if (widget.validator != null) {
      return widget.validator!(totalSeconds);
    }
    
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final errorMessage = _validateDuration();
    final hasError = errorMessage != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            // Minutes input
            Expanded(
              child: TextFormField(
                controller: _minutesController,
                enabled: widget.enabled,
                decoration: InputDecoration(
                  labelText: 'Minutes',
                  hintText: '0',
                  suffixText: 'min',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: hasError ? Colors.red : theme.primaryColor,
                      width: 2,
                    ),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.red, width: 2),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.red, width: 2),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 16,
                  ),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(3), // Max 999 minutes
                ],
              ),
            ),
            const SizedBox(width: 12),
            // Seconds input
            Expanded(
              child: TextFormField(
                controller: _secondsController,
                enabled: widget.enabled,
                decoration: InputDecoration(
                  labelText: 'Seconds',
                  hintText: '30',
                  suffixText: 'sec',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: hasError ? Colors.red : theme.primaryColor,
                      width: 2,
                    ),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.red, width: 2),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.red, width: 2),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 16,
                  ),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  // Custom formatter to limit seconds to 0-59
                  TextInputFormatter.withFunction((oldValue, newValue) {
                    if (newValue.text.isEmpty) return newValue;
                    
                    final number = int.tryParse(newValue.text);
                    if (number == null || number > 59) {
                      return oldValue;
                    }
                    return newValue;
                  }),
                ],
                onChanged: (value) {
                  // Auto-convert seconds > 59 to minutes
                  final seconds = int.tryParse(value);
                  if (seconds != null && seconds > 59) {
                    final additionalMinutes = seconds ~/ 60;
                    final remainingSeconds = seconds % 60;
                    
                    final currentMinutes = int.tryParse(_minutesController.text) ?? 0;
                    _minutesController.text = (currentMinutes + additionalMinutes).toString();
                    _secondsController.text = remainingSeconds.toString();
                  }
                },
              ),
            ),
          ],
        ),
        
        // Error message and helpful hints
        const SizedBox(height: 8),
        if (hasError)
          Row(
            children: [
              const Icon(
                Icons.error_outline,
                color: Colors.red,
                size: 16,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  errorMessage,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.red,
                  ),
                ),
              ),
            ],
          )
        else
          Row(
            children: [
              Icon(
                Icons.info_outline,
                color: Colors.grey[600],
                size: 16,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  'Set a realistic goal duration for your habit',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
              ),
            ],
          ),
        
        // Quick preset buttons
        if (widget.enabled) ...[
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildPresetButton('30s', 30, context),
                const SizedBox(width: 8),
                _buildPresetButton('1m', 60, context),
                const SizedBox(width: 8),
                _buildPresetButton('5m', 300, context),
                const SizedBox(width: 8),
                _buildPresetButton('10m', 600, context),
                const SizedBox(width: 8),
                _buildPresetButton('15m', 900, context),
                const SizedBox(width: 8),
                _buildPresetButton('30m', 1800, context),
                const SizedBox(width: 8),
                _buildPresetButton('1h', 3600, context),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPresetButton(String label, int seconds, BuildContext context) {
    final theme = Theme.of(context);
    final isSelected = _totalSeconds == seconds;
    
    return GestureDetector(
      onTap: () {
        final minutes = seconds ~/ 60;
        final remainingSeconds = seconds % 60;
        
        _minutesController.text = minutes > 0 ? minutes.toString() : '';
        _secondsController.text = remainingSeconds > 0 ? remainingSeconds.toString() : '';
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected 
              ? theme.primaryColor
              : theme.primaryColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: theme.primaryColor.withValues(alpha: 0.3),
          ),
        ),
        child: Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: isSelected ? Colors.white : theme.primaryColor,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

/// Extension to easily format duration for display
extension DurationFormatting on int {
  String toMinutesAndSeconds() {
    final minutes = this ~/ 60;
    final seconds = this % 60;
    
    if (minutes > 0 && seconds > 0) {
      return '${minutes}m ${seconds}s';
    } else if (minutes > 0) {
      return '${minutes}m';
    } else {
      return '${seconds}s';
    }
  }
}
