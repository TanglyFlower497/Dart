import 'package:finac/presentation/viewmodels/finance_viewmodel.dart';
import 'package:finac/presentation/widgets/youtube_video_player.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class Regra503020Page extends StatefulWidget {
  const Regra503020Page({super.key});

  @override
  State<Regra503020Page> createState() => _Regra503020PageState();
}

class _Regra503020PageState extends State<Regra503020Page> {
  final _incomeController = TextEditingController(text: '2000');

  @override
  void dispose() {
    _incomeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<FinanceViewModel>();
    final completed = vm.isModuleCompleted('regra_503020');
    final income = FinanceViewModel.parseCurrency(_incomeController.text);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'A Regra de Ouro: 50/30/20',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'O que é a regra 50/30/20?',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF6C63FF),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Uma forma prática de dividir sua renda para cobrir necessidades, aproveitar o presente e construir seu futuro.',
              style: TextStyle(fontSize: 15, height: 1.5),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _incomeController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Teste com sua renda mensal (R\$)',
                filled: true,
                fillColor: Colors.white,
                prefixIcon: const Icon(Icons.payments_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 20),
            _buildRuleCard(
              percentage: '50%',
              amount: FinanceViewModel.formatBRL(income * 0.50),
              title: 'Necessidades Básicas',
              description: 'Aluguel, contas de luz/água, alimentação e transporte.',
              color: const Color(0xFF6C63FF),
              icon: Icons.home,
            ),
            const SizedBox(height: 14),
            _buildRuleCard(
              percentage: '30%',
              amount: FinanceViewModel.formatBRL(income * 0.30),
              title: 'Desejos Pessoais',
              description: 'Lazer, hobbies, assinaturas e passeios.',
              color: const Color(0xFF00D1B2),
              icon: Icons.sports_esports,
            ),
            const SizedBox(height: 14),
            _buildRuleCard(
              percentage: '20%',
              amount: FinanceViewModel.formatBRL(income * 0.20),
              title: 'Dívidas e Investimentos',
              description: 'Quitar pendências ou investir para seus objetivos.',
              color: const Color(0xFFFFB300),
              icon: Icons.trending_up,
            ),
            const SizedBox(height: 28),
            const Text(
              'Aprenda em Vídeo',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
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
                        vm.completeModule(
                          'regra_503020',
                          'A Regra de Ouro: 50/30/20',
                        );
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
                  backgroundColor: const Color(0xFF6C63FF),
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

  Widget _buildRuleCard({
    required String percentage,
    required String amount,
    required String title,
    required String description,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withAlpha(60)),
        boxShadow: [
          BoxShadow(
            color: color.withAlpha(15),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withAlpha(26),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '$percentage • $title',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  amount,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}