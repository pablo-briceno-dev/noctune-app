import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:noctune/core/audio/playback_speed.dart';
import 'package:noctune/core/audio/sleep_timer.dart';
import 'package:noctune/core/l10n/l10n_x.dart';
import 'package:noctune/core/router/app_routes.dart';
import 'package:noctune/core/theme/tokens.dart';
import 'package:noctune/features/player/presentation/playback_sheets.dart';
import 'package:noctune/features/player/presentation/queue_sheet.dart';

class NowPlayingActions extends ConsumerWidget {
  const NowPlayingActions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final speed = ref.watch(playbackSpeedProvider);
    final timer = ref.watch(sleepTimerProvider);
    final timerLabel = !timer.active
        ? l.sleepTimerShort
        : timer.endOfTrack
        ? l.sleepEndOfTrackShort
        : formatRemaining(timer.remaining!);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _Action(
          icon: Icons.queue_music,
          label: l.queueTitle,
          onTap: () => showQueueSheet(context),
        ),
        _Action(
          icon: Icons.speed,
          label: '${formatSpeed(speed)}×',
          active: (speed - 1).abs() > 0.001,
          onTap: () => showSpeedSheet(context),
        ),
        _Action(
          icon: timer.active ? Icons.bedtime : Icons.bedtime_outlined,
          label: timerLabel,
          active: timer.active,
          onTap: () => showSleepTimerSheet(context),
        ),
        if (Platform.isAndroid)
          _Action(
            icon: Icons.equalizer,
            label: l.equalizerTitle,
            onTap: () => context.push(AppRoutes.equalizer),
          ),
      ],
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final color = active
        ? Theme.of(context).colorScheme.primary
        : context.tokens.muted;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              style: TextStyle(
                fontSize: 11,
                color: color,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
