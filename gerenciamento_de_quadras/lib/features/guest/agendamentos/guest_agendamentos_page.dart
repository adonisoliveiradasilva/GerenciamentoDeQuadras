import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../core/widgets/atoms/custom_toast.dart';
import '../../../core/widgets/atoms/pagination_controls.dart';
import '../../../core/widgets/atoms/primary_button.dart';
import '../../../core/widgets/atoms/search_input.dart';
import '../../../core/widgets/molecules/action_list_card.dart';
import '../../../core/widgets/molecules/agendamento_details_modal.dart';
import '../../../core/widgets/molecules/delete_confirmation_modal.dart';
import '../widgets/guest_mode_bar.dart';
import 'guest_agendamentos_controller.dart';

class GuestAgendamentosPage extends StatelessWidget {
  final GuestAgendamentosController controller;
  final VoidCallback onCriarAgendamento;

  const GuestAgendamentosPage({
    super.key,
    required this.controller,
    required this.onCriarAgendamento,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const GuestModeBar(),
            const SizedBox(height: 16),
            const Text(
              'Seus agendamentos',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: Color(0xFF0D253F),
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Acompanhe e gerencie suas reservas',
              style: TextStyle(color: Colors.blueGrey, fontSize: 14),
            ),
            const SizedBox(height: 24),

            SearchInput(hintText: 'Pesquisar', onChanged: controller.pesquisar),
            const SizedBox(height: 24),

            Expanded(
              child: ListenableBuilder(
                listenable: controller,
                builder: (context, child) {
                  if (controller.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (controller.errorMessage != null) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            controller.errorMessage!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.redAccent),
                          ),
                          const SizedBox(height: 12),
                          TextButton(
                            onPressed: controller.carregarAgendamentos,
                            child: const Text('Tentar novamente'),
                          ),
                        ],
                      ),
                    );
                  }

                  final lista = controller.agendamentos;
                  if (lista.isEmpty) {
                    return Center(
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: const Color(
                                  0xFF1E65D0,
                                ).withValues(alpha: 0.1),
                                shape: BoxShape.circle,
                              ),
                              child: const Center(
                                child: FaIcon(
                                  FontAwesomeIcons.calendarDay,
                                  color: Color(0xFF1E65D0),
                                  size: 24,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Nenhum agendamento encontrado',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Color(0xFF0D253F),
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Crie seu primeiro agendamento agora mesmo sem precisar de login.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.blueGrey,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 20),
                            PrimaryButton(
                              text: 'Criar agendamento',
                              icon: const FaIcon(
                                FontAwesomeIcons.circlePlus,
                                color: Colors.white,
                                size: 17,
                              ),
                              onPressed: onCriarAgendamento,
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: lista.length,
                    itemBuilder: (context, index) {
                      final item = lista[index];
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.dataFormatada,
                            style: const TextStyle(
                              color: Colors.blueGrey,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ActionListCard(
                            title: item.descricaoCliente,
                            onView: () {
                              showDialog(
                                context: context,
                                builder: (context) => AgendamentoDetailsModal(
                                  cliente: item.clienteNome,
                                  data: item.dataFormatada,
                                  horario: item.intervaloHorario,
                                  quadra: item.quadraNome,
                                  telefone: item.telefoneFormatado,
                                  isConvidado: true,
                                ),
                              );
                            },
                            onDelete: () async {
                              final confirmou = await showDialog<bool>(
                                context: context,
                                builder: (context) => DeleteConfirmationModal(
                                  title: 'Agendamentos',
                                  subtitle: 'Cancelar agendamento',
                                  itemName:
                                      '${item.dataFormatada}\n${item.descricaoCliente}',
                                ),
                              );

                              if (confirmou == true && context.mounted) {
                                final error = await controller
                                    .cancelarAgendamento(item.id);
                                if (context.mounted) {
                                  if (error != null) {
                                    CustomToast.showError(context, error);
                                  } else {
                                    CustomToast.showSuccess(
                                      context,
                                      'Agendamento cancelado com sucesso!',
                                    );
                                  }
                                }
                              }
                            },
                          ),
                          const SizedBox(height: 8),
                        ],
                      );
                    },
                  );
                },
              ),
            ),

            const SizedBox(height: 12),

            ListenableBuilder(
              listenable: controller,
              builder: (context, child) {
                final total = controller.totalPages == 0
                    ? 1
                    : controller.totalPages;
                return PaginationControls(
                  currentPage: controller.currentPage,
                  totalPages: total,
                  itemsPerPage: controller.itemsPerPage,
                  onItemsPerPageChanged: (v) {
                    if (v != null) controller.alterarItensPorPagina(v);
                  },
                  onPrevious: controller.paginaAnterior,
                  onNext: controller.proximaPagina,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
