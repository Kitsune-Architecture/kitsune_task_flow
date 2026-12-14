import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'exceptions_architecture.dart';
import 'pairs_architecture.dart';
import 'scan_architecture.dart';

/// **La coordinación entre dominios** (§5.8, §5.9, R44, R47, R48 y R49).
void main() {
  final files = ScanArchitecture.files();
  final domains = _domains();

  /// El dominio al que pertenece un nombre con [suffix] (`TasksServiceRule`).
  String? domainOf(String name, String suffix) {
    for (final domain in domains.entries) {
      if (name.endsWith('${domain.value}$suffix')) {
        return domain.key;
      }
    }
    return null;
  }

  test('§5.8 · un service use no conoce a ningún otro service', () {
    const services = 'lib/core/uses/services/';
    final found = <String>{};

    for (final file in files.where((file) => file.path.startsWith(services))) {
      final own = file.path.substring(services.length).split('/').first;
      for (final match in RegExp(
        r'\b([A-Z]\w*Service(?:Rule|Use))\b',
      ).allMatches(file.code)) {
        final name = match.group(1)!;
        final other = domainOf(
          name,
          name.endsWith('Rule') ? 'ServiceRule' : 'ServiceUse',
        );
        if (other != null && other != own) {
          found.add('§5.8 · ${file.path} · $other');
        }
      }
    }

    expectRuleArchitecture('§5.8', found);
  });

  test('§5.9, R44 y R47 · las piezas de otro dominio, solo en un caso atómico '
      'declarado o si son del kernel', () {
    // Un modelo de lectura (R44) y un efecto no atómico (R47) usan piezas
    // propias o valores simples: nunca las del otro dominio. Solo el caso
    // atómico declarado usa sus policies y su adapter.
    const services = 'lib/core/uses/services/';
    final rules = ScanArchitecture.rulesByDomain(files);
    final found = <String>{};

    for (final file in files.where((file) => file.path.startsWith(services))) {
      final own = file.path.substring(services.length).split('/').first;
      final allowed = atomicArchitecture[file.path] ?? const <String>{};

      for (final match in RegExp(
        r'\b([A-Z]\w*AdapterUse)\b',
      ).allMatches(file.code)) {
        final other = domainOf(match.group(1)!, 'AdapterUse');
        if (other != null && other != own && !allowed.contains(other)) {
          found.add('§5.9 · ${file.path} · $other');
        }
      }
      // Cualquier nombre: un miembro de un data rule no lleva su sufijo (§6.3).
      for (final match in RegExp(
        r'\b([A-Z]\w*)\b',
      ).allMatches(file.codeWithoutText)) {
        final name = match.group(1)!;
        final other = rules[name];
        if (other != null &&
            other != own &&
            !allowed.contains(other) &&
            !kernelArchitecture.contains(other) &&
            !proofsArchitecture.containsKey(name)) {
          found.add('§5.9 · ${file.path} · $other');
        }
      }
    }

    expectRuleArchitecture('§5.9', found);
  });

  test('§5.9 · cada caso atómico declarado existe', () {
    expect(
      [
        for (final path in atomicArchitecture.keys)
          if (!File(path).existsSync()) path,
      ],
      isEmpty,
      reason: 'Casos atómicos declarados cuyo service ya no existe.',
    );
  });

  test(
    'R49 · un consumer solo usa los contratos declarados, por su dominio',
    () {
      const consumers = 'lib/core/rules/consumers/';
      final found = <String>{};
      final seen = <String>{};

      for (final file in files.where(
        (file) => file.path.startsWith(consumers),
      )) {
        if (file.path.split('/').length < 6) {
          continue;
        }
        final own = file.path.substring(consumers.length).split('/').first;

        for (final name in file.declaredClasses) {
          if (!name.endsWith('ConsumerRule')) {
            continue;
          }
          seen.add(name);
          final declared = coordinatorsArchitecture[name];

          // El coordinador se nombra por su caso de uso y su dominio:
          // `<Caso><Dominio>ConsumerRule`, nunca solo el del dominio.
          if (declared != null &&
              (name == '${domains[own]}ConsumerRule' ||
                  !name.endsWith('${domains[own]}ConsumerRule'))) {
            found.add('R49 · ${file.path} · $name: nombre');
          }

          for (final match in RegExp(
            r'\b([A-Z]\w*ServiceRule)\s+(\w+)',
          ).allMatches(file.code)) {
            final other = domainOf(match.group(1)!, 'ServiceRule');
            final parameter = match.group(2)!;
            if (other == null) {
              continue;
            }
            if (declared == null) {
              if (other != own) {
                found.add('R49 · ${file.path} · $other');
              }
              continue;
            }
            if (!declared.contains(other)) {
              found.add('R49 · ${file.path} · $other');
            }
            // Sus contratos se nombran por su dominio, no `service`.
            if (parameter == 'service' || parameter == '_service') {
              found.add('R49 · ${file.path} · $parameter');
            }
          }
        }
      }

      expect(
        coordinatorsArchitecture.keys.toSet().difference(seen).toList()..sort(),
        isEmpty,
        reason: 'Coordinadores declarados que no existen en consumers/.',
      );
      expectRuleArchitecture('R49', found);
    },
  );

  test('R49 · la lista de pares no tiene ciclos', () {
    final edges = <String, Set<String>>{};

    for (final entry in coordinatorsArchitecture.entries) {
      final owner = domainOf(entry.key, 'ConsumerRule');
      if (owner != null) {
        edges
            .putIfAbsent(owner, () => {})
            .addAll({...entry.value}..remove(owner));
      }
    }
    for (final entry in atomicArchitecture.entries) {
      final owner = entry.key.split('/')[4];
      edges.putIfAbsent(owner, () => {}).addAll(entry.value);
    }

    final cycles = <String>[];
    void visit(String node, List<String> path) {
      if (path.contains(node)) {
        cycles.add([...path, node].join(' → '));
        return;
      }
      for (final next in edges[node] ?? const <String>{}) {
        visit(next, [...path, node]);
      }
    }

    for (final start in edges.keys) {
      visit(start, const []);
    }

    expect(cycles, isEmpty);
  });

  test('R48 · un comprobante solo lo construye su dominio', () {
    final found = <String>{};

    for (final file in files) {
      for (final MapEntry(key: proof, value: domain)
          in proofsArchitecture.entries) {
        final owns =
            file.path.startsWith('lib/core/rules/data/$domain/') ||
            file.path.startsWith('lib/core/uses/services/$domain/');
        if (!owns &&
            RegExp('\\b$proof(?:\\.\\w+)?\\s*\\(').hasMatch(file.code)) {
          found.add('R48 · ${file.path} · $proof');
        }
      }
    }

    expectRuleArchitecture('R48', found);
  });
}

/// Los dominios de `core/`, por sus carpetas, con su nombre en PascalCase; los
/// más largos primero, para que `TasksServiceRule` no caiga en otro dominio
/// cuyo nombre sea el final del suyo.
Map<String, String> _domains() {
  final found = <String, String>{};

  for (final root in ['lib/core/rules/services', 'lib/core/uses/adapters']) {
    for (final entity in Directory(root).listSync()) {
      if (entity is! Directory) {
        continue;
      }
      final name = ScanArchitecture.relative(entity.path).split('/').last;
      found[name] = name
          .split('_')
          .map((part) => part[0].toUpperCase() + part.substring(1))
          .join();
    }
  }

  return Map.fromEntries(
    found.entries.toList()
      ..sort((a, b) => b.value.length.compareTo(a.value.length)),
  );
}
