import 'package:flutter/material.dart';

class ChallengeItem {
  final String id;
  final String title;
  final String description;
  final int xpReward;
  final IconData icon;
  final bool isCompleted;
  final double progress;

  const ChallengeItem({
    required this.id,
    required this.title,
    required this.description,
    required this.xpReward,
    required this.icon,
    required this.isCompleted,
    required this.progress,
  });
}

class AppNotification {
  final String title;
  final String message;
  final DateTime createdAt;
  bool read;

  AppNotification({
    required this.title,
    required this.message,
    DateTime? createdAt,
    this.read = false,
  }) : createdAt = createdAt ?? DateTime.now();
}

class FinanceViewModel extends ChangeNotifier {
  double _balance = 34.00;
  double _income = 0.0;
  double _essentialExpenses = 0.0;
  double _leisureExpenses = 0.0;

  double _goalTarget = 1000.00;
  double _goalCurrent = 600.00;

  int _simulationsCompleted = 0;
  String? _investorProfile;
  final Set<String> _completedModules = {};
  final List<AppNotification> _notifications = [
    AppNotification(
      title: 'Bem-vindo ao Finac!',
      message: 'Explore os módulos educacionais ou faça sua primeira simulação.',
    ),
  ];

  // Getters financeiros
  double get balance => _balance;
  double get income => _income;
  double get essentialExpenses => _essentialExpenses;
  double get leisureExpenses => _leisureExpenses;
  double get availableToInvest => _income - _essentialExpenses - _leisureExpenses;

  // Percentuais reais do orçamento
  double get essentialPercent => _income > 0 ? (_essentialExpenses / _income) : 0.0;
  double get leisurePercent => _income > 0 ? (_leisureExpenses / _income) : 0.0;
  double get investPercent => _income > 0 ? (availableToInvest / _income) : 0.0;

  // Meta de emergência
  double get goalTarget => _goalTarget;
  double get goalCurrent => _goalCurrent;
  double get goalProgress =>
      _goalTarget > 0 ? (_goalCurrent / _goalTarget).clamp(0.0, 1.0) : 0.0;
  double get goalRemaining =>
      (_goalTarget - _goalCurrent) > 0 ? (_goalTarget - _goalCurrent) : 0.0;

  // Progresso e gamificação
  int get simulationsCompleted => _simulationsCompleted;
  String? get investorProfile => _investorProfile;
  Set<String> get completedModules => Set.unmodifiable(_completedModules);
  List<AppNotification> get notifications => List.unmodifiable(_notifications);
  int get unreadNotificationsCount =>
      _notifications.where((n) => !n.read).length;

  bool isModuleCompleted(String moduleId) => _completedModules.contains(moduleId);

  List<ChallengeItem> get challenges {
    final bool balanced503020 = _income > 0 &&
        essentialPercent <= 0.50 &&
        leisurePercent <= 0.30 &&
        investPercent >= 0.20;

    return [
      ChallengeItem(
        id: 'first_sim',
        title: 'Primeiro Passo',
        description: 'Complete e salve seu primeiro planejamento no simulador.',
        xpReward: 50,
        icon: Icons.calculate,
        isCompleted: _simulationsCompleted > 0,
        progress: _simulationsCompleted > 0 ? 1.0 : 0.0,
      ),
      ChallengeItem(
        id: 'all_modules',
        title: 'Estudante Dedicado',
        description: 'Conclua todos os 3 módulos educacionais.',
        xpReward: 150,
        icon: Icons.school,
        isCompleted: _completedModules.length >= 3,
        progress: (_completedModules.length / 3).clamp(0.0, 1.0),
      ),
      ChallengeItem(
        id: 'balanced_rule',
        title: 'Mestre do 50/30/20',
        description: 'Monte um orçamento com até 50% essenciais, 30% lazer e 20%+ investimento.',
        xpReward: 100,
        icon: Icons.pie_chart,
        isCompleted: balanced503020,
        progress: balanced503020 ? 1.0 : (_income > 0 ? 0.5 : 0.0),
      ),
      ChallengeItem(
        id: 'goal_complete',
        title: 'Escudo Financeiro',
        description: 'Atinja 100% da sua meta de Reserva de Emergência.',
        xpReward: 200,
        icon: Icons.shield,
        isCompleted: goalProgress >= 1.0,
        progress: goalProgress,
      ),
      ChallengeItem(
        id: 'investor_profile',
        title: 'Autoconhecimento',
        description: 'Descubra seu Perfil de Investidor na aba Perfil.',
        xpReward: 75,
        icon: Icons.person_search,
        isCompleted: _investorProfile != null,
        progress: _investorProfile != null ? 1.0 : 0.0,
      ),
    ];
  }

  List<ChallengeItem> get unlockedChallenges =>
      challenges.where((c) => c.isCompleted).toList();

  int get totalXp {
    final moduleXp = _completedModules.length * 50;
    final challengeXp = unlockedChallenges.fold<int>(
      0,
      (sum, item) => sum + item.xpReward,
    );
    return moduleXp + challengeXp;
  }

  int get level => (totalXp ~/ 150) + 1;

  double get levelProgress => (totalXp % 150) / 150.0;

  String get rankTitle {
    if (totalXp >= 450) return 'Investidor Mestre';
    if (totalXp >= 300) return 'Estrategista Financeiro';
    if (totalXp >= 150) return 'Poupador Disciplinado';
    return 'Iniciante Financeiro';
  }

  // Utilitários de parsing e formatação pt-BR
  static double parseCurrency(String raw) {
    final cleaned = raw.trim().replaceAll(' ', '').replaceAll(',', '.');
    return double.tryParse(cleaned) ?? 0.0;
  }

  static String formatBRL(double value) {
    final isNegative = value < 0;
    final absVal = value.abs().toStringAsFixed(2);
    final parts = absVal.split('.');
    final intPart = parts[0];
    final decPart = parts[1];

    final buffer = StringBuffer();
    for (int i = 0; i < intPart.length; i++) {
      final reverseIndex = intPart.length - i;
      buffer.write(intPart[i]);
      if (reverseIndex > 1 && reverseIndex % 3 == 1) {
        buffer.write('.');
      }
    }
    return '${isNegative ? '-' : ''}R\$ ${buffer.toString()},$decPart';
  }

  // Ações de atualização
  void updateBalance(double value) {
    _balance = value;
    notifyListeners();
  }

  void updateIncome(double value) {
    _income = value < 0 ? 0 : value;
    notifyListeners();
  }

  void updateEssentialExpenses(double value) {
    _essentialExpenses = value < 0 ? 0 : value;
    notifyListeners();
  }

  void updateLeisureExpenses(double value) {
    _leisureExpenses = value < 0 ? 0 : value;
    notifyListeners();
  }

  void saveSimulation({bool applySurplusToBalance = false}) {
    final wasFirst = _simulationsCompleted == 0;
    _simulationsCompleted++;

    if (applySurplusToBalance && availableToInvest > 0) {
      _balance += availableToInvest;
    }

    if (wasFirst) {
      _addNotification(
        'Conquista desbloqueada!',
        'Você concluiu o desafio "Primeiro Passo" (+50 XP).',
      );
    }
    notifyListeners();
  }

  void addToGoal(double amount) {
    if (amount <= 0) return;
    final wasCompleted = goalProgress >= 1.0;
    _goalCurrent += amount;
    if (_balance >= amount) {
      _balance -= amount;
    }

    if (!wasCompleted && goalProgress >= 1.0) {
      _addNotification(
        'Meta atingida!',
        'Parabéns! Você completou sua Reserva de Emergência (+200 XP).',
      );
    }
    notifyListeners();
  }

  void updateGoalTarget(double newTarget) {
    if (newTarget <= 0) return;
    _goalTarget = newTarget;
    notifyListeners();
  }

  void completeModule(String moduleId, String moduleName) {
    if (_completedModules.add(moduleId)) {
      _addNotification(
        'Módulo concluído!',
        'Você finalizou "$moduleName" e ganhou +50 XP.',
      );
      notifyListeners();
    }
  }

  void setInvestorProfile(String profile) {
    final isNew = _investorProfile == null;
    _investorProfile = profile;
    if (isNew) {
      _addNotification(
        'Perfil definido!',
        'Seu perfil de investidor é $profile (+75 XP).',
      );
    }
    notifyListeners();
  }

  void markAllNotificationsRead() {
    for (final n in _notifications) {
      n.read = true;
    }
    notifyListeners();
  }

  void resetProgress() {
    _balance = 34.00;
    _income = 0.0;
    _essentialExpenses = 0.0;
    _leisureExpenses = 0.0;
    _goalTarget = 1000.00;
    _goalCurrent = 600.00;
    _simulationsCompleted = 0;
    _investorProfile = null;
    _completedModules.clear();
    _notifications
      ..clear()
      ..add(
        AppNotification(
          title: 'Progresso reiniciado',
          message: 'Seus dados foram restaurados para o estado inicial.',
        ),
      );
    notifyListeners();
  }

  void _addNotification(String title, String message) {
    _notifications.insert(0, AppNotification(title: title, message: message));
  }
}