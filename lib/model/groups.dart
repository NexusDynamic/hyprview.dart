import 'stream_info.dart';

/// The tab name and kind the user gave a port (Port setup).
class PortAssignment {
  final String group;
  final Kind kind;

  const PortAssignment(this.group, this.kind);

  static PortAssignment defaultFor(StreamInfo port) =>
      PortAssignment(port.kind.label.toUpperCase(), port.kind);

  @override
  bool operator ==(Object other) =>
      other is PortAssignment && other.group == group && other.kind == kind;

  @override
  int get hashCode => Object.hash(group, kind);
}

/// One displayed stream made of one or more ports with the same rate.
class StreamGroup {
  final StreamInfo info;
  final List<StreamInfo> members;

  const StreamGroup(this.info, this.members);

  bool get merged => members.length > 1;
}

int portIndex(StreamInfo port) => port.channels.first.port;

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

StreamGroup _group(String name, Kind kind, List<StreamInfo> members) {
  if (members.length == 1) {
    final port = members.first;
    return StreamGroup(
      port.copyWith(kind: kind, name: 'Port ${portIndex(port)} ($name)'),
      members,
    );
  }
  final idx = [for (final m in members) portIndex(m)];
  return StreamGroup(
    StreamInfo(
      key: 'group:$name:${members.first.rate}',
      name: '$name · ports ${portList(idx)}',
      kind: kind,
      rate: members.first.rate,
      labels: [
        for (var i = 0; i < members.length; i++)
          for (final l in members[i].labels) 'P${idx[i]}:$l',
      ],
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
  for (final port in sorted) {
    final a = assignments[portIndex(port)] ?? PortAssignment.defaultFor(port);
    if (port.irregular || a.kind == Kind.event) {
      groups.add(_group(a.group, a.kind, [port]));
      continue;
    }
    pools.putIfAbsent((a.group, port.rate), () => (a.kind, [])).$2.add(port);
  }
  for (final MapEntry(key: (name, _), value: (kind, members))
      in pools.entries) {
    groups.add(_group(name, kind, members));
  }
  groups.sort(
    (a, b) => portIndex(a.members.first) - portIndex(b.members.first),
  );
  return groups;
}
