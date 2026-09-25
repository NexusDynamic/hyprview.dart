import 'package:libhyperscanner/libhyperscanner.dart';
import 'package:signal_viewer/signal_viewer.dart';

/// The stream of port [portIdx] of a device configuration: key `hs:<port>`
/// (what the port setup is saved under), named `Port <n>`.
StreamInfo portStream(HsConfig config, int portIdx, {int? channelCount}) {
  final port = config.port(portIdx);
  final n = channelCount ?? port.nChannels;
  final props = port.channels;
  return StreamInfo(
    key: 'hs:$portIdx',
    name: 'Port $portIdx',
    tag: 'P$portIdx',
    type: port.dataType,
    kind: kindFromType(port.dataType),
    rate: port.samplingRate.toDouble(),
    labels: [
      for (var c = 0; c < n; c++)
        c < props.length && props[c].label.isNotEmpty
            ? props[c].label
            : 'ch${c + 1}',
    ],
    units: [for (var c = 0; c < n; c++) c < props.length ? props[c].unit : ''],
    channels: [for (var c = 0; c < n; c++) ChannelRef(portIdx, c)],
  );
}
