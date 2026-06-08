import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart' as intl;

import '../../core/theme/app_theme.dart';
import '../../models/expense.dart';
import '../../providers/expense_provider.dart';
import '../../providers/finance_provider.dart';

class FinancialReportScreen extends StatefulWidget {
  const FinancialReportScreen({super.key});

  @override
  State<FinancialReportScreen> createState() => _FinancialReportScreenState();
}

class _FinancialReportScreenState extends State<FinancialReportScreen> {
  // Default: last 30 days
  DateTime _from = DateTime.now().subtract(const Duration(days: 30));
  DateTime _to = DateTime.now();
  String _expenseCategoryFilter = 'الكل';

  static const List<String> _quickRanges = ['هذا الشهر', '3 أشهر', '6 أشهر', 'سنة', 'مخصص'];
  String _selectedRange = 'هذا الشهر';

  void _applyRange(String range) {
    final now = DateTime.now();
    setState(() {
      _selectedRange = range;
      switch (range) {
        case 'هذا الشهر':
          _from = DateTime(now.year, now.month, 1);
          _to = now;
          break;
        case '3 أشهر':
          _from = DateTime(now.year, now.month - 2, 1);
          _to = now;
          break;
        case '6 أشهر':
          _from = DateTime(now.year, now.month - 5, 1);
          _to = now;
          break;
        case 'سنة':
          _from = DateTime(now.year, 1, 1);
          _to = now;
          break;
      }
    });
  }

  Future<void> _pickCustomRange(BuildContext ctx) async {
    final from = await showDatePicker(
      context: ctx,
      initialDate: _from,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      helpText: 'تاريخ البداية',
    );
    if (from == null || !ctx.mounted) return;
    final to = await showDatePicker(
      context: ctx,
      initialDate: _to,
      firstDate: from,
      lastDate: DateTime.now().add(const Duration(days: 1)),
      helpText: 'تاريخ النهاية',
    );
    if (to != null) setState(() { _from = from; _to = to; _selectedRange = 'مخصص'; });
  }

  @override
  Widget build(BuildContext context) {
    final financeProv = Provider.of<FinanceProvider>(context);
    final expenseProv = Provider.of<ExpenseProvider>(context);

    // ── حساب الإيرادات ─────────────────────────────────────────────────
    final incomeList = financeProv.transactions.where((t) =>
      t.type == 'income' && !t.date.isBefore(_from) && !t.date.isAfter(_to)).toList();
    final totalIncome = incomeList.fold(0.0, (s, t) => s + t.amount);

    // ── حساب المصروفات (Finance + Expenses) ───────────────────────────
    final finExpenseList = financeProv.transactions.where((t) =>
      t.type == 'expense' && !t.date.isBefore(_from) && !t.date.isAfter(_to)).toList();
    final expenseList = expenseProv.filterByDateAndCategory(
      from: _from, to: _to, category: _expenseCategoryFilter);

    final totalFinExpenses = finExpenseList.fold(0.0, (s, t) => s + t.amount);
    final totalOpExpenses = expenseList.fold(0.0, (s, e) => s + e.amount);
    final totalExpenses = totalFinExpenses + totalOpExpenses;
    final netProfit = totalIncome - totalExpenses;

    // ── توزيع المصروفات حسب الفئة ─────────────────────────────────────
    final Map<String, double> breakdown = {};
    for (var e in expenseList) {
      breakdown[e.category] = (breakdown[e.category] ?? 0) + e.amount;
    }
    // Add finance purchase expenses
    for (var t in finExpenseList) {
      breakdown[t.category] = (breakdown[t.category] ?? 0) + t.amount;
    }

    final totalOps = incomeList.length + finExpenseList.length + expenseList.length;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('التقارير المالية المتقدمة')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── نطاق الوقت السريع ──────────────────────────────────────
              _buildQuickRangePicker(context),
              const SizedBox(height: 16),

              // ── بطاقات الملخص ──────────────────────────────────────────
              _buildSummaryCards(totalIncome, totalExpenses, netProfit, totalOps),
              const SizedBox(height: 20),

              // ── فلتر فئة المصروفات ─────────────────────────────────────
              _buildCategoryFilter(),
              const SizedBox(height: 20),

              // ── رسم بياني: توزيع المصروفات ────────────────────────────
              if (breakdown.isNotEmpty) ...[
                _buildChartCard(
                  title: 'توزيع المصروفات حسب الفئة',
                  child: _buildExpensesPieChart(breakdown),
                ),
                const SizedBox(height: 16),
              ],

              // ── رسم بياني: الإيرادات مقابل المصروفات ──────────────────
              _buildChartCard(
                title: 'الإيرادات مقابل المصروفات',
                child: _buildIncomeExpenseBar(totalIncome, totalExpenses),
              ),
              const SizedBox(height: 16),

              // ── ملخص النطاق الزمني ─────────────────────────────────────
              _buildDateRangeInfo(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickRangePicker(BuildContext ctx) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('الفترة الزمنية', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _quickRanges.map((r) {
              final sel = _selectedRange == r;
              return Padding(
                padding: const EdgeInsets.only(left: 8),
                child: GestureDetector(
                  onTap: () {
                    if (r == 'مخصص') { _pickCustomRange(ctx); }
                    else { _applyRange(r); }
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: sel ? AppTheme.primaryGreen : AppTheme.primaryGreen.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(r, style: TextStyle(
                      color: sel ? Colors.white : AppTheme.primaryGreen,
                      fontFamily: 'Cairo',
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    )),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCards(double income, double expenses, double net, int ops) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.6,
      children: [
        _statCard('إجمالي الإيرادات', '${income.toStringAsFixed(1)} ر', Icons.trending_up, Colors.green),
        _statCard('إجمالي المصروفات', '${expenses.toStringAsFixed(1)} ر', Icons.trending_down, Colors.redAccent),
        _statCard('صافي الربح', '${net.toStringAsFixed(1)} ر', net >= 0 ? Icons.account_balance_wallet : Icons.money_off,
          net >= 0 ? Colors.teal : Colors.red),
        _statCard('عدد العمليات', '$ops عملية', Icons.receipt_long, Colors.blue),
      ],
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 24),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: color)),
              Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('تصفية المصروفات حسب الفئة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _filterChip('الكل'),
              ...ExpenseModel.categories.map((c) => _filterChip(c)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _filterChip(String cat) {
    final sel = _expenseCategoryFilter == cat;
    return Padding(
      padding: const EdgeInsets.only(left: 6),
      child: ChoiceChip(
        label: Text(cat, style: const TextStyle(fontFamily: 'Cairo', fontSize: 11)),
        selected: sel,
        selectedColor: Colors.redAccent,
        labelStyle: TextStyle(color: sel ? Colors.white : null),
        onSelected: (_) => setState(() => _expenseCategoryFilter = cat),
      ),
    );
  }

  Widget _buildExpensesPieChart(Map<String, double> breakdown) {
    final colors = [
      Colors.green, Colors.blue, Colors.purple, Colors.orange,
      Colors.brown, Colors.teal, Colors.pink, Colors.cyan,
      Colors.red, Colors.indigo,
    ];
    final entries = breakdown.entries.toList();
    final total = entries.fold(0.0, (s, e) => s + e.value);

    return SizedBox(
      height: 220,
      child: Row(
        children: [
          Expanded(
            child: PieChart(PieChartData(
              sections: entries.asMap().entries.map((entry) {
                final i = entry.key;
                final e = entry.value;
                final pct = total == 0 ? 0.0 : (e.value / total) * 100;
                return PieChartSectionData(
                  color: colors[i % colors.length],
                  value: e.value,
                  title: '${pct.toStringAsFixed(0)}%',
                  radius: 55,
                  titleStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
                );
              }).toList(),
              sectionsSpace: 2,
            )),
          ),
          const SizedBox(width: 12),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: entries.asMap().entries.map((entry) {
              final i = entry.key;
              final e = entry.value;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(width: 10, height: 10, decoration: BoxDecoration(
                      color: colors[i % colors.length], borderRadius: BorderRadius.circular(3),
                    )),
                    const SizedBox(width: 6),
                    Text('${e.key} (${e.value.toStringAsFixed(0)})',
                      style: const TextStyle(fontSize: 10)),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildIncomeExpenseBar(double income, double expenses) {
    final maxY = (income > expenses ? income : expenses) * 1.2;
    return SizedBox(
      height: 200,
      child: BarChart(BarChartData(
        maxY: maxY == 0 ? 100 : maxY,
        gridData: FlGridData(show: true, drawVerticalLine: false,
          getDrawingHorizontalLine: (_) => FlLine(color: Colors.grey.withValues(alpha: 0.2), strokeWidth: 0.5)),
        borderData: FlBorderData(show: false),
        barGroups: [
          BarChartGroupData(x: 0, barRods: [BarChartRodData(
            toY: income, color: Colors.green, width: 40, borderRadius: BorderRadius.circular(6),
          )]),
          BarChartGroupData(x: 1, barRods: [BarChartRodData(
            toY: expenses, color: Colors.redAccent, width: 40, borderRadius: BorderRadius.circular(6),
          )]),
        ],
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(sideTitles: SideTitles(
            showTitles: true, reservedSize: 44,
            getTitlesWidget: (v, _) => Text('${v.toInt()}', style: const TextStyle(fontSize: 9)),
          )),
          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true,
            getTitlesWidget: (v, _) {
              if (v == 0) return const Padding(padding: EdgeInsets.only(top: 4), child: Text('الإيرادات', style: TextStyle(fontFamily: 'Cairo', fontSize: 12)));
              if (v == 1) return const Padding(padding: EdgeInsets.only(top: 4), child: Text('المصروفات', style: TextStyle(fontFamily: 'Cairo', fontSize: 12)));
              return const Text('');
            },
          )),
        ),
      )),
    );
  }

  Widget _buildChartCard({required String title, required Widget child}) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildDateRangeInfo() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.primaryGreen.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.date_range, color: AppTheme.primaryGreen, size: 20),
          const SizedBox(width: 10),
          Text(
            'من ${intl.DateFormat('yyyy/MM/dd').format(_from)} إلى ${intl.DateFormat('yyyy/MM/dd').format(_to)}',
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
