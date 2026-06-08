import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../models/animal.dart';
import '../../models/pen.dart';
import '../../providers/animal_provider.dart';
import '../../providers/finance_provider.dart';
import '../../providers/operation_provider.dart';
import '../../providers/pen_provider.dart';

class AnimalsScreen extends StatefulWidget {
  final String category;
  const AnimalsScreen({super.key, required this.category});

  @override
  State<AnimalsScreen> createState() => _AnimalsScreenState();
}

class _AnimalsScreenState extends State<AnimalsScreen> {
  final _searchController = TextEditingController();
  String _selectedPen = 'الكل';
  String _selectedHealth = 'الكل';
  String _selectedGender = 'الكل';
  bool _showArchived = false;

  // ── Multi-Select state ──────────────────────────────────────────────────
  bool _isSelectMode = false;
  final Set<String> _selectedIds = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<PenProvider>(context, listen: false).loadPens();
      Provider.of<AnimalProvider>(context, listen: false).loadAnimals();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _enterSelectMode(String id) {
    setState(() {
      _isSelectMode = true;
      _selectedIds.add(id);
    });
  }

  void _exitSelectMode() {
    setState(() {
      _isSelectMode = false;
      _selectedIds.clear();
    });
  }

  void _toggleSelection(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
        if (_selectedIds.isEmpty) _isSelectMode = false;
      } else {
        _selectedIds.add(id);
      }
    });
  }

  void _selectAll(List<AnimalModel> animals) {
    setState(() {
      _selectedIds.addAll(animals.map((a) => a.id));
    });
  }

  @override
  Widget build(BuildContext context) {
    final animalProv = Provider.of<AnimalProvider>(context);
    final penProv = Provider.of<PenProvider>(context);
    final penNames = ['الكل', ...penProv.pens.map((p) => p.name)];

    final filteredAnimals = animalProv.searchAndFilter(
      query: _searchController.text,
      category: widget.category,
      penName: _selectedPen,
      healthStatus: _selectedHealth,
      gender: _selectedGender,
      showArchive: _showArchived,
    );

    final title = 'إدارة ${AnimalProvider.getCategoryLabel(widget.category)}';

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: _isSelectMode
            ? _buildSelectModeAppBar(filteredAnimals)
            : _buildNormalAppBar(title),
        body: Column(
          children: [
            if (!_isSelectMode) _buildSearchAndFilters(penNames),
            Expanded(
              child: animalProv.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : filteredAnimals.isEmpty
                      ? _buildEmptyState()
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                          itemCount: filteredAnimals.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final animal = filteredAnimals[index];
                            return _buildAnimalCard(animal, penProv.pens);
                          },
                        ),
            ),
          ],
        ),
        floatingActionButton: _isSelectMode
            ? null
            : FloatingActionButton(
                backgroundColor: AppTheme.primaryGreen,
                foregroundColor: Colors.white,
                onPressed: () => _showAddOptions(context, penProv.pens),
                child: const Icon(Icons.add),
              ),
        // ── شريط العمليات الجماعية ────────────────────────────────────────
        bottomNavigationBar: _isSelectMode && _selectedIds.isNotEmpty
            ? _buildBulkActionsBar(penProv.pens)
            : null,
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // APP BARS
  // ══════════════════════════════════════════════════════════════════════════

  AppBar _buildNormalAppBar(String title) {
    return AppBar(
      title: Text(title),
      actions: [
        TextButton.icon(
          style: TextButton.styleFrom(foregroundColor: Colors.white),
          onPressed: () => setState(() { _showArchived = !_showArchived; }),
          icon: Icon(_showArchived ? Icons.visibility : Icons.visibility_off),
          label: Text(
            _showArchived ? 'الأرشيف' : 'النشط',
            style: const TextStyle(fontFamily: 'Cairo', fontSize: 12),
          ),
        ),
      ],
    );
  }

  AppBar _buildSelectModeAppBar(List<AnimalModel> allFiltered) {
    return AppBar(
      backgroundColor: Colors.indigo.shade700,
      leading: IconButton(
        icon: const Icon(Icons.close),
        onPressed: _exitSelectMode,
      ),
      title: Text(
        'تم تحديد ${_selectedIds.length} حيوان',
        style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold),
      ),
      actions: [
        TextButton.icon(
          style: TextButton.styleFrom(foregroundColor: Colors.white),
          onPressed: () => _selectAll(allFiltered),
          icon: const Icon(Icons.select_all),
          label: const Text('تحديد الكل', style: TextStyle(fontFamily: 'Cairo', fontSize: 12)),
        ),
      ],
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // BULK ACTIONS BAR
  // ══════════════════════════════════════════════════════════════════════════

  Widget _buildBulkActionsBar(List<PenModel> pens) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 8, offset: const Offset(0, -2))],
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _bulkBtn('بيع', Icons.monetization_on, Colors.green, () => _bulkSell(pens)),
              const SizedBox(width: 6),
              _bulkBtn('نفوق', Icons.warning_amber, Colors.red, () => _bulkDeath()),
              const SizedBox(width: 6),
              _bulkBtn('ذبح', Icons.restaurant, Colors.orange, () => _bulkSlaughter()),
              const SizedBox(width: 6),
              _bulkBtn('نقل', Icons.swap_horiz, Colors.blue, () => _bulkTransfer(pens)),
              const SizedBox(width: 6),
              _bulkBtn('تعديل', Icons.edit, Colors.purple, () => _bulkEdit(pens)),
              const SizedBox(width: 6),
              _bulkBtn('حذف', Icons.delete, Colors.red.shade900, () => _bulkDelete()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bulkBtn(String label, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(color: color, fontFamily: 'Cairo', fontWeight: FontWeight.bold, fontSize: 13)),
          ],
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // ANIMAL CARD
  // ══════════════════════════════════════════════════════════════════════════

  Widget _buildAnimalCard(AnimalModel animal, List<PenModel> pens) {
    final isSelected = _selectedIds.contains(animal.id);
    Color healthColor = Colors.green;
    String healthText = 'سليم';
    if (animal.healthStatus == 'sick') { healthColor = Colors.redAccent; healthText = 'مريض'; }
    else if (animal.healthStatus == 'treatment') { healthColor = Colors.orange; healthText = 'تحت العلاج'; }

    return GestureDetector(
      onLongPress: _isSelectMode ? null : () => _enterSelectMode(animal.id),
      onTap: _isSelectMode ? () => _toggleSelection(animal.id) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: _isSelectMode && isSelected
              ? Border.all(color: Colors.indigo.shade700, width: 2)
              : Border.all(color: Colors.transparent),
        ),
        child: Card(
          margin: EdgeInsets.zero,
          color: isSelected ? Colors.indigo.withValues(alpha: 0.07) : null,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Checkbox (في وضع التحديد) أو أيقونة
                if (_isSelectMode)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Checkbox(
                      value: isSelected,
                      activeColor: Colors.indigo.shade700,
                      onChanged: (_) => _toggleSelection(animal.id),
                    ),
                  )
                else
                  Container(
                    width: 60, height: 60,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryGreen.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      animal.gender == 'male' ? Icons.male : Icons.female,
                      color: animal.gender == 'male' ? Colors.blue : Colors.pink,
                      size: 30,
                    ),
                  ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('حيوان رقم: ${animal.nameOrNumber}',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: healthColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(healthText,
                              style: TextStyle(color: healthColor, fontSize: 10, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text('السلالة: ${animal.type} | اللون: ${animal.color}',
                        style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      Text('العمر: ${animal.ageMonths} أشهر | الشبك: ${animal.penName}',
                        style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      if (animal.notes.isNotEmpty)
                        Text('ملاحظات: ${animal.notes}',
                          style: const TextStyle(fontSize: 11, color: Colors.grey, fontStyle: FontStyle.italic),
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
                if (!_showArchived && !_isSelectMode)
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, color: Colors.grey),
                    onSelected: (action) => _handleMenuAction(context, action, animal, pens),
                    itemBuilder: (_) => [
                      const PopupMenuItem(value: 'edit', child: Text('تعديل البيانات', style: TextStyle(fontFamily: 'Cairo'))),
                      const PopupMenuItem(value: 'transfer', child: Text('نقل الشبك', style: TextStyle(fontFamily: 'Cairo'))),
                      const PopupMenuItem(value: 'sell', child: Text('تسجيل بيع', style: TextStyle(fontFamily: 'Cairo'))),
                      const PopupMenuItem(value: 'slaughter', child: Text('تسجيل ذبح', style: TextStyle(fontFamily: 'Cairo'))),
                      const PopupMenuItem(value: 'death', child: Text('تسجيل نفوق', style: TextStyle(fontFamily: 'Cairo'))),
                      const PopupMenuDivider(),
                      const PopupMenuItem(value: 'delete', child: Text('حذف نهائي', style: TextStyle(fontFamily: 'Cairo', color: Colors.red))),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // SINGLE ACTIONS
  // ══════════════════════════════════════════════════════════════════════════

  void _handleMenuAction(BuildContext context, String action, AnimalModel animal, List<PenModel> pens) {
    final animalProv = Provider.of<AnimalProvider>(context, listen: false);
    final financeProv = Provider.of<FinanceProvider>(context, listen: false);
    final operationProv = Provider.of<OperationProvider>(context, listen: false);

    switch (action) {
      case 'edit': _showAddEditBottomSheet(context, animal, pens); break;
      case 'transfer': _showTransferDialog(context, animal, pens); break;
      case 'sell': _showSellDialog(context, animal, animalProv, financeProv, operationProv); break;
      case 'death': _showDeathDialog(context, animal, animalProv, operationProv); break;
      case 'slaughter': _showSlaughterDialog(context, animal, animalProv, operationProv); break;
      case 'delete': _showDeleteConfirm(context, animal, animalProv); break;
    }
  }

  // ══════════════════════════════════════════════════════════════════════════
  // BULK ACTION DIALOGS
  // ══════════════════════════════════════════════════════════════════════════

  void _bulkSell(List<PenModel> pens) {
    final priceCtrl = TextEditingController();
    final detailsCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool pricePerHead = true;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setS) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text('بيع ${_selectedIds.length} حيوان', style: const TextStyle(fontFamily: 'Cairo')),
          content: Form(key: formKey, child: Column(mainAxisSize: MainAxisSize.min, children: [
            Row(children: [
              Expanded(child: RadioListTile<bool>(
                title: const Text('سعر للرأس', style: TextStyle(fontSize: 12)),
                value: true, groupValue: pricePerHead, // ignore: deprecated_member_use
                onChanged: (v) => setS(() => pricePerHead = v!), // ignore: deprecated_member_use
                dense: true,
              )),
              Expanded(child: RadioListTile<bool>(
                title: const Text('إجمالي الدفعة', style: TextStyle(fontSize: 12)),
                value: false, groupValue: pricePerHead, // ignore: deprecated_member_use
                onChanged: (v) => setS(() => pricePerHead = v!), // ignore: deprecated_member_use
                dense: true,
              )),
            ]),
            TextFormField(
              controller: priceCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: pricePerHead ? 'سعر الرأس (ريال)' : 'الإجمالي (ريال)'),
              validator: (v) => (v == null || v.isEmpty) ? 'يرجى إدخال السعر' : null,
            ),
            const SizedBox(height: 8),
            TextFormField(controller: detailsCtrl, decoration: const InputDecoration(labelText: 'ملاحظات / تفاصيل المشتري')),
          ])),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                final price = double.parse(priceCtrl.text);
                final total = pricePerHead ? price * _selectedIds.length : price;
                final animalProv = Provider.of<AnimalProvider>(context, listen: false);
                final financeProv = Provider.of<FinanceProvider>(context, listen: false);
                final opProv = Provider.of<OperationProvider>(context, listen: false);
                await animalProv.sellAnimalsBulk(
                  ids: _selectedIds.toList(), totalPrice: total,
                  date: DateTime.now(), details: detailsCtrl.text,
                );
                financeProv.loadTransactions();
                opProv.loadOperations();
                if (ctx.mounted) Navigator.pop(ctx);
                _exitSelectMode();
              },
              child: const Text('تسجيل البيع'),
            ),
          ],
        ),
      )),
    );
  }

  void _bulkDeath() {
    final reasonCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text('تسجيل نفوق ${_selectedIds.length} حيوان', style: const TextStyle(fontFamily: 'Cairo')),
          content: Form(key: formKey, child: TextFormField(
            controller: reasonCtrl,
            decoration: const InputDecoration(labelText: 'سبب النفوق أو ملاحظات'),
            validator: (v) => (v == null || v.isEmpty) ? 'يرجى كتابة السبب' : null,
            maxLines: 2,
          )),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                final animalProv = Provider.of<AnimalProvider>(context, listen: false);
                final opProv = Provider.of<OperationProvider>(context, listen: false);
                await animalProv.recordDeathBulk(
                  ids: _selectedIds.toList(), date: DateTime.now(), details: reasonCtrl.text,
                );
                opProv.loadOperations();
                if (ctx.mounted) Navigator.pop(ctx);
                _exitSelectMode();
              },
              child: const Text('تسجيل النفوق'),
            ),
          ],
        ),
      ),
    );
  }

  void _bulkSlaughter() {
    final detailsCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text('تسجيل ذبح ${_selectedIds.length} حيوان', style: const TextStyle(fontFamily: 'Cairo')),
          content: TextFormField(
            controller: detailsCtrl,
            decoration: const InputDecoration(labelText: 'تفاصيل الذبح (مناسبة، استهلاك، صدقة...)'),
            maxLines: 2,
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
              onPressed: () async {
                final animalProv = Provider.of<AnimalProvider>(context, listen: false);
                final opProv = Provider.of<OperationProvider>(context, listen: false);
                await animalProv.recordSlaughterBulk(
                  ids: _selectedIds.toList(), date: DateTime.now(), details: detailsCtrl.text,
                );
                opProv.loadOperations();
                if (ctx.mounted) Navigator.pop(ctx);
                _exitSelectMode();
              },
              child: const Text('تسجيل الذبح'),
            ),
          ],
        ),
      ),
    );
  }

  void _bulkTransfer(List<PenModel> pens) {
    if (pens.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('لا توجد حظائر مسجلة.')));
      return;
    }
    String targetPen = pens.first.name;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setS) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text('نقل ${_selectedIds.length} حيوان', style: const TextStyle(fontFamily: 'Cairo')),
          content: DropdownButtonFormField<String>(
            initialValue: targetPen,
            decoration: const InputDecoration(labelText: 'الشبك الجديد'),
            items: pens.map((p) => DropdownMenuItem(value: p.name, child: Text(p.name))).toList(),
            onChanged: (v) => setS(() => targetPen = v!),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
              onPressed: () async {
                final animalProv = Provider.of<AnimalProvider>(context, listen: false);
                final opProv = Provider.of<OperationProvider>(context, listen: false);
                await animalProv.transferPenBulk(
                  ids: _selectedIds.toList(), newPenName: targetPen,
                );
                opProv.loadOperations();
                if (ctx.mounted) Navigator.pop(ctx);
                _exitSelectMode();
              },
              child: const Text('نقل الحيوانات'),
            ),
          ],
        ),
      )),
    );
  }

  void _bulkEdit(List<PenModel> pens) {
    String? newPen;
    String? newHealth;
    String? newNotes;
    String? newCategory;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(builder: (ctx, setS) => Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
            left: 20, right: 20, top: 20,
          ),
          child: SingleChildScrollView(child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('تعديل ${_selectedIds.length} حيوان',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center),
              const SizedBox(height: 4),
              const Text('اترك الحقل فارغاً إذا لم تريد تغييره',
                style: TextStyle(fontSize: 12, color: Colors.grey), textAlign: TextAlign.center),
              const SizedBox(height: 16),

              if (pens.isNotEmpty)
                DropdownButtonFormField<String>(
                  initialValue: newPen,
                  decoration: const InputDecoration(labelText: 'الشبك الجديد (اختياري)'),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('بدون تغيير')),
                    ...pens.map((p) => DropdownMenuItem(value: p.name, child: Text(p.name))),
                  ],
                  onChanged: (v) => setS(() => newPen = v),
                ),
              const SizedBox(height: 12),

              DropdownButtonFormField<String>(
                initialValue: newHealth,
                decoration: const InputDecoration(labelText: 'الحالة الصحية الجديدة (اختياري)'),
                items: const [
                  DropdownMenuItem(value: null, child: Text('بدون تغيير')),
                  DropdownMenuItem(value: 'healthy', child: Text('سليم')),
                  DropdownMenuItem(value: 'sick', child: Text('مريض')),
                  DropdownMenuItem(value: 'treatment', child: Text('تحت العلاج')),
                ],
                onChanged: (v) => setS(() => newHealth = v),
              ),
              const SizedBox(height: 12),

              DropdownButtonFormField<String>(
                initialValue: newCategory,
                decoration: const InputDecoration(labelText: 'تغيير الفئة (اختياري)'),
                items: [
                  const DropdownMenuItem(value: null, child: Text('بدون تغيير')),
                  ...AnimalProvider.categoryNames.entries.map(
                    (e) => DropdownMenuItem(value: e.key, child: Text(e.value))),
                ],
                onChanged: (v) => setS(() => newCategory = v),
              ),
              const SizedBox(height: 12),

              TextFormField(
                decoration: const InputDecoration(labelText: 'إضافة ملاحظة مشتركة (اختياري)'),
                onChanged: (v) => newNotes = v,
                maxLines: 2,
              ),
              const SizedBox(height: 20),

              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.purple),
                onPressed: () async {
                  if (newPen == null && newHealth == null && newNotes == null && newCategory == null) {
                    Navigator.pop(ctx);
                    return;
                  }
                  final animalProv = Provider.of<AnimalProvider>(context, listen: false);
                  final opProv = Provider.of<OperationProvider>(context, listen: false);
                  await animalProv.updateAnimalsBulk(
                    ids: _selectedIds.toList(),
                    penName: newPen,
                    healthStatus: newHealth,
                    notes: newNotes,
                    category: newCategory,
                  );
                  opProv.loadOperations();
                  if (ctx.mounted) Navigator.pop(ctx);
                  _exitSelectMode();
                },
                child: const Text('تطبيق التعديلات', style: TextStyle(color: Colors.white, fontFamily: 'Cairo')),
              ),
              const SizedBox(height: 20),
            ],
          )),
        ),
      )),
    );
  }

  void _bulkDelete() {
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('تأكيد الحذف الجماعي', style: TextStyle(fontFamily: 'Cairo', color: Colors.red)),
          content: Text('هل أنت متأكد من حذف ${_selectedIds.length} حيوان نهائياً؟\nلا يمكن التراجع عن هذا الإجراء.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () async {
                final animalProv = Provider.of<AnimalProvider>(context, listen: false);
                final penProv2 = Provider.of<PenProvider>(context, listen: false);
                await animalProv.deleteAnimalsBulk(_selectedIds.toList());
                penProv2.loadPens();
                if (ctx.mounted) Navigator.pop(ctx);
                _exitSelectMode();
              },
              child: const Text('حذف نهائي'),
            ),
          ],
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // SEARCH AND FILTERS
  // ══════════════════════════════════════════════════════════════════════════

  Widget _buildSearchAndFilters(List<String> penNames) {
    return Container(
      padding: const EdgeInsets.all(12),
      color: Theme.of(context).cardColor,
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'البحث عن حيوان (بالرقم، السلالة، اللون)...',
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
                _buildFilterDropdown(
                  label: 'الشبك', value: _selectedPen, items: penNames,
                  onChanged: (v) => setState(() => _selectedPen = v!),
                ),
                const SizedBox(width: 8),
                _buildFilterDropdown(
                  label: 'الحالة الصحية', value: _selectedHealth,
                  items: ['الكل', 'healthy', 'sick', 'treatment'],
                  displayMapper: (v) => v == 'healthy' ? 'سليم' : v == 'sick' ? 'مريض' : v == 'treatment' ? 'تحت العلاج' : 'الكل',
                  onChanged: (v) => setState(() => _selectedHealth = v!),
                ),
                const SizedBox(width: 8),
                _buildFilterDropdown(
                  label: 'الجنس', value: _selectedGender,
                  items: ['الكل', 'male', 'female'],
                  displayMapper: (v) => v == 'male' ? 'ذكور' : v == 'female' ? 'إناث' : 'الكل',
                  onChanged: (v) => setState(() => _selectedGender = v!),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterDropdown({
    required String label, required String value,
    required List<String> items, required ValueChanged<String?> onChanged,
    String Function(String)? displayMapper,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: AppTheme.primaryGreen.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value, onChanged: onChanged,
          items: items.map((item) => DropdownMenuItem<String>(
            value: item,
            child: Text(displayMapper != null ? displayMapper(item) : item,
              style: const TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.bold)),
          )).toList(),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.pets, size: 64, color: Colors.grey),
        const SizedBox(height: 12),
        Text(
          _showArchived ? 'لا توجد حيوانات مؤرشفة.' : 'لا توجد حيوانات مسجلة.',
          style: const TextStyle(color: Colors.grey, fontSize: 16),
        ),
      ],
    ));
  }

  // ══════════════════════════════════════════════════════════════════════════
  // ADD OPTIONS + ADD/EDIT SHEETS
  // ══════════════════════════════════════════════════════════════════════════

  void _showAddOptions(BuildContext context, List<PenModel> pens) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('اختر طريقة الإضافة',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, fontFamily: 'Cairo')),
            const SizedBox(height: 20),
            ListTile(
              leading: CircleAvatar(
                backgroundColor: AppTheme.primaryGreen.withValues(alpha: 0.1),
                child: const Icon(Icons.person_add_alt_1, color: AppTheme.primaryGreen),
              ),
              title: const Text('إضافة فردية (حيوان واحد)', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold)),
              subtitle: const Text('إضافة حيوان واحد وتحديد بياناته بالتفصيل', style: TextStyle(fontFamily: 'Cairo', fontSize: 12)),
              onTap: () { Navigator.pop(ctx); _showAddEditBottomSheet(context, null, pens); },
            ),
            const Divider(),
            ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.blue.withValues(alpha: 0.1),
                child: const Icon(Icons.group_add, color: Colors.blue),
              ),
              title: const Text('إضافة كميات (دفعة واحدة)', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold)),
              subtitle: const Text('إضافة مجموعة من الحيوانات دفعة واحدة مع توليد أرقام تلقائية', style: TextStyle(fontFamily: 'Cairo', fontSize: 12)),
              onTap: () { Navigator.pop(ctx); _showBulkAddBottomSheet(context, pens); },
            ),
            const SizedBox(height: 10),
          ]),
        ),
      ),
    );
  }

  void _showAddEditBottomSheet(BuildContext context, AnimalModel? animal, List<PenModel> pens) {
    final isEdit = animal != null;
    final formKey = GlobalKey<FormState>();

    final numberCtrl = TextEditingController(text: animal?.nameOrNumber ?? '');
    final typeCtrl = TextEditingController(text: animal?.type ?? '');
    final ageCtrl = TextEditingController(text: animal?.ageMonths.toString() ?? '');
    final colorCtrl = TextEditingController(text: animal?.color ?? '');
    final priceCtrl = TextEditingController(text: animal?.price.toString() ?? '0.0');
    final notesCtrl = TextEditingController(text: animal?.notes ?? '');

    String selectedGender = animal?.gender ?? 'male';
    String selectedHealth = animal?.healthStatus ?? 'healthy';
    String selectedPen = animal?.penName ?? (pens.isNotEmpty ? pens.first.name : '');

    String selectedCategory = animal?.category ?? widget.category;
    final isDefault = ['sheep', 'goat', 'camel', 'horse', 'cow'].contains(selectedCategory);
    String catDropdown = isDefault ? selectedCategory : 'custom';
    final customCatCtrl = TextEditingController(text: isDefault ? '' : selectedCategory);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 20, right: 20, top: 20),
          child: StatefulBuilder(builder: (ctx, setS) => SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(isEdit ? 'تعديل بيانات الحلال' : 'إضافة حلال جديد',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                const SizedBox(height: 16),

                TextFormField(controller: numberCtrl, decoration: const InputDecoration(labelText: 'الاسم أو الرقم التعريفي'),
                  validator: (v) => v!.isEmpty ? 'يرجى إدخال الرقم التعريفي' : null),
                const SizedBox(height: 12),

                DropdownButtonFormField<String>(
                  initialValue: catDropdown,
                  decoration: const InputDecoration(labelText: 'الفئة / القسم'),
                  items: const [
                    DropdownMenuItem(value: 'sheep', child: Text('غنم')),
                    DropdownMenuItem(value: 'goat', child: Text('معزا')),
                    DropdownMenuItem(value: 'camel', child: Text('إبل')),
                    DropdownMenuItem(value: 'horse', child: Text('خيل')),
                    DropdownMenuItem(value: 'cow', child: Text('بقر')),
                    DropdownMenuItem(value: 'custom', child: Text('أخرى (فئة جديدة)')),
                  ],
                  onChanged: (v) => setS(() => catDropdown = v!),
                ),
                const SizedBox(height: 12),

                if (catDropdown == 'custom') ...[
                  TextFormField(controller: customCatCtrl, decoration: const InputDecoration(labelText: 'اسم الفئة الجديدة'),
                    validator: (v) => v!.isEmpty ? 'يرجى إدخال اسم الفئة' : null),
                  const SizedBox(height: 12),
                ],

                TextFormField(controller: typeCtrl, decoration: const InputDecoration(labelText: 'نوع السلالة (نعيمي، نجدي، حري...)'),
                  validator: (v) => v!.isEmpty ? 'يرجى إدخال نوع السلالة' : null),
                const SizedBox(height: 12),

                Row(children: [
                  Expanded(child: TextFormField(controller: ageCtrl, keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'العمر (أشهر)'),
                    validator: (v) => v!.isEmpty ? 'يرجى إدخال العمر' : null)),
                  const SizedBox(width: 12),
                  Expanded(child: TextFormField(controller: priceCtrl, keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'سعر الشراء (ريال)'))),
                ]),
                const SizedBox(height: 12),

                TextFormField(controller: colorCtrl, decoration: const InputDecoration(labelText: 'اللون'),
                  validator: (v) => v!.isEmpty ? 'يرجى إدخال اللون' : null),
                const SizedBox(height: 12),

                DropdownButtonFormField<String>(
                  initialValue: selectedGender, decoration: const InputDecoration(labelText: 'الجنس'),
                  items: const [
                    DropdownMenuItem(value: 'male', child: Text('ذكر (طلي / تيس)')),
                    DropdownMenuItem(value: 'female', child: Text('أنثى (شاة / عنز)')),
                  ],
                  onChanged: (v) => setS(() => selectedGender = v!),
                ),
                const SizedBox(height: 12),

                DropdownButtonFormField<String>(
                  initialValue: selectedHealth, decoration: const InputDecoration(labelText: 'الحالة الصحية'),
                  items: const [
                    DropdownMenuItem(value: 'healthy', child: Text('سليم')),
                    DropdownMenuItem(value: 'sick', child: Text('مريض')),
                    DropdownMenuItem(value: 'treatment', child: Text('تحت العلاج')),
                  ],
                  onChanged: (v) => setS(() => selectedHealth = v!),
                ),
                const SizedBox(height: 12),

                if (pens.isNotEmpty) ...[
                  DropdownButtonFormField<String>(
                    initialValue: selectedPen, decoration: const InputDecoration(labelText: 'الشبك المخصص'),
                    items: pens.map((p) => DropdownMenuItem(value: p.name, child: Text(p.name))).toList(),
                    onChanged: (v) => setS(() => selectedPen = v!),
                  ),
                  const SizedBox(height: 12),
                ],

                TextFormField(controller: notesCtrl, decoration: const InputDecoration(labelText: 'ملاحظات إضافية'), maxLines: 2),
                const SizedBox(height: 20),

                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryGreen),
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;
                    final animalProv = Provider.of<AnimalProvider>(context, listen: false);
                    final finalCat = catDropdown == 'custom' ? customCatCtrl.text.trim() : catDropdown;

                    final finalAnimal = AnimalModel(
                      id: animal?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                      nameOrNumber: numberCtrl.text,
                      category: finalCat,
                      type: typeCtrl.text,
                      ageMonths: int.parse(ageCtrl.text),
                      gender: selectedGender,
                      color: colorCtrl.text,
                      healthStatus: selectedHealth,
                      price: double.tryParse(priceCtrl.text) ?? 0.0,
                      addedDate: animal?.addedDate ?? DateTime.now(),
                      penName: selectedPen,
                      notes: notesCtrl.text,
                      isSold: animal?.isSold ?? false,
                      isDead: animal?.isDead ?? false,
                      isSlaughtered: animal?.isSlaughtered ?? false,
                    );

                    if (isEdit) { await animalProv.updateAnimal(finalAnimal); }
                    else { await animalProv.addAnimal(finalAnimal); }

                    if (context.mounted) {
                      Provider.of<PenProvider>(context, listen: false).loadPens();
                      Navigator.pop(ctx);
                    }
                  },
                  child: Text(isEdit ? 'حفظ التعديلات' : 'إضافة الحيوان',
                    style: const TextStyle(color: Colors.white, fontFamily: 'Cairo')),
                ),
                const SizedBox(height: 20),
              ]),
            ),
          )),
        ),
      ),
    );
  }

  void _showBulkAddBottomSheet(BuildContext context, List<PenModel> pens) {
    final bulkFormKey = GlobalKey<FormState>();
    final quantityCtrl = TextEditingController(text: '5');
    final typeCtrl = TextEditingController();
    final ageCtrl = TextEditingController();
    final colorCtrl = TextEditingController();
    final priceCtrl = TextEditingController(text: '0.0');
    final notesCtrl = TextEditingController();
    String namingMethod = 'sequential';
    final startNumCtrl = TextEditingController(text: '101');
    final prefixCtrl = TextEditingController(text: 'A-');
    final fixedNameCtrl = TextEditingController(text: 'دفعة_جديدة');
    String selectedGender = 'male';
    String selectedHealth = 'healthy';
    String selectedPen = pens.isNotEmpty ? pens.first.name : '';
    String selectedCategory = widget.category;
    final isDefault = ['sheep', 'goat', 'camel', 'horse', 'cow'].contains(selectedCategory);
    String catDropdown = isDefault ? selectedCategory : 'custom';
    final customCatCtrl = TextEditingController(text: isDefault ? '' : selectedCategory);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 20, right: 20, top: 20),
          child: StatefulBuilder(builder: (ctx, setS) => SingleChildScrollView(
            child: Form(
              key: bulkFormKey,
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                const Text('إضافة كمية من الحلال دفعة واحدة',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, fontFamily: 'Cairo'), textAlign: TextAlign.center),
                const SizedBox(height: 16),

                Row(children: [
                  Expanded(child: TextFormField(
                    controller: quantityCtrl, keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'الكمية (عدد الرؤوس)'),
                    validator: (v) { final n = int.tryParse(v ?? ''); return (n == null || n <= 0) ? 'يجب إدخال عدد أكبر من 0' : null; },
                  )),
                  const SizedBox(width: 12),
                  Expanded(child: TextFormField(
                    controller: priceCtrl, keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'سعر الرأس (ريال)'),
                    validator: (v) => v!.isEmpty ? 'يرجى إدخال السعر' : null,
                  )),
                ]),
                const SizedBox(height: 12),

                DropdownButtonFormField<String>(
                  initialValue: catDropdown, decoration: const InputDecoration(labelText: 'الفئة / القسم'),
                  items: const [
                    DropdownMenuItem(value: 'sheep', child: Text('غنم')),
                    DropdownMenuItem(value: 'goat', child: Text('معزا')),
                    DropdownMenuItem(value: 'camel', child: Text('إبل')),
                    DropdownMenuItem(value: 'horse', child: Text('خيل')),
                    DropdownMenuItem(value: 'cow', child: Text('بقر')),
                    DropdownMenuItem(value: 'custom', child: Text('أخرى (فئة جديدة)')),
                  ],
                  onChanged: (v) => setS(() => catDropdown = v!),
                ),
                const SizedBox(height: 12),

                if (catDropdown == 'custom') ...[
                  TextFormField(controller: customCatCtrl, decoration: const InputDecoration(labelText: 'اسم الفئة الجديدة'),
                    validator: (v) => v!.isEmpty ? 'يرجى إدخال اسم الفئة' : null),
                  const SizedBox(height: 12),
                ],

                DropdownButtonFormField<String>(
                  initialValue: namingMethod, decoration: const InputDecoration(labelText: 'طريقة الترقيم'),
                  items: const [
                    DropdownMenuItem(value: 'sequential', child: Text('أرقام تسلسلية (101, 102...)')),
                    DropdownMenuItem(value: 'prefix', child: Text('بادئة + رقم (A-1, A-2...)')),
                    DropdownMenuItem(value: 'fixed', child: Text('اسم ثابت (دفعة (1), دفعة (2)...)')),
                  ],
                  onChanged: (v) => setS(() => namingMethod = v!),
                ),
                const SizedBox(height: 12),

                if (namingMethod == 'sequential') ...[
                  TextFormField(controller: startNumCtrl, keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'رقم البدء'),
                    validator: (v) => v!.isEmpty ? 'يرجى إدخال رقم البدء' : null),
                  const SizedBox(height: 12),
                ] else if (namingMethod == 'prefix') ...[
                  Row(children: [
                    Expanded(flex: 2, child: TextFormField(controller: prefixCtrl,
                      decoration: const InputDecoration(labelText: 'البادئة'),
                      validator: (v) => v!.isEmpty ? 'البادئة مطلوبة' : null)),
                    const SizedBox(width: 12),
                    Expanded(flex: 3, child: TextFormField(controller: startNumCtrl, keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'رقم البدء'),
                      validator: (v) => v!.isEmpty ? 'مطلوب' : null)),
                  ]),
                  const SizedBox(height: 12),
                ] else ...[
                  TextFormField(controller: fixedNameCtrl, decoration: const InputDecoration(labelText: 'الاسم الثابت'),
                    validator: (v) => v!.isEmpty ? 'الاسم الثابت مطلوب' : null),
                  const SizedBox(height: 12),
                ],

                TextFormField(controller: typeCtrl, decoration: const InputDecoration(labelText: 'نوع السلالة'),
                  validator: (v) => v!.isEmpty ? 'يرجى تحديد السلالة' : null),
                const SizedBox(height: 12),

                Row(children: [
                  Expanded(child: TextFormField(controller: ageCtrl, keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'العمر (أشهر)'),
                    validator: (v) => v!.isEmpty ? 'يرجى إدخال العمر' : null)),
                  const SizedBox(width: 12),
                  Expanded(child: TextFormField(controller: colorCtrl,
                    decoration: const InputDecoration(labelText: 'اللون المشترك'),
                    validator: (v) => v!.isEmpty ? 'يرجى إدخال اللون' : null)),
                ]),
                const SizedBox(height: 12),

                DropdownButtonFormField<String>(
                  initialValue: selectedGender, decoration: const InputDecoration(labelText: 'الجنس'),
                  items: const [
                    DropdownMenuItem(value: 'male', child: Text('ذكور')),
                    DropdownMenuItem(value: 'female', child: Text('إناث')),
                  ],
                  onChanged: (v) => setS(() => selectedGender = v!),
                ),
                const SizedBox(height: 12),

                DropdownButtonFormField<String>(
                  initialValue: selectedHealth, decoration: const InputDecoration(labelText: 'الحالة الصحية'),
                  items: const [
                    DropdownMenuItem(value: 'healthy', child: Text('سليم')),
                    DropdownMenuItem(value: 'sick', child: Text('مريض')),
                    DropdownMenuItem(value: 'treatment', child: Text('تحت العلاج')),
                  ],
                  onChanged: (v) => setS(() => selectedHealth = v!),
                ),
                const SizedBox(height: 12),

                if (pens.isNotEmpty) ...[
                  DropdownButtonFormField<String>(
                    initialValue: selectedPen, decoration: const InputDecoration(labelText: 'الشبك المخصص للدفعة'),
                    items: pens.map((p) => DropdownMenuItem(value: p.name, child: Text(p.name))).toList(),
                    onChanged: (v) => setS(() => selectedPen = v!),
                  ),
                  const SizedBox(height: 12),
                ],

                TextFormField(controller: notesCtrl, decoration: const InputDecoration(labelText: 'ملاحظات على الدفعة'), maxLines: 2),
                const SizedBox(height: 20),

                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryGreen),
                  onPressed: () async {
                    if (!bulkFormKey.currentState!.validate()) return;
                    final qty = int.parse(quantityCtrl.text);
                    final finalCat = catDropdown == 'custom' ? customCatCtrl.text.trim() : catDropdown;
                    final List<AnimalModel> newAnimals = [];
                    final baseTime = DateTime.now().millisecondsSinceEpoch;
                    final startNum = int.tryParse(startNumCtrl.text) ?? 1;

                    for (int i = 0; i < qty; i++) {
                      String name = '';
                      if (namingMethod == 'sequential') { name = '${startNum + i}'; }
                      else if (namingMethod == 'prefix') { name = '${prefixCtrl.text}${startNum + i}'; }
                      else { name = '${fixedNameCtrl.text} (${i + 1})'; }

                      newAnimals.add(AnimalModel(
                        id: '${baseTime}_$i',
                        nameOrNumber: name,
                        category: finalCat,
                        type: typeCtrl.text,
                        ageMonths: int.tryParse(ageCtrl.text) ?? 0,
                        gender: selectedGender,
                        color: colorCtrl.text,
                        healthStatus: selectedHealth,
                        price: double.tryParse(priceCtrl.text) ?? 0.0,
                        addedDate: DateTime.now(),
                        penName: selectedPen,
                        notes: notesCtrl.text,
                      ));
                    }

                    await Provider.of<AnimalProvider>(context, listen: false).addAnimalsBulk(
                      newAnimals, pricePerHead: double.tryParse(priceCtrl.text) ?? 0.0,
                    );

                    if (context.mounted) {
                      Provider.of<PenProvider>(context, listen: false).loadPens();
                      Navigator.pop(ctx);
                    }
                  },
                  child: const Text('إضافة الدفعة بالكامل',
                    style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold, color: Colors.white)),
                ),
                const SizedBox(height: 20),
              ]),
            ),
          )),
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // SINGLE ACTION DIALOGS
  // ══════════════════════════════════════════════════════════════════════════

  void _showTransferDialog(BuildContext context, AnimalModel animal, List<PenModel> pens) {
    if (pens.isEmpty) return;
    String targetPen = pens.firstWhere((p) => p.name != animal.penName, orElse: () => pens.first).name;

    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('نقل الحيوان إلى شبك آخر', style: TextStyle(fontFamily: 'Cairo', fontSize: 16)),
          content: StatefulBuilder(builder: (ctx, setS) => DropdownButtonFormField<String>(
            initialValue: targetPen,
            items: pens.map((p) => DropdownMenuItem(value: p.name, child: Text(p.name))).toList(),
            onChanged: (v) => setS(() => targetPen = v!),
          )),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryGreen),
              onPressed: () async {
                await Provider.of<AnimalProvider>(context, listen: false).transferPen(
                  animalId: animal.id, newPenName: targetPen, oldPenName: animal.penName,
                );
                if (context.mounted) {
                  Provider.of<PenProvider>(context, listen: false).loadPens();
                  Provider.of<OperationProvider>(context, listen: false).loadOperations();
                  Navigator.pop(ctx);
                }
              },
              child: const Text('نقل'),
            ),
          ],
        ),
      ),
    );
  }

  void _showSellDialog(BuildContext context, AnimalModel animal, AnimalProvider animalProv,
      FinanceProvider financeProv, OperationProvider operationProv) {
    final priceCtrl = TextEditingController();
    final detailsCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('تسجيل عملية بيع', style: TextStyle(fontFamily: 'Cairo')),
          content: Form(key: formKey, child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextFormField(controller: priceCtrl, keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'سعر البيع (ريال)'),
              validator: (v) => v!.isEmpty ? 'يرجى إدخال السعر' : null),
            const SizedBox(height: 12),
            TextFormField(controller: detailsCtrl, decoration: const InputDecoration(labelText: 'تفاصيل المشتري / ملاحظات')),
          ])),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                await animalProv.sellAnimal(
                  id: animal.id, price: double.parse(priceCtrl.text),
                  date: DateTime.now(), details: detailsCtrl.text,
                );
                financeProv.loadTransactions();
                operationProv.loadOperations();
                if (context.mounted) {
                  Provider.of<PenProvider>(context, listen: false).loadPens();
                  Navigator.pop(ctx);
                }
              },
              child: const Text('تسجيل بيع'),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeathDialog(BuildContext context, AnimalModel animal, AnimalProvider animalProv, OperationProvider operationProv) {
    final reasonCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('تسجيل نفوق (وفاة)', style: TextStyle(fontFamily: 'Cairo')),
          content: Form(key: formKey, child: TextFormField(
            controller: reasonCtrl,
            decoration: const InputDecoration(labelText: 'سبب الوفاة أو ملاحظات'),
            validator: (v) => v!.isEmpty ? 'يرجى كتابة الملاحظات' : null,
          )),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                await animalProv.recordDeath(id: animal.id, date: DateTime.now(), details: reasonCtrl.text);
                operationProv.loadOperations();
                if (context.mounted) {
                  Provider.of<PenProvider>(context, listen: false).loadPens();
                  Navigator.pop(ctx);
                }
              },
              child: const Text('تسجيل نفوق'),
            ),
          ],
        ),
      ),
    );
  }

  void _showSlaughterDialog(BuildContext context, AnimalModel animal, AnimalProvider animalProv, OperationProvider operationProv) {
    final detailsCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('تسجيل ذبح الحيوان', style: TextStyle(fontFamily: 'Cairo')),
          content: TextFormField(controller: detailsCtrl,
            decoration: const InputDecoration(labelText: 'تفاصيل (مناسبة، صدقة، استهلاك...)')),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
              onPressed: () async {
                await animalProv.recordSlaughter(id: animal.id, date: DateTime.now(), details: detailsCtrl.text);
                operationProv.loadOperations();
                if (context.mounted) {
                  Provider.of<PenProvider>(context, listen: false).loadPens();
                  Navigator.pop(ctx);
                }
              },
              child: const Text('تسجيل ذبح'),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirm(BuildContext context, AnimalModel animal, AnimalProvider animalProv) {
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('تأكيد الحذف النهائي', style: TextStyle(fontFamily: 'Cairo')),
          content: Text('هل أنت متأكد من حذف الحيوان رقم ${animal.nameOrNumber} نهائياً؟'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () async {
                await animalProv.deleteAnimal(animal.id);
                if (context.mounted) {
                  Provider.of<PenProvider>(context, listen: false).loadPens();
                  Navigator.pop(ctx);
                }
              },
              child: const Text('حذف نهائي'),
            ),
          ],
        ),
      ),
    );
  }
}
