import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart' as intl;

import '../../core/theme/app_theme.dart';
import '../../models/expense.dart';
import '../../providers/expense_provider.dart';

class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  String _selectedCategory = 'الكل';
  DateTime? _fromDate;
  DateTime? _toDate;
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ExpenseModel> _getFiltered(List<ExpenseModel> all) {
    return all.where((e) {
      final matchCat = _selectedCategory == 'الكل' || e.category == _selectedCategory;
      final matchFrom = _fromDate == null || !e.date.isBefore(_fromDate!);
      final matchTo = _toDate == null || !e.date.isAfter(_toDate!);
      final q = _searchController.text.toLowerCase();
      final matchSearch = q.isEmpty ||
          e.title.toLowerCase().contains(q) ||
          e.category.toLowerCase().contains(q) ||
          e.notes.toLowerCase().contains(q);
      return matchCat && matchFrom && matchTo && matchSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<ExpenseProvider>(context);
    final filtered = _getFiltered(prov.expenses);
    final filteredTotal = filtered.fold(0.0, (s, e) => s + e.amount);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('إدارة المصروفات'),
          actions: [
            IconButton(
              icon: const Icon(Icons.filter_list),
              tooltip: 'تصفية حسب التاريخ',
              onPressed: () => _showDateFilter(context),
            ),
          ],
        ),
        body: Column(
          children: [
            // ── ملخص ───────────────────────────────────────────────────
            _buildSummaryBar(prov, filteredTotal, filtered.length),

            // ── شريط البحث والفلترة ─────────────────────────────────────
            _buildSearchAndFilter(),

            // ── قائمة المصروفات ──────────────────────────────────────────
            Expanded(
              child: prov.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : filtered.isEmpty
                      ? _buildEmptyState()
                      : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 10),
                          itemBuilder: (ctx, i) => _buildExpenseCard(ctx, filtered[i], prov),
                        ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: AppTheme.primaryGreen,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add),
          label: const Text('إضافة مصروف', style: TextStyle(fontFamily: 'Cairo')),
          onPressed: () => _showAddEditSheet(context, prov, null),
        ),
      ),
    );
  }

  Widget _buildSummaryBar(ExpenseProvider prov, double filteredTotal, int count) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.redAccent.shade700, Colors.red.shade400],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _summaryItem('إجمالي المصروفات', '${filteredTotal.toStringAsFixed(1)} ر', Icons.money_off),
          _summaryItem('عدد العمليات', '$count', Icons.receipt_long),
          _summaryItem('المتوسط', '${(count == 0 ? 0 : filteredTotal / count).toStringAsFixed(1)} ر', Icons.bar_chart),
        ],
      ),
    );
  }

  Widget _summaryItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 22),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 10)),
      ],
    );
  }

  Widget _buildSearchAndFilter() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      color: Theme.of(context).cardColor,
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'بحث في المصروفات...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(icon: const Icon(Icons.clear), onPressed: () { _searchController.clear(); setState(() {}); })
                  : null,
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _catChip('الكل'),
                ...ExpenseModel.categories.map((c) => _catChip(c)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _catChip(String cat) {
    final selected = _selectedCategory == cat;
    return Padding(
      padding: const EdgeInsets.only(left: 6),
      child: ChoiceChip(
        label: Text(cat, style: const TextStyle(fontFamily: 'Cairo', fontSize: 11)),
        selected: selected,
        selectedColor: AppTheme.primaryGreen,
        labelStyle: TextStyle(color: selected ? Colors.white : null),
        onSelected: (_) => setState(() => _selectedCategory = cat),
      ),
    );
  }

  Widget _buildExpenseCard(BuildContext ctx, ExpenseModel e, ExpenseProvider prov) {
    final color = _categoryColor(e.category);
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.12),
          child: Icon(_categoryIcon(e.category), color: color, size: 22),
        ),
        title: Text(e.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(e.category, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
            if (e.notes.isNotEmpty)
              Text(e.notes, style: const TextStyle(fontSize: 11, color: Colors.grey), maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(intl.DateFormat('yyyy/MM/dd').format(e.date), style: const TextStyle(fontSize: 11, color: Colors.grey)),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(e.amount.toStringAsFixed(1), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: color)),
            const Text('ريال', style: TextStyle(fontSize: 10, color: Colors.grey)),
          ],
        ),
        onLongPress: () => _showOptions(ctx, e, prov),
        onTap: () => _showOptions(ctx, e, prov),
      ),
    );
  }

  void _showOptions(BuildContext ctx, ExpenseModel e, ExpenseProvider prov) {
    showModalBottomSheet(
      context: ctx,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(e.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.edit, color: Colors.blue),
                title: const Text('تعديل المصروف'),
                onTap: () { Navigator.pop(ctx); _showAddEditSheet(context, prov, e); },
              ),
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('حذف المصروف', style: TextStyle(color: Colors.red)),
                onTap: () async { Navigator.pop(ctx); await prov.deleteExpense(e.id); },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddEditSheet(BuildContext ctx, ExpenseProvider prov, ExpenseModel? existing) {
    final isEdit = existing != null;
    final formKey = GlobalKey<FormState>();
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final amountCtrl = TextEditingController(text: existing?.amount.toString() ?? '');
    final notesCtrl = TextEditingController(text: existing?.notes ?? '');
    String selectedCat = existing?.category ?? ExpenseModel.categories.first;
    DateTime selectedDate = existing?.date ?? DateTime.now();

    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (sheetCtx) => Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetCtx).viewInsets.bottom,
            left: 20, right: 20, top: 20,
          ),
          child: StatefulBuilder(builder: (_, setS) => SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(isEdit ? 'تعديل المصروف' : 'إضافة مصروف جديد',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(labelText: 'عنوان المصروف'),
                    validator: (v) => v!.isEmpty ? 'يرجى إدخال العنوان' : null,
                  ),
                  const SizedBox(height: 12),

                  DropdownButtonFormField<String>(
                    initialValue: selectedCat,
                    decoration: const InputDecoration(labelText: 'فئة المصروف'),
                    items: ExpenseModel.categories.map((c) =>
                      DropdownMenuItem(value: c, child: Text(c))).toList(),
                    onChanged: (v) => setS(() => selectedCat = v!),
                  ),
                  const SizedBox(height: 12),

                  TextFormField(
                    controller: amountCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'المبلغ (ريال)', suffixText: 'ر.س'),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'يرجى إدخال المبلغ';
                      if (double.tryParse(v) == null || double.parse(v) <= 0) return 'مبلغ غير صحيح';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  // Date picker
                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: sheetCtx,
                        initialDate: selectedDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime.now().add(const Duration(days: 1)),
                      );
                      if (picked != null) setS(() => selectedDate = picked);
                    },
                    child: InputDecorator(
                      decoration: const InputDecoration(labelText: 'التاريخ', suffixIcon: Icon(Icons.calendar_today)),
                      child: Text(intl.DateFormat('yyyy/MM/dd').format(selectedDate)),
                    ),
                  ),
                  const SizedBox(height: 12),

                  TextFormField(
                    controller: notesCtrl,
                    decoration: const InputDecoration(labelText: 'ملاحظات (اختياري)'),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 20),

                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryGreen),
                    onPressed: () async {
                      if (!formKey.currentState!.validate()) return;
                      final expense = ExpenseModel(
                        id: existing?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                        title: titleCtrl.text.trim(),
                        category: selectedCat,
                        amount: double.parse(amountCtrl.text),
                        date: selectedDate,
                        notes: notesCtrl.text.trim(),
                      );
                      if (isEdit) {
                        await prov.updateExpense(expense);
                      } else {
                        await prov.addExpense(expense);
                      }
                      if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                    },
                    child: Text(isEdit ? 'حفظ التعديلات' : 'إضافة المصروف',
                      style: const TextStyle(color: Colors.white, fontFamily: 'Cairo')),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          )),
        ),
      ),
    );
  }

  Future<void> _showDateFilter(BuildContext ctx) async {
    final from = await showDatePicker(
      context: ctx,
      initialDate: _fromDate ?? DateTime.now().subtract(const Duration(days: 30)),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      helpText: 'تاريخ البداية',
    );
    if (from == null) return;
    if (!ctx.mounted) return;
    final to = await showDatePicker(
      context: ctx,
      initialDate: _toDate ?? DateTime.now(),
      firstDate: from,
      lastDate: DateTime.now().add(const Duration(days: 1)),
      helpText: 'تاريخ النهاية',
    );
    if (to != null) setState(() { _fromDate = from; _toDate = to; });
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.money_off, size: 64, color: Colors.grey.shade400),
          const SizedBox(height: 12),
          const Text('لا توجد مصروفات مسجلة.', style: TextStyle(color: Colors.grey, fontSize: 16)),
          const SizedBox(height: 6),
          const Text('اضغط + لإضافة مصروف جديد', style: TextStyle(color: Colors.grey, fontSize: 12)),
        ],
      ),
    );
  }

  Color _categoryColor(String cat) {
    const colors = {
      'أعلاف': Color(0xFF4CAF50),
      'أدوية': Color(0xFF2196F3),
      'تطعيمات': Color(0xFF9C27B0),
      'نقل': Color(0xFFFF9800),
      'رواتب': Color(0xFF795548),
      'صيانة': Color(0xFF607D8B),
      'كهرباء': Color(0xFFFFEB3B),
      'مياه': Color(0xFF00BCD4),
      'إيجارات': Color(0xFFE91E63),
      'مصروفات أخرى': Color(0xFF9E9E9E),
    };
    return colors[cat] ?? Colors.teal;
  }

  IconData _categoryIcon(String cat) {
    const icons = {
      'أعلاف': Icons.grass,
      'أدوية': Icons.medical_services,
      'تطعيمات': Icons.vaccines,
      'نقل': Icons.local_shipping,
      'رواتب': Icons.people,
      'صيانة': Icons.build,
      'كهرباء': Icons.bolt,
      'مياه': Icons.water_drop,
      'إيجارات': Icons.home,
      'مصروفات أخرى': Icons.more_horiz,
    };
    return icons[cat] ?? Icons.attach_money;
  }
}
