import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vdp_app/features/vithi/providers/vithi_providers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('strip is open on a first launch and remembers a collapsed choice', () async {
    final notifier = CetasikaStripExpandedNotifier();
    addTearDown(notifier.dispose);

    expect(notifier.state, isTrue, reason: 'first launch must reveal the feature');
    await notifier.load();
    expect(notifier.state, isTrue);

    await notifier.setExpanded(false);
    expect(notifier.state, isFalse);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(kCetasikaStripExpandedPreferenceKey), isFalse);

    final restored = CetasikaStripExpandedNotifier();
    addTearDown(restored.dispose);
    await restored.load();
    expect(restored.state, isFalse, reason: 'collapsed preference must survive restart');
  });

  test('strip restores an explicitly open choice', () async {
    SharedPreferences.setMockInitialValues({
      kCetasikaStripExpandedPreferenceKey: true,
    });
    final notifier = CetasikaStripExpandedNotifier();
    addTearDown(notifier.dispose);

    await notifier.load();
    expect(notifier.state, isTrue);
  });
}
