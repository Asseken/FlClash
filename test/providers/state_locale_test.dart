import 'package:fl_clash/common/app_localizations.dart';
import 'package:fl_clash/common/app_ports.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/providers/database.dart';
import 'package:fl_clash/providers/state.dart';
import 'package:fl_clash/views/navigation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod/riverpod.dart';

import '../helpers/test_profiles.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    navigationPort = navigation;
    addTearDown(() => navigationPort = null);
    container = ProviderContainer(
      overrides: [profilesProvider.overrideWith(TestProfiles.new)],
    );
  });

  tearDown(() {
    container.dispose();
  });

  test('shared state carries the notification stop action switch', () async {
    loadAppLocalizations(const Locale('en'));
    container.listen(sharedStateProvider, (_, _) {});
    expect(container.read(sharedStateProvider).showStopAction, true);

    container
        .read(appSettingProvider.notifier)
        .update((state) => state.copyWith(showNotificationStopAction: false));
    expect(container.read(sharedStateProvider).showStopAction, false);
  });

  test('shared state follows the locale whose messages are loaded', () async {
    container.listen(sharedStateProvider, (_, _) {});
    loadAppLocalizations(const Locale('en'));
    container.read(loadedLocaleProvider.notifier).value = const Locale('en');
    final en = container.read(sharedStateProvider);

    loadAppLocalizations(const Locale('zh', 'CN'));
    addTearDown(() => loadAppLocalizations(const Locale('en')));
    expect(container.read(sharedStateProvider).stopText, en.stopText);

    container.read(loadedLocaleProvider.notifier).value = const Locale(
      'zh',
      'CN',
    );
    final zh = container.read(sharedStateProvider);
    expect(zh.stopText, isNot(en.stopText));
    expect(zh.proxyTraffic, isNot(en.proxyTraffic));
    expect(zh.directTraffic, isNot(en.directTraffic));
    expect(zh.stopTip, isNot(en.stopTip));
    expect(zh.startTip, isNot(en.startTip));
  });
}
