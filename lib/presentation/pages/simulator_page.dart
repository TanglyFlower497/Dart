import 'package:finac/presentation/viewmodels/finance_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SimulatorPage extends StatefulWidget {
  const SimulatorPage({super.key});

  @override
  State<SimulatorPage> createState() => _SimulatorPageState();
}

class _SimulatorPageState extends State<SimulatorPage> {
  late final TextEditingController _incomeController;
  late final TextEditingController _essentialController;
  late final TextEditingController _leisureController;
  bool _applySurplusToBalance = false;

  @override
  void initState() {
    super.initState();
    final vm = context.read<FinanceViewModel>();
    _incomeController = TextEditingController(
      text: vm.income > 0 ? vm.income.toStringAsFixed(2).replaceAll('.', ',') : '',
    );
    _essentialController = TextEditingController(
      text: vm.essentialExpenses > 0
          ? vm.essentialExpenses.toStringAsFixed(2).replaceAll('.', ',')
          : '',
    );
    _leisureController = TextEditingController(
      text: vm.leisureExpenses > 0
          ? vm.leisureExpenses.toStringAsFixed(2).replaceAll('.', ',')
          : '',
    );
  }

  @override
  void dispose() {
    _incomeController.dispose();
    _essentialController.dispose();
    _leisureController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final financeVM = context.watch<FinanceViewModel>();
    final available = financeVM.availableToInvest;
    final isDeficit = available < 0;
    final statusColor =
        isDeficit ? Colors.redAccent : const Color(0xFF00D1B2);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Simulador Prático',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Planeje seu Mês',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Insira seus valores para ver quanto você pode investir ou poupar segundo a regra 50/30/20.',
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 28),
            _buildInputField(
              controller: _incomeController,
              label: 'Renda ou Mesada (R\$)',
              icon: Icons.account_balance_wallet,
              onChanged: (val) =>
                  financeVM.updateIncome(FinanceViewModel.parseCurrency(val)),
            ),
            const SizedBox(height: 16),
            _buildInputField(
              controller: _essentialController,
              label: 'Gastos Essenciais (R\$)',
              icon: Icons.home,
              onChanged: (val) => financeVM.updateEssentialExpenses(
                FinanceViewModel.parseCurrency(val),
              ),
            ),
            const SizedBox(height: 16),
            _buildInputField(
              controller: _leisureController,
              label: 'Gastos com Lazer (R\$)',
              icon: Icons.sports_esports,
              onChanged: (val) => financeVM.updateLeisureExpenses(
                FinanceViewModel.parseCurrency(val),
              ),
            ),
            const SizedBox(height: 28),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: statusColor.withAlpha(26),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: statusColor.withAlpha(80)),
              ),
              child: Column(
                children: [
                  Text(
                    isDeficit
                        ? 'Orçamento no Vermelho (Déficit)'
                        : 'Disponível para Investir',
                    style: const TextStyle(fontSize: 15, color: Colors.black54),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    FinanceViewModel.formatBRL(available),
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                  ),
                  if (financeVM.income > 0) ...[
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 8),
                    _buildRuleComparisonRow(
                      label: 'Essenciais (ideal até 50%)',
                      actualPercent: financeVM.essentialPercent,
                      idealMax: 0.50,
                    ),
                    const SizedBox(height: 6),
                    _buildRuleComparisonRow(
                      label: 'Lazer (ideal até 30%)',
                      actualPercent: financeVM.leisurePercent,
                      idealMax: 0.30,
                    ),
                    const SizedBox(height: 6),
                    _buildRuleComparisonRow(
                      label: 'Investimento (ideal 20%+)',
                      actualPercent: financeVM.investPercent,
                      idealMin: 0.20,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (!isDeficit && available > 0)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _applySurplusToBalance,
                activeColor: const Color(0xFF6C63FF),
                title: const Text(
                  'Somar valor disponível ao meu saldo inicial',
                  style: TextStyle(fontSize: 14),
                ),
                onChanged: (v) =>
                    setState(() => _applySurplusToBalance = v ?? false),
              ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: financeVM.income <= 0
                    ? null
                    : () {
                        financeVM.saveSimulation(
                          applySurplusToBalance: _applySurplusToBalance,
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Planejamento salvo com sucesso!'),
                          ),
                        );
                        Navigator.pop(context);
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C63FF),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Salvar Planejamento',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRuleComparisonRow({
    required String label,
    required double actualPercent,
    double? idealMax,
    double? idealMin,
  }) {
    final pct = (actualPercent * 100).toStringAsFixed(0);
    final bool isGood = idealMax != null
        ? actualPercent <= idealMax
        : actualPercent >= (idealMin ?? 0);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 13)),
        Text(
          '$pct%',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isGood ? const Color(0xFF00A88F) : Colors.redAccent,
          ),
        ),
      ],
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required ValueChanged<String> onChanged,
  }) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        prefixIcon: Icon(icon, color: const Color(0xFF6C63FF)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF6C63FF), width: 2),
        ),
      ),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      onChanged: onChanged,
    );
  }
}