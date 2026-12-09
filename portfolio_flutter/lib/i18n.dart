import 'dart:ui' show PlatformDispatcher;

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'web_hooks.dart';

enum Lang { en, pt }

/// Texto bilíngue. O inglês é o padrão (vagas remotas internacionais).
class Tx {
  const Tx(this.en, this.pt);
  const Tx.same(String text) : en = text, pt = text;
  final String en;
  final String pt;

  String of(Lang lang) => lang == Lang.pt ? pt : en;
}

class LangController extends ValueNotifier<Lang> {
  LangController._(super.value, this._prefs);

  static const _key = 'lang';
  final SharedPreferences? _prefs;

  /// Usa a escolha salva; na primeira visita, o idioma do navegador.
  static Future<LangController> load() async {
    SharedPreferences? prefs;
    String? saved;
    try {
      prefs = await SharedPreferences.getInstance();
      saved = prefs.getString(_key);
    } catch (_) {
      // localStorage indisponível (modo privado, bloqueio de cookies): segue sem salvar.
    }
    final lang = switch (saved) {
      'pt' => Lang.pt,
      'en' => Lang.en,
      _ => PlatformDispatcher.instance.locale.languageCode == 'pt' ? Lang.pt : Lang.en,
    };
    setHtmlLang(lang == Lang.pt ? 'pt-BR' : 'en');
    return LangController._(lang, prefs);
  }

  void toggle() => set(value == Lang.en ? Lang.pt : Lang.en);

  void set(Lang lang) {
    value = lang;
    setHtmlLang(lang == Lang.pt ? 'pt-BR' : 'en');
    try {
      _prefs?.setString(_key, lang.name);
    } catch (_) {}
  }
}

class L10n extends InheritedNotifier<LangController> {
  const L10n({super.key, required LangController controller, required super.child}) : super(notifier: controller);

  static LangController controllerOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<L10n>()!.notifier!;

  static Lang of(BuildContext context) => controllerOf(context).value;
}

extension TxContext on BuildContext {
  Lang get lang => L10n.of(this);
  String tr(Tx tx) => tx.of(lang);
  String t(String en, String pt) => lang == Lang.pt ? pt : en;
}
