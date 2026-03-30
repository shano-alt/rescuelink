import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class SOSButtonWidget extends StatefulWidget {
  final VoidCallback onTap;
  final Function(String) onLongPress;

  const SOSButtonWidget({
    super.key,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  State<SOSButtonWidget> createState() => _SOSButtonWidgetState();
}

class _SOSButtonWidgetState extends State<SOSButtonWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  bool _showQuickSelect = false;

  final List<Map<String, dynamic>> _emergencyTypes = [
    {'type': 'Medical', 'icon': 'local_hospital', 'color': Color(0xFFE53935)},
    {
      'type': 'Fire',
      'icon': 'local_fire_department',
      'color': Color(0xFFFF6D00),
    },
    {'type': 'Flood', 'icon': 'water', 'color': Color(0xFF1565C0)},
    {'type': 'Earthquake', 'icon': 'crisis_alert', 'color': Color(0xFF6D4C41)},
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.06).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        GestureDetector(
          onTap: widget.onTap,
          onLongPress: () {
            HapticFeedback.heavyImpact();
            setState(() => _showQuickSelect = !_showQuickSelect);
          },
          child: AnimatedBuilder(
            animation: _pulseAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: _pulseAnimation.value,
                child: child,
              );
            },
            child: Container(
              width: double.infinity,
              height: 18.h,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFB71C1C), AppTheme.primaryEmergency],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryEmergency.withValues(alpha: 0.45),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CustomIconWidget(
                    iconName: 'warning_amber_rounded',
                    color: Colors.white,
                    size: 40,
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    'SOS',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 4,
                    ),
                  ),
                  Text(
                    'Tap to send emergency signal',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                  SizedBox(height: 0.5.h),
                  Text(
                    'Hold for quick type selection',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.65),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (_showQuickSelect) ...[
          SizedBox(height: 1.5.h),
          Container(
            padding: EdgeInsets.all(3.w),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              boxShadow: AppTheme.elevatedShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Select Emergency Type',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 1.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: _emergencyTypes.map((e) {
                    return GestureDetector(
                      onTap: () {
                        setState(() => _showQuickSelect = false);
                        widget.onLongPress(e['type'] as String);
                      },
                      child: Column(
                        children: [
                          Container(
                            width: 14.w,
                            height: 14.w,
                            decoration: BoxDecoration(
                              color: (e['color'] as Color).withValues(
                                alpha: 0.12,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: CustomIconWidget(
                                iconName: e['icon'] as String,
                                color: e['color'] as Color,
                                size: 26,
                              ),
                            ),
                          ),
                          SizedBox(height: 0.5.h),
                          Text(
                            e['type'] as String,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurface,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
