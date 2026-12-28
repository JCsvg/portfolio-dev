import 'package:web/web.dart' as web;

// Com o armazenamento bloqueado o navegador lança erro, e o site segue sem ele.
String? readStored(String key) {
  try {
    return web.window.localStorage.getItem(key);
  } catch (_) {
    return null;
  }
}

void writeStored(String key, String value) {
  try {
    web.window.localStorage.setItem(key, value);
  } catch (_) {}
}
