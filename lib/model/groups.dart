import 'package:flutter/foundation.dart';

import 'stream_info.dart';

/// The tab name, kind and channel names the user gave a port (Port setup).
/// They apply to that port of every device and recording.
class PortAssignment {
  final String group;
  final Kind kind;

  /// Names of channels by index (0-based), e.g. the cap position `Cz`.
  final Map<int, String> names;

  const PortAssignment(this.group, this.kind, {this.names = const {}});

  static PortAssignment defaultFor(StreamInfo port) =>
      PortAssignment(port.kind.label.toUpperCase(), port.kind);

  PortAssignment copyWith({
    String? group,
    Kind? kind,
    Map<int, String>? names,
  }) => PortAssignment(
    group ?? this.group,
    kind ?? this.kind,
    names: names ?? this.names,
  );

  @override
  bool operator ==(Object other) =>
      other is PortAssignment &&
      other.group == group &&
      other.kind == kind &&
      mapEquals(other.names, names);

  @override
  int get hashCode => Object.hash(
    group,
    kind,
    Object.hashAllUnordered([
      for (final e in names.entries) Object.hash(e.key, e.value),
    ]),
  );
}

/// One displayed stream made of one or more ports with the same rate.
class StreamGroup {
  final StreamInfo info;
  final List<StreamInfo> members;

  const StreamGroup(this.info, this.members);

  bool get merged => members.length > 1;
}

int portIndex(StreamInfo port) => port.channels.first.stream;

/// "0–3, 5" for ports 0, 1, 2, 3, 5.
String portList(List<int> ports) {
  final runs = <String>[];
  var start = ports.first, prev = ports.first;
  for (final p in [...ports.skip(1), null]) {
    if (p != null && p == prev + 1) {
      prev = p;
      continue;
    }
    runs.add(start == prev ? '$start' : '$start–$prev');
    if (p != null) start = prev = p;
  }
  return runs.join(', ');
}

StreamGroup _group(
  String name,
  Kind kind,
  List<StreamInfo> members,
  Map<int, String> Function(int port) names,
) {
  if (members.length == 1) {
    final port = members.first;
    final n = names(portIndex(port));
    return StreamGroup(
      port.copyWith(
        kind: kind,
        name: 'Port ${portIndex(port)} ($name)',
        labels: [
          for (var c = 0; c < port.labels.length; c++) n[c] ?? port.labels[c],
        ],
        deviceLabels: port.labels,
      ),
      members,
    );
  }
  final idx = [for (final m in members) portIndex(m)];
  final device = [
    for (var i = 0; i < members.length; i++)
      for (final l in members[i].labels) 'P${idx[i]}:$l',
  ];
  return StreamGroup(
    StreamInfo(
      key: 'group:$name:${members.first.rate}',
      name: '$name · ports ${portList(idx)}',
      kind: kind,
      rate: members.first.rate,
      labels: [
        for (var i = 0, k = 0; i < members.length; i++)
          for (var c = 0; c < members[i].labels.length; c++, k++)
            names(idx[i])[c] ?? device[k],
      ],
      deviceLabels: device,
      units: [for (final m in members) ...m.units],
      channels: [for (final m in members) ...m.channels],
    ),
    members,
  );
}

/// Group ports by assigned name and sampling rate, ordered by their first
/// port. Irregular and event ports are never merged.
List<StreamGroup> buildGroups(
  List<StreamInfo> ports,
  Map<int, PortAssignment> assignments,
) {
  final sorted = [...ports]..sort((a, b) => portIndex(a) - portIndex(b));
  final pools = <(String, double), (Kind, List<StreamInfo>)>{};
  final groups = <StreamGroup>[];
  Map<int, String> names(int port) => assignments[port]?.names ?? const {};
  for (final port in sorted) {
    final a = assignments[portIndex(port)] ?? PortAssignment.defaultFor(port);
    if (port.irregular || a.kind == Kind.event) {
      groups.add(_group(a.group, a.kind, [port], names));
      continue;
    }
    pools.putIfAbsent((a.group, port.rate), () => (a.kind, [])).$2.add(port);
  }
  for (final MapEntry(key: (name, _), value: (kind, members))
      in pools.entries) {
    groups.add(_group(name, kind, members, names));
  }
  groups.sort(
    (a, b) => portIndex(a.members.first) - portIndex(b.members.first),
  );
  return groups;
}
