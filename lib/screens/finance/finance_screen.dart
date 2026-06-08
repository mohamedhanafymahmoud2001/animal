import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart' as intl;

import '../../core/theme/app_theme.dart';
import '../../models/finance.dart';
import '../../providers/finance_provider.dart';

class FinanceScreen extends StatefulWidget {
  const FinanceScreen({super.key});

  @override
  State<FinanceScreen> createState() => _FinanceScreenState();
}

class _FinanceScreenState extends State<FinanceScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<FinanceProvider>(context, listen: false).loadTransactions();
    });
  }

  @override
  Widget build(BuildContext context) {
    final financeProv = Provider.of<FinanceProvider>(context);

    final netProfit = financeProv.netProfitOrLoss;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Aggregate category expenses
    final categoryExpenses = financeProv.getCategoryExpenses();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('المصروفات والأرباح'),
        ),
        body: Column(
          children: [
            // Net profit dashboard header
            _buildFinanceHeader(financeProv, netProfit, isDark),
            
            // Middle section: Tabs / Chart / List Title
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Expenses Breakdown Chart
                    if (categoryExpenses.isNotEmpty) ...[
                      const Text(
                        'توزيع المصروفات حسب التصنيف',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 12),
                      _buildCategoryChart(categoryExpenses),
                      const SizedBox(height: 24),
                    ],

                    // Ledger list title
                    const Text(
                      'سجل المعاملات المالية',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 8),

                    if (financeProv.transactions.isEmpty)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(32.0),
                          child: Center(child: Text('لا توجد قيود مالية مسجلة حالياً.')),
                        ),
                      )
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: financeProv.transactions.length,
                        separatorBuilder: (ctx, idx) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final tx = financeProv.transactions[index];
                          return _buildTransactionCard(tx, financeProv);
                        },
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: AppTheme.primaryGreen,
          foregroundColor: Colors.white,
          onPressed: () => _showAddTransactionBottomSheet(context, financeProv),
          child: const Icon(Icons.add_card),
        ),
      ),
    );
  }

  Widget _buildFinanceHeader(FinanceProvider financeProv, double netProfit, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      color: Theme.of(context).cardColor,
      child: Column(
        children: [
          // Total Profit/Loss card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: netProfit >= 0
                    ? [Colors.green.shade800, Colors.green.shade600]
                    : [Colors.red.shade800, Colors.red.shade600],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'صافي الأرباح / الخسائر:',
                      style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${netProfit.toStringAsFixed(1)} ريال',
                      style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                Icon(
                  netProfit >= 0 ? Icons.trending_up : Icons.trending_down,
                  color: Colors.white,
                  size: 40,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Side-by-side totals
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('إجمالي الإيرادات (+)', style: TextStyle(color: Colors.green, fontSize: 11, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 2),
                      Text(
                        '${financeProv.totalIncome.toStringAsFixed(1)} ريال',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.green),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('إجمالي المصروفات (-)', style: TextStyle(color: Colors.redAccent, fontSize: 11, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 2),
                      Text(
                        '${financeProv.totalExpense.toStringAsFixed(1)} ريال',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.redAccent),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChart(Map<String, double> data) {
    final bars = data.entries.map((e) {
      return BarChartGroupData(
        x: data.keys.toList().indexOf(e.key),
        barRods: [
          BarChartRodData(
            toY: e.value,
            color: AppTheme.primaryGreen,
            width: 16,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      );
    }).toList();

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SizedBox(
          height: 180,
          child: BarChart(
            BarChartData(
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(show: false),
              barGroups: bars,
              titlesData: FlTitlesData(
                show: true,
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      final index = value.toInt();
                      if (index >= 0 && index < data.keys.length) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(
                            data.keys.toList()[index],
                            style: const TextStyle(fontFamily: 'Cairo', fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        );
                      }
                      return const Text('');
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTransactionCard(FinanceModel tx, FinanceProvider financeProv) {
    final isIncome = tx.type == 'income';
    final color = isIncome ? Colors.green : Colors.redAccent;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            // Icon
            CircleAvatar(
              backgroundColor: color.withValues(alpha: 0.12),
              radius: 20,
              child: Icon(
                isIncome ? Icons.add_circle_outline : Icons.remove_circle_outline,
                color: color,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            
            // Description & Metadata
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tx.description,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: isIncome 
                              ? Colors.green.withValues(alpha: 0.08) 
                              : Colors.redAccent.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          tx.category,
                          style: TextStyle(
                            fontSize: 10, 
                            color: isIncome ? Colors.green : Colors.redAccent, 
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Cairo',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(Icons.access_time, size: 12, color: Colors.grey.shade400),
                      const SizedBox(width: 4),
                      Text(
                        intl.DateFormat('yyyy-MM-dd').format(tx.date),
                        style: const TextStyle(fontSize: 10, color: Colors.grey),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            
            // Amount & Delete Button
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${isIncome ? '+' : '-'}${tx.amount} ريال',
                  style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 13),
                ),
                const SizedBox(width: 4),
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: const Icon(Icons.delete_outline, color: Colors.grey, size: 20),
                  onPressed: () => _showDeleteConfirm(context, tx, financeProv),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirm(BuildContext context, FinanceModel tx, FinanceProvider financeProv) {
    showDialog(
      context: context,
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('تأكيد الحذف', style: TextStyle(fontFamily: 'Cairo')),
            content: const Text('هل تريد حذف هذه العملية المالية نهائياً؟ سيتم إعادة حساب الإجماليات فوراً.'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
              ElevatedButton(
                onPressed: () async {
                  await financeProv.deleteTransaction(tx.id);
                  if (context.mounted) {
                    Navigator.pop(context);
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: const Text('حذف'),
              ),
            ],
          ),
        );
      },
    );
  }

  // Add transaction bottom sheet form
  void _showAddTransactionBottomSheet(BuildContext context, FinanceProvider financeProv) {
    final formKey = GlobalKey<FormState>();
    final amountController = TextEditingController();
    final descriptionController = TextEditingController();

    String selectedType = 'expense';
    String selectedCategory = 'أعلاف';
    DateTime selectedDate = DateTime.now();

    final categories = ['أعلاف', 'أدوية', 'رواتب', 'سلف عمال', 'نقل', 'مشتريات', 'مبيعات', 'أخرى'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              left: 20,
              right: 20,
              top: 20,
            ),
            child: StatefulBuilder(
              builder: (context, setModalState) {
                return SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'تسجيل قيد مالي جديد',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),

                        // Income or Expense selection
                        Row(
                          children: [
                            Expanded(
                              child: ChoiceChip(
                                label: const Center(child: Text('مصروف (-)', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold))),
                                selected: selectedType == 'expense',
                                selectedColor: Colors.red.withValues(alpha: 0.18),
                                labelStyle: TextStyle(color: selectedType == 'expense' ? Colors.red : Colors.grey),
                                onSelected: (s) => setModalState(() => selectedType = 'expense'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ChoiceChip(
                                label: const Center(child: Text('إيراد (+)', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold))),
                                selected: selectedType == 'income',
                                selectedColor: Colors.green.withValues(alpha: 0.18),
                                labelStyle: TextStyle(color: selectedType == 'income' ? Colors.green : Colors.grey),
                                onSelected: (s) => setModalState(() => selectedType = 'income'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Amount Input
                        TextFormField(
                          controller: amountController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'المبلغ المالي (ريال)'),
                          validator: (v) => v!.isEmpty ? 'يرجى إدخال المبلغ' : null,
                        ),
                        const SizedBox(height: 12),

                        // Category Dropdown
                        DropdownButtonFormField<String>(
                          initialValue: selectedCategory,
                          decoration: const InputDecoration(labelText: 'التصنيف'),
                          items: categories.map((cat) {
                            return DropdownMenuItem(value: cat, child: Text(cat));
                          }).toList(),
                          onChanged: (v) => setModalState(() => selectedCategory = v!),
                        ),
                        const SizedBox(height: 12),

                        // Date picker
                        OutlinedButton.icon(
                          onPressed: () async {
                            final date = await showDatePicker(
                              context: context,
                              initialDate: selectedDate,
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2030),
                            );
                            if (date != null) {
                              setModalState(() {
                                selectedDate = date;
                              });
                            }
                          },
                          icon: const Icon(Icons.date_range),
                          label: Text(
                            'تاريخ القيد: ${intl.DateFormat('yyyy-MM-dd').format(selectedDate)}',
                            style: const TextStyle(fontFamily: 'Cairo'),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Description
                        TextFormField(
                          controller: descriptionController,
                          decoration: const InputDecoration(labelText: 'وصف المعاملة (مثال: شراء كيس شعير، بيع خروف...)'),
                          maxLines: 2,
                          validator: (v) => v!.isEmpty ? 'يرجى كتابة وصف المعاملة' : null,
                        ),
                        const SizedBox(height: 20),

                        ElevatedButton(
                          onPressed: () async {
                            if (formKey.currentState!.validate()) {
                              final amount = double.parse(amountController.text);
                              final txId = DateTime.now().millisecondsSinceEpoch.toString();

                              await financeProv.addTransaction(FinanceModel(
                                id: txId,
                                type: selectedType,
                                category: selectedCategory,
                                amount: amount,
                                date: selectedDate,
                                description: descriptionController.text,
                              ));

                              if (context.mounted) {
                                Navigator.pop(context);
                              }
                            }
                          },
                          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryGreen),
                          child: const Text('تسجيل القيد المالي'),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
