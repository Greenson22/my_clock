import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

import '../../../../core/presentation/widgets/app_popup_menu.dart';
import '../../service/countdown_model.dart';
import '../../service/countdown_utils.dart';

class TimerCard extends StatelessWidget {
  final CountdownTimer timer;
  final bool isReorderEnabled;
  final VoidCallback onStopAlarm;
  final VoidCallback onResume;
  final VoidCallback onPause;
  final VoidCallback onReset;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const TimerCard({
    super.key,
    required this.timer,
    required this.isReorderEnabled,
    required this.onStopAlarm,
    required this.onResume,
    required this.onPause,
    required this.onReset,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final bool isPaused = timer.isPaused;
    final bool isDone = timer.isDone;
    final Color stateColor;
    final theme = Theme.of(context);

    final ColorScheme colorScheme = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;
    final Color? customColor =
        timer.nameColor != null ? Color(timer.nameColor!) : null;

    if (isDone) {
      stateColor = Colors.orange.shade700;
    } else if (customColor != null) {
      stateColor = customColor;
    } else if (isPaused) {
      stateColor = colorScheme.outline;
    } else {
      stateColor = colorScheme.primary;
    }

    final Color cardBgColor;
    final Color borderColor;
    if (isDone) {
      cardBgColor = isDark
          ? Colors.orange.shade900.withValues(alpha: 0.25)
          : Colors.orange.shade50;
      borderColor = Colors.orange.shade300.withValues(alpha: 0.7);
    } else if (!isPaused) {
      final accentColor = customColor ?? colorScheme.primaryContainer;
      cardBgColor = Color.alphaBlend(
        accentColor.withValues(alpha: isDark ? 0.3 : 0.18),
        colorScheme.surface,
      );
      borderColor = stateColor.withValues(alpha: 0.45);
    } else {
      cardBgColor = colorScheme.surfaceContainerLow;
      borderColor = colorScheme.outlineVariant.withValues(alpha: 0.5);
    }

    final double progress = timer.initialDurationSeconds > 0
        ? (timer.remainingSeconds / timer.initialDurationSeconds).clamp(0.0, 1.0)
        : 0.0;

    return Card(
      elevation: isDone ? 4.0 : (isPaused ? 0.5 : 2.0),
      color: cardBgColor,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: borderColor, width: isDone ? 1.5 : 1.0),
      ),
      clipBehavior:
          Clip.antiAlias, // Penting agar Positioned tidak keluar dari Card
      child: Stack(
        children: [
          InkWell(
            onTap: onEdit,
            borderRadius: BorderRadius.circular(24),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: stateColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          timer.iconChar ?? '⏱️',
                          style: const TextStyle(fontSize: 18),
                        ),
                      ),
                      AppPopupMenuButton<String>(
                        icon: Icons.more_vert_rounded,
                        iconColor: colorScheme.onSurfaceVariant,
                        iconSize: 20,
                        items: const [
                          AppPopupMenuItemData<String>(
                            value: 'reset',
                            label: 'Reset',
                            icon: Icons.refresh_rounded,
                          ),
                          AppPopupMenuItemData<String>(
                            value: 'delete',
                            label: 'Hapus',
                            icon: Icons.delete_outline_rounded,
                            isDestructive: true,
                            showDividerBefore: true,
                          ),
                        ],
                        onSelected: (value) {
                          if (value == 'reset') {
                            onReset();
                          } else if (value == 'delete') {
                            onDelete();
                          }
                        },
                      ),
                    ],
                  ),
                  CircularPercentIndicator(
                    radius: 40.0,
                    lineWidth: 6.0,
                    percent: isDone ? 1.0 : progress,
                    center: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: isDone
                          ? Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.alarm_on_rounded,
                                  size: 20,
                                  color: stateColor,
                                ),
                                const SizedBox(height: 2),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    formatDuration(
                                      timer.initialDurationSeconds,
                                    ),
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      fontFamily: 'monospace',
                                      letterSpacing: -0.5,
                                      color: stateColor,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                formatDuration(timer.remainingSeconds),
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  fontFamily: 'monospace',
                                  letterSpacing: -0.5,
                                  color: customColor ?? colorScheme.onSurface,
                                ),
                              ),
                            ),
                    ),
                    progressColor: stateColor,
                    backgroundColor: stateColor.withValues(alpha: 0.15),
                    circularStrokeCap: CircularStrokeCap.round,
                  ),
                  Column(
                    children: [
                      Text(
                        timer.name,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: timer.nameColor != null
                              ? Color(timer.nameColor!)
                              : colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      if (isDone)
                        FilledButton.icon(
                          icon: const Icon(Icons.alarm_off_rounded, size: 16),
                          label: const Text("Matikan"),
                          onPressed: onStopAlarm,
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.orange.shade700,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 0,
                            ),
                            minimumSize: const Size(0, 34),
                            shape: const StadiumBorder(),
                          ),
                        )
                      else if (isPaused)
                        IconButton.filled(
                          iconSize: 22,
                          icon: const Icon(Icons.play_arrow_rounded),
                          onPressed: onResume,
                          tooltip: 'Lanjutkan',
                          style: IconButton.styleFrom(
                            backgroundColor: colorScheme.primary,
                            foregroundColor: colorScheme.onPrimary,
                            minimumSize: const Size(42, 36),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        )
                      else
                        IconButton.filled(
                          iconSize: 22,
                          icon: const Icon(Icons.pause_rounded),
                          onPressed: onPause,
                          tooltip: 'Jeda',
                          style: IconButton.styleFrom(
                            backgroundColor: colorScheme.secondaryContainer,
                            foregroundColor: colorScheme.onSecondaryContainer,
                            minimumSize: const Size(42, 36),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (isReorderEnabled)
            Positioned(
              top: 6,
              left: 0,
              right: 0,
              child: Align(
                alignment: Alignment.topCenter,
                child: Column(
                  children: [
                    Container(
                      width: 20,
                      height: 2,
                      decoration: BoxDecoration(
                        color: Colors.grey.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Container(
                      width: 20,
                      height: 2,
                      decoration: BoxDecoration(
                        color: Colors.grey.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
