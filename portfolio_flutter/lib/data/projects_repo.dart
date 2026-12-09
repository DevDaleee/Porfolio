/// Lista de "Outros projetos": primeiro a cópia embutida no app, depois a API em Go.
///
/// A API roda no plano gratuito do Render, que dorme sem uso e leva perto de um
/// minuto para acordar. Por isso o site nunca espera por ela: desenha com a cópia
/// local e troca pela resposta da API quando (e se) ela chegar.
library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import 'content.dart';

/// Endereço da API. Troque no build com `--dart-define=API_URL=...`.
const apiUrl = String.fromEnvironment('API_URL', defaultValue: 'https://devdaleee-portfolio-api.onrender.com');

enum ProjectsSource { bundled, api }

@immutable
class ProjectsState {
  const ProjectsState(this.projects, this.source);
  final List<OtherProject> projects;
  final ProjectsSource source;
}

/// Decodifica o documento `{"version": 1, "projects": [...]}` da API.
List<OtherProject> parseProjects(String body) {
  final json = jsonDecode(body) as Map<String, dynamic>;
  final list = [for (final p in json['projects'] as List) OtherProject.fromJson(p as Map<String, dynamic>)];
  if (list.isEmpty) throw const FormatException('catálogo vazio');
  return list;
}

class ProjectsController extends ValueNotifier<ProjectsState> {
  ProjectsController() : super(const ProjectsState([], ProjectsSource.bundled));

  /// Carrega a cópia embutida. Rápido (asset local): pode ser aguardado antes do runApp.
  Future<void> loadBundled() async {
    final body = await rootBundle.loadString('assets/data/projects.json');
    value = ProjectsState(parseProjects(body), ProjectsSource.bundled);
  }

  /// Busca na API sem bloquear a tela. Qualquer falha mantém a cópia local.
  Future<void> refreshFromApi({http.Client? client, Duration timeout = const Duration(seconds: 75)}) async {
    final c = client ?? http.Client();
    try {
      final res = await c.get(Uri.parse('$apiUrl/api/projects')).timeout(timeout);
      if (res.statusCode != 200) return;
      value = ProjectsState(parseProjects(utf8.decode(res.bodyBytes)), ProjectsSource.api);
    } catch (e) {
      debugPrint('projects: API indisponível, usando a cópia local ($e)');
    } finally {
      if (client == null) c.close();
    }
  }
}
