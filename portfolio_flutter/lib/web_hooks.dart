import 'dart:js_interop';

@JS('portfolioReady')
external JSFunction? get _portfolioReady;

@JS('document.documentElement')
external _HtmlElement get _htmlElement;

extension type _HtmlElement(JSObject _) implements JSObject {
  external void setAttribute(String name, String value);
}

/// Avisa o `web/index.html` que o Flutter desenhou o primeiro frame, para
/// esconder o conteúdo HTML estático (que continua no DOM para buscadores).
void onFirstFrame() {
  _portfolioReady?.callAsFunction();
}

/// Mantém o `<html lang>` em sintonia com o idioma escolhido.
void setHtmlLang(String lang) {
  _htmlElement.setAttribute('lang', lang);
}
