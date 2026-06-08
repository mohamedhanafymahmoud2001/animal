import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart' as intl;

import '../../core/theme/app_theme.dart';
import '../../models/finance.dart';
import '../../models/operation.dart';
import '../../providers/finance_provider.dart';
import '../../providers/operation_provider.dart';

class OperationsScreen extends StatefulWidget {
  final String? initialType; // To pre-select type from Dashboard metrics click

  const OperationsScreen({super.key, this.initialType});

  @override
  State<OperationsScreen> createState() => _OperationsScreenState();
}

class _OperationsScreenState extends State<OperationsScreen> {
  final _searchController = TextEditingController();
  String _selectedType = 'الكل';
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    if (widget.initialType != null) {
      _selectedType = widget.initialType!;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<OperationProvider>(context, listen: false).loadOperations();
    });
  }

  @override
  Widget build(BuildContext context) {
    final operationProv = Provider.of<OperationProvider>(context);

    // List of operations types
    final opTypes = [
      'الكل',
      'نفوق',
      'بيع',
      'شراء',
      'ذبح',
      'تطعيم',
      'علاج',
      'نقل',
      'مصروفات',
    ];

    final filteredOps = operationProv.filterOperations(
      type: _selectedType,
      startDate: _startDate,
      endDate: _endDate,
      query: _searchController.text,
    );

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('سجل العمليات اليومية'),
        ),
        body: Column(
          children: [
            // Filters section
            _buildFiltersBar(opTypes),
            
            // Sorter/Total summary
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'العمليات المتاحة: ${filteredOps.length}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.grey),
                  ),
                  if (_startDate != null || _endDate != null || _selectedType != 'الكل')
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _startDate = null;
                          _endDate = null;
                          _selectedType = 'الكل';
                        });
                      },
                      child: const Text('إعادة ضبط الفلاتر', style: TextStyle(fontSize: 12)),
                    )
                ],
              ),
            ),

            // Operations List
            Expanded(
              child: operationProv.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : filteredOps.isEmpty
                      ? _buildEmptyState()
                      : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: filteredOps.length,
                          separatorBuilder: (ctx, idx) => const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final op = filteredOps[index];
                            return _buildOperationCard(op, operationProv);
                          },
                        ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: AppTheme.primaryGreen,
          foregroundColor: Colors.white,
          onPressed: () => _showAddOperationBottomSheet(context, operationProv),
          child: const Icon(Icons.post_add),
        ),
      ),
    );
  }

  Widget _buildFiltersBar(List<String> opTypes) {
    final dateFormat = intl.DateFormat('yyyy-MM-dd');
    
    return Container(
      padding: const EdgeInsets.all(12),
      color: Theme.of(context).cardColor,
      child: Column(
        children: [
          // Search & Dropdown Row
          Row(
            children: [
              Expanded(
                flex: 3,
                child: TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() {}),
                  decoration: const InputDecoration(
                    hintText: 'ابحث عن عملية...',
                    prefixIcon: Icon(Icons.search, size: 20),
                    contentPadding: EdgeInsets.symmetric(vertical: 6),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryGreen.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedType,
                      isExpanded: true,
                      onChanged: (val) {
                        setState(() {
                          _selectedType = val!;
                        });
                      },
                      items: opTypes.map((item) {
                        return DropdownMenuItem<String>(
                          value: item,
                          child: Text(
                            item,
                            style: const TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          
          // Date Range picker Row
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: _startDate ?? DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2030),
                    );
                    if (date != null) {
                      setState(() {
                        _startDate = date;
                      });
                    }
                  },
                  icon: const Icon(Icons.date_range, size: 16),
                  label: Text(
                    _startDate == null ? 'من تاريخ' : dateFormat.format(_startDate!),
                    style: const TextStyle(fontFamily: 'Cairo', fontSize: 11),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: _endDate ?? DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2030),
                    );
                    if (date != null) {
                      setState(() {
                        _endDate = date;
                      });
                    }
                  },
                  icon: const Icon(Icons.date_range, size: 16),
                  label: Text(
                    _endDate == null ? 'إلى تاريخ' : dateFormat.format(_endDate!),
                    style: const TextStyle(fontFamily: 'Cairo', fontSize: 11),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.history, size: 64, color: Colors.grey),
          const SizedBox(height: 12),
          const Text(
            'لا توجد عمليات مسجلة تطابق معايير التصفية.',
            style: TextStyle(color: Colors.grey, fontSize: 15),
          ),
        ],
      ),
    );
  }

  Widget _buildOperationCard(DailyOperationModel op, OperationProvider opProv) {
    Color typeColor = AppTheme.primaryGreen;
    IconData typeIcon = Icons.info_outline;

    switch (op.type) {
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
      case 'مصروفات':
        typeColor = Colors.deepOrange;
        typeIcon = Icons.payment;
        break;
    }

    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: typeColor.withValues(alpha: 0.15),
          child: Icon(typeIcon, color: typeColor),
        ),
        title: Text(
          op.details,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          intl.DateFormat('yyyy-MM-dd HH:mm').format(op.date),
          style: const TextStyle(fontSize: 11, color: Colors.grey),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (op.cost != null) ...[
              Text(
                '${op.cost} ريال',
                style: TextStyle(fontWeight: FontWeight.bold, color: typeColor, fontSize: 13),
              ),
              const SizedBox(width: 8),
            ],
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
              onPressed: () => _showDeleteConfirm(context, op, opProv),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirm(BuildContext context, DailyOperationModel op, OperationProvider opProv) {
    showDialog(
      context: context,
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('تأكيد الحذف', style: TextStyle(fontFamily: 'Cairo')),
            content: const Text('هل تريد حذف هذه العملية من السجل بشكل نهائي؟ (تنبيه: لن يتغير سجل الحيوان الأصلي أو حسابات المال عند حذف السجل).'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
              ElevatedButton(
                onPressed: () async {
                  await opProv.deleteOperation(op.id);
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

  // Dialog: Add general Custom Operation (تطعيم، علاج، مصروفات)
  void _showAddOperationBottomSheet(BuildContext context, OperationProvider opProv) {
    final formKey = GlobalKey<FormState>();
    final detailsController = TextEditingController();
    final costController = TextEditingController();

    String selectedType = 'تطعيم';
    DateTime selectedDate = DateTime.now();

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
                          'تسجيل عملية جديدة يدوياً',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),

                        // Operation Type Dropdown
                        DropdownButtonFormField<String>(
                          initialValue: selectedType,
                          decoration: const InputDecoration(labelText: 'نوع العملية'),
                          items: const [
                            DropdownMenuItem(value: 'تطعيم', child: Text('تطعيم وتحصين')),
                            DropdownMenuItem(value: 'علاج', child: Text('علاج ومرض')),
                            DropdownMenuItem(value: 'مصروفات', child: Text('مصروفات عامة')),
                            DropdownMenuItem(value: 'نقل', child: Text('نقل الشبوك')),
                          ],
                          onChanged: (v) => setModalState(() => selectedType = v!),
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
                          icon: const Icon(Icons.calendar_today),
                          label: Text(
                            'تاريخ العملية: ${intl.DateFormat('yyyy-MM-dd').format(selectedDate)}',
                            style: const TextStyle(fontFamily: 'Cairo'),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Cost (only if type is مصروفات, or optional)
                        TextFormField(
                          controller: costController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'التكلفة / التكلفة المالية (اختياري)'),
                        ),
                        const SizedBox(height: 12),

                        // Details
                        TextFormField(
                          controller: detailsController,
                          decoration: const InputDecoration(labelText: 'تفاصيل العملية وملاحظاتك...'),
                          maxLines: 3,
                          validator: (v) => v!.isEmpty ? 'يرجى كتابة تفاصيل السجل' : null,
                        ),
                        const SizedBox(height: 20),

                        ElevatedButton(
                          onPressed: () async {
                            if (formKey.currentState!.validate()) {
                              final cost = double.tryParse(costController.text);
                              final opId = DateTime.now().millisecondsSinceEpoch.toString();

                              // Record Operation log
                              await opProv.addOperation(DailyOperationModel(
                                id: opId,
                                type: selectedType,
                                date: selectedDate,
                                details: detailsController.text,
                                cost: cost,
                              ));

                              // If cost exists and it is general expense, record to financials
                              if (cost != null && cost > 0 && selectedType == 'مصروفات') {
                                if (context.mounted) {
                                  final finProv = Provider.of<FinanceProvider>(context, listen: false);
                                  await finProv.addTransaction(FinanceModel(
                                    id: opId,
                                    type: 'expense',
                                    category: 'أخرى',
                                    amount: cost,
                                    date: selectedDate,
                                    description: 'مصروف مسجل يدوياً: ${detailsController.text}',
                                  ));
                                }
                              }

                              if (context.mounted) {
                                Navigator.pop(context);
                              }
                            }
                          },
                          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryGreen),
                          child: const Text('تسجيل السجل'),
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
