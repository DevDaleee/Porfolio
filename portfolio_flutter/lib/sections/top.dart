import 'package:material_ui/material_ui.dart';

import '../data/content.dart';
import '../i18n.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/hero_visual.dart';

class NavItem {
  const NavItem(this.id, this.label);
  final String id;
  final Tx label;
}

const navItems = [
  NavItem('about', Tx('About', 'Sobre')),
  NavItem('experience', Tx('Experience', 'Experiência')),
  NavItem('projects', Tx('Projects', 'Projetos')),
  NavItem('stack', Tx('Stack', 'Stack')),
  NavItem('contact', Tx('Contact', 'Contato')),
];

class NavBar extends StatelessWidget {
  const NavBar({super.key, required this.solid, required this.onSelect, required this.onHome});
  final bool solid;
  final ValueChanged<String> onSelect;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < Breakpoints.desktop;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: context.t('Main navigation', 'Navegação principal'),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 64,
        decoration: BoxDecoration(
          color: solid ? AppColors.bg.withValues(alpha: 0.94) : Colors.transparent,
          border: Border(bottom: BorderSide(color: solid ? AppColors.border : Colors.transparent)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: Breakpoints.maxContent),
            child: Row(
              children: [
                Pressable(
                  onTap: onHome,
                  builder: (context, active) => Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: active ? AppColors.go : AppColors.border),
                    ),
                    child: Semantics(
                      label: Profile.name,
                      child: Text(
                        'ML',
                        style: mono.copyWith(color: AppColors.text, fontWeight: FontWeight.w700, fontSize: 14),
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                if (!compact)
                  for (final item in navItems)
                    Pressable(
                      onTap: () => onSelect(item.id),
                      builder: (context, active) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        child: Text(
                          context.tr(item.label),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: active ? AppColors.text : AppColors.textMuted,
                          ),
                        ),
                      ),
                    ),
                const SizedBox(width: 12),
                const LangToggle(),
                if (width >= Breakpoints.tablet) ...[const SizedBox(width: 12), const CvButton()],
                if (compact)
                  Builder(
                    builder: (context) => IconButton(
                      tooltip: context.t('Menu', 'Menu'),
                      icon: const Icon(Icons.menu, color: AppColors.text),
                      onPressed: () => Scaffold.of(context).openEndDrawer(),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class LangToggle extends StatelessWidget {
  const LangToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = L10n.controllerOf(context);
    final lang = controller.value;
    Widget seg(String label, bool on) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: on ? AppColors.surfaceHigh : null, borderRadius: BorderRadius.circular(4)),
      child: Text(label, style: mono.copyWith(fontSize: 12, color: on ? AppColors.text : AppColors.textMuted)),
    );
    return Semantics(
      button: true,
      label: lang == Lang.en ? 'Mudar para português' : 'Switch to English',
      excludeSemantics: true,
      child: Pressable(
        onTap: controller.toggle,
        builder: (context, active) => Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: active ? AppColors.go : AppColors.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [seg('PT', lang == Lang.pt), seg('EN', lang == Lang.en)],
          ),
        ),
      ),
    );
  }
}

class HeroSection extends StatelessWidget {
  const HeroSection({super.key, required this.onProjects});
  final VoidCallback onProjects;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= Breakpoints.desktop;
    final t = Theme.of(context).textTheme;

    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.success.withValues(alpha: 0.5)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: const BoxDecoration(color: AppColors.success, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(context.tr(Profile.openTo), style: mono.copyWith(fontSize: 12, color: AppColors.success)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Heading(
          Profile.fullName,
          level: 1,
          style: t.displayLarge?.copyWith(fontSize: width < Breakpoints.tablet ? 40 : (wide ? 60 : 52)),
        ),
        const SizedBox(height: 14),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: context.t('Software Engineer · ', 'Engenheiro de Software · ')),
              const TextSpan(
                text: 'Flutter',
                style: TextStyle(color: AppColors.flutter),
              ),
              const TextSpan(text: ' + '),
              const TextSpan(
                text: 'Go',
                style: TextStyle(color: AppColors.go),
              ),
            ],
          ),
          style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 20),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Text(context.tr(Profile.tagline), style: t.bodyLarge),
        ),
        const SizedBox(height: 32),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            AppButton(label: context.t('See projects', 'Ver projetos'), onTap: onProjects, primary: true),
            const CvButton(),
            AppButton(label: 'GitHub', url: Profile.github, icon: BrandIcons.github),
            AppButton(label: 'LinkedIn', url: Profile.linkedin, icon: BrandIcons.linkedin),
          ],
        ),
      ],
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(24, wide ? 140 : 112, 24, wide ? 80 : 48),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Breakpoints.maxContent),
          child: wide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(flex: 10, child: text),
                    const SizedBox(width: 48),
                    const Expanded(flex: 11, child: HeroVisual(stacked: false)),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    text,
                    const SizedBox(height: 56),
                    HeroVisual(stacked: width < 640),
                  ],
                ),
        ),
      ),
    );
  }
}

class MetricsStrip extends StatelessWidget {
  const MetricsStrip({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border.symmetric(horizontal: BorderSide(color: AppColors.border)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Breakpoints.maxContent),
          child: LayoutBuilder(
            builder: (context, c) {
              final cols = c.maxWidth >= 1000 ? 5 : (c.maxWidth >= 620 ? 3 : 2);
              const gap = 16.0;
              final w = (c.maxWidth - gap * (cols - 1)) / cols;
              return Wrap(
                spacing: gap,
                runSpacing: 28,
                children: [
                  for (final m in metrics)
                    SizedBox(
                      width: w,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.tr(m.value),
                            style: const TextStyle(
                              fontFamily: Fonts.mono,
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                              color: AppColors.text,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            context.tr(m.label),
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.4),
                          ),
                          const SizedBox(height: 4),
                          Text(m.source, style: mono.copyWith(fontSize: 11, color: AppColors.go)),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
