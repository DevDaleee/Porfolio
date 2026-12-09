/// Ganchos para a página HTML (avisar que o app desenhou, atualizar `<html lang>`).
/// No navegador usa `dart:js_interop`; nos testes (VM) não faz nada.
library;

export 'web_hooks_stub.dart' if (dart.library.js_interop) 'web_hooks_web.dart';
