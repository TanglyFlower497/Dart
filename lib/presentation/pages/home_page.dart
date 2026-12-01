import 'package:finac/presentation/pages/challenges_page.dart';
import 'package:finac/presentation/pages/juros_page.dart';
import 'package:finac/presentation/pages/poupanca_page.dart';
import 'package:finac/presentation/pages/profile_page.dart';
import 'package:finac/presentation/pages/regra_503020_page.dart';
import 'package:finac/presentation/pages/simulator_page.dart';
import 'package:finac/presentation/viewmodels/finance_viewmodel.dart';
import 'package:finac/presentation/widgets/module_card.dart';
import 'package:flutter/material.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _showNotificationsSheet(BuildContext context, FinanceViewModel vm) {
    vm.markAllNotificationsRead();
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        final items = vm.notifications;
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Notificações',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              if (items.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: Text('Nenhuma notificação por enquanto.')),
                )
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const Divider(height: 16),
                    itemBuilder: (_, index) {
                      final item = items[index];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const CircleAvatar(
                          backgroundColor: Color(0xFF6C63FF),
                          child: Icon(Icons.notifications, color: Colors.white, size: 18),
                        ),
                        title: Text(
                          item.title,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(item.message),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final financeVM = context.watch<FinanceViewModel>();

    final List<Widget> pages = <Widget>[
      _HomeContent(onOpenChallenges: () => _onItemTapped(1)),
      const ChallengesPage(),
      const ProfilePage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Finanças na Palma da Mão',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_none),
                onPressed: () => _showNotificationsSheet(context, financeVM),
              ),
              if (financeVM.unreadNotificationsCount > 0)
                Positioned(
                  right: 10,
                  top: 10,
                  child: Container(
                    width: 9,
                    height: 9,
                    decoration: const BoxDecoration(
                      color: Color(0xFF00D1B2),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
          GestureDetector(
            onTap: () => _onItemTapped(2),
            child: const CircleAvatar(
              backgroundColor: Color(0xFF00D1B2),
              child: Icon(Icons.person, color: Colors.white),
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Início',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.emoji_events_outlined),
            activeIcon: Icon(Icons.emoji_events),
            label: 'Desafios',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: const Color(0xFF6C63FF),
        onTap: _onItemTapped,
      ),
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SimulatorPage()),
              ),
              backgroundColor: const Color(0xFF6C63FF),
              icon: const Icon(Icons.calculate, color: Colors.white),
              label: const Text('Simular', style: TextStyle(color: Colors.white)),
            )
          : null,
    );
  }
}

class _HomeContent extends StatelessWidget {
  final VoidCallback onOpenChallenges;

  const _HomeContent({required this.onOpenChallenges});

  void _showEditBalanceDialog(BuildContext context, FinanceViewModel vm) {
    String inputValue = vm.balance.toStringAsFixed(2).replaceAll('.', ',');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Atualizar Saldo'),
        content: TextFormField(
          initialValue: inputValue,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Saldo atual (R\$)',
            border: OutlineInputBorder(),
          ),
          onChanged: (val) => inputValue = val,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              vm.updateBalance(FinanceViewModel.parseCurrency(inputValue));
              Navigator.pop(context);
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }

  void _showDepositGoalDialog(BuildContext context, FinanceViewModel vm) {
    String inputValue = '';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Aportar na Reserva'),
        content: TextFormField(
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Valor do aporte (R\$)',
            hintText: 'Ex: 100,00',
            border: OutlineInputBorder(),
          ),
          onChanged: (val) => inputValue = val,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              final amount = FinanceViewModel.parseCurrency(inputValue);
              if (amount > 0) {
                vm.addToGoal(amount);
              }
              Navigator.pop(context);
            },
            child: const Text('Adicionar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final financeVM = context.watch<FinanceViewModel>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildBalanceCard(context, financeVM),
          const SizedBox(height: 24),
          _buildSectionTitle('Módulos Educacionais'),
          const SizedBox(height: 12),
          ModuleCard(
            title: 'A Magia e o Perigo dos Juros',
            description: 'Entenda a diferença entre juros simples e compostos.',
            icon: Icons.trending_up,
            isCompleted: financeVM.isModuleCompleted('juros'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const JurosPage()),
            ),
          ),
          const SizedBox(height: 12),
          ModuleCard(
            title: 'Por que poupar?',
            description: 'Descubra a importância da reserva de emergência.',
            icon: Icons.savings,
            isCompleted: financeVM.isModuleCompleted('poupanca'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const PoupancaPage()),
            ),
          ),
          const SizedBox(height: 12),
          ModuleCard(
            title: 'A Regra de Ouro: 50/30/20',
            description: 'Aprenda a dividir seu dinheiro de forma eficiente.',
            icon: Icons.pie_chart_outline,
            isCompleted: financeVM.isModuleCompleted('regra_503020'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const Regra503020Page()),
            ),
          ),
          const SizedBox(height: 24),
          _buildSectionTitle('Metas de Economia'),
          const SizedBox(height: 12),
          _buildGoalsCard(context, financeVM),
          const SizedBox(height: 24),
          _buildSectionTitle('Conquistas Recentes'),
          const SizedBox(height: 12),
          _buildChallengesCard(financeVM),
          const SizedBox(height: 84),
        ],
      ),
    );
  }

  Widget _buildBalanceCard(BuildContext context, FinanceViewModel vm) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6C63FF), Color(0xFF8E87FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6C63FF).withAlpha(77),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'Saldo Disponível',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                    const SizedBox(width: 6),
                    InkWell(
                      onTap: () => _showEditBalanceDialog(context, vm),
                      child: const Icon(
                        Icons.edit,
                        color: Colors.white70,
                        size: 16,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  FinanceViewModel.formatBRL(vm.balance),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Nível ${vm.level} • ${vm.totalXp} XP',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          const Icon(Icons.account_balance_wallet, size: 48, color: Colors.white24),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    );
  }

  Widget _buildGoalsCard(BuildContext context, FinanceViewModel vm) {
    final percentText = '${(vm.goalProgress * 100).toStringAsFixed(0)}%';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Reserva de Emergência',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
              ),
              Text(
                percentText,
                style: const TextStyle(
                  color: Color(0xFF00D1B2),
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LinearPercentIndicator(
            lineHeight: 10.0,
            percent: vm.goalProgress,
            progressColor: const Color(0xFF00D1B2),
            backgroundColor: Colors.grey.shade100,
            barRadius: const Radius.circular(10),
            padding: EdgeInsets.zero,
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  vm.goalRemaining > 0
                      ? 'Faltam ${FinanceViewModel.formatBRL(vm.goalRemaining)} de ${FinanceViewModel.formatBRL(vm.goalTarget)}'
                      : 'Meta atingida! (${FinanceViewModel.formatBRL(vm.goalCurrent)})',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
              ),
              TextButton.icon(
                onPressed: () => _showDepositGoalDialog(context, vm),
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Aportar'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChallengesCard(FinanceViewModel vm) {
    final unlocked = vm.unlockedChallenges;
    final latest = unlocked.isNotEmpty ? unlocked.last : null;

    return InkWell(
      onTap: onOpenChallenges,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFFFD700).withAlpha(51),
                shape: BoxShape.circle,
              ),
              child: Icon(
                latest?.icon ?? Icons.emoji_events,
                color: const Color(0xFFFFB300),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    latest?.title ?? 'Comece sua jornada!',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    latest?.description ??
                        'Conclua um módulo ou salve uma simulação para ganhar XP.',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}