import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../i18n.dart';
import '../theme.dart';
import 'common.dart';

/// Topo "Phone + Terminal": o app Flutter (Biblioteca Pessoal) à esquerda e os
/// logs dos serviços Go à direita, ligados por uma linha. Tocar no livro sobe
/// o progresso, um pulso percorre a linha e o terminal recebe o caminho da
/// requisição. Toca sozinho a cada ~4 s até o usuário interagir, exceto com
/// redução de movimento ativada.
class HeroVisual extends StatefulWidget {
  const HeroVisual({super.key, required this.stacked});

  /// Layout empilhado (mobile): celular em cima, terminal embaixo.
  final bool stacked;

  @override
  State<HeroVisual> createState() => _HeroVisualState();
}

class _LogLine {
  const _LogLine(this.tag, this.text, {this.ok = false, this.prompt = false});
  final String tag;
  final String text;
  final bool ok;
  final bool prompt;
}

class _HeroVisualState extends State<HeroVisual> with SingleTickerProviderStateMixin {
  static const _maxLines = 6;
  static const _totalPages = 416;

  final _stackKey = GlobalKey();
  final _cardAnchorKey = GlobalKey();
  final _logAnchorKey = GlobalKey();
  late final AnimationController _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 650));

  int _progress = 64;
  int _seq = 1081;
  bool _busy = false;
  bool _userInteracted = false;
  Timer? _autoplay;
  final _timers = <Timer>[];
  (Offset, Offset)? _anchors;

  final List<_LogLine> _lines = [
    const _LogLine(r'$', 'docker compose up -d', prompt: true),
    const _LogLine('gateway', 'listening :8080 (jwt)'),
    const _LogLine('books', 'connected postgres/books'),
    const _LogLine('stats', 'subscribed books.events (durable)'),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (reduce || _userInteracted) {
      _autoplay?.cancel();
      _autoplay = null;
    } else {
      _autoplay ??= Timer.periodic(const Duration(seconds: 4), (_) => _run());
    }
  }

  @override
  void dispose() {
    _autoplay?.cancel();
    for (final t in _timers) {
      t.cancel();
    }
    _pulse.dispose();
    super.dispose();
  }

  void _onUserTap() {
    _userInteracted = true;
    _autoplay?.cancel();
    _autoplay = null;
    _run();
  }

  Future<void> _run() async {
    if (_busy || !mounted) return;
    _busy = true;
    final reduce = MediaQuery.disableAnimationsOf(context);
    setState(() => _progress = _progress >= 100 ? 64 : _progress + 1);
    final p = _progress;
    final s = ++_seq;
    final latency = 3 + math.Random().nextInt(4);
    final next = [
      _LogLine('gateway', 'PATCH /api/books/42 200 ${latency}ms'),
      _LogLine('books', 'book.updated id=42 progress=$p'),
      _LogLine('nats', 'publish books.events seq=$s'),
      _LogLine('stats', 'consumed seq=$s (idempotent)', ok: true),
    ];
    if (!reduce) await _pulse.forward(from: 0);
    if (!mounted) return;
    for (var i = 0; i < next.length; i++) {
      _timers.add(
        Timer(Duration(milliseconds: reduce ? 0 : i * 170), () {
          if (!mounted) return;
          setState(() {
            _lines.add(next[i]);
            while (_lines.length > _maxLines) {
              _lines.removeAt(0);
            }
          });
          if (i == next.length - 1) _busy = false;
        }),
      );
    }
    _timers.removeWhere((t) => !t.isActive);
  }

  void _measure() {
    final stackBox = _stackKey.currentContext?.findRenderObject() as RenderBox?;
    final a = _cardAnchorKey.currentContext?.findRenderObject() as RenderBox?;
    final b = _logAnchorKey.currentContext?.findRenderObject() as RenderBox?;
    if (stackBox == null || a == null || b == null || !stackBox.hasSize) return;
    final start = a.localToGlobal(a.size.center(Offset.zero), ancestor: stackBox);
    final end = b.localToGlobal(b.size.center(Offset.zero), ancestor: stackBox);
    if (_anchors == null || (_anchors!.$1 - start).distance > 0.5 || (_anchors!.$2 - end).distance > 0.5) {
      setState(() => _anchors = (start, end));
    }
  }

  @override
  Widget build(BuildContext context) {
    // Recalcula a linha depois de cada layout (resize, fontes carregadas, idioma).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _measure();
    });

    final phone = _Phone(
      progress: _progress,
      pages: (_progress * _totalPages / 100).round(),
      totalPages: _totalPages,
      anchorKey: _cardAnchorKey,
      onTap: _onUserTap,
    );
    final terminal = _Terminal(lines: _lines, anchorKey: _logAnchorKey, leftInset: widget.stacked ? 14 : 52);
    final connector = IgnorePointer(
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (context, _) => CustomPaint(
          painter: _ConnectorPainter(anchors: _anchors, pulse: _pulse.value, vertical: widget.stacked),
        ),
      ),
    );

    if (widget.stacked) {
      return Stack(
        key: _stackKey,
        children: [
          Column(
            children: [
              Center(child: phone),
              const SizedBox(height: 40),
              terminal,
            ],
          ),
          Positioned.fill(child: connector),
        ],
      );
    }

    return SizedBox(
      height: 500,
      child: Stack(
        key: _stackKey,
        clipBehavior: Clip.none,
        children: [
          // Terminal atrás, deslocado para a direita; o celular fica na frente.
          Positioned(left: 200, right: 0, top: 70, child: terminal),
          Positioned(left: 0, top: 0, child: phone),
          Positioned.fill(child: connector),
        ],
      ),
    );
  }
}

class _Phone extends StatelessWidget {
  const _Phone({
    required this.progress,
    required this.pages,
    required this.totalPages,
    required this.anchorKey,
    required this.onTap,
  });
  final int progress;
  final int pages;
  final int totalPages;
  final Key anchorKey;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const screenText = TextStyle(fontFamily: Fonts.sans, color: AppColors.text);
    return Container(
      width: 236,
      height: 480,
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: const Color(0xFF05080B),
        borderRadius: BorderRadius.circular(38),
        border: Border.all(color: const Color(0xFF2A3644), width: 1.5),
        boxShadow: const [BoxShadow(color: Color(0x99000000), blurRadius: 40, offset: Offset(0, 20))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: ColoredBox(
          color: AppColors.surface,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Barra de status + "ilha".
                Row(
                  children: [
                    Text('9:41', style: mono.copyWith(fontSize: 10, color: AppColors.text)),
                    const Spacer(),
                    Container(
                      width: 56,
                      height: 14,
                      decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(8)),
                    ),
                    const Spacer(),
                    const Icon(Icons.wifi, size: 11, color: AppColors.text),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  context.t('My library', 'Minha biblioteca'),
                  style: screenText.copyWith(fontSize: 19, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(context.t('Flutter web client', 'Cliente Flutter web'), style: mono.copyWith(fontSize: 10)),
                const SizedBox(height: 18),
                Text(context.t('READING NOW', 'LENDO AGORA'), style: mono.copyWith(fontSize: 10, letterSpacing: 1.2)),
                const SizedBox(height: 8),
                Semantics(
                  button: true,
                  label: context.t(
                    'Demo: log reading progress, $progress percent',
                    'Demonstração: registrar progresso de leitura, $progress por cento',
                  ),
                  excludeSemantics: true,
                  child: Pressable(
                    onTap: onTap,
                    borderRadius: 12,
                    builder: (context, active) => AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: active ? const Color(0xFF213040) : AppColors.surfaceHigh,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.flutter.withValues(alpha: active ? 0.7 : 0.35)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 38,
                            height: 54,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(3),
                              gradient: const LinearGradient(
                                colors: [Color(0xFF02569B), Color(0xFF54C5F8)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Clean Architecture',
                                  style: screenText.copyWith(fontSize: 12.5, fontWeight: FontWeight.w600),
                                ),
                                Text('Robert C. Martin', style: mono.copyWith(fontSize: 9.5)),
                                const SizedBox(height: 8),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(3),
                                  child: TweenAnimationBuilder<double>(
                                    tween: Tween(end: progress / 100),
                                    duration: const Duration(milliseconds: 300),
                                    builder: (context, v, _) => LinearProgressIndicator(
                                      value: v,
                                      minHeight: 5,
                                      backgroundColor: AppColors.border,
                                      color: AppColors.flutter,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  '$progress% · $pages/$totalPages ${context.t('pages', 'páginas')}',
                                  style: mono.copyWith(fontSize: 9.5, color: AppColors.text),
                                ),
                              ],
                            ),
                          ),
                          // Ponto de onde sai a linha conectora.
                          Padding(
                            padding: const EdgeInsets.only(top: 22, left: 4),
                            child: Container(
                              key: anchorKey,
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(color: AppColors.flutter, shape: BoxShape.circle),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(context.t('tap the book  ↗', 'toque no livro  ↗'), style: mono.copyWith(fontSize: 9.5)),
                const SizedBox(height: 18),
                Text(context.t('UP NEXT', 'PRÓXIMOS'), style: mono.copyWith(fontSize: 10, letterSpacing: 1.2)),
                const SizedBox(height: 8),
                for (final (title, color) in const [
                  ('Designing Data-Intensive Apps', Color(0xFF00ADD8)),
                  ('The Go Programming Language', Color(0xFF3FB950)),
                ])
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Container(
                          width: 22,
                          height: 30,
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.75),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            title,
                            overflow: TextOverflow.ellipsis,
                            style: screenText.copyWith(fontSize: 11.5, color: AppColors.textMuted),
                          ),
                        ),
                      ],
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

class _Terminal extends StatelessWidget {
  const _Terminal({required this.lines, required this.anchorKey, required this.leftInset});
  final List<_LogLine> lines;
  final Key anchorKey;

  /// Recuo à esquerda: no desktop o celular fica por cima desse trecho.
  final double leftInset;

  static Color _tagColor(String tag) => switch (tag) {
    'gateway' => const Color(0xFFD2A8FF),
    'books' => AppColors.go,
    'nats' => const Color(0xFFE3B341),
    'stats' => AppColors.success,
    _ => AppColors.textMuted,
  };

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.t(
        'Terminal with Go service logs reacting to the app',
        'Terminal com logs dos serviços Go reagindo ao app',
      ),
      excludeSemantics: true,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF0D131A),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
          boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 30, offset: Offset(0, 14))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 34,
              padding: EdgeInsets.only(left: leftInset, right: 14),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  for (final c in const [Color(0xFFFF5F57), Color(0xFFFEBC2E), Color(0xFF28C840)])
                    Container(
                      width: 10,
                      height: 10,
                      margin: const EdgeInsets.only(right: 7),
                      decoration: BoxDecoration(color: c, shape: BoxShape.circle),
                    ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'my-personal-lib — logs',
                      overflow: TextOverflow.ellipsis,
                      style: mono.copyWith(fontSize: 11),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(leftInset, 14, 14, 16),
              child: SizedBox(
                height: 6 * 21,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < lines.length; i++)
                      SizedBox(
                        height: 21,
                        child: Row(
                          children: [
                            // Ponto de chegada da linha conectora (primeira linha do log).
                            Container(
                              key: i == 0 ? anchorKey : null,
                              width: 6,
                              height: 6,
                              margin: const EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(
                                color: i == 0 ? AppColors.go : Colors.transparent,
                                shape: BoxShape.circle,
                              ),
                            ),
                            Expanded(child: _line(lines[i])),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _line(_LogLine l) {
    final style = mono.copyWith(fontSize: 12, color: AppColors.text, height: 1.2);
    return Text.rich(
      TextSpan(
        children: [
          if (l.prompt)
            TextSpan(
              text: r'$ ',
              style: style.copyWith(color: AppColors.success),
            )
          else
            TextSpan(
              text: '[${l.tag}]'.padRight(10),
              style: style.copyWith(color: _tagColor(l.tag)),
            ),
          TextSpan(text: l.text),
          if (l.ok)
            TextSpan(
              text: ' ✓',
              style: style.copyWith(color: AppColors.success),
            ),
        ],
      ),
      style: style,
      maxLines: 1,
      overflow: TextOverflow.clip,
      softWrap: false,
    );
  }
}

class _ConnectorPainter extends CustomPainter {
  _ConnectorPainter({required this.anchors, required this.pulse, required this.vertical});
  final (Offset, Offset)? anchors;
  final double pulse;
  final bool vertical;

  @override
  void paint(Canvas canvas, Size size) {
    if (anchors == null) return;
    final (a, b) = anchors!;
    final path = Path()..moveTo(a.dx, a.dy);
    if (vertical) {
      // Empilhado: desce do card e chega por cima na primeira linha do log.
      final dy = b.dy - a.dy;
      path.cubicTo(a.dx + 40, a.dy + dy * 0.45, b.dx, b.dy - dy * 0.45, b.dx, b.dy);
    } else {
      final dx = (b.dx - a.dx).abs().clamp(40.0, 400.0);
      path.cubicTo(a.dx + dx * 0.9, a.dy, b.dx - dx * 0.9, b.dy, b.dx, b.dy);
    }

    final bounds = Rect.fromPoints(a, b);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..color = AppColors.go.withValues(alpha: 0.16)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..shader = const LinearGradient(colors: [AppColors.flutter, AppColors.go]).createShader(bounds.inflate(1)),
    );

    if (pulse > 0 && pulse < 1) {
      final metric = path.computeMetrics().first;
      final pos = metric.getTangentForOffset(metric.length * Curves.easeInOut.transform(pulse))!.position;
      canvas.drawCircle(
        pos,
        10,
        Paint()
          ..color = AppColors.go.withValues(alpha: 0.35)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
      canvas.drawCircle(pos, 3.5, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(_ConnectorPainter old) => old.anchors != anchors || old.pulse != pulse || old.vertical != vertical;
}
