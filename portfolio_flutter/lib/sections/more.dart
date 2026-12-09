import 'package:material_ui/material_ui.dart';

import '../data/content.dart';
import '../data/projects_repo.dart';
import '../i18n.dart';
import '../theme.dart';
import '../widgets/common.dart';

class StackSection extends StatelessWidget {
  const StackSection({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Section(
      label: '// stack',
      title: 'Stack',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, c) {
              final cols = c.maxWidth >= 900 ? 2 : 1;
              const gap = 20.0;
              final w = (c.maxWidth - gap * (cols - 1)) / cols;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final g in stackGroups)
                    SizedBox(
                      width: w,
                      child: Panel(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Heading(context.tr(g.title), level: 3, style: t.titleLarge),
                            const SizedBox(height: 14),
                            Chips(g.items),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          Text(context.tr(practices), style: t.bodyMedium),
        ],
      ),
    );
  }
}

class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final wide = MediaQuery.sizeOf(context).width >= Breakpoints.tablet;

    final bio = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/images/profile-pic.jpg',
                width: 72,
                height: 72,
                fit: BoxFit.cover,
                semanticLabel: context.t('Photo of Marcos Lima', 'Foto de Marcos Lima'),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(Profile.fullName, style: t.titleLarge),
                  Text(context.tr(Profile.location), style: mono.copyWith(fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text(context.tr(Profile.summary), style: t.bodyLarge),
      ],
    );

    final side = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Heading(context.t('Education', 'Formação'), level: 3, style: t.titleLarge),
        const SizedBox(height: 12),
        for (final e in education)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.tr(e.title), style: t.bodyMedium?.copyWith(color: AppColors.text, height: 1.4)),
                Text('${e.school} · ${context.tr(e.period)}', style: mono.copyWith(fontSize: 12)),
              ],
            ),
          ),
        const SizedBox(height: 12),
        Heading(context.t('Languages', 'Idiomas'), level: 3, style: t.titleLarge),
        const SizedBox(height: 12),
        for (final (lang, level) in languages)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: context.tr(lang),
                    style: const TextStyle(color: AppColors.text),
                  ),
                  TextSpan(text: ' — ${context.tr(level)}'),
                ],
              ),
              style: t.bodyMedium,
            ),
          ),
      ],
    );

    return Section(
      label: '// about',
      title: context.t('About', 'Sobre'),
      child: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: bio),
                const SizedBox(width: 64),
                Expanded(flex: 2, child: side),
              ],
            )
          : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [bio, const SizedBox(height: 40), side]),
    );
  }
}

class ContactSection extends StatelessWidget {
  const ContactSection({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Section(
      label: '// contact',
      title: context.t('Let\'s talk', 'Vamos conversar'),
      lead: context.t(
        'Open to Flutter front-end, Go back-end and full-stack Flutter + Go roles.',
        'Aberto a vagas de front-end com Flutter, back-end com Go e full-stack Flutter + Go.',
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExternalLink(
            url: 'mailto:${Profile.email}',
            newTab: false,
            builder: (context, active) => Padding(
              padding: const EdgeInsets.all(2),
              child: Text(
                Profile.email,
                style: t.headlineSmall?.copyWith(
                  fontFamily: Fonts.mono,
                  color: active ? AppColors.go : AppColors.text,
                  decoration: active ? TextDecoration.underline : null,
                  decorationColor: AppColors.go,
                ),
              ),
            ),
          ),
          const SizedBox(height: 28),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              const AppButton(label: 'LinkedIn', url: Profile.linkedin, icon: BrandIcons.linkedin),
              const AppButton(label: 'GitHub', url: Profile.github, icon: BrandIcons.github),
              AppButton(
                label: context.t('CV (English)', 'CV (inglês)'),
                url: Profile.cvPath(Lang.en),
                icon: Icons.download_rounded,
              ),
              AppButton(
                label: context.t('CV (Portuguese)', 'CV (português)'),
                url: Profile.cvPath(Lang.pt),
                icon: Icons.download_rounded,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class TerminalFooter extends StatelessWidget {
  const TerminalFooter({super.key, required this.projects});
  final ProjectsController projects;

  @override
  Widget build(BuildContext context) {
    final year = DateTime.now().year;
    final line = mono.copyWith(fontSize: 12.5);
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Color(0xFF080B0F),
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Breakpoints.maxContent),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: r'$ ',
                      style: line.copyWith(color: AppColors.success),
                    ),
                    const TextSpan(text: 'whoami'),
                  ],
                ),
                style: line.copyWith(color: AppColors.text),
              ),
              Text(
                'marcos-lima · ${context.t('software engineer', 'engenheiro de software')} · flutter + go',
                style: line,
              ),
              const SizedBox(height: 8),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: r'$ ',
                      style: line.copyWith(color: AppColors.success),
                    ),
                    const TextSpan(text: 'cat build.txt'),
                  ],
                ),
                style: line.copyWith(color: AppColors.text),
              ),
              // "+ a Go API" só aparece quando a lista de projetos veio mesmo da API.
              ValueListenableBuilder(
                valueListenable: projects,
                builder: (context, state, _) => Text(
                  state.source == ProjectsSource.api
                      ? 'built with Flutter + a Go API · © $year ${Profile.name}'
                      : 'built with Flutter · © $year ${Profile.name}',
                  style: line,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
