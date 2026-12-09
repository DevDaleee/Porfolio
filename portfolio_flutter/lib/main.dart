import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

import 'data/projects_repo.dart';
import 'i18n.dart';
import 'sections/more.dart';
import 'sections/top.dart';
import 'sections/work.dart';
import 'theme.dart';
import 'web_hooks.dart';
import 'widgets/common.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Gera a árvore de semântica no DOM (títulos, textos e links como HTML),
  // o que melhora acessibilidade e a leitura do conteúdo pelos buscadores.
  SemanticsBinding.instance.ensureSemantics();
  final lang = await LangController.load();
  final projects = ProjectsController();
  await projects.loadBundled();
  runApp(PortfolioApp(lang: lang, projects: projects));
  unawaited(projects.refreshFromApi());
  WidgetsBinding.instance.addPostFrameCallback((_) => onFirstFrame());
}

class PortfolioApp extends StatelessWidget {
  const PortfolioApp({super.key, required this.lang, required this.projects});
  final LangController lang;
  final ProjectsController projects;

  @override
  Widget build(BuildContext context) {
    return L10n(
      controller: lang,
      child: Builder(
        builder: (context) => MaterialApp(
          title: context.t(
            'Marcos Lima | Software Engineer · Flutter + Go',
            'Marcos Lima | Engenheiro de Software · Flutter + Go',
          ),
          debugShowCheckedModeBanner: false,
          theme: buildTheme(),
          home: HomePage(projects: projects),
        ),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.projects});
  final ProjectsController projects;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _scroll = ScrollController();
  final _keys = {for (final i in navItems) i.id: GlobalKey()};
  bool _scrolled = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      final scrolled = _scroll.offset > 40;
      if (scrolled != _scrolled) setState(() => _scrolled = scrolled);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _goTo(String id) {
    final ctx = _keys[id]?.currentContext;
    if (ctx == null) return;
    final reduce = MediaQuery.disableAnimationsOf(context);
    Scrollable.ensureVisible(
      ctx,
      duration: reduce ? Duration.zero : const Duration(milliseconds: 600),
      curve: Curves.easeInOutCubic,
    );
  }

  void _toTop() => _scroll.animateTo(
    0,
    duration: MediaQuery.disableAnimationsOf(context)
        ? const Duration(milliseconds: 1)
        : const Duration(milliseconds: 600),
    curve: Curves.easeInOutCubic,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      endDrawer: Drawer(
        backgroundColor: AppColors.surface,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final item in navItems)
                ListTile(
                  title: Text(context.tr(item.label), style: const TextStyle(color: AppColors.text)),
                  onTap: () {
                    Navigator.of(context).pop();
                    _goTo(item.id);
                  },
                ),
              const SizedBox(height: 16),
              const Align(alignment: Alignment.centerLeft, child: CvButton(primary: true)),
            ],
          ),
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            controller: _scroll,
            child: Column(
              children: [
                HeroSection(onProjects: () => _goTo('projects')),
                const MetricsStrip(),
                KeyedSubtree(key: _keys['experience'], child: const ExperienceSection()),
                KeyedSubtree(key: _keys['projects'], child: const CaseStudiesSection()),
                OtherProjectsSection(projects: widget.projects),
                KeyedSubtree(key: _keys['stack'], child: const StackSection()),
                KeyedSubtree(key: _keys['about'], child: const AboutSection()),
                KeyedSubtree(key: _keys['contact'], child: const ContactSection()),
                TerminalFooter(projects: widget.projects),
              ],
            ),
          ),
          NavBar(solid: _scrolled, onSelect: _goTo, onHome: _toTop),
        ],
      ),
    );
  }
}
