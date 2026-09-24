import 'package:flutter_test/flutter_test.dart';
import 'package:hyprview/hyperscanner/hyperscanner_provider.dart';
import 'package:signal_viewer/signal_viewer.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('defaults for new tabs survive a restart', () async {
    SharedPreferences.setMockInitialValues({});
    final a = Preferences();
    await a.load();
    a.defaults[Kind.eeg] = const KindDefaults(
      windowS: 5,
      scale: 50,
      notch: 50,
      refMode: RefMode.average,
    );
    a.lineWidth = 2;
    await a.save();

    final b = Preferences();
    await b.load();
    final eeg = b.defaults[Kind.eeg]!;
    expect(eeg.windowS, 5);
    expect(eeg.scale, 50);
    expect(eeg.highpass, isNull);
    expect(eeg.notch, 50);
    expect(eeg.refMode, RefMode.average);
    expect(b.lineWidth, 2);
  });

  test('source setup and channel names survive a restart', () async {
    SharedPreferences.setMockInitialValues({});
    final a = Preferences();
    await a.load();
    a.sources = {
      'hs:0': const SourceAssignment(
        'EEG',
        Kind.eeg,
        names: {0: 'Fp1', 7: 'Cz'},
      ),
      'hs:5': const SourceAssignment('EMG', Kind.emg),
      'lsl:abc': const SourceAssignment('MOCAP', Kind.imu),
    };
    await a.save();

    final b = Preferences();
    await b.load();
    expect(b.sources, a.sources);
    expect(b.sources['hs:0']!.names, {0: 'Fp1', 7: 'Cz'});
    expect(b.sources['hs:5']!.kind, Kind.emg);
  });

  test('the port setup of earlier versions is read as source setup', () async {
    SharedPreferences.setMockInitialValues({
      'files.ports':
          '{"3": {"group": "EEG", "kind": "eeg", "names": {"1": "Cz"}}}',
    });
    final p = Preferences(extraKeys: HyperscannerProvider().prefsKeys);
    await p.load();
    HyperscannerProvider.migratePortSetup(p);
    expect(p.sources, {
      'hs:3': const SourceAssignment('EEG', Kind.eeg, names: {1: 'Cz'}),
    });
  });
}
