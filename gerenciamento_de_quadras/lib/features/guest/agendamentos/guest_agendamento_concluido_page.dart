import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../core/models/agendamento_model.dart';
import '../../../core/widgets/atoms/primary_button.dart';

class GuestAgendamentoConcluidoPage extends StatelessWidget {
  final AgendamentoModel agendamento;

  const GuestAgendamentoConcluidoPage({super.key, required this.agendamento});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FA),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 28),
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: const Color(0xFF2E7D32).withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Container(
                    width: 62,
                    height: 62,
                    decoration: const BoxDecoration(
                      color: Color(0xFF2E7D32),
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: FaIcon(
                        FontAwesomeIcons.check,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Agendamento concluído!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF0D253F),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Sua reserva foi confirmada com sucesso. Você pode acompanhá-la em seus agendamentos.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.blueGrey,
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 28),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0D253F).withValues(alpha: 0.06),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 4,
                          height: 18,
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E65D0),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'Resumo da reserva',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF0D253F),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _InfoRow(
                      icon: FontAwesomeIcons.tableTennisPaddleBall,
                      label: 'Quadra',
                      value: agendamento.quadraNome,
                    ),
                    const Divider(height: 22, color: Colors.black12),
                    _InfoRow(
                      icon: FontAwesomeIcons.calendarDay,
                      label: 'Data',
                      value: agendamento.dataFormatada,
                    ),
                    const Divider(height: 22, color: Colors.black12),
                    _InfoRow(
                      icon: FontAwesomeIcons.clock,
                      label: 'Horário',
                      value: agendamento.intervaloHorario,
                    ),
                    const Divider(height: 22, color: Colors.black12),
                    _InfoRow(
                      icon: FontAwesomeIcons.solidUser,
                      label: 'Nome completo',
                      value: agendamento.clienteNome,
                    ),
                    if (agendamento.telefoneFormatado != null) ...[
                      const Divider(height: 22, color: Colors.black12),
                      _InfoRow(
                        icon: FontAwesomeIcons.phone,
                        label: 'Telefone para contato',
                        value: agendamento.telefoneFormatado!,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 28),
              PrimaryButton(
                text: 'Ver meus agendamentos',
                icon: const FaIcon(
                  FontAwesomeIcons.solidCalendarDays,
                  color: Colors.white,
                  size: 16,
                ),
                onPressed: () => Navigator.pop(context, 'ver_agendamentos'),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF1E65D0),
                    side: const BorderSide(
                      color: Color(0xFF1E65D0),
                      width: 1.5,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    backgroundColor: Colors.white,
                  ),
                  icon: const FaIcon(FontAwesomeIcons.circlePlus, size: 16),
                  label: const Text(
                    'Fazer outro agendamento',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  onPressed: () => Navigator.pop(context, 'novo_agendamento'),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final FaIconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 24,
          child: Center(
            child: FaIcon(icon, color: const Color(0xFF1E65D0), size: 15),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(color: Colors.blueGrey, fontSize: 12),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  color: Color(0xFF0D253F),
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
