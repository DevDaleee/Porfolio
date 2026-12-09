import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/link.dart';

import '../data/content.dart';
import '../i18n.dart';
import '../theme.dart';

/// Ícones de marca do FontAwesome 4 (assets/fonts/FontAwesome.ttf).
abstract final class BrandIcons {
  static const linkedin = IconData(0xf0e1, fontFamily: 'FontAwesome');
  static const github = IconData(0xf09b, fontFamily: 'FontAwesome');
}

/// Título marcado como h1–h6 na árvore de semântica (vira HTML no Flutter Web).
class Heading extends StatelessWidget {
  const Heading(this.text, {super.key, required this.level, this.style, this.textAlign});
  final String text;
  final int level;
  final TextStyle? style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => Semantics(
    headingLevel: level,
    child: Text(text, style: style, textAlign: textAlign),
  );
}

/// Área clicável e focável por teclado, com foco visível.
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.onTap, required this.builder, this.borderRadius = 6});
  final VoidCallback? onTap;
  final Widget Function(BuildContext context, bool active) builder;
  final double borderRadius;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return FocusableActionDetector(
      enabled: widget.onTap != null,
      mouseCursor: SystemMouseCursors.click,
      onShowHoverHighlight: (v) => setState(() => _hovered = v),
      onShowFocusHighlight: (v) => setState(() => _focused = v),
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
        SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
      },
      actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => widget.onTap?.call())},
      child: GestureDetector(
        onTap: widget.onTap,
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            border: _focused ? Border.all(color: AppColors.go, width: 2) : null,
          ),
          child: widget.builder(context, _hovered || _focused),
        ),
      ),
    );
  }
}

/// Link real (`<a href>`), abre em nova aba e é seguido pelos rastreadores.
class ExternalLink extends StatelessWidget {
  const ExternalLink({super.key, required this.url, required this.builder, this.newTab = true});
  final String url;
  final bool newTab;
  final Widget Function(BuildContext context, bool active) builder;

  @override
  Widget build(BuildContext context) {
    final uri = url.startsWith('http') || url.startsWith('mailto:') ? Uri.parse(url) : Uri.base.resolve(url);
    return Link(
      uri: uri,
      target: newTab ? LinkTarget.blank : LinkTarget.self,
      builder: (context, follow) => Pressable(onTap: follow, builder: builder),
    );
  }
}

/// Link de texto com seta, no estilo "Code →".
class ArrowLink extends StatelessWidget {
  const ArrowLink({super.key, required this.label, required this.url, this.color = AppColors.go});
  final String label;
  final String url;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ExternalLink(
      url: url,
      builder: (context, active) => Padding(
        padding: const EdgeInsets.all(2),
        child: Text(
          '$label →',
          style: mono.copyWith(
            color: color,
            fontWeight: FontWeight.w500,
            decoration: active ? TextDecoration.underline : null,
            decorationColor: color,
          ),
        ),
      ),
    );
  }
}

/// Chip monoespaçado com borda e sem preenchimento.
class StackChip extends StatelessWidget {
  const StackChip(this.label, {super.key, this.color = AppColors.textMuted});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(label, style: mono.copyWith(fontSize: 12, color: color)),
    );
  }
}

class Chips extends StatelessWidget {
  const Chips(this.items, {super.key});
  final List<String> items;

  @override
  Widget build(BuildContext context) =>
      Wrap(spacing: 8, runSpacing: 8, children: [for (final i in items) StackChip(i)]);
}

class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.padding = const EdgeInsets.all(28), this.highlight = false});
  final Widget child;
  final EdgeInsets padding;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: highlight ? AppColors.go.withValues(alpha: 0.6) : AppColors.border),
      ),
      child: child,
    );
  }
}

/// Seção com largura máxima, rótulo monoespaçado e título.
class Section extends StatelessWidget {
  const Section({super.key, required this.label, required this.title, this.lead, required this.child});
  final String label;
  final String title;
  final String? lead;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final narrow = MediaQuery.sizeOf(context).width < Breakpoints.tablet;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: narrow ? 64 : 104, horizontal: 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Breakpoints.maxContent),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(width: double.infinity),
              Text(label, style: mono.copyWith(color: AppColors.go)),
              const SizedBox(height: 10),
              Heading(title, level: 2, style: t.headlineLarge?.copyWith(fontSize: narrow ? 30 : null)),
              if (lead != null) ...[
                const SizedBox(height: 12),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: Text(lead!, style: t.bodyLarge),
                ),
              ],
              SizedBox(height: narrow ? 36 : 56),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

/// Botão com borda (secundário) ou preenchido (primário). Se `url` for dado, vira link.
class AppButton extends StatelessWidget {
  const AppButton({super.key, required this.label, this.url, this.onTap, this.primary = false, this.icon});
  final String label;
  final String? url;
  final VoidCallback? onTap;
  final bool primary;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    Widget body(BuildContext context, bool active) => AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
      decoration: BoxDecoration(
        color: primary ? (active ? const Color(0xFF33C3E6) : AppColors.go) : (active ? AppColors.surfaceHigh : null),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: primary ? AppColors.go : AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: primary ? AppColors.bg : AppColors.text),
            const SizedBox(width: 8),
          ],
          Text(
            label,
            style: TextStyle(
              fontFamily: Fonts.sans,
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: primary ? AppColors.bg : AppColors.text,
            ),
          ),
        ],
      ),
    );
    if (url != null) return ExternalLink(url: url!, builder: body);
    return Pressable(onTap: onTap, builder: body);
  }
}

/// Botão "Baixar CV" que segue o idioma ativo.
class CvButton extends StatelessWidget {
  const CvButton({super.key, this.primary = false});
  final bool primary;

  @override
  Widget build(BuildContext context) {
    return AppButton(
      label: context.t('Download CV', 'Baixar CV'),
      url: Profile.cvPath(context.lang),
      primary: primary,
      icon: Icons.download_rounded,
    );
  }
}

/// Moldura de celular com um print real do app.
class PhoneFrame extends StatelessWidget {
  const PhoneFrame({super.key, required this.asset, required this.label, this.width = 220});
  final String asset;
  final String label;
  final double width;

  @override
  Widget build(BuildContext context) {
    final r = width * 0.16;
    return Container(
      width: width,
      padding: EdgeInsets.all(width * 0.035),
      decoration: BoxDecoration(
        color: const Color(0xFF05080B),
        borderRadius: BorderRadius.circular(r),
        border: Border.all(color: const Color(0xFF2A3644), width: 1.5),
        boxShadow: const [BoxShadow(color: Color(0x80000000), blurRadius: 30, offset: Offset(0, 14))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(r * 0.8),
        child: Image.asset(asset, fit: BoxFit.fitWidth, semanticLabel: label),
      ),
    );
  }
}
