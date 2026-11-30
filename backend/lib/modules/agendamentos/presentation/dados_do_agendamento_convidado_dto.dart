import '../../../core/http/requisicao.dart';

class DadosDoAgendamentoConvidadoDto {
  final int quadraId;
  final DateTime dataInicio;
  final DateTime dataFim;
  final String nome;
  final String telefone;
  final String? convidadoToken;
  final double valorTotal;

  DadosDoAgendamentoConvidadoDto({
    required this.quadraId,
    required this.dataInicio,
    required this.dataFim,
    required this.nome,
    required this.telefone,
    this.convidadoToken,
    this.valorTotal = 0.0,
  });

  factory DadosDoAgendamentoConvidadoDto.deJson(Map<String, Object?> json) {
    final leitor = LeitorDeCampos(json);

    final quadraId = leitor.inteiro('quadraId', minimo: 1);
    final dataInicioStr = leitor.texto('dataInicio');
    final dataFimStr = leitor.texto('dataFim');
    final nome = leitor.texto('nome', minimo: 2, maximo: 120);
    final telefoneBruto = leitor.texto('telefone', maximo: 20);
    final convidadoToken = leitor.texto(
      'convidadoToken',
      obrigatorio: false,
      minimo: 8,
      maximo: 128,
    );

    DateTime? dataInicio;
    if (dataInicioStr != null) {
      dataInicio = DateTime.tryParse(dataInicioStr);
      if (dataInicio == null) {
        leitor.adicionarErro(
          'dataInicio',
          'Use uma data e hora válida no formato ISO 8601.',
        );
      }
    }

    DateTime? dataFim;
    if (dataFimStr != null) {
      dataFim = DateTime.tryParse(dataFimStr);
      if (dataFim == null) {
        leitor.adicionarErro(
          'dataFim',
          'Use uma data e hora válida no formato ISO 8601.',
        );
      }
    }

    String? telefoneDigitos;
    if (telefoneBruto != null) {
      final digitos = telefoneBruto.replaceAll(RegExp(r'\D'), '');
      if (digitos.length < 10 || digitos.length > 11) {
        leitor.adicionarErro(
          'telefone',
          'Informe o DDD e o número (10 ou 11 dígitos).',
        );
      } else {
        telefoneDigitos = digitos;
      }
    }

    leitor.validar();

    final rawValor = json['valorTotal'];
    final valorTotal = rawValor is num ? rawValor.toDouble() : 0.0;

    return DadosDoAgendamentoConvidadoDto(
      quadraId: quadraId!,
      dataInicio: dataInicio!,
      dataFim: dataFim!,
      nome: nome!,
      telefone: telefoneDigitos!,
      convidadoToken: convidadoToken,
      valorTotal: valorTotal,
    );
  }
}
