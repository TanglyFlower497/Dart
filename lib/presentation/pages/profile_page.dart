import 'package:finac/presentation/viewmodels/finance_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final Map<int, int> _answers = {};

  static const _questions = [
    (
      question: '1. Qual é o seu principal objetivo ao investir?',
      options: [
        ('Preservar meu dinheiro sem correr riscos', 1),
        ('Equilibrar segurança e algum crescimento', 2),
        ('Buscar o maior retorno no longo prazo', 3),
      ],
    ),
    (
      question: '2. Se seus investimentos caíssem 15% em um mês, o que faria?',
      options: [
        ('Resgataria tudo imediatamente', 1),
        ('Esperaria o mercado se recuperar', 2),
        ('Aproveitaria para investir mais barato', 3),
      ],
    ),
    (
      question: '3. Por quanto tempo pretende deixar o dinheiro aplicado?',
      options: [
        ('Menos de 1 ano', 1),
        ('Entre 1 e 5 anos', 2),
        ('Mais de 5 anos', 3),
      ],
    ),
  ];

  void _calculateProfile(FinanceViewModel vm) {
    final score = _answers.values.fold<int>(0, (a, b) => a + b);
    final String profile;
    if (score <= 4) {
      profile = 'Conservador';
    } else if (score <= 7) {
      profile = 'Moderado';
    } else {
      profile = 'Arrojado';
    }
    vm.setInvestorProfile(profile);
  }

  String _profileAdvice(String profile) {
    switch (profile) {
      case 'Conservador':
        return 'Priorize liquidez e segurança: Tesouro Selic, CDBs com liquidez diária e fundos DI.';
      case 'Moderado':
        return 'Combine renda fixa (Tesouro IPCA+, CDBs) com uma parcela menor em fundos imobiliários ou ações.';
      default:
        return 'Com horizonte longo e reserva pronta, você tolera mais volatilidade em ações, ETFs e FIIs.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<FinanceViewModel>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 34,
                  backgroundColor: Color(0xFF6C63FF),
                  child: Icon(Icons.person, size: 36, color: Colors.white),
                ),
                const SizedBox(height: 12),
                Text(
                  vm.rankTitle,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Nível ${vm.level} • ${vm.totalXp} XP',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _statBox('Módulos', '${vm.completedModules.length}/3'),
                    _statBox('Simulações', '${vm.simulationsCompleted}'),
                    _statBox(
                      'Perfil',
                      vm.investorProfile ?? 'Pendente',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Perfil do Investidor',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          if (vm.investorProfile != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: const Color(0xFF6C63FF).withAlpha(20),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFF6C63FF).withAlpha(80),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Seu perfil: ${vm.investorProfile}',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF6C63FF),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(_profileAdvice(vm.investorProfile!)),
                ],
              ),
            ),
          Material(
            color: Colors.white,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: Colors.grey.shade200),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Descubra seu perfil em 3 perguntas:',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  for (int i = 0; i < _questions.length; i++) ...[
                    Text(
                      _questions[i].question,
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                    ..._questions[i].options.map(
                      (opt) => RadioListTile<int>(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(opt.$1, style: const TextStyle(fontSize: 13)),
                        value: opt.$2,
                        groupValue: _answers[i],
                        activeColor: const Color(0xFF6C63FF),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _answers[i] = val);
                          }
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _answers.length == _questions.length
                          ? () => _calculateProfile(vm)
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6C63FF),
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Calcular Meu Perfil'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: TextButton.icon(
              onPressed: () {
                vm.resetProgress();
                setState(() => _answers.clear());
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Progresso reiniciado.')),
                );
              },
              icon: const Icon(Icons.refresh, color: Colors.redAccent),
              label: const Text(
                'Reiniciar progresso do app',
                style: TextStyle(color: Colors.redAccent),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statBox(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
            color: Color(0xFF6C63FF),
          ),
        ),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
      ],
    );
  }
}