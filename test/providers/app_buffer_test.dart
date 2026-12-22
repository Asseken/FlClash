import 'dart:typed_data';

import 'package:fl_clash/common/fixed.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod/riverpod.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer();
  });

  tearDown(() {
    container.dispose();
  });

  group('append-backed buffers notify on every arrival', () {
    test('Logs.add advances the generation and reaches listeners', () {
      container.read(logsProvider.notifier).value = FixedList(3);
      final revisions = <int>[];
      final subscription = container.listen(
        logsProvider.select((state) => state.revision),
        (_, next) => revisions.add(next),
      );
      addTearDown(subscription.close);

      final notifier = container.read(logsProvider.notifier);
      notifier.add(Log.app('a'));
      notifier.add(Log.app('b'));

      expect(revisions.length, 2, reason: 'one notification per log line');
      expect(container.read(logsProvider).list.map((log) => log.payload), [
        'a',
        'b',
      ]);
    });

    test('Logs.clear resets the buffer and reaches listeners', () {
      final notifier = container.read(logsProvider.notifier);
      notifier.add(Log.app('before'));
      final revisions = <int>[];
      final subscription = container.listen(
        logsProvider.select((state) => state.revision),
        (_, next) => revisions.add(next),
      );
      addTearDown(subscription.close);

      notifier.clear();

      expect(container.read(logsProvider).list, isEmpty);
      expect(revisions, [0]);
    });

    test('Requests.addRequest reaches listeners', () {
      container.read(requestsProvider.notifier).value = ConnectionLog(3);
      var notifications = 0;
      final subscription = container.listen(
        requestsProvider.select((state) => state.revision),
        (_, _) => notifications++,
      );
      addTearDown(subscription.close);

      container.read(requestsProvider.notifier).addRequests([
        TrackerInfo(
          id: 1,
          start: DateTime.utc(2026),
          metadata: const Metadata(network: 'tcp', host: 'example.com'),
          chains: const ['Proxy'],
          rule: 'DOMAIN',
          rulePayload: 'example.com',
        ),
      ]);

      expect(notifications, 1);
      expect(container.read(requestsProvider).length, 1);
    });

    test('Requests.updateTraffic updates the requests it names', () {
      TrackerInfo request(int id) => TrackerInfo(
        id: id,
        upload: 460,
        start: DateTime.utc(2026),
        metadata: const Metadata(network: 'tcp', host: 'example.com'),
        chains: const ['Proxy'],
        rule: 'DOMAIN',
        rulePayload: 'example.com',
      );
      final notifier = container.read(requestsProvider.notifier);
      notifier.value = ConnectionLog(3);
      notifier.addRequests([request(1)]);
      notifier.addRequests([request(2)]);
      var notifications = 0;
      final subscription = container.listen(
        requestsProvider.select((state) => state.revision),
        (_, _) => notifications++,
      );
      addTearDown(subscription.close);

      notifier.updateTraffic({99: (upload: 1, download: 1)});
      expect(notifications, 0);

      notifier.updateTraffic({
        1: (upload: 520, download: 257835),
        99: (upload: 1, download: 1),
      });

      expect(notifications, 1);
      expect(
        container
            .read(requestsProvider)
            .list
            .map((request) => (request.id, request.upload, request.download)),
        [(1, 520, 257835), (2, 460, 0)],
      );
    });

    test('Requests notifies once per close, sync and closeAll that changes '
        'the log, and not for one that changes nothing', () {
      TrackerInfo request(int id, int second) => TrackerInfo(
        id: id,
        start: DateTime.utc(2026).add(Duration(seconds: second)),
        metadata: const Metadata(network: 'tcp', host: 'example.com'),
        chains: const ['Proxy'],
        rule: 'DOMAIN',
        rulePayload: 'example.com',
      );
      final notifier = container.read(requestsProvider.notifier);
      notifier.value = ConnectionLog(3);
      notifier.addRequests([request(1, 0)]);
      notifier.addRequests([request(2, 1)]);
      notifier.addRequests([request(3, 2)]);
      var notifications = 0;
      final subscription = container.listen(
        requestsProvider.select((state) => state.revision),
        (_, _) => notifications++,
      );
      addTearDown(subscription.close);
      final later = DateTime.utc(2026, 1, 2);
      void listOpen(List<TrackerInfo> open) {
        notifier.poll(
          open,
          Int64List.fromList([
            for (final info in open) trackerDetailHash(info),
          ]),
          later,
        );
      }

      notifier.close([1], at: later);
      expect(notifications, 1);
      notifier.close([1, 99], at: later);
      expect(notifications, 1);

      listOpen([request(3, 2)]);
      expect(notifications, 2);
      expect(container.read(requestsProvider)[2]!.closedAt, later);
      listOpen([request(3, 2)]);
      expect(notifications, 2);

      notifier.closeAll(at: later);
      expect(notifications, 3);
      notifier.closeAll(at: later);
      expect(notifications, 3);
      expect(container.read(requestsProvider).activeCount, 0);
    });

    test('Traffics.addTraffic reaches listeners and clear resets', () {
      container.read(trafficsProvider.notifier).value = FixedList(3);
      var notifications = 0;
      final subscription = container.listen(
        trafficsProvider,
        (_, _) => notifications++,
      );
      addTearDown(subscription.close);

      final notifier = container.read(trafficsProvider.notifier);
      notifier.addTraffic(const Traffic(up: 1, down: 2));
      notifier.addTraffic(const Traffic(up: 3, down: 4));
      expect(notifications, 2);

      notifier.clear();
      expect(notifications, 3);
      expect(container.read(trafficsProvider).length, 0);
    });
  });
}
