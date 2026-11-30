enum StatusAgendamento { pendente, cancelado, realizado }

class Agendamento {
  final int id;
  final int quadraId;
  final int? clienteId;
  final String? convidadoNome;
  final String? convidadoTelefone;
  final String? convidadoToken;
  final String? quadraNome;
  final String? clienteNome;
  final DateTime dataInicio;
  final DateTime dataFim;
  final StatusAgendamento status;
  final double valorTotal;
  final DateTime criadoEm;
  final DateTime atualizadoEm;

  bool get isConvidado => clienteId == null;

  Agendamento({
    required this.id,
    required this.quadraId,
    this.clienteId,
    this.convidadoNome,
    this.convidadoTelefone,
    this.convidadoToken,
    this.quadraNome,
    this.clienteNome,
    required this.dataInicio,
    required this.dataFim,
    required this.status,
    required this.valorTotal,
    required this.criadoEm,
    required this.atualizadoEm,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'quadraId': quadraId,
    'quadraNome': quadraNome ?? 'Quadra #$quadraId',
    'clienteId': clienteId,
    'clienteNome':
        clienteNome ??
        convidadoNome ??
        (clienteId != null ? 'Cliente #$clienteId' : 'Convidado'),
    'convidado': isConvidado,
    if (convidadoTelefone != null) 'convidadoTelefone': convidadoTelefone,
    'dataInicio': dataInicio.toIso8601String(),
    'dataFim': dataFim.toIso8601String(),
    'status': status.name,
    'valorTotal': valorTotal,
  };
}
