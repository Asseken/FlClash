import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:test/test.dart';

void main() {
  group('ProxyGroup definition', () {
    const group = ProxyGroup(
      profileId: 7,
      id: 99,
      name: 'Auto',
      type: GroupType.URLTest,
      proxies: ['A'],
      use: [],
      url: 'https://cp.cloudflare.com/generate_204',
      interval: 300,
      timeout: 5000,
      lazy: false,
      filter: '',
      tolerance: 50,
      strategy: LoadBalanceStrategy.roundRobin,
      order: 'a0',
    );

    test('emits only what the core reads', () {
      final definition = group.definition;

      expect(definition['name'], 'Auto');
      expect(definition['type'], 'url-test');
      expect(definition['proxies'], ['A']);
      expect(definition['interval'], 300);
      expect(definition['timeout'], 5000);
      expect(definition['lazy'], false);
      expect(definition.containsKey('profileId'), isFalse);
      expect(definition.containsKey('id'), isFalse);
      expect(definition.containsKey('order'), isFalse);
      expect(definition.containsKey('use'), isFalse);
      expect(definition.containsKey('filter'), isFalse);
      expect(definition.containsKey('max-failed-times'), isFalse);
    });

    test('scopes tolerance and strategy to the types that read them', () {
      expect(group.definition['tolerance'], 50);
      expect(group.definition.containsKey('strategy'), isFalse);

      final balanced = group.copyWith(type: GroupType.LoadBalance).definition;

      expect(balanced['strategy'], 'round-robin');
      expect(balanced.containsKey('tolerance'), isFalse);
    });

    test('emits policy-priority only on a smart group and reads it back', () {
      final weighted = group.copyWith(policyPriority: 'HK:1.5;US:0.8');
      final smart = weighted.copyWith(type: GroupType.Smart);

      expect(weighted.definition.containsKey('policy-priority'), isFalse);
      expect(
        smart.definition,
        containsPair('policy-priority', 'HK:1.5;US:0.8'),
      );
      expect(smart.withDefinitionYaml(smart.definitionYaml), smart);
    });

    test('emits the options mihomo reads for one type only on that type', () {
      final options = group.copyWith(
        defaultSelected: 'A',
        hashKey: 'in-user',
        emptyFallback: 'DIRECT',
      );

      expect(options.definition['empty-fallback'], 'DIRECT');
      expect(options.definition.containsKey('default-selected'), isFalse);
      expect(options.definition.containsKey('hash-key'), isFalse);
      expect(
        options.copyWith(type: GroupType.Selector).definition,
        containsPair('default-selected', 'A'),
      );
      final sticky = options.copyWith(
        type: GroupType.LoadBalance,
        strategy: LoadBalanceStrategy.stickySessions,
      );
      expect(sticky.definition, containsPair('hash-key', 'in-user'));
      expect(
        sticky
            .copyWith(strategy: LoadBalanceStrategy.roundRobin)
            .definition
            .containsKey('hash-key'),
        isFalse,
      );
    });

    test('reads its YAML back and keeps what the YAML does not carry', () {
      final edited = group.withDefinitionYaml(
        group.definitionYaml.replaceFirst('interval: 300', 'interval: 600'),
      );

      expect(edited.id, 99);
      expect(edited.profileId, 7);
      expect(edited.order, 'a0');
      expect(edited.definition, {...group.definition, 'interval': 600});
    });

    test('keeps the options its YAML leaves out and drops a removed line', () {
      final added = group.copyWith(expectedStatus: '', emptyFallback: '');
      final yaml = added.definitionYaml;

      expect(
        added.withDefinitionYaml(
          yaml.replaceFirst('interval: 300', 'interval: 600'),
        ),
        added.copyWith(interval: 600),
      );
      expect(
        added.withDefinitionYaml(yaml.replaceFirst('interval: 300\n', '')),
        added.copyWith(interval: null),
      );
    });

    test('reads a bare number where the group holds text', () {
      final edited = group.withDefinitionYaml(
        'name: 2024\ntype: select\nproxies: [1, A]\nexpected-status: 200\n',
      );

      expect(edited.name, '2024');
      expect(edited.proxies, ['1', 'A']);
      expect(edited.expectedStatus, '200');
    });

    test('emits use-position only for providers placed before a proxy', () {
      final mixed = group.copyWith(
        proxies: ['A', 'B'],
        use: ['p1', 'p2', 'p3'],
        usePosition: {'p1': 1, 'p2': 2, 'p3': -1, 'gone': 0},
      );

      expect(mixed.definition['use-position'], {'p1': 1, 'p3': 0});
      expect(
        group.copyWith(usePosition: {'gone': 0}).definition,
        isNot(contains('use-position')),
      );
    });

    test('reads use-position from its YAML as the core would place it', () {
      final edited = group.withDefinitionYaml(
        'name: Auto\ntype: select\nproxies: [A, B]\nuse: [p1, p2, p3]\n'
        'use-position: {p1: 1, p2: x, p3: 2, gone: 0}\n',
      );
      final mixed = group.copyWith(
        proxies: ['A', 'B'],
        use: ['p1'],
        usePosition: {'p1': 1},
      );
      final stale = group.copyWith(use: ['p1'], usePosition: {'p1': 5});

      expect(edited.usePosition, {'p1': 1});
      expect(
        mixed
            .withDefinitionYaml(
              'name: Auto\ntype: select\nproxies: [A, B]\nuse: [p1]\n',
            )
            .usePosition,
        isNull,
      );
      expect(
        stale
            .withDefinitionYaml(
              'name: Auto\ntype: select\nproxies: [A, B, C, D, E, F]\n'
              'use: [p1]\n',
            )
            .usePosition,
        isNull,
      );
    });

    test('reads include-all as both include-all keys', () {
      for (final (key, keys) in [
        ('include-all', ['include-all-proxies', 'include-all-providers']),
        ('include-all-proxies', ['include-all-proxies']),
        ('include-all-providers', ['include-all-providers']),
      ]) {
        final edited = group.withDefinitionYaml(
          '${group.definitionYaml}$key: true\n',
        );
        expect(edited.definition, {
          ...group.definition,
          for (final key in keys) key: true,
        }, reason: key);
        expect(
          edited.withDefinitionYaml(group.definitionYaml).definition,
          group.definition,
          reason: key,
        );
      }
    });

    test('rejects YAML that is not a named and typed mapping', () {
      for (final content in ['- Auto', 'name: Auto', 'type: select', '{']) {
        expect(
          () => group.withDefinitionYaml(content),
          throwsFormatException,
          reason: content,
        );
      }
    });
  });
}
