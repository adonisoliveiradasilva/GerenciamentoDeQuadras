import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../agendamentos/guest_agendamento_form_page.dart';
import '../agendamentos/guest_agendamentos_controller.dart';
import '../agendamentos/guest_agendamentos_page.dart';

class GuestLayout extends StatefulWidget {
  const GuestLayout({super.key});

  @override
  State<GuestLayout> createState() => _GuestLayoutState();
}

class _GuestLayoutState extends State<GuestLayout> {
  int _selectedIndex = 0;
  late final GuestAgendamentosController _agendamentosController;

  @override
  void initState() {
    super.initState();
    _agendamentosController = GuestAgendamentosController();
  }

  @override
  void dispose() {
    _agendamentosController.dispose();
    super.dispose();
  }

  void _irParaAba(int index) {
    setState(() {
      _selectedIndex = index;
    });
    if (index == 1) {
      _agendamentosController.carregarAgendamentos();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FA),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          GuestAgendamentoFormPage(
            onAgendamentoCriado: _agendamentosController.carregarAgendamentos,
            onVerMeusAgendamentos: () => _irParaAba(1),
          ),
          GuestAgendamentosPage(
            controller: _agendamentosController,
            onCriarAgendamento: () => _irParaAba(0),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF1E65D0),
        unselectedItemColor: const Color(0xFF7A8FA6),
        onTap: _irParaAba,
        items: const [
          BottomNavigationBarItem(
            icon: Padding(
              padding: EdgeInsets.only(bottom: 4),
              child: FaIcon(FontAwesomeIcons.calendarPlus),
            ),
            label: 'Novo agendamento',
          ),
          BottomNavigationBarItem(
            icon: Padding(
              padding: EdgeInsets.only(bottom: 4),
              child: FaIcon(FontAwesomeIcons.solidCalendarDays),
            ),
            label: 'Meus agendamentos',
          ),
        ],
      ),
    );
  }
}
