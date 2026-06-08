import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart' as intl;

import '../../core/theme/app_theme.dart';
import '../../core/utils/export_helper.dart';

import '../../providers/animal_provider.dart';
import '../../providers/finance_provider.dart';
import '../../providers/operation_provider.dart';
import '../../providers/expense_provider.dart';

import 'report_preview_screen.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final animalProv = Provider.of<AnimalProvider>(context, listen: false);
    final financeProv = Provider.of<FinanceProvider>(context, listen: false);
    final operationProv = Provider.of<OperationProvider>(context, listen: false);
    final expenseProv = Provider.of<ExpenseProvider>(context, listen: false);

    // Helpers
    IconData getCategoryIcon(String cat) {
      switch (cat) {
        case 'sheep': return Icons.pets;
        case 'goat': return Icons.pets_outlined;
        case 'camel': return Icons.landscape;
        case 'horse': return Icons.speed;
        case 'cow': return Icons.agriculture;
        default: return Icons.cruelty_free;
      }
    }

    Color getCategoryColor(String cat) {
      switch (cat) {
        case 'sheep': return AppTheme.primaryGreen;
        case 'goat': return Colors.brown;
        case 'camel': return Colors.orange;
        case 'horse': return Colors.deepOrange;
        case 'cow': return Colors.blueGrey;
        default: return Colors.teal;
      }
    }

    String getCategoryLabel(String cat) {
      switch (cat) {
        case 'sheep': return 'الأغنام';
        case 'goat': return 'الماعز';
        case 'camel': return 'الإبل';
        case 'horse': return 'الخيل';
        case 'cow': return 'البقر';
        default: return cat;
      }
    }

    // Categories to display reports for
    final defaultCategories = ['sheep', 'goat', 'camel', 'horse', 'cow'];
    final activeCategories = animalProv.animals
        .where((a) => !a.isSold && !a.isDead && !a.isSlaughtered)
        .map((a) => a.category)
        .toSet()
        .toList();
    final allCategories = {...defaultCategories, ...activeCategories}.toList();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('التقارير والتصدير'),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'اختر نوع التقرير لمعاينته وتصديره ومشاركته:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 16),

            // Dynamic Animal Reports
            ...allCategories.map((cat) {
              final label = getCategoryLabel(cat);
              return Column(
                children: [
                  _buildReportItem(
                    context,
                    title: 'تقرير $label (النشطة)',
                    description: 'يتضمن معلومات الأرقام التعريفية، السلالات، الأعمار، الشبوك، والحالة الصحية لـ $label.',
                    icon: getCategoryIcon(cat),
                    color: getCategoryColor(cat),
                    onPreview: () => _previewCategoryReport(context, animalProv, cat),
                  ),
                  const SizedBox(height: 12),
                ],
              );
            }),

            // 1. Operating Expenses report
            _buildReportItem(
              context,
              title: 'تقرير المصروفات التشغيلية',
              description: 'يتضمن تفاصيل المصروفات التشغيلية مثل الأعلاف، الأدوية، التحصينات، والرواتب مع إحصائيات المجموع والمتوسط.',
              icon: Icons.payments,
              color: Colors.redAccent,
              onPreview: () => _previewExpensesReport(context, expenseProv),
            ),
            const SizedBox(height: 12),

            // 2. Deaths report
            _buildReportItem(
              context,
              title: 'تقرير الوفيات (النفوق)',
              description: 'يتضمن سجل الوفيات والتاريخ والأسباب أو الملاحظات المسجلة.',
              icon: Icons.warning_amber_outlined,
              color: Colors.redAccent,
              onPreview: () => _previewOperationsReport(context, operationProv, 'نفوق'),
            ),
            const SizedBox(height: 12),

            // 3. Sales report
            _buildReportItem(
              context,
              title: 'تقرير المبيعات المكتملة',
              description: 'يتضمن تفاصيل المبيعات وسعر البيع وتاريخ البيع وتفاصيل العملية.',
              icon: Icons.monetization_on,
              color: Colors.green,
              onPreview: () => _previewOperationsReport(context, operationProv, 'بيع'),
            ),
            const SizedBox(height: 12),

            // 4. Finances report
            _buildReportItem(
              context,
              title: 'تقرير الأرباح والخسائر والمالية',
              description: 'يتضمن كشف حساب كامل للحركة المالية والرواتب والأعلاف والمشتريات.',
              icon: Icons.account_balance,
              color: Colors.indigo,
              onPreview: () => _previewFinanceReport(context, financeProv),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReportItem(
    BuildContext context, {
    required String title,
    required String description,
    required IconData icon,
    required Color color,
    required VoidCallback onPreview,
  }) {
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: color.withValues(alpha: 0.12),
                  child: Icon(icon, color: color),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              description,
              style: const TextStyle(fontSize: 11, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(
                  onPressed: onPreview,
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: color),
                    foregroundColor: color,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  icon: const Icon(Icons.visibility, size: 18),
                  label: const Text('معاينة التقرير', style: TextStyle(fontFamily: 'Cairo', fontSize: 11, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // --- Dynamic Category Preview & Export ---
  void _previewCategoryReport(BuildContext context, AnimalProvider prov, String category) {
    final activeAnimals = prov.getActiveByCategory(category);
    final categoryLabel = AnimalProvider.getCategoryLabel(category);
    final headers = ['رقم الحيوان', 'السلالة', 'العمر (بالأشهر)', 'الجنس', 'اللون', 'الحالة الصحية', 'سعر الشراء', 'الشبك', 'تاريخ الإضافة'];
    final rows = activeAnimals.map((a) {
      return [
        a.nameOrNumber,
        a.type,
        a.ageMonths,
        a.gender == 'male' ? 'ذكر' : 'أنثى',
        a.color,
        a.healthStatus == 'healthy' ? 'سليم' : (a.healthStatus == 'sick' ? 'مريض' : 'تحت العلاج'),
        a.price,
        a.penName,
        intl.DateFormat('yyyy-MM-dd').format(a.addedDate),
      ];
    }).toList();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReportPreviewScreen(
          title: 'تقرير $categoryLabel (النشطة)',
          headers: headers,
          rows: rows,
          summary: {
            'إجمالي الحلال': '${activeAnimals.length} رأس',
            'متوسط العمر': '${(activeAnimals.isEmpty ? 0 : activeAnimals.map((a) => a.ageMonths).reduce((a, b) => a + b) / activeAnimals.length).toStringAsFixed(1)} شهر',
          },
          onExportExcel: () => ExportHelper.exportToExcel(
            fileName: 'تقرير_$categoryLabel',
            headers: headers,
            rows: rows,
          ),
          onShare: () => ExportHelper.exportToExcel(
            fileName: 'تقرير_$categoryLabel',
            headers: headers,
            rows: rows,
          ),
        ),
      ),
    );
  }

  // --- Operations Preview & Export ---
  void _previewOperationsReport(BuildContext context, OperationProvider prov, String type) {
    final ops = prov.operations.where((o) => o.type == type).toList();
    final headers = ['التاريخ', 'نوع العملية', 'التفاصيل', 'القيمة/التكلفة'];
    final rows = ops.map((o) {
      return [
        intl.DateFormat('yyyy-MM-dd HH:mm').format(o.date),
        o.type,
        o.details,
        o.cost ?? 0.0,
      ];
    }).toList();

    final totalCost = ops.fold(0.0, (sum, o) => sum + (o.cost ?? 0.0));

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReportPreviewScreen(
          title: 'تقرير عمليات $type',
          headers: headers,
          rows: rows,
          summary: {
            'عدد العمليات': '${ops.length} عملية',
            if (totalCost > 0) 'إجمالي القيمة': '$totalCost ريال',
          },
          onExportExcel: () => ExportHelper.exportToExcel(
            fileName: 'تقرير_عمليات_$type',
            headers: headers,
            rows: rows,
          ),
          onShare: () => ExportHelper.exportToExcel(
            fileName: 'تقرير_عمليات_$type',
            headers: headers,
            rows: rows,
          ),
        ),
      ),
    );
  }

  // --- Expenses Preview & Export ---
  void _previewExpensesReport(BuildContext context, ExpenseProvider prov) {
    final expenses = prov.expenses;
    final headers = ['التاريخ', 'عنوان المصروف', 'الفئة', 'المبلغ (ريال)', 'الوصف/ملاحظات'];
    final rows = expenses.map((e) {
      return [
        intl.DateFormat('yyyy-MM-dd').format(e.date),
        e.title,
        e.category,
        e.amount,
        e.notes,
      ];
    }).toList();

    final total = prov.totalExpenses;
    final avg = prov.averageExpense;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReportPreviewScreen(
          title: 'تقرير المصروفات التشغيلية',
          headers: headers,
          rows: rows,
          summary: {
            'عدد العمليات': '${expenses.length} عملية',
            'إجمالي المصروفات': '${total.toStringAsFixed(1)} ريال',
            'متوسط المصروف': '${avg.toStringAsFixed(1)} ريال',
          },
          onExportExcel: () => ExportHelper.exportToExcel(
            fileName: 'تقرير_المصروفات_التشغيلية',
            headers: headers,
            rows: rows,
          ),
          onShare: () => ExportHelper.exportToExcel(
            fileName: 'تقرير_المصروفات_التشغيلية',
            headers: headers,
            rows: rows,
          ),
        ),
      ),
    );
  }

  // --- Financials Preview & Export ---
  void _previewFinanceReport(BuildContext context, FinanceProvider prov) {
    final txs = prov.transactions;
    final headers = ['التاريخ', 'النوع', 'التصنيف', 'المبلغ (ريال)', 'الوصف'];
    final rows = txs.map((t) {
      return [
        intl.DateFormat('yyyy-MM-dd').format(t.date),
        t.type == 'income' ? 'إيراد (+)' : 'مصروف (-)',
        t.category,
        t.amount,
        t.description,
      ];
    }).toList();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReportPreviewScreen(
          title: 'تقرير الأرباح والخسائر والمالية',
          headers: headers,
          rows: rows,
          summary: {
            'إجمالي الإيرادات': '${prov.totalIncome.toStringAsFixed(1)} ر',
            'إجمالي المصروفات': '${prov.totalExpense.toStringAsFixed(1)} ر',
            'صافي الربح/الخسارة': '${prov.netProfitOrLoss.toStringAsFixed(1)} ر',
          },
          onExportExcel: () => ExportHelper.exportToExcel(
            fileName: 'التقرير_المالي_العام',
            headers: headers,
            rows: rows,
          ),
          onShare: () => ExportHelper.exportToExcel(
            fileName: 'التقرير_المالي_العام',
            headers: headers,
            rows: rows,
          ),
        ),
      ),
    );
  }
}
