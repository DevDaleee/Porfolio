import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:portfolio/data/projects_repo.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final bundled = File('assets/data/projects.json').readAsStringSync();

  test('a cópia embutida tem todos os campos de cada card', () {
    final projects = parseProjects(bundled);
    expect(projects, isNotEmpty);
    for (final p in projects) {
      expect(p.id, isNotEmpty);
      expect(p.summary.en, isNotEmpty);
      expect(p.summary.pt, isNotEmpty);
      expect(p.stack, isNotEmpty);
    }
  });

  test('carrega a cópia embutida', () async {
    final c = ProjectsController();
    await c.loadBundled();
    expect(c.value.source, ProjectsSource.bundled);
    expect(c.value.projects.length, parseProjects(bundled).length);
  });

  test('troca pela resposta da API quando ela responde', () async {
    final c = ProjectsController();
    await c.loadBundled();
    final api = MockClient((req) async {
      expect(req.url.path, '/api/projects');
      return http.Response.bytes(
        utf8.encode(
          '{"version":1,"projects":[{"id":"x","name":"Só na API","summary":{"en":"a","pt":"b"},"stack":["Go"]}]}',
        ),
        200,
      );
    });
    await c.refreshFromApi(client: api);
    expect(c.value.source, ProjectsSource.api);
    expect(c.value.projects.single.name, 'Só na API');
  });

  for (final (name, client) in [
    ('erro 503', MockClient((_) async => http.Response('', 503))),
    ('JSON quebrado', MockClient((_) async => http.Response('{', 200))),
    ('lista vazia', MockClient((_) async => http.Response('{"version":1,"projects":[]}', 200))),
    ('sem rede', MockClient((_) async => throw http.ClientException('offline'))),
  ]) {
    test('mantém a cópia local com $name', () async {
      final c = ProjectsController();
      await c.loadBundled();
      await c.refreshFromApi(client: client);
      expect(c.value.source, ProjectsSource.bundled);
      expect(c.value.projects, isNotEmpty);
    });
  }

  test('desiste quando a API demora demais (servidor dormindo)', () async {
    final c = ProjectsController();
    await c.loadBundled();
    final slow = MockClient((_) => Future.delayed(const Duration(seconds: 5), () => http.Response('', 200)));
    await c.refreshFromApi(client: slow, timeout: const Duration(milliseconds: 50));
    expect(c.value.source, ProjectsSource.bundled);
  });
}
