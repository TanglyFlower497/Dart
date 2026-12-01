import 'dart:math';

import 'package:finac/presentation/viewmodels/finance_viewmodel.dart';
import 'package:finac/presentation/widgets/youtube_video_player.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class JurosPage extends StatefulWidget {
  const JurosPage({super.key});

  @override
  State<JurosPage> createState() => _JurosPageState();
}

class _JurosPageState extends State<JurosPage> {
  final _capitalController = TextEditingController(text: '1000');
  final _rateController = TextEditingController(text: '1');
  final _monthsController = TextEditingController(text: '12');

  @override
  void dispose() {
    _capitalController.dispose();
    _rateController.dispose();
    _monthsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<FinanceViewModel>();
    final completed = vm.isModuleCompleted('juros');

    final capital = FinanceViewModel.parseCurrency(_capitalController.text);
    final rate = FinanceViewModel.parseCurrency(_rateController.text) / 100.0;
    final months = int.tryParse(_monthsController.text.trim()) ?? 0;

    final simpleTotal = capital * (1 + rate * months);
    final compoundTotal = capital * pow(1 + rate, months);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'A Magia dos Juros',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Juros: Amigo ou Vilão?',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF6C63FF),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Os juros podem trabalhar para você (investimentos) ou contra você (dívidas). Entender como eles funcionam é o primeiro passo para a liberdade financeira.',
              style: TextStyle(fontSize: 15, height: 1.5),
            ),
            const SizedBox(height: 24),
            _buildInfoCard(
              title: 'Juros Simples',
              content:
                  'Calculados apenas sobre o valor inicial. É como uma linha reta que cresce devagar.',
              icon: Icons.linear_scale,
              color: Colors.blue,
            ),
            const SizedBox(height: 16),
            _buildInfoCard(
              title: 'Juros Compostos',
              content:
                  'Juros sobre juros! O valor cresce de forma exponencial ao longo do tempo.',
              icon: Icons.trending_up,
              color: const Color(0xFF00D1B2),
            ),
            const SizedBox(height: 28),
            const Text(
              'Compare na Prática',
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
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _capitalController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Valor (R\$)',
                            isDense: true,
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _rateController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Taxa %/mês',
                            isDense: true,
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _monthsController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Meses',
                            isDense: true,
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          const Text('Simples', style: TextStyle(color: Colors.grey)),
                          Text(
                            FinanceViewModel.formatBRL(simpleTotal),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.blue,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          const Text('Compostos', style: TextStyle(color: Colors.grey)),
                          Text(
                            FinanceViewModel.formatBRL(compoundTotal),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Color(0xFF00D1B2),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            const Text(
              'Assista e Aprenda',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            // Substitua pelo link do vídeo educativo de juros compostos escolhido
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
                        vm.completeModule('juros', 'A Magia e o Perigo dos Juros');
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

  Widget _buildInfoCard({
    required String title,
    required String content,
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
          Text(content, style: const TextStyle(color: Colors.black87, height: 1.4)),
        ],
      ),
    );
  }
}