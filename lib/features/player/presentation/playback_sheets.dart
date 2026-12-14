import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:noctune/core/audio/playback_speed.dart';
import 'package:noctune/core/audio/sleep_timer.dart';
import 'package:noctune/core/l10n/l10n_x.dart';
import 'package:noctune/core/theme/tokens.dart';

Future<void> showSpeedSheet(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  builder: (_) => const _SpeedSheet(),
);

Future<void> showSleepTimerSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _SleepSheet(),
    );

class _SpeedSheet extends ConsumerWidget {
  const _SpeedSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final speed = ref.watch(playbackSpeedProvider);
    final ctl = ref.read(playbackSpeedProvider.notifier);
    final scheme = Theme.of(context).colorScheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l.speedTitle,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Text(
              '${formatSpeed(speed)}×',
              style: TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.w800,
                color: scheme.primary,
              ),
            ),
            Slider(
              min: 0.5,
              max: 2.0,
              divisions: 30,
              value: speed,
              label: '${formatSpeed(speed)}×',
              onChanged: ctl.set,
            ),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              alignment: WrapAlignment.center,
              children: [
                for (final p in speedPresets)
                  ChoiceChip(
                    label: Text('${formatSpeed(p)}×'),
                    selected: (speed - p).abs() < 0.001,
                    showCheckmark: false,
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: (speed - p).abs() < 0.001
                          ? scheme.onPrimary
                          : null,
                    ),
                    onSelected: (_) => ctl.set(p),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: (speed - 1).abs() < 0.001 ? null : () => ctl.set(1.0),
              child: Text(l.speedReset),
            ),
          ],
        ),
      ),
    );
  }
}

class _SleepSheet extends ConsumerWidget {
  const _SleepSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = context.tokens;
    final timer = ref.watch(sleepTimerProvider);
    final ctl = ref.read(sleepTimerProvider.notifier);
    final primary = Theme.of(context).colorScheme.primary;

    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                l.sleepTimerTitle,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (timer.active)
              Container(
                margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Icon(Icons.bedtime, color: primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        timer.endOfTrack
                            ? l.sleepEndOfTrackActive
                            : l.sleepRemaining(
                                formatRemaining(timer.remaining!),
                              ),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    TextButton(
                      onPressed: ctl.cancel,
                      child: Text(l.sleepCancel),
                    ),
                  ],
                ),
              ),
            for (final m in const [15, 30, 45, 60, 90])
              ListTile(
                leading: Icon(Icons.timer_outlined, color: t.muted),
                title: Text(l.sleepMinutes(m)),
                onTap: () {
                  ctl.startMinutes(m);
                  Navigator.pop(context);
                },
              ),
            ListTile(
              leading: Icon(Icons.music_note, color: t.muted),
              title: Text(l.sleepEndOfTrack),
              onTap: () {
                ctl.startEndOfTrack();
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
