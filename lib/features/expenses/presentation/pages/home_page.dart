import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:masrofaty_app/features/auth/presentation/cubit/auth_cubit.dart';
import '../../../../core/localization/app_language.dart';
import '../../domain/entities/expense.dart';
import '../cubit/expenses_cubit.dart';
import '../cubit/expenses_state.dart';
import '../../../settings/presentation/pages/app_settings_page.dart';
import 'add_expense_page.dart';
import 'stats_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    return Scaffold(
      appBar: AppBar(title: Text(ar ? 'مصروفاتي' : 'Masrofaty'), actions: [
        IconButton(tooltip: ar ? 'الإحصائيات' : 'Insights', icon: const Icon(Icons.auto_graph_rounded),
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StatsPage()))),
        IconButton(tooltip: ar ? 'الإعدادات' : 'Settings', icon: const Icon(Icons.tune_rounded),
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AppSettingsPage()))),
        IconButton(tooltip: ar ? 'خروج' : 'Sign out', icon: const Icon(Icons.logout_rounded), onPressed: () => context.read<AuthCubit>().signOut()),
      ]),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddExpensePage())),
        icon: const Icon(Icons.add_rounded), label: Text(ar ? 'إضافة حركة' : 'Add transaction')),
      body: BlocBuilder<ExpensesCubit, ExpensesState>(builder: (context, state) {
        if (state.status == ExpensesStatus.loading) return const Center(child: CircularProgressIndicator());
        if (state.status == ExpensesStatus.failure && state.expenses.isEmpty) return Center(child: Text(state.message ?? 'Error'));
        return RefreshIndicator(onRefresh: () => context.read<ExpensesCubit>().load(), child: ListView(
          physics: const AlwaysScrollableScrollPhysics(), padding: const EdgeInsets.fromLTRB(16, 10, 16, 100), children: [
            Row(children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(ar ? 'أهلاً بك 👋' : 'Hello there 👋', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: const Color(0xFF777E89))),
              const SizedBox(height: 3), Text(ar ? 'ميزانيتك في لمحة' : 'Your money at a glance', style: Theme.of(context).textTheme.bodySmall),
            ])), Container(width: 48, height: 48, decoration: BoxDecoration(color: const Color(0xFFFFE6CF), borderRadius: BorderRadius.circular(16)),
              child: const Icon(Icons.savings_rounded, color: Color(0xFFEC9B53), size: 27))]),
            const SizedBox(height: 14), _BalanceCard(state: state, ar: ar), const SizedBox(height: 12),
            Row(children: [Expanded(child: _TotalCard(label: ar ? 'الدخل' : 'Income', value: state.totalIncome, color: const Color(0xFF21A67A), icon: Icons.south_west_rounded)),
              const SizedBox(width: 10), Expanded(child: _TotalCard(label: ar ? 'المصروفات' : 'Expenses', value: state.totalExpense, color: const Color(0xFFE57967), icon: Icons.north_east_rounded))]),
            const SizedBox(height: 24), Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(ar ? 'أحدث الحركات' : 'Recent activity', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
              TextButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StatsPage())), child: Text(ar ? 'الإحصائيات' : 'Insights'))]),
            if (state.expenses.isEmpty) _EmptyState(ar: ar, onAdd: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddExpensePage())))
            else ...state.expenses.take(12).map((e) => _ExpenseTile(expense: e, ar: ar)),
          ]));
      }),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.state, required this.ar});
  final ExpensesState state; final bool ar;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(26),
      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF397C83), Color(0xFF365B78), Color(0xFF535B88)]),
      boxShadow: [BoxShadow(color: const Color(0xFF365B78).withOpacity(.2), blurRadius: 20, offset: const Offset(0, 9))]),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [const Icon(Icons.account_balance_wallet_outlined, color: Colors.white), const SizedBox(width: 8),
        Text(ar ? 'إجمالي الرصيد' : 'Total balance', style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w600))]),
      const SizedBox(height: 14), ValueListenableBuilder<double>(valueListenable: egpExchangeRate, builder: (_, rate, __) => ValueListenableBuilder<String>(
        valueListenable: selectedCurrency, builder: (_, code, __) => Text((state.balance * rate).toStringAsFixed(2) + ' ' + code,
          textDirection: TextDirection.ltr, style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800)))),
      const SizedBox(height: 8), Text(ar ? 'الدخل مطروحاً منه المصروفات' : 'Income minus your expenses', style: const TextStyle(color: Colors.white70, fontSize: 12)),
    ]));
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({required this.label, required this.value, required this.color, required this.icon});
  final String label; final double value; final Color color; final IconData icon;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(13), decoration: BoxDecoration(color: Colors.white,
    borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFEAEFF0))), child: Row(children: [
      CircleAvatar(backgroundColor: color.withOpacity(.12), child: Icon(icon, color: color, size: 20)), const SizedBox(width: 8),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: Theme.of(context).textTheme.labelMedium), const SizedBox(height: 4),
        ValueListenableBuilder<double>(valueListenable: egpExchangeRate, builder: (_, rate, __) => ValueListenableBuilder<String>(valueListenable: selectedCurrency,
          builder: (_, code, __) => Text((value * rate).toStringAsFixed(0) + ' ' + code, maxLines: 1, overflow: TextOverflow.ellipsis,
            textDirection: TextDirection.ltr, style: TextStyle(fontWeight: FontWeight.w800, color: color))))]))]));
}

class _ExpenseTile extends StatelessWidget {
  const _ExpenseTile({required this.expense, required this.ar});
  final Expense expense; final bool ar;
  @override
  Widget build(BuildContext context) {
    final income = expense.type == ExpenseType.income;
    final color = income ? const Color(0xFF21A67A) : const Color(0xFFE57967);
    return Card(margin: const EdgeInsets.only(bottom: 8), child: ListTile(
      leading: CircleAvatar(backgroundColor: color.withOpacity(.12), child: Icon(income ? Icons.south_west_rounded : Icons.receipt_long_rounded, color: color)),
      title: Text(expense.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(expense.category + ' • ' + expense.date.day.toString() + '/' + expense.date.month.toString()),
      trailing: ValueListenableBuilder<double>(valueListenable: egpExchangeRate, builder: (_, rate, __) => ValueListenableBuilder<String>(valueListenable: selectedCurrency,
        builder: (_, code, __) => Text((income ? '+' : '−') + (expense.amount * rate).toStringAsFixed(2) + ' ' + code,
          textDirection: TextDirection.ltr, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 12)))),
    ));
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.ar, required this.onAdd});
  final bool ar; final VoidCallback onAdd;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(24), decoration: BoxDecoration(color: const Color(0xFFF0F4F4), borderRadius: BorderRadius.circular(22)),
    child: Column(children: [const CircleAvatar(radius: 34, backgroundColor: Color(0xFFDDEFEA), child: Icon(Icons.receipt_long_rounded, size: 32, color: Color(0xFF397C83))),
      const SizedBox(height: 12), Text(ar ? 'لسه مفيش حركات' : 'No transactions yet', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
      const SizedBox(height: 5), Text(ar ? 'أضف أول حركة وابدأ متابعة ميزانيتك' : 'Add your first transaction to get started', textAlign: TextAlign.center)]));
}
