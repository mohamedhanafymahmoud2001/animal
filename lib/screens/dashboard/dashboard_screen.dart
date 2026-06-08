import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart' as intl;

import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
import '../../models/operation.dart';
import '../../providers/animal_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/finance_provider.dart';
import '../../providers/operation_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/expense_provider.dart';

// Screens to navigate
import '../animals/animals_screen.dart';
import '../finance/finance_screen.dart';
import '../operations/operations_screen.dart';
import '../pens/pens_screen.dart';
import '../reports/reports_screen.dart';
import '../settings/settings_screen.dart';
import '../workers/workers_screen.dart';
import '../auth/login_screen.dart';
import '../expenses/expenses_screen.dart';
import '../finance/financial_report_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch latest data when dashboard loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AnimalProvider>(context, listen: false).loadAnimals();
      Provider.of<FinanceProvider>(context, listen: false).loadTransactions();
      Provider.of<OperationProvider>(context, listen: false).loadOperations();
      Provider.of<ExpenseProvider>(context, listen: false).loadExpenses();
    });
  }

  IconData _getCategoryIcon(String cat) {
    switch (cat) {
      case 'sheep': return Icons.pets;
      case 'goat': return Icons.pets_outlined;
      case 'camel': return Icons.landscape;
      case 'horse': return Icons.speed;
      case 'cow': return Icons.agriculture;
      default: return Icons.cruelty_free;
    }
  }

  Color _getCategoryColor(String cat) {
    switch (cat) {
      case 'sheep': return AppTheme.primaryGreen;
      case 'goat': return Colors.brown;
      case 'camel': return Colors.orange;
      case 'horse': return Colors.deepOrange;
      case 'cow': return Colors.blueGrey;
      default: {
        final colorsList = [
          Colors.teal,
          Colors.purple,
          Colors.pink,
          Colors.amber,
          Colors.cyan,
          Colors.indigo,
        ];
        final hash = cat.hashCode.abs();
        return colorsList[hash % colorsList.length];
      }
    }
  }

  String _getCategoryLabel(String cat) {
    switch (cat) {
      case 'sheep': return 'الغنم';
      case 'goat': return 'المعزا';
      case 'camel': return 'الإبل';
      case 'horse': return 'الخيل';
      case 'cow': return 'البقر';
      default: return cat;
    }
  }

  @override
  Widget build(BuildContext context) {
    final settingsProv = Provider.of<SettingsProvider>(context);
    final animalProv = Provider.of<AnimalProvider>(context);
    final financeProv = Provider.of<FinanceProvider>(context);
    final operationProv = Provider.of<OperationProvider>(context);
    final expenseProv = Provider.of<ExpenseProvider>(context);
    
    final isDark = settingsProv.isDarkMode;

    // Metrics calculation
    final activeAnimals = animalProv.animals
        .where((a) => !a.isSold && !a.isDead && !a.isSlaughtered)
        .toList();
    final totalHerd = activeAnimals.length;
    
    // ignore: removed unused births variable
    final deaths = animalProv.totalDead;
    final sold = animalProv.totalSold;
    final slaughtered = animalProv.totalSlaughtered;

    final totalIncome = financeProv.totalIncome;
    final totalExpenses = financeProv.totalExpense + expenseProv.totalExpenses;
    final netProfit = totalIncome - totalExpenses;

    // Categories to display
    final defaultCategories = ['sheep', 'goat', 'camel', 'horse', 'cow'];
    final activeCategoriesList = activeAnimals.map((a) => a.category).toSet().toList();
    final allCategories = {...defaultCategories, ...activeCategoriesList}.toList();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('نظام إدارة الحلال'),
          actions: [
            IconButton(
              icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
              onPressed: () {
                settingsProv.updateDarkMode(!isDark);
              },
            ),
            IconButton(
              icon: const Icon(Icons.settings),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                );
              },
            ),
          ],
        ),
        drawer: _buildDrawer(context, allCategories),
        body: RefreshIndicator(
          onRefresh: () async {
            animalProv.loadAnimals();
            financeProv.loadTransactions();
            operationProv.loadOperations();
            expenseProv.loadExpenses();
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Welcome header
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: AppTheme.primaryGreen.withValues(alpha: 0.1),
                      child: const Icon(Icons.account_circle, color: AppTheme.primaryGreen, size: 30),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'مرحباً بك، مدير الحلال',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          intl.DateFormat('EEEE, d MMMM yyyy', 'ar').format(DateTime.now()),
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Metrics Grid
                LayoutBuilder(
                  builder: (context, constraints) {
                    final double cardWidth = (constraints.maxWidth - 16) / 2;
                    return Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: [
                        ...allCategories.map((cat) {
                          final count = animalProv.totalActiveByCategory(cat);
                          return _buildMetricCard(
                            width: cardWidth,
                            title: 'إجمالي ${_getCategoryLabel(cat)}',
                            value: '$count رأس',
                            icon: _getCategoryIcon(cat),
                            color: _getCategoryColor(cat),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => AnimalsScreen(category: cat)),
                            ),
                          );
                        }),
                        _buildMetricCard(
                          width: cardWidth,
                          title: 'عدد الحيوانات النشطة',
                          value: '$totalHerd رأس',
                          icon: Icons.pets,
                          color: AppTheme.primaryGreen,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const ReportsScreen()),
                          ),
                        ),
                        _buildMetricCard(
                          width: cardWidth,
                          title: 'الحيوانات المباعة',
                          value: '$sold رأس',
                          icon: Icons.monetization_on_outlined,
                          color: Colors.teal,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const OperationsScreen(initialType: 'بيع')),
                          ),
                        ),
                        _buildMetricCard(
                          width: cardWidth,
                          title: 'الحيوانات النافقة',
                          value: '$deaths رأس',
                          icon: Icons.error_outline,
                          color: Colors.redAccent,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const OperationsScreen(initialType: 'نفوق')),
                          ),
                        ),
                        _buildMetricCard(
                          width: cardWidth,
                          title: 'الحيوانات المذبوحة',
                          value: '$slaughtered رأس',
                          icon: Icons.restaurant,
                          color: Colors.orange,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const OperationsScreen(initialType: 'ذبح')),
                          ),
                        ),
                        _buildMetricCard(
                          width: cardWidth,
                          title: 'إجمالي الإيرادات',
                          value: '${totalIncome.toStringAsFixed(1)} ريال',
                          icon: Icons.trending_up,
                          color: Colors.green.shade800,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const FinanceScreen()),
                          ),
                        ),
                        _buildMetricCard(
                          width: cardWidth,
                          title: 'إجمالي المصروفات',
                          value: '${totalExpenses.toStringAsFixed(1)} ريال',
                          icon: Icons.trending_down,
                          color: Colors.red.shade700,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const ExpensesScreen()),
                          ),
                        ),
                        _buildMetricCard(
                          width: cardWidth,
                          title: 'صافي الربح',
                          value: '${netProfit.toStringAsFixed(1)} ريال',
                          icon: Icons.account_balance_wallet_outlined,
                          color: netProfit >= 0 ? Colors.teal : Colors.redAccent,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const FinancialReportScreen()),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 24),

                // Charts Section
                const Text(
                  'الرسوم البيانية والإحصائيات',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                
                // Charts Container
                if (totalHerd == 0 && financeProv.transactions.isEmpty)
                  Card(
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(32),
                      child: const Column(
                        children: [
                          Icon(Icons.bar_chart, size: 60, color: Colors.grey),
                          SizedBox(height: 12),
                          Text('لا توجد بيانات كافية لرسم الإحصائيات حالياً. أضف حلالاً أو معاملات مالية.', textAlign: TextAlign.center),
                        ],
                      ),
                    ),
                  )
                else
                  Column(
                    children: [
                      // Herd Ratio Chart
                      if (totalHerd > 0) ...[
                        _buildChartCard(
                          title: 'نسبة الحلال في القطيع حسب النوع',
                          child: SizedBox(
                            height: 200,
                            child: PieChart(
                              PieChartData(
                                sections: allCategories.where((cat) => animalProv.totalActiveByCategory(cat) > 0).map((cat) {
                                  final count = animalProv.totalActiveByCategory(cat);
                                  final percentage = (count / totalHerd) * 100;
                                  return PieChartSectionData(
                                    color: _getCategoryColor(cat),
                                    value: count.toDouble(),
                                    title: '${_getCategoryLabel(cat)} (${percentage.toStringAsFixed(0)}%)',
                                    radius: 50,
                                    titleStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
                                  );
                                }).toList(),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      // Expense Breakdown Chart
                      if (expenseProv.expenses.isNotEmpty) ...[
                        _buildChartCard(
                          title: 'توزيع المصروفات التشغيلية حسب الفئة',
                          child: SizedBox(
                            height: 220,
                            child: Row(
                              children: [
                                Expanded(
                                  child: PieChart(
                                    PieChartData(
                                      sections: expenseProv.categoryBreakdown.entries.toList().asMap().entries.map((entry) {
                                        final idx = entry.key;
                                        final e = entry.value;
                                        final double totalExps = expenseProv.totalExpenses;
                                        final percentage = totalExps == 0 ? 0.0 : (e.value / totalExps) * 100;
                                        
                                        final colorsList = [
                                          Colors.green, Colors.blue, Colors.purple, Colors.orange,
                                          Colors.brown, Colors.teal, Colors.pink, Colors.cyan,
                                          Colors.red, Colors.indigo,
                                        ];
                                        final color = colorsList[idx % colorsList.length];

                                        return PieChartSectionData(
                                          color: color,
                                          value: e.value,
                                          title: '${percentage.toStringAsFixed(0)}%',
                                          radius: 55,
                                          titleStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
                                        );
                                      }).toList(),
                                      sectionsSpace: 2,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: expenseProv.categoryBreakdown.entries.toList().asMap().entries.map((entry) {
                                    final idx = entry.key;
                                    final e = entry.value;
                                    
                                    final colorsList = [
                                      Colors.green, Colors.blue, Colors.purple, Colors.orange,
                                      Colors.brown, Colors.teal, Colors.pink, Colors.cyan,
                                      Colors.red, Colors.indigo,
                                    ];
                                    final color = colorsList[idx % colorsList.length];

                                    return Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 2),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Container(
                                            width: 10, height: 10,
                                            decoration: BoxDecoration(
                                              color: color,
                                              borderRadius: BorderRadius.circular(3),
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            '${e.key} (${e.value.toStringAsFixed(0)} ر)',
                                            style: const TextStyle(fontSize: 10, fontFamily: 'Cairo'),
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      // Financial Chart
                      if (financeProv.transactions.isNotEmpty) ...[
                        _buildChartCard(
                          title: 'حركة الأرباح والخسائر',
                          child: SizedBox(
                            height: 220,
                            child: BarChart(
                              BarChartData(
                                gridData: const FlGridData(show: false),
                                borderData: FlBorderData(show: false),
                                barGroups: [
                                  BarChartGroupData(
                                    x: 0,
                                    barRods: [
                                      BarChartRodData(
                                        toY: financeProv.totalIncome,
                                        color: Colors.green,
                                        width: 20,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ],
                                  ),
                                  BarChartGroupData(
                                    x: 1,
                                    barRods: [
                                      BarChartRodData(
                                        toY: financeProv.totalExpense,
                                        color: Colors.redAccent,
                                        width: 20,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ],
                                  ),
                                ],
                                titlesData: FlTitlesData(
                                  show: true,
                                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                  leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                  bottomTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      getTitlesWidget: (value, meta) {
                                        if (value.toInt() == 0) return const Text('الإيرادات', style: TextStyle(fontFamily: 'Cairo', fontSize: 12));
                                        if (value.toInt() == 1) return const Text('المصروفات', style: TextStyle(fontFamily: 'Cairo', fontSize: 12));
                                        return const Text('');
                                      },
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ]
                    ],
                  ),
                const SizedBox(height: 24),

                // Recent Operations
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'آخر العمليات المسجلة',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const OperationsScreen()),
                        );
                      },
                      child: const Text('عرض الكل'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                
                // Operations list
                if (operationProv.operations.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(24.0),
                      child: Center(child: Text('لا توجد عمليات مسجلة حتى الآن.')),
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: operationProv.operations.length > 5 ? 5 : operationProv.operations.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final op = operationProv.operations[index];
                      return _buildOperationItem(op);
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Drawer layout
  Widget _buildDrawer(BuildContext context, List<String> allCategories) {
    final animalProv = Provider.of<AnimalProvider>(context, listen: false);
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              color: AppTheme.primaryGreen,
              width: double.infinity,
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.eco, size: 50, color: AppTheme.secondaryGold),
                  SizedBox(height: 12),
                  Text(
                    'نظام إدارة الحلال',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  Text(
                    'إدارة ذكية ومستقلة 100%',
                    style: TextStyle(fontSize: 12, color: Colors.white70),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _buildDrawerItem(Icons.dashboard, 'لوحة التحكم', () => Navigator.of(context).pop()),
                  ExpansionTile(
                    leading: const Icon(Icons.pets, color: AppTheme.primaryGreen),
                    title: const Text(
                      'إدارة الحلال (الأقسام)',
                      style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600),
                    ),
                    children: allCategories.map((cat) {
                      final count = animalProv.totalActiveByCategory(cat);
                      return ListTile(
                        contentPadding: const EdgeInsets.only(right: 32, left: 16),
                        leading: Icon(_getCategoryIcon(cat), color: _getCategoryColor(cat), size: 20),
                        title: Text(
                          _getCategoryLabel(cat),
                          style: const TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                        trailing: Text(
                          '$count رأس',
                          style: const TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                        onTap: () {
                          Navigator.of(context).pop();
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => AnimalsScreen(category: cat)),
                          );
                        },
                      );
                    }).toList(),
                  ),
                  _buildDrawerItem(Icons.grid_on, 'إدارة الشبوك', () {
                    Navigator.of(context).pop();
                    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PensScreen()));
                  }),
                  _buildDrawerItem(Icons.history, 'سجل العمليات اليومية', () {
                    Navigator.of(context).pop();
                    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const OperationsScreen()));
                  }),
                  _buildDrawerItem(Icons.people, 'إدارة العمال والحضور', () {
                    Navigator.of(context).pop();
                    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const WorkersScreen()));
                  }),
                  _buildDrawerItem(Icons.account_balance, 'المصروفات والأرباح مالياً', () {
                    Navigator.of(context).pop();
                    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const FinanceScreen()));
                  }),
                  _buildDrawerItem(Icons.payments, 'إدارة المصروفات التشغيلية', () {
                    Navigator.of(context).pop();
                    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ExpensesScreen()));
                  }),
                  _buildDrawerItem(Icons.analytics, 'التقارير المالية المتقدمة', () {
                    Navigator.of(context).pop();
                    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const FinancialReportScreen()));
                  }),
                  _buildDrawerItem(Icons.description, 'التقارير والتصدير', () {
                    Navigator.of(context).pop();
                    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ReportsScreen()));
                  }),
                  _buildDrawerItem(Icons.settings, 'الإعدادات وقاعدة البيانات', () {
                    Navigator.of(context).pop();
                    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsScreen()));
                  }),
                ],
              ),
            ),
            const Divider(),
            _buildDrawerItem(
              Icons.logout, 
              'تسجيل الخروج', 
              () {
                Provider.of<AuthProvider>(context, listen: false).logout();
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              },
              color: Colors.redAccent,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem(IconData icon, String title, VoidCallback onTap, {Color? color}) {
    return ListTile(
      leading: Icon(icon, color: color ?? AppTheme.primaryGreen),
      title: Text(title, style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600, color: color)),
      onTap: onTap,
    );
  }

  // Dashboard card
  Widget _buildMetricCard({
    required double width,
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: GlassCard(
        width: width,
        opacity: isDark ? 0.04 : 0.08,
        borderRadius: 16,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: color, size: 28),
                const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(fontSize: 13, color: Colors.grey, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChartCard({required String title, required Widget child}) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildOperationItem(DailyOperationModel op) {
    Color typeColor = AppTheme.primaryGreen;
    IconData typeIcon = Icons.info_outline;

    switch (op.type) {
      case 'ولادة':
        typeColor = Colors.teal;
        typeIcon = Icons.child_friendly;
        break;
      case 'نفوق':
        typeColor = Colors.redAccent;
        typeIcon = Icons.warning_amber_outlined;
        break;
      case 'بيع':
        typeColor = Colors.green;
        typeIcon = Icons.monetization_on;
        break;
      case 'شراء':
        typeColor = Colors.blue;
        typeIcon = Icons.shopping_cart;
        break;
      case 'ذبح':
        typeColor = Colors.orange;
        typeIcon = Icons.restaurant;
        break;
      case 'تطعيم':
        typeColor = Colors.purple;
        typeIcon = Icons.vaccines;
        break;
      case 'علاج':
        typeColor = Colors.pink;
        typeIcon = Icons.medical_services;
        break;
      case 'نقل':
        typeColor = Colors.indigo;
        typeIcon = Icons.swap_horiz;
        break;
    }

    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: typeColor.withValues(alpha: 0.15),
          child: Icon(typeIcon, color: typeColor),
        ),
        title: Text(
          op.details,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          intl.DateFormat('yyyy-MM-dd HH:mm').format(op.date),
          style: const TextStyle(fontSize: 11, color: Colors.grey),
        ),
        trailing: op.cost != null
            ? Text(
                '${op.cost} ريال',
                style: TextStyle(fontWeight: FontWeight.bold, color: typeColor),
              )
            : null,
      ),
    );
  }
}
