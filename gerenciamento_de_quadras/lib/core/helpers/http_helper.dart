import 'dart:convert';

import 'package:http/http.dart' as http;

Map<String, dynamic> decodificarJson(http.Response response) {
  final texto = utf8.decode(response.bodyBytes);
  return jsonDecode(texto) as Map<String, dynamic>;
}

String extrairMensagemErro(http.Response response, String padrao) {
  try {
    final body = decodificarJson(response);

    final erroObj = body['erro'];
    final fonte = erroObj is Map<String, dynamic> ? erroObj : body;

    final campos = fonte['campos'];
    if (campos is Map && campos.isNotEmpty) {
      return campos.values.join('\n');
    }

    final mensagem = fonte['mensagem']?.toString();
    if (mensagem != null && mensagem.trim().isNotEmpty) {
      return mensagem;
    }

    return padrao;
  } catch (_) {
    return padrao;
  }
}
