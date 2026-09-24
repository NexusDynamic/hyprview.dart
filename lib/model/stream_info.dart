import 'package:libhyperscanner/libhyperscanner.dart';

/// Display kind of a stream, which decides its defaults and which
/// processing applies.
enum Kind {
  eeg('EEG'),
  emg('EMG'),
  imu('IMU'),
  event('Event'),
  other('Other');

  final String label;
  const Kind(this.label);
}

/// Map a stream type (a Hyperscanner data type, an LSL stream type) to a
/// display kind.
Kind kindFromType(String type) => switch (type.trim().toLowerCase()) {
  'eeg' => Kind.eeg,
  'emg' || 'exg' || 'ecg' || 'eog' => Kind.emg,
  'imu' || 'gyro' || 'accel' || 'acc' || 'motion' || 'mocap' => Kind.imu,
  'event' || 'markers' || 'marker' || 'trigger' || 'triggers' => Kind.event,
  _ => Kind.other,
};

/// Static description of a stream of multichannel samples: one port, or
/// several streams of a source shown together.
class StreamInfo {
  /// Unique id, e.g. `hs:5` or `group:EEG:500`.
  final String key;
  final String name;

  /// A short name for the stream in the labels of channels merged from
  /// several streams, e.g. `P0` in `P0:ch1`.
  final String tag;
  final Kind kind;

  /// Nominal sampling rate in Hz, 0 for irregular streams.
  final double rate;

  /// Channel names: the device's, or the user's (Port setup).
  final List<String> labels;

  /// The device's channel labels, e.g. `P0:ch1`, whatever the user named
  /// the channels; empty if the same as [labels].
  final List<String> deviceLabels;

  final List<String> units;

  /// Where each channel comes from.
  final List<HsChannelRef> channels;

  const StreamInfo({
    required this.key,
    required this.name,
    String? tag,
    required this.kind,
    required this.rate,
    required this.labels,
    this.deviceLabels = const [],
    required this.units,
    required this.channels,
  }) : tag = tag ?? name;

  int get channelCount => labels.length;

  /// The device's label of [channel].
  String deviceLabel(int channel) =>
      channel < deviceLabels.length ? deviceLabels[channel] : labels[channel];

  /// Whether the user named [channel].
  bool renamed(int channel) => deviceLabel(channel) != labels[channel];

  bool get irregular => rate <= 0;

  /// Whether high-pass and notch filtering make sense.
  bool get filterable => (kind == Kind.eeg || kind == Kind.emg) && rate > 0;

  /// Whether channels can be marked bad (EEG/EMG with more than one).
  bool get badChannels =>
      (kind == Kind.eeg || kind == Kind.emg) && channelCount > 1;

  bool get canReference => badChannels && channelCount > 2;

  bool get canMean => kind != Kind.event && channelCount > 1;

  String unit([int channel = 0]) =>
      channel < units.length ? units[channel] : '';

  /// Indices of the streams (e.g. ports) its channels come from.
  List<int> get streamIndices => {for (final c in channels) c.stream}.toList();

  StreamInfo copyWith({
    String? name,
    Kind? kind,
    List<String>? labels,
    List<String>? deviceLabels,
  }) => StreamInfo(
    key: key,
    name: name ?? this.name,
    tag: tag,
    kind: kind ?? this.kind,
    rate: rate,
    labels: labels ?? this.labels,
    deviceLabels: deviceLabels ?? this.deviceLabels,
    units: units,
    channels: channels,
  );

  /// One port of a device configuration.
  factory StreamInfo.port(HsConfig config, int portIdx, {int? channelCount}) {
    final port = config.port(portIdx);
    final n = channelCount ?? port.nChannels;
    final props = port.channels;
    return StreamInfo(
      key: 'hs:$portIdx',
      name: 'Port $portIdx',
      tag: 'P$portIdx',
      kind: kindFromType(port.dataType),
      rate: port.samplingRate.toDouble(),
      labels: [
        for (var c = 0; c < n; c++)
          c < props.length && props[c].label.isNotEmpty
              ? props[c].label
              : 'ch${c + 1}',
      ],
      units: [
        for (var c = 0; c < n; c++) c < props.length ? props[c].unit : '',
      ],
      channels: [for (var c = 0; c < n; c++) HsChannelRef(portIdx, c)],
    );
  }
}

String prettyUnit(String unit) => unit.toLowerCase() == 'uv' ? 'µV' : unit;
