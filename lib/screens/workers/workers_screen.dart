import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart' as intl;

import '../../core/theme/app_theme.dart';
import '../../models/worker.dart';
import '../../providers/finance_provider.dart';
import '../../providers/worker_provider.dart';
import 'worker_detail_screen.dart';

class WorkersScreen extends StatefulWidget {
  const WorkersScreen({super.key});

  @override
  State<WorkersScreen> createState() => _WorkersScreenState();
}

class _WorkersScreenState extends State<WorkersScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<WorkerProvider>(context, listen: false).loadWorkers();
    });
  }

  @override
  Widget build(BuildContext context) {
    final workerProv = Provider.of<WorkerProvider>(context);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('إدارة العمال'),
        ),
        body: workerProv.isLoading
            ? const Center(child: CircularProgressIndicator())
            : workerProv.workers.isEmpty
                ? _buildEmptyState()
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: workerProv.workers.length,
                    separatorBuilder: (ctx, idx) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final worker = workerProv.workers[index];
                      return _buildWorkerCard(worker, workerProv);
                    },
                  ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: AppTheme.primaryGreen,
          foregroundColor: Colors.white,
          onPressed: () => _showAddEditBottomSheet(context, null, workerProv),
          child: const Icon(Icons.person_add),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.people_outline, size: 64, color: Colors.grey),
          const SizedBox(height: 12),
          const Text(
            'لا يوجد عمال مسجلين حالياً.',
            style: TextStyle(color: Colors.grey, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildWorkerCard(WorkerModel worker, WorkerProvider workerProv) {
    final todayKey = intl.DateFormat('yyyy-MM-dd').format(DateTime.now());
    final isPresentToday = worker.attendance[todayKey] ?? false;

    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => WorkerDetailScreen(workerId: worker.id),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row
              Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: AppTheme.primaryGreen.withValues(alpha: 0.1),
                    child: const Icon(Icons.person, color: AppTheme.primaryGreen, size: 28),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          worker.name,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                        Text(
                          'الجنسية: ${worker.nationality} | الهاتف: ${worker.phone}',
                          style: const TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, color: Colors.grey),
                    onSelected: (action) {
                      if (action == 'edit') {
                        _showAddEditBottomSheet(context, worker, workerProv);
                      } else if (action == 'expense') {
                        _showExpenseDialog(context, worker, workerProv);
                      } else if (action == 'delete') {
                        _showDeleteConfirm(context, worker, workerProv);
                      }
                    },
                    itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                      const PopupMenuItem<String>(value: 'edit', child: Text('تعديل البيانات', style: TextStyle(fontFamily: 'Cairo'))),
                      const PopupMenuItem<String>(value: 'expense', child: Text('سجل سلفة / مصروف', style: TextStyle(fontFamily: 'Cairo'))),
                      const PopupMenuDivider(),
                      const PopupMenuItem<String>(value: 'delete', child: Text('حذف العامل', style: TextStyle(fontFamily: 'Cairo', color: Colors.red))),
                    ],
                  ),
                ],
              ),
              const Divider(height: 20),

              // Middle details row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('الراتب الشهري', style: TextStyle(fontSize: 11, color: Colors.grey)),
                      Text('${worker.salary.toStringAsFixed(0)} ريال', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('المصروفات والسلف', style: TextStyle(fontSize: 11, color: Colors.grey)),
                      Text('${worker.expenses.toStringAsFixed(0)} ريال', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.redAccent)),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('التقييم', style: TextStyle(fontSize: 11, color: Colors.grey)),
                      Row(
                        children: List.generate(5, (index) {
                          return GestureDetector(
                            onTap: () {
                              workerProv.updateRating(worker.id, (index + 1).toDouble());
                            },
                            child: Icon(
                              index < worker.rating ? Icons.star : Icons.star_border,
                              color: Colors.amber,
                              size: 18,
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'المهام: ${worker.tasks}',
                style: const TextStyle(fontSize: 12, color: Colors.grey, fontStyle: FontStyle.italic),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 10),

              // Attendance row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'تسجيل الحضور لليوم:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                  Row(
                    children: [
                      ChoiceChip(
                        label: const Text('حضور', style: TextStyle(fontFamily: 'Cairo', fontSize: 11)),
                        selected: isPresentToday,
                        selectedColor: Colors.green.withValues(alpha: 0.2),
                        labelStyle: TextStyle(color: isPresentToday ? Colors.green : Colors.grey, fontWeight: FontWeight.bold),
                        onSelected: (selected) {
                          workerProv.recordAttendance(worker.id, DateTime.now(), true);
                        },
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text('غياب', style: TextStyle(fontFamily: 'Cairo', fontSize: 11)),
                        selected: !isPresentToday && worker.attendance.containsKey(todayKey),
                        selectedColor: Colors.red.withValues(alpha: 0.2),
                        labelStyle: TextStyle(
                          color: !isPresentToday && worker.attendance.containsKey(todayKey) ? Colors.red : Colors.grey,
                          fontWeight: FontWeight.bold,
                        ),
                        onSelected: (selected) {
                          workerProv.recordAttendance(worker.id, DateTime.now(), false);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Add / Edit Bottom Sheet ──────────────────────────────
  void _showAddEditBottomSheet(BuildContext context, WorkerModel? worker, WorkerProvider workerProv) {
    final isEdit = worker != null;
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: worker?.name ?? '');
    final nationalityController = TextEditingController(text: worker?.nationality ?? '');
    final phoneController = TextEditingController(text: worker?.phone ?? '');
    final salaryController = TextEditingController(text: worker?.salary.toString() ?? '');
    final tasksController = TextEditingController(text: worker?.tasks ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom + 16,
              left: 20,
              right: 20,
              top: 20,
            ),
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isEdit ? 'تعديل بيانات العامل' : 'إضافة عامل جديد',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'اسم العامل بالكامل'),
                      validator: (v) => v!.isEmpty ? 'يرجى إدخال اسم العامل' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: nationalityController,
                      decoration: const InputDecoration(labelText: 'الجنسية'),
                      validator: (v) => v!.isEmpty ? 'يرجى إدخال الجنسية' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(labelText: 'رقم الهاتف / الجوال'),
                      validator: (v) => v!.isEmpty ? 'يرجى إدخال رقم الهاتف' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: salaryController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'الراتب الشهري (ريال)'),
                      validator: (v) => v!.isEmpty ? 'يرجى إدخال قيمة الراتب' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: tasksController,
                      decoration: const InputDecoration(labelText: 'المهام والمسؤوليات'),
                      maxLines: 2,
                      validator: (v) => v!.isEmpty ? 'يرجى كتابة المهام' : null,
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () async {
                        if (formKey.currentState!.validate()) {
                          final finalWorker = WorkerModel(
                            id: worker?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                            name: nameController.text,
                            nationality: nationalityController.text,
                            phone: phoneController.text,
                            salary: double.parse(salaryController.text),
                            tasks: tasksController.text,
                            hireDate: worker?.hireDate ?? DateTime.now(),
                            rating: worker?.rating ?? 5.0,
                            attendance: worker?.attendance ?? {},
                            expenses: worker?.expenses ?? 0.0,
                          );
                          if (isEdit) {
                            await workerProv.updateWorker(finalWorker);
                          } else {
                            await workerProv.addWorker(finalWorker);
                          }
                          if (context.mounted) Navigator.pop(context);
                        }
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryGreen),
                      child: Text(isEdit ? 'حفظ التعديلات' : 'إضافة العامل'),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // ── Expense / Advance Dialog ─────────────────────────────
  void _showExpenseDialog(BuildContext context, WorkerModel worker, WorkerProvider workerProv) {
    final formKey = GlobalKey<FormState>();
    final amountController = TextEditingController();
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: Text('تسجيل سلفة للعامل ${worker.name}', style: const TextStyle(fontFamily: 'Cairo', fontSize: 15)),
            content: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'القيمة المالية (ريال)'),
                    validator: (v) => v!.isEmpty ? 'يرجى إدخال القيمة' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: reasonController,
                    decoration: const InputDecoration(labelText: 'السبب أو الملاحظات'),
                    validator: (v) => v!.isEmpty ? 'يرجى كتابة سبب الصرف' : null,
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
              ElevatedButton(
                onPressed: () async {
                  if (formKey.currentState!.validate()) {
                    await workerProv.addWorkerAdvance(
                      worker.id,
                      double.parse(amountController.text),
                      reasonController.text,
                      DateTime.now(),
                    );
                    if (context.mounted) {
                      Provider.of<FinanceProvider>(context, listen: false).loadTransactions();
                      Navigator.pop(context);
                    }
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryGreen),
                child: const Text('تسجيل سلفة'),
              ),
            ],
          ),
        );
      },
    );
  }

  // ── Delete Confirmation ──────────────────────────────────
  void _showDeleteConfirm(BuildContext context, WorkerModel worker, WorkerProvider workerProv) {
    showDialog(
      context: context,
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('تأكيد حذف العامل', style: TextStyle(fontFamily: 'Cairo')),
            content: Text('هل أنت متأكد من رغبتك في حذف العامل "${worker.name}" نهائياً؟'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
              ElevatedButton(
                onPressed: () async {
                  await workerProv.deleteWorker(worker.id);
                  if (context.mounted) Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: const Text('حذف نهائي'),
              ),
            ],
          ),
        );
      },
    );
  }
}
