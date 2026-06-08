import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart' as intl;

import '../../core/theme/app_theme.dart';
import '../../models/finance.dart';
import '../../models/worker.dart';
import '../../providers/finance_provider.dart';
import '../../providers/worker_provider.dart';

class WorkerDetailScreen extends StatefulWidget {
  final String workerId;
  const WorkerDetailScreen({super.key, required this.workerId});

  @override
  State<WorkerDetailScreen> createState() => _WorkerDetailScreenState();
}

class _WorkerDetailScreenState extends State<WorkerDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<WorkerProvider>(context);
    final WorkerModel? worker = provider.getWorkerById(widget.workerId);

    if (worker == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('تفاصيل العامل')),
        body: const Center(child: Text('العامل غير موجود')),
      );
    }

    final todayKey = intl.DateFormat('yyyy-MM-dd').format(DateTime.now());
    final isPresentToday = worker.attendance[todayKey] ?? false;

    // إحصائيات الحضور
    final totalDays = worker.attendance.length;
    final presentDays = worker.attendance.values.where((v) => v).length;
    final absentDays = totalDays - presentDays;

    // تاريخ العمليات المالية
    final financeHistory = provider.getWorkerFinanceHistory(worker.name);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) => [
            SliverAppBar(
              expandedHeight: 220,
              floating: false,
              pinned: true,
              backgroundColor: AppTheme.primaryGreen,
              foregroundColor: Colors.white,
              flexibleSpace: FlexibleSpaceBar(
                background: _buildHeader(worker, isPresentToday),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.white),
                  onPressed: () => _showEditBottomSheet(context, worker, provider),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.white),
                  onPressed: () => _showDeleteConfirm(context, worker, provider),
                ),
              ],
            ),
            SliverToBoxAdapter(
              child: _buildStatCards(worker, presentDays, absentDays),
            ),
            SliverPersistentHeader(
              pinned: true,
              delegate: _SliverTabBarDelegate(
                TabBar(
                  controller: _tabController,
                  labelColor: AppTheme.primaryGreen,
                  unselectedLabelColor: Colors.grey,
                  indicatorColor: AppTheme.primaryGreen,
                  labelStyle: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold, fontSize: 13),
                  tabs: const [
                    Tab(text: 'المعلومات'),
                    Tab(text: 'الرواتب والسلف'),
                    Tab(text: 'الحضور'),
                  ],
                ),
              ),
            ),
          ],
          body: TabBarView(
            controller: _tabController,
            children: [
              _buildInfoTab(worker, provider, isPresentToday, todayKey),
              _buildPaymentsTab(worker, provider, financeHistory),
              _buildAttendanceTab(worker),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: AppTheme.primaryGreen,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.payments),
          label: const Text('صرف / سلفة', style: TextStyle(fontFamily: 'Cairo')),
          onPressed: () => _showPaymentMenu(context, worker, provider),
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────────────────
  // Header Widget
  // ──────────────────────────────────────────────────────────
  Widget _buildHeader(WorkerModel worker, bool isPresentToday) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.primaryGreen.withValues(alpha: 0.9), Colors.green.shade800],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 56, 16, 16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 36,
                backgroundColor: Colors.white.withValues(alpha: 0.2),
                child: const Icon(Icons.person, color: Colors.white, size: 42),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      worker.name,
                      style: const TextStyle(
                          color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${worker.nationality} | ${worker.phone}',
                      style: const TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: isPresentToday
                            ? Colors.green.shade300
                            : Colors.orange.shade300,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        isPresentToday ? '● حاضر اليوم' : '● لم يُسجَّل حضور',
                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────────────────
  // Stat Cards Row
  // ──────────────────────────────────────────────────────────
  Widget _buildStatCards(WorkerModel worker, int presentDays, int absentDays) {
    return Container(
      color: Theme.of(context).cardColor,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          _statCard('الراتب الشهري', '${worker.salary.toStringAsFixed(0)} ريال', Colors.green, Icons.monetization_on),
          const SizedBox(width: 8),
          _statCard('المصروفات\nوالسلف', '${worker.expenses.toStringAsFixed(0)} ريال', Colors.redAccent, Icons.account_balance_wallet),
          const SizedBox(width: 8),
          _statCard('أيام\nالحضور', '$presentDays يوم', Colors.blue, Icons.check_circle_outline),
        ],
      ),
    );
  }

  Widget _statCard(String title, String value, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 13),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 2),
            Text(
              title,
              style: const TextStyle(fontSize: 10, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────────────────
  // Tab 1: المعلومات الأساسية + الحضور اليومي
  // ──────────────────────────────────────────────────────────
  Widget _buildInfoTab(
      WorkerModel worker, WorkerProvider provider, bool isPresentToday, String todayKey) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // البيانات الأساسية
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('البيانات الأساسية',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const Divider(),
                _infoRow(Icons.badge, 'الاسم', worker.name),
                _infoRow(Icons.flag, 'الجنسية', worker.nationality),
                _infoRow(Icons.phone, 'الهاتف', worker.phone),
                _infoRow(Icons.calendar_today, 'تاريخ التعيين',
                    intl.DateFormat('yyyy-MM-dd').format(worker.hireDate)),
                _infoRow(Icons.work, 'المهام', worker.tasks),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // التقييم
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('التقييم الحالي',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 8),
                Row(
                  children: List.generate(5, (index) {
                    return GestureDetector(
                      onTap: () => provider.updateRating(worker.id, (index + 1).toDouble()),
                      child: Icon(
                        index < worker.rating ? Icons.star : Icons.star_border,
                        color: Colors.amber,
                        size: 30,
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // تسجيل الحضور لليوم
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.today, size: 18, color: Colors.grey),
                    const SizedBox(width: 8),
                    Text(
                      'تسجيل حضور اليوم: ${intl.DateFormat('yyyy-MM-dd').format(DateTime.now())}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () =>
                            provider.recordAttendance(worker.id, DateTime.now(), true),
                        icon: const Icon(Icons.check),
                        label: const Text('حضور'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isPresentToday ? Colors.green : Colors.grey.shade300,
                          foregroundColor: isPresentToday ? Colors.white : Colors.black54,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () =>
                            provider.recordAttendance(worker.id, DateTime.now(), false),
                        icon: const Icon(Icons.close),
                        label: const Text('غياب'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: !isPresentToday && worker.attendance.containsKey(todayKey)
                              ? Colors.redAccent
                              : Colors.grey.shade300,
                          foregroundColor: !isPresentToday && worker.attendance.containsKey(todayKey)
                              ? Colors.white
                              : Colors.black54,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey),
          const SizedBox(width: 8),
          Text('$label: ', style: const TextStyle(color: Colors.grey, fontSize: 13)),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────────────────────
  // Tab 2: الرواتب والسلف
  // ──────────────────────────────────────────────────────────
  Widget _buildPaymentsTab(
      WorkerModel worker, WorkerProvider provider, List<FinanceModel> history) {
    // حساب إجمالي الرواتب والسلف
    final totalSalaries = history
        .where((tx) => tx.category == 'رواتب')
        .fold(0.0, (sum, tx) => sum + tx.amount);
    final totalAdvances = history
        .where((tx) => tx.category == 'سلف عمال')
        .fold(0.0, (sum, tx) => sum + tx.amount);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // ملخص
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.payments, color: Colors.green),
                    const SizedBox(height: 4),
                    Text(
                      '${totalSalaries.toStringAsFixed(0)} ريال',
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green, fontSize: 16),
                    ),
                    const Text('إجمالي الرواتب المصروفة', style: TextStyle(fontSize: 11, color: Colors.grey)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.money_off, color: Colors.orange),
                    const SizedBox(height: 4),
                    Text(
                      '${totalAdvances.toStringAsFixed(0)} ريال',
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.orange, fontSize: 16),
                    ),
                    const Text('إجمالي السلف المدفوعة', style: TextStyle(fontSize: 11, color: Colors.grey)),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // زري الإجراء
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => _showPaySalaryDialog(context, worker, provider),
                icon: const Icon(Icons.payments),
                label: const Text('صرف الراتب', style: TextStyle(fontFamily: 'Cairo')),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => _showAdvanceDialog(context, worker, provider),
                icon: const Icon(Icons.account_balance_wallet),
                label: const Text('تسجيل سلفة', style: TextStyle(fontFamily: 'Cairo')),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // سجل العمليات
        const Text(
          'سجل الرواتب والسلف',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 8),

        if (history.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: Text('لا توجد عمليات مسجلة حتى الآن.')),
            ),
          )
        else
          ...history.map((tx) => _buildPaymentCard(tx)),
      ],
    );
  }

  Widget _buildPaymentCard(FinanceModel tx) {
    final isSalary = tx.category == 'رواتب';
    final color = isSalary ? Colors.green : Colors.orange;
    final icon = isSalary ? Icons.payments : Icons.account_balance_wallet;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.12),
          child: Icon(icon, color: color, size: 22),
        ),
        title: Text(
          tx.description,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          intl.DateFormat('yyyy/MM/dd').format(tx.date),
          style: const TextStyle(fontSize: 11, color: Colors.grey),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                tx.category,
                style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${tx.amount.toStringAsFixed(0)} ريال',
              style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────────────────
  // Tab 3: سجل الحضور التفصيلي
  // ──────────────────────────────────────────────────────────
  Widget _buildAttendanceTab(WorkerModel worker) {
    final entries = worker.attendance.entries.toList()
      ..sort((a, b) => b.key.compareTo(a.key));

    if (entries.isEmpty) {
      return const Center(child: Text('لا يوجد سجل حضور حتى الآن.'));
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: entries.length,
      separatorBuilder: (context, index) => const SizedBox(height: 6),
      itemBuilder: (context, index) {
        final entry = entries[index];
        final isPresent = entry.value;
        return ListTile(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          tileColor: isPresent
              ? Colors.green.withValues(alpha: 0.06)
              : Colors.red.withValues(alpha: 0.06),
          leading: CircleAvatar(
            radius: 18,
            backgroundColor:
                isPresent ? Colors.green.withValues(alpha: 0.15) : Colors.red.withValues(alpha: 0.15),
            child: Icon(
              isPresent ? Icons.check : Icons.close,
              color: isPresent ? Colors.green : Colors.redAccent,
              size: 18,
            ),
          ),
          title: Text(entry.key, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isPresent ? Colors.green : Colors.redAccent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              isPresent ? 'حضور' : 'غياب',
              style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
        );
      },
    );
  }

  // ──────────────────────────────────────────────────────────
  // Dialogs & Actions
  // ──────────────────────────────────────────────────────────

  void _showPaymentMenu(BuildContext context, WorkerModel worker, WorkerProvider provider) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Directionality(
        textDirection: TextDirection.rtl,
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 16),
              const Text('اختر نوع العملية', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 8),
              ListTile(
                leading: const CircleAvatar(backgroundColor: Colors.green, child: Icon(Icons.payments, color: Colors.white)),
                title: const Text('صرف راتب شهري', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('الراتب المعتمد: ${worker.salary.toStringAsFixed(0)} ريال'),
                onTap: () {
                  Navigator.pop(context);
                  _showPaySalaryDialog(context, worker, provider);
                },
              ),
              ListTile(
                leading: const CircleAvatar(backgroundColor: Colors.orange, child: Icon(Icons.account_balance_wallet, color: Colors.white)),
                title: const Text('تسجيل سلفة', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('تُخصم من إجمالي مستحقات العامل'),
                onTap: () {
                  Navigator.pop(context);
                  _showAdvanceDialog(context, worker, provider);
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  void _showPaySalaryDialog(BuildContext context, WorkerModel worker, WorkerProvider provider) {
    final formKey = GlobalKey<FormState>();
    final amountController = TextEditingController(text: worker.salary.toStringAsFixed(0));
    final months = ['يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
        'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'];
    String selectedMonth = months[DateTime.now().month - 1];
    int selectedYear = DateTime.now().year;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: Row(
              children: [
                const CircleAvatar(backgroundColor: Colors.green, radius: 16, child: Icon(Icons.payments, color: Colors.white, size: 18)),
                const SizedBox(width: 8),
                Text('صرف راتب - ${worker.name}', style: const TextStyle(fontSize: 15)),
              ],
            ),
            content: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'قيمة الراتب (ريال)',
                      prefixIcon: Icon(Icons.money),
                    ),
                    validator: (v) => v!.isEmpty ? 'أدخل القيمة' : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedMonth,
                    decoration: const InputDecoration(labelText: 'الشهر'),
                    items: months.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                    onChanged: (v) => setDialogState(() => selectedMonth = v!),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Text('السنة: ', style: TextStyle(color: Colors.grey)),
                      Text('$selectedYear', style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    margin: const EdgeInsets.only(top: 8),
                    decoration: BoxDecoration(
                      color: Colors.green.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline, color: Colors.green, size: 16),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'سيتم تسجيل هذا الراتب تلقائياً في سجل المصروفات.',
                            style: TextStyle(fontSize: 11, color: Colors.green),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
              ElevatedButton(
                onPressed: () async {
                  if (formKey.currentState!.validate()) {
                    final amount = double.parse(amountController.text);
                    await provider.paySalary(
                      worker.id,
                      amount,
                      '$selectedMonth $selectedYear',
                      DateTime.now(),
                    );
                    if (context.mounted) {
                      Provider.of<FinanceProvider>(context, listen: false).loadTransactions();
                      Navigator.pop(context);
                      _showSuccessSnack(context, 'تم صرف راتب ${worker.name} بنجاح ✓');
                    }
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryGreen),
                child: const Text('تأكيد الصرف'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAdvanceDialog(BuildContext context, WorkerModel worker, WorkerProvider provider) {
    final formKey = GlobalKey<FormState>();
    final amountController = TextEditingController();
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Row(
            children: [
              const CircleAvatar(backgroundColor: Colors.orange, radius: 16, child: Icon(Icons.account_balance_wallet, color: Colors.white, size: 18)),
              const SizedBox(width: 8),
              Text('تسجيل سلفة - ${worker.name}', style: const TextStyle(fontSize: 15)),
            ],
          ),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'مبلغ السلفة (ريال)',
                    prefixIcon: Icon(Icons.money),
                  ),
                  validator: (v) => v!.isEmpty ? 'أدخل المبلغ' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: reasonController,
                  decoration: const InputDecoration(
                    labelText: 'سبب السلفة',
                    prefixIcon: Icon(Icons.notes),
                  ),
                  maxLines: 2,
                  validator: (v) => v!.isEmpty ? 'أدخل السبب' : null,
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.orange, size: 16),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'سيتم تسجيل السلفة في النظام المالي كمصروف تلقائياً.',
                          style: TextStyle(fontSize: 11, color: Colors.orange),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
            ElevatedButton(
              onPressed: () async {
                if (formKey.currentState!.validate()) {
                  final amount = double.parse(amountController.text);
                  await provider.addWorkerAdvance(
                    worker.id,
                    amount,
                    reasonController.text,
                    DateTime.now(),
                  );
                  if (context.mounted) {
                    Provider.of<FinanceProvider>(context, listen: false).loadTransactions();
                    Navigator.pop(context);
                    _showSuccessSnack(context, 'تم تسجيل السلفة بنجاح ✓');
                  }
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
              child: const Text('تأكيد السلفة'),
            ),
          ],
        ),
      ),
    );
  }

  void _showSuccessSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message, style: const TextStyle(fontFamily: 'Cairo')),
      backgroundColor: Colors.green,
      behavior: SnackBarBehavior.floating,
    ));
  }

  void _showEditBottomSheet(BuildContext context, WorkerModel worker, WorkerProvider provider) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: worker.name);
    final nationalityController = TextEditingController(text: worker.nationality);
    final phoneController = TextEditingController(text: worker.phone);
    final salaryController = TextEditingController(text: worker.salary.toString());
    final tasksController = TextEditingController(text: worker.tasks);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
            left: 20, right: 20, top: 20,
          ),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('تعديل بيانات العامل',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center),
                const SizedBox(height: 16),
                TextFormField(controller: nameController, decoration: const InputDecoration(labelText: 'الاسم'), validator: (v) => v!.isEmpty ? 'مطلوب' : null),
                const SizedBox(height: 10),
                TextFormField(controller: nationalityController, decoration: const InputDecoration(labelText: 'الجنسية'), validator: (v) => v!.isEmpty ? 'مطلوب' : null),
                const SizedBox(height: 10),
                TextFormField(controller: phoneController, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'الهاتف'), validator: (v) => v!.isEmpty ? 'مطلوب' : null),
                const SizedBox(height: 10),
                TextFormField(controller: salaryController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'الراتب (ريال)'), validator: (v) => v!.isEmpty ? 'مطلوب' : null),
                const SizedBox(height: 10),
                TextFormField(controller: tasksController, decoration: const InputDecoration(labelText: 'المهام'), maxLines: 2, validator: (v) => v!.isEmpty ? 'مطلوب' : null),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () async {
                    if (formKey.currentState!.validate()) {
                      await provider.updateWorker(worker.copyWith(
                        name: nameController.text,
                        nationality: nationalityController.text,
                        phone: phoneController.text,
                        salary: double.parse(salaryController.text),
                        tasks: tasksController.text,
                      ));
                      if (context.mounted) Navigator.pop(context);
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryGreen),
                  child: const Text('حفظ التعديلات'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showDeleteConfirm(BuildContext context, WorkerModel worker, WorkerProvider provider) {
    showDialog(
      context: context,
      builder: (_) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('تأكيد الحذف'),
          content: Text('هل تريد حذف العامل "${worker.name}" نهائياً؟'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
            ElevatedButton(
              onPressed: () async {
                await provider.deleteWorker(worker.id);
                if (context.mounted) Navigator.of(context).popUntil((r) => r.isFirst);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('حذف نهائي'),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// SliverPersistentHeaderDelegate for TabBar
// ─────────────────────────────────────────────────────────────
class _SliverTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar _tabBar;
  const _SliverTabBarDelegate(this._tabBar);

  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: _tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverTabBarDelegate oldDelegate) => false;
}
