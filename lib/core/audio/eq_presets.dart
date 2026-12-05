/// Preakistes definidos para 5 bandas (la cantidad típica en Android).
/// Si el dispositivo tiene otra cantidad, se interpolan
class EqPreset {
  final String id;
  final List<double> gains5;

  const EqPreset(this.id, this.gains5);
}

const eqPresets = <EqPreset>[
  EqPreset('flat', [0, 0, 0, 0, 0]),
  EqPreset('bass', [6, 4, 1, 0, 0]),
  EqPreset('treble', [-1, 0, 1, 4, 6]),
  EqPreset('vocal', [-2, -1, 3, 3, 1]),
  EqPreset('rock', [4, 2, -1, 2, 4]),
  EqPreset('pop', [-1, 2, 4, 2, -1]),
  EqPreset('jazz', [3, 2, -1, 1, 3]),
  EqPreset('classical', [4, 3, -2, 0, 3]),
];

List<double> resampleGains(List<double> gains, int n) {
  if (n <= 0) return const [];
  if (gains.length == n) return List.of(gains);
  if (n == 1) return [gains.first];

  return [
    for (var i = 0; i < n; i++)
      () {
        final pos = i * (gains.length - 1) / (n - 1);
        final lo = pos.floor();
        final hi = pos.ceil();
        return gains[lo] + (gains[hi] - gains[lo]) * (pos - lo);
      }(),
  ];
}
