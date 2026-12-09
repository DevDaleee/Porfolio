import 'package:material_ui/material_ui.dart';

import '../data/content.dart';
import '../data/projects_repo.dart';
import '../i18n.dart';
import '../theme.dart';
import '../widgets/common.dart';

class ExperienceSection extends StatelessWidget {
  const ExperienceSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Section(
      label: '// experience',
      title: context.t('Experience', 'Experiência'),
      child: Column(children: [for (var i = 0; i < jobs.length; i++) _JobItem(jobs[i], last: i == jobs.length - 1)]),
    );
  }
}

class _JobItem extends StatelessWidget {
  const _JobItem(this.job, {required this.last});
  final Job job;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final wide = MediaQuery.sizeOf(context).width >= Breakpoints.tablet;
    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.tr(job.period), style: mono.copyWith(color: AppColors.go)),
        const SizedBox(height: 4),
        Text(context.tr(job.role), style: t.bodyMedium),
      ],
    );
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Heading(job.company, level: 3, style: t.headlineSmall),
        if (!wide) ...[const SizedBox(height: 6), header],
        const SizedBox(height: 8),
        Text(context.tr(job.context), style: t.bodyMedium?.copyWith(color: AppColors.text)),
        const SizedBox(height: 14),
        for (final b in job.bullets)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: Text('›', style: mono.copyWith(color: AppColors.go, fontSize: 15)),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(context.tr(b), style: t.bodyMedium)),
              ],
            ),
          ),
        const SizedBox(height: 8),
        Chips(job.stack),
        if (job.note != null) ...[
          const SizedBox(height: 12),
          Text(context.tr(job.note!), style: mono.copyWith(fontSize: 12)),
        ],
      ],
    );

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (wide)
            SizedBox(
              width: 200,
              child: Padding(padding: const EdgeInsets.only(top: 4), child: header),
            ),
          Column(
            children: [
              const SizedBox(height: 8),
              Container(
                width: 11,
                height: 11,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.bg,
                  border: Border.all(color: AppColors.go, width: 2),
                ),
              ),
              if (!last) Expanded(child: Container(width: 1, color: AppColors.border)),
            ],
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : 56),
              child: body,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Estudos de caso
// ---------------------------------------------------------------------------

class CaseStudiesSection extends StatelessWidget {
  const CaseStudiesSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Section(
      label: '// case studies',
      title: context.t('Case studies', 'Estudos de caso'),
      lead: context.t(
        'From the screen to the service: how each piece fits together.',
        'Da tela ao serviço: como cada parte se encaixa.',
      ),
      child: const Column(
        children: [
          _CaseStudy(kind: _Case.library),
          SizedBox(height: 24),
          _CaseStudy(kind: _Case.iatrain),
          SizedBox(height: 24),
          _CaseStudy(kind: _Case.brisanet),
        ],
      ),
    );
  }
}

enum _Case { library, iatrain, brisanet }

class _CaseStudy extends StatelessWidget {
  const _CaseStudy({required this.kind});
  final _Case kind;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final wide = MediaQuery.sizeOf(context).width >= Breakpoints.desktop;

    final (
      String tag,
      String title,
      String problem,
      List<String> points,
      List<String> stack,
      Widget links,
    ) = switch (kind) {
      _Case.library => (
        'Go · Flutter',
        context.t('Personal Library', 'Biblioteca Pessoal'),
        context.t(
          'A reading tracker built as Go microservices: two services (books and stats), each with its own PostgreSQL, talking over REST and NATS JetStream events.',
          'App de acompanhamento de leitura em microsserviços Go: dois serviços (livros e estatísticas), cada um com seu PostgreSQL, comunicando por REST e por eventos no NATS JetStream.',
        ),
        [
          context.t(
            'Idempotent consumer for book events; service and handler tests.',
            'Consumidor idempotente para os eventos de livros; testes de serviço e de handlers.',
          ),
          context.t(
            'JWT auth behind an Nginx API gateway; migrations with goose; everything up with Docker Compose.',
            'Autenticação JWT atrás de um API gateway em Nginx; migrações com goose; tudo sobe com Docker Compose.',
          ),
          context.t('Flutter web client in progress.', 'Cliente Flutter web em andamento.'),
        ],
        ['Go', 'chi', 'pgx', 'sqlc', 'goose', 'NATS JetStream', 'PostgreSQL', 'JWT', 'Nginx', 'Docker Compose'],
        ArrowLink(label: context.t('Code', 'Código'), url: 'https://github.com/DevDaleee/my-personal-lib'),
      ),
      _Case.iatrain => (
        'Flutter · Mobile',
        'IATrain',
        context.t(
          'Training app for Android and iOS with ~150 active paying users, built by a 5-person team.',
          'App de treinos para Android e iOS com ~150 usuários ativos pagantes, feito por um time de 5 pessoas.',
        ),
        [
          context.t(
            'Rewrote the codebase with DDD: startup from 6 s to 2.5 s (-58%), fewer crashes, better store ratings.',
            'Reescrevi a base de código com DDD: inicialização de 6 s para 2,5 s (-58%), menos crashes e melhores avaliações.',
          ),
          context.t(
            '50 tests (unit, widget, integration) + 1 E2E; CI/CD with GitHub Actions + Fastlane deploys "release" commits.',
            '50 testes (unitários, de widget e de integração) + 1 E2E; CI/CD com GitHub Actions + Fastlane publica os commits de "release".',
          ),
          context.t(
            'Staging back-end in Docker on an internal server via Tailscale, exposed with ngrok.',
            'Homologação com o back-end em Docker num servidor interno via Tailscale, exposto com ngrok.',
          ),
        ],
        ['Flutter', 'DDD', 'Kotlin', 'Swift', 'GitHub Actions', 'Fastlane', 'Docker'],
        ArrowLink(
          label: 'Google Play',
          url: 'https://play.google.com/store/apps/details?id=com.iatrainltda.iatrain',
          color: AppColors.flutter,
        ),
      ),
      _Case.brisanet => (
        'Flutter · Libraries',
        context.t('Field-safety libraries · Brisanet', 'Bibliotecas de segurança em campo · Brisanet'),
        context.t(
          'An ecosystem of 5 internal libraries used by every Brisanet field technician.',
          'Um ecossistema de 5 bibliotecas internas usadas por todos os técnicos de campo da Brisanet.',
        ),
        [
          context.t(
            'Rewrote a library that was blocking technicians\' work at scale, earning an innovation merit award.',
            'Reescrevi uma biblioteca que travava em massa o trabalho dos técnicos, o que rendeu um mérito de inovação.',
          ),
        ],
        ['Flutter', 'Dart'],
        Text(
          context.t('Internal code — details in interview.', 'Código interno, detalhes em entrevista.'),
          style: mono.copyWith(fontSize: 12),
        ),
      ),
    };

    final visual = switch (kind) {
      _Case.library => _WithScreenshot(
        asset: 'assets/images/prints/library_home.png',
        label: context.t('Personal Library app: home screen', 'App Biblioteca Pessoal: tela inicial'),
        child: const _ArchitectureDiagram(),
      ),
      _Case.iatrain => const _StartupChart(),
      _Case.brisanet => const _LibrariesVisual(),
    };

    final textCol = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(tag, style: mono.copyWith(color: AppColors.go, fontSize: 12)),
        const SizedBox(height: 8),
        Heading(title, level: 3, style: t.headlineSmall),
        const SizedBox(height: 10),
        Text(problem, style: t.bodyMedium?.copyWith(color: AppColors.text)),
        const SizedBox(height: 14),
        for (final p in points)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('›', style: mono.copyWith(color: AppColors.go, fontSize: 15)),
                const SizedBox(width: 10),
                Expanded(child: Text(p, style: t.bodyMedium)),
              ],
            ),
          ),
        const SizedBox(height: 8),
        Chips(stack),
        const SizedBox(height: 16),
        links,
      ],
    );

    return Panel(
      child: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: textCol),
                const SizedBox(width: 40),
                Expanded(child: visual),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [textCol, const SizedBox(height: 28), visual],
            ),
    );
  }
}

/// Print real do app numa moldura de celular, ao lado do visual do estudo de caso.
class _WithScreenshot extends StatelessWidget {
  const _WithScreenshot({required this.asset, required this.label, required this.child});
  final String asset;
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final phone = PhoneFrame(asset: asset, label: label, width: 190);
    return LayoutBuilder(
      builder: (context, c) => c.maxWidth >= 500
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                phone,
                const SizedBox(width: 20),
                Expanded(child: child),
              ],
            )
          : Column(children: [phone, const SizedBox(height: 20), child]),
    );
  }
}

/// Diagrama: cliente Flutter → gateway Nginx → serviços Go ↔ NATS, cada um com seu Postgres.
class _ArchitectureDiagram extends StatelessWidget {
  const _ArchitectureDiagram();

  @override
  Widget build(BuildContext context) {
    Widget box(String title, String sub, Color color) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: mono.copyWith(color: AppColors.text, fontSize: 12, fontWeight: FontWeight.w500),
          ),
          Text(sub, style: mono.copyWith(fontSize: 10.5)),
        ],
      ),
    );
    Widget arrow(String label) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        children: [
          Container(width: 1, height: 12, color: AppColors.border),
          Text(label, style: mono.copyWith(fontSize: 10)),
          const Icon(Icons.arrow_downward, size: 12, color: AppColors.textMuted),
        ],
      ),
    );

    return Semantics(
      label: context.t(
        'Architecture: Flutter web client, Nginx gateway with JWT, books and stats services in Go, each with PostgreSQL, connected by NATS JetStream.',
        'Arquitetura: cliente Flutter web, gateway Nginx com JWT, serviços de livros e estatísticas em Go, cada um com PostgreSQL, ligados pelo NATS JetStream.',
      ),
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF0D131A),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            box('Flutter web', context.t('client', 'cliente'), AppColors.flutter),
            arrow('HTTPS'),
            box('Nginx gateway', 'JWT', AppColors.textMuted),
            arrow('REST'),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      box('books', 'Go · chi · sqlc', AppColors.go),
                      arrow('pgx'),
                      box('PostgreSQL', 'books', AppColors.textMuted),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 10, left: 6, right: 6),
                  child: Column(
                    children: [
                      Text('publish →', style: mono.copyWith(fontSize: 10, color: const Color(0xFFE3B341))),
                      const SizedBox(height: 4),
                      box('NATS', 'JetStream', const Color(0xFFE3B341)),
                      const SizedBox(height: 4),
                      Text('→ consume', style: mono.copyWith(fontSize: 10, color: const Color(0xFFE3B341))),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      box('stats', context.t('Go · idempotent', 'Go · idempotente'), AppColors.go),
                      arrow('pgx'),
                      box('PostgreSQL', 'stats', AppColors.textMuted),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Gráfico antes/depois da inicialização do IATrain.
class _StartupChart extends StatelessWidget {
  const _StartupChart();

  @override
  Widget build(BuildContext context) {
    Widget bar(String label, double seconds, Color color) => Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(label, style: mono.copyWith(fontSize: 12)),
              const Spacer(),
              Text(
                '${seconds.toString().replaceAll('.0', '')} s',
                style: mono.copyWith(color: AppColors.text, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 6),
          LayoutBuilder(
            builder: (context, c) => TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: seconds / 6),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
              builder: (context, v, _) => Container(
                height: 22,
                width: c.maxWidth * v,
                decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
              ),
            ),
          ),
        ],
      ),
    );

    return Semantics(
      label: context.t(
        'App startup time: 6 seconds before, 2.5 seconds after the DDD rewrite, 58% faster.',
        'Tempo de inicialização: 6 segundos antes, 2,5 segundos depois da reescrita com DDD, 58% mais rápido.',
      ),
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF0D131A),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.t('app startup', 'inicialização do app'), style: mono.copyWith(color: AppColors.text)),
            const SizedBox(height: 18),
            bar(context.t('before', 'antes'), 6, const Color(0xFF3A4654)),
            bar(context.t('after DDD rewrite', 'depois da reescrita com DDD'), 2.5, AppColors.flutter),
            Text(
              '-58%',
              style: mono.copyWith(color: AppColors.success, fontSize: 22, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

/// Visual abstrato das 5 bibliotecas (sem nomes internos nem código).
class _LibrariesVisual extends StatelessWidget {
  const _LibrariesVisual();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.t(
        'Five internal libraries, one of them rewritten.',
        'Cinco bibliotecas internas, uma delas reescrita.',
      ),
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF0D131A),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: AppColors.flutter.withValues(alpha: 0.6)),
              ),
              child: Text(
                context.t('field technician apps', 'apps dos técnicos de campo'),
                style: mono.copyWith(color: AppColors.text, fontSize: 12),
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: [
                for (var i = 1; i <= 5; i++)
                  Container(
                    width: 92,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: i == 3 ? AppColors.go.withValues(alpha: 0.1) : AppColors.bg,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: i == 3 ? AppColors.go : AppColors.border),
                    ),
                    child: Column(
                      children: [
                        Text('lib 0$i', style: mono.copyWith(color: AppColors.text, fontSize: 12)),
                        if (i == 3)
                          Text(
                            context.t('rewritten', 'reescrita'),
                            style: mono.copyWith(color: AppColors.go, fontSize: 10),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Outros projetos
// ---------------------------------------------------------------------------

class OtherProjectsSection extends StatelessWidget {
  const OtherProjectsSection({super.key, required this.projects});
  final ProjectsController projects;

  @override
  Widget build(BuildContext context) {
    return Section(
      label: '// more projects',
      title: context.t('Other projects', 'Outros projetos'),
      child: LayoutBuilder(
        builder: (context, c) {
          final cols = c.maxWidth >= 1000 ? 4 : (c.maxWidth >= 560 ? 2 : 1);
          const gap = 20.0;
          final w = (c.maxWidth - gap * (cols - 1)) / cols;
          return ValueListenableBuilder(
            valueListenable: projects,
            builder: (context, state, _) => Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final p in state.projects) SizedBox(key: ValueKey(p.id), width: w, child: _ProjectCard(p)),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ProjectCard extends StatelessWidget {
  const _ProjectCard(this.p);
  final OtherProject p;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Panel(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 150,
            width: double.infinity,
            alignment: Alignment.center,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: const Color(0xFF0D131A),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: AppColors.border),
            ),
            child: p.screenshot != null
                ? Image.asset(
                    p.screenshot!,
                    width: double.infinity,
                    height: 150,
                    fit: BoxFit.cover,
                    alignment: const Alignment(0, -0.62),
                    semanticLabel: context.t('${p.name} app screen', 'Tela do app ${p.name}'),
                  )
                : ExcludeSemantics(
                    child: Text(p.thumb, style: mono.copyWith(color: AppColors.flutter, fontSize: 16)),
                  ),
          ),
          const SizedBox(height: 16),
          Heading(p.name, level: 3, style: t.titleLarge),
          const SizedBox(height: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 72),
            child: Text(context.tr(p.summary), style: t.bodyMedium?.copyWith(fontSize: 14, height: 1.55)),
          ),
          const SizedBox(height: 12),
          Chips(p.stack),
          if (p.url != null) ...[
            const SizedBox(height: 14),
            ArrowLink(label: context.t('Code', 'Código'), url: p.url!),
          ],
        ],
      ),
    );
  }
}
