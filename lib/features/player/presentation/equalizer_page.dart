import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:noctune/core/audio/eq_presets.dart';
import 'package:noctune/core/audio/equalizer_provider.dart';
import 'package:noctune/core/l10n/l10n_x.dart';
import 'package:noctune/core/theme/tokens.dart';
import 'package:noctune/l10n/app_localizations.dart';

class EqualizerPage extends ConsumerStatefulWidget {
  const EqualizerPage({super.key});

  @override
  ConsumerState<EqualizerPage> createState() => _EqualizerPageState();
}

class _EqualizerPageState extends ConsumerState<EqualizerPage> {
  @override
  void initState() {
    super.initState();
    ref.read(equalizerProvider.notifier).init();
  }

  String _presetName(AppLocalizations l, String id) => switch (id) {
    'flat' => l.eqFlat,
    'bass' => l.eqBass,
    'treble' => l.eqTreble,
    'vocal' => l.eqVocal,
    'rock' => l.eqRock,
    'pop' => l.eqPop,
    'jazz' => l.eqJazz,
    'classical' => l.eqClassical,
    _ => l.eqCustom,
  };

  String _hz(double f) => f >= 1000
      ? '${(f / 1000).toStringAsFixed(f % 1000 == 0 ? 0 : 1)} kHz'
      : '${f.round()} Hz';

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    final eq = ref.watch(equalizerProvider);
    final ctrl = ref.read(equalizerProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text(l.equalizerTitle),
        actions: [
          if (eq.ready)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Switch(value: eq.enabled, onChanged: ctrl.setEnabled),
            ),
        ],
      ),
      body: !eq.supported
          ? _Message(icon: Icons.equalizer, text: l.equalizerUnsupported)
          : !eq.ready
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 16),
                    Text(
                      l.equalizerNeedsAudio,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: t.muted),
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final p in eqPresets)
                      ChoiceChip(
                        label: Text(_presetName(l, p.id)),
                        selected: eq.presetId == p.id,
                        showCheckmark: false,
                        labelStyle: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: eq.presetId == p.id
                              ? Theme.of(context).colorScheme.onPrimary
                              : null,
                        ),
                        onSelected: (_) => ctrl.applyPreset(p.id),
                      ),
                    if (eq.presetId == 'custom')
                      ChoiceChip(
                        label: Text(l.eqCustom),
                        selected: true,
                        showCheckmark: false,
                        labelStyle: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onPrimary,
                        ),
                        onSelected: null,
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < eq.gains.length; i++)
                      Expanded(
                        child: Column(
                          children: [
                            Text(
                              '${eq.gains[i] > 0 ? '+' : ''}${eq.gains[i].toStringAsFixed(0)} dB',
                              style: TextStyle(fontSize: 12, color: t.muted),
                            ),
                            SizedBox(
                              height: 220,
                              child: RotatedBox(
                                quarterTurns: 3,
                                child: Slider(
                                  min: eq.minDb,
                                  max: eq.maxDb,
                                  value: eq.gains[i].clamp(eq.minDb, eq.maxDb),
                                  onChanged: eq.enabled
                                      ? (v) => ctrl.setGain(i, v)
                                      : null,
                                ),
                              ),
                            ),
                            Text(
                              _hz(eq.frequencies[i]),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48, color: context.tokens.muted),
          const SizedBox(height: 12),
          Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(color: context.tokens.muted),
          ),
        ],
      ),
    ),
  );
}
