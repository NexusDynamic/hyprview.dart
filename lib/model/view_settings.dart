import 'stream_info.dart';

enum ScaleMode {
  fixed('Fixed'),
  auto('Auto (shared)'),
  perChannel('Auto (per channel)');

  final String label;
  const ScaleMode(this.label);
}

enum ColourMode { channel, power }

enum PowerStyle {
  trace('Trace colour'),
  heatmap('Lane heatmap'),
  both('Both');

  final String label;
  const PowerStyle(this.label);
}

const highpassPresets = <double?>[null, 0.1, 0.5, 1, 5, 10, 20];
const notchPresets = <double?>[null, 50, 60];

/// The display choices of one tab. Channels are indices into the stream's
/// labels; [scale] is the signal value per lane (e.g. µV/div) in fixed
/// mode.
class ViewSettings {
  final double windowS;
  final ScaleMode scaleMode;
  final double scale;
  final Set<int> hidden;
  final Set<int> bad;
  final bool baseline;

  /// Average reference over the good channels.
  final bool reference;

  /// One trace: the mean of the shown good channels.
  final bool mean;
  final double? highpass;
  final double? notch;
  final ColourMode colour;
  final String powerMetric;
  final PowerStyle powerStyle;

  /// Event channels decoded as Manchester trigger words.
  final Set<int> decoded;

  const ViewSettings({
    this.windowS = 10,
    this.scaleMode = ScaleMode.fixed,
    this.scale = 100,
    this.hidden = const {},
    this.bad = const {},
    this.baseline = true,
    this.reference = false,
    this.mean = false,
    this.highpass,
    this.notch,
    this.colour = ColourMode.channel,
    this.powerMetric = 'rms',
    this.powerStyle = PowerStyle.trace,
    this.decoded = const {},
  });

  ViewSettings copyWith({
    double? windowS,
    ScaleMode? scaleMode,
    double? scale,
    Set<int>? hidden,
    Set<int>? bad,
    bool? baseline,
    bool? reference,
    bool? mean,
    double? Function()? highpass,
    double? Function()? notch,
    ColourMode? colour,
    String? powerMetric,
    PowerStyle? powerStyle,
    Set<int>? decoded,
  }) => ViewSettings(
    windowS: windowS ?? this.windowS,
    scaleMode: scaleMode ?? this.scaleMode,
    scale: scale ?? this.scale,
    hidden: hidden ?? this.hidden,
    bad: bad ?? this.bad,
    baseline: baseline ?? this.baseline,
    reference: reference ?? this.reference,
    mean: mean ?? this.mean,
    highpass: highpass != null ? highpass() : this.highpass,
    notch: notch != null ? notch() : this.notch,
    colour: colour ?? this.colour,
    powerMetric: powerMetric ?? this.powerMetric,
    powerStyle: powerStyle ?? this.powerStyle,
    decoded: decoded ?? this.decoded,
  );

  /// Keep only the choices that apply to [info] (validity rules of the
  /// Python viewer).
  ViewSettings validFor(StreamInfo info) {
    var s = this;
    if (!info.badChannels) s = s.copyWith(bad: const {});
    if (!info.canReference) s = s.copyWith(reference: false);
    if (!info.canMean) s = s.copyWith(mean: false);
    if (!info.filterable) {
      s = s.copyWith(
        highpass: () => null,
        notch: () => null,
        colour: ColourMode.channel,
      );
    }
    return s;
  }
}

/// Defaults a new tab of one kind starts with (Preferences).
class KindDefaults {
  final double windowS;
  final ScaleMode scaleMode;
  final double scale;
  final double? highpass;
  final double? notch;
  final bool reference;

  const KindDefaults({
    this.windowS = 10,
    this.scaleMode = ScaleMode.fixed,
    this.scale = 100,
    this.highpass,
    this.notch,
    this.reference = false,
  });

  static const factory = {
    Kind.eeg: KindDefaults(highpass: 0.5),
    Kind.emg: KindDefaults(highpass: 20),
    Kind.imu: KindDefaults(scaleMode: ScaleMode.perChannel),
    Kind.event: KindDefaults(),
    Kind.other: KindDefaults(scaleMode: ScaleMode.perChannel),
  };

  ViewSettings toSettings() => ViewSettings(
    windowS: windowS,
    scaleMode: scaleMode,
    scale: scale,
    highpass: highpass,
    notch: notch,
    reference: reference,
  );

  Map<String, Object?> toJson() => {
    'window_s': windowS,
    'scale_mode': scaleMode.name,
    'scale': scale,
    'highpass': highpass,
    'notch': notch,
    'reference': reference,
  };

  static KindDefaults fromJson(Map<String, Object?> j, KindDefaults fallback) =>
      KindDefaults(
        windowS: (j['window_s'] as num?)?.toDouble() ?? fallback.windowS,
        scaleMode: ScaleMode.values.firstWhere(
          (m) => m.name == j['scale_mode'],
          orElse: () => fallback.scaleMode,
        ),
        scale: (j['scale'] as num?)?.toDouble() ?? fallback.scale,
        highpass: j.containsKey('highpass')
            ? (j['highpass'] as num?)?.toDouble()
            : fallback.highpass,
        notch: j.containsKey('notch')
            ? (j['notch'] as num?)?.toDouble()
            : fallback.notch,
        reference: j['reference'] as bool? ?? fallback.reference,
      );
}

String formatHz(double? value) => value == null ? 'Off' : '${_g(value)} Hz';

/// "0.5 Hz" -> 0.5; "off", "" or "0" -> null. Accepts a decimal comma.
/// Throws [FormatException] if the text is not a frequency.
double? parseHz(String text) {
  var t = text.trim().toLowerCase();
  if (t.endsWith('hz')) t = t.substring(0, t.length - 2).trim();
  if (t.isEmpty || t == 'off' || t == 'none') return null;
  final value = double.parse(t.replaceAll(',', '.'));
  if (value < 0 || !value.isFinite) throw FormatException('Invalid', text);
  return value == 0 ? null : value;
}

/// A number without trailing zeros, like Python's `:g`.
String _g(double v) {
  if (v == v.roundToDouble()) return v.toInt().toString();
  var s = v.toStringAsPrecision(6);
  if (s.contains('.') && !s.contains('e')) {
    s = s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }
  return s;
}

String formatNumber(double v) => _g(v);
