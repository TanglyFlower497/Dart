import 'package:finac/presentation/viewmodels/finance_viewmodel.dart';
import 'package:finac/presentation/widgets/youtube_video_player.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PoupancaPage extends StatefulWidget {
  const PoupancaPage({super.key});

  @override
  State<PoupancaPage> createState() => _PoupancaPageState();
}

class _PoupancaPageState extends State<PoupancaPage> {
  final _monthlyExpenseController = TextEditingController(text: '500');

  @override
  void dispose() {
    _monthlyExpenseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<FinanceViewModel>();
    final completed = vm.isModuleCompleted('poupanca');
    final monthlyExpense =
        FinanceViewModel.parseCurrency(_monthlyExpenseController.text);
    final suggestedReserve = monthlyExpense * 6;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Por que poupar?',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'A Importância de Poupar',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF00D1B2),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Poupar não é apenas guardar dinheiro, é comprar sua tranquilidade futura. A reserva de emergência ideal cobre cerca de 6 meses de despesas essenciais.',
              style: TextStyle(fontSize: 15, height: 1.5),
            ),
            const SizedBox(height: 24),
            _buildConceptCard(
              title: 'Reserva de Emergência',
              description:
                  'Um fundo para cobrir imprevistos sem precisar recorrer a empréstimos caros.',
              icon: Icons.shield,
              color: Colors.orange,
            ),
            const SizedBox(height: 16),
            _buildConceptCard(
              title: 'Pague-se Primeiro',
              description:
                  'Separe sua economia assim que receber seu dinheiro, antes de começar a gastar.',
              icon: Icons.savings,
              color: const Color(0xFF6C63FF),
            ),
            const SizedBox(height: 28),
            const Text(
              'Calcule sua Reserva Ideal',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _monthlyExpenseController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Custo mensal essencial (R\$)',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Meta sugerida (6 meses)',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                          Text(
                            FinanceViewModel.formatBRL(suggestedReserve),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF00D1B2),
                            ),
                          ),
                        ],
                      ),
                      ElevatedButton(
                        onPressed: suggestedReserve > 0
                            ? () {
                                vm.updateGoalTarget(suggestedReserve);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Meta atualizada na tela inicial!'),
                                  ),
                                );
                              }
                            : null,
                        child: const Text('Definir Meta'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            const Text(
              'Vídeo: O Hábito de Poupar',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            // Substitua pelo link do vídeo educativo sobre poupança escolhido
            const YoutubeVideoPlayer(
              videoUrl: 'https://www.youtube.com/watch?v=fXW30XyW8vM',
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: completed
                    ? null
                    : () {
                        vm.completeModule('poupanca', 'Por que poupar?');
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Módulo concluído! +50 XP'),
                          ),
                        );
                      },
                icon: Icon(completed ? Icons.check_circle : Icons.flag),
                label: Text(
                  completed ? 'Módulo Concluído' : 'Concluir Módulo (+50 XP)',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00D1B2),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConceptCard({
    required String title,
    required String description,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withAlpha(51)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            description,
            style: const TextStyle(color: Colors.black87, height: 1.4),
          ),
        ],
      ),
    );
  }
}