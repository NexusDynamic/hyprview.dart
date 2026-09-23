import 'package:flutter_test/flutter_test.dart';
import 'package:hyprview/model/stream_info.dart';
import 'package:hyprview/model/view_settings.dart';
import 'package:hyprview/settings/prefs.dart';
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
}
