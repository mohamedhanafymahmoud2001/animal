import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';

import '../../models/pen.dart';
import '../../providers/pen_provider.dart';

class PensScreen extends StatefulWidget {
  const PensScreen({super.key});

  @override
  State<PensScreen> createState() => _PensScreenState();
}

class _PensScreenState extends State<PensScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<PenProvider>(context, listen: false).loadPens();
    });
  }

  @override
  Widget build(BuildContext context) {
    final penProv = Provider.of<PenProvider>(context);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('إدارة الشبوك'),
        ),
        body: penProv.isLoading
            ? const Center(child: CircularProgressIndicator())
            : penProv.pens.isEmpty
                ? _buildEmptyState()
                : GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 0.85,
                    ),
                    itemCount: penProv.pens.length,
                    itemBuilder: (context, index) {
                      final pen = penProv.pens[index];
                      return _buildPenCard(pen, penProv);
                    },
                  ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: AppTheme.primaryGreen,
          foregroundColor: Colors.white,
          onPressed: () => _showAddEditBottomSheet(context, null, penProv),
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.grid_on, size: 64, color: Colors.grey),
          const SizedBox(height: 12),
          const Text(
            'لا توجد شبوك مسجلة حالياً.',
            style: TextStyle(color: Colors.grey, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildPenCard(PenModel pen, PenProvider penProv) {
    final ratio = pen.maxCapacity > 0 ? (pen.currentCount / pen.maxCapacity) : 0.0;
    final isFull = ratio >= 1.0;
    final isWarning = ratio >= 0.85;

    Color progressColor = AppTheme.primaryGreen;
    if (isFull) {
      progressColor = Colors.red;
    } else if (isWarning) {
      progressColor = Colors.orange;
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isFull
              ? Colors.red.withValues(alpha: 0.5)
              : isWarning
                  ? Colors.orange.withValues(alpha: 0.5)
                  : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Pen name and options menu
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    pen.name,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, size: 18, color: Colors.grey),
                  onSelected: (action) {
                    if (action == 'edit') {
                      _showAddEditBottomSheet(context, pen, penProv);
                    } else if (action == 'delete') {
                      _showDeleteConfirm(context, pen, penProv);
                    }
                  },
                  itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                    const PopupMenuItem<String>(value: 'edit', child: Text('تعديل', style: TextStyle(fontFamily: 'Cairo'))),
                    const PopupMenuItem<String>(value: 'delete', child: Text('حذف الشبك', style: TextStyle(fontFamily: 'Cairo', color: Colors.red))),
                  ],
                ),
              ],
            ),
            
            Text(
              'نوع الشبك: ${pen.type}',
              style: const TextStyle(fontSize: 10, color: Colors.grey),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const Spacer(),
            
            // Count indicator
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('الإشغال:', style: TextStyle(fontSize: 11, color: Colors.grey)),
                Text(
                  '${pen.currentCount} / ${pen.maxCapacity}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: isFull ? Colors.red : (isDark ? Colors.white : Colors.black),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            
            // Progress Bar
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: ratio > 1.0 ? 1.0 : ratio,
                color: progressColor,
                backgroundColor: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.05),
                minHeight: 8,
              ),
            ),
            
            if (isFull) ...[
              const SizedBox(height: 8),
              const Row(
                children: [
                  Icon(Icons.warning_amber, color: Colors.red, size: 12),
                  SizedBox(width: 4),
                  Text(
                    'الشبك ممتلئ!',
                    style: TextStyle(color: Colors.red, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ],
              )
            ]
          ],
        ),
      ),
    );
  }

  // Bottom Sheet: Add/Edit Pen
  void _showAddEditBottomSheet(BuildContext context, PenModel? pen, PenProvider penProv) {
    final isEdit = pen != null;
    final formKey = GlobalKey<FormState>();

    final nameController = TextEditingController(text: pen?.name ?? '');
    final capacityController = TextEditingController(text: pen?.maxCapacity.toString() ?? '30');

    final defaultTypes = [
      'الغنم الجنبة',
      'الغنم الخلفة',
      'البهم',
      'المطافيل',
      'الطليان',
      'الرخال',
      'الجفار',
      'التيوس',
      'العزل',
      'أخرى',
    ];
    String selectedType = pen != null && defaultTypes.contains(pen.type) ? pen.type : defaultTypes.first;
    final customTypeController = TextEditingController(text: pen != null && !defaultTypes.contains(pen.type) ? pen.type : '');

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
                        Text(
                          isEdit ? 'تعديل بيانات الشبك' : 'إضافة شبك جديد',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        
                        // Name
                        TextFormField(
                          controller: nameController,
                          decoration: const InputDecoration(labelText: 'اسم الشبك (أو رقمه)'),
                          validator: (v) => v!.isEmpty ? 'يرجى إدخال اسم الشبك' : null,
                        ),
                        const SizedBox(height: 12),
                        
                        // Type Dropdown
                        DropdownButtonFormField<String>(
                          initialValue: selectedType,
                          decoration: const InputDecoration(labelText: 'نوع الشبك'),
                          items: defaultTypes.map((type) {
                            return DropdownMenuItem(value: type, child: Text(type));
                          }).toList(),
                          onChanged: (v) {
                            setModalState(() {
                              selectedType = v!;
                            });
                          },
                        ),
                        const SizedBox(height: 12),

                        // Custom Type field (if selected type is "أخرى")
                        if (selectedType == 'أخرى') ...[
                          TextFormField(
                            controller: customTypeController,
                            decoration: const InputDecoration(labelText: 'اكتب نوع الشبك الخاص'),
                            validator: (v) => v!.isEmpty ? 'يرجى إدخال نوع الشبك' : null,
                          ),
                          const SizedBox(height: 12),
                        ],

                        // Capacity Limit
                        TextFormField(
                          controller: capacityController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'السعة القصوى (عدد رؤوس الحلال)'),
                          validator: (v) => v!.isEmpty ? 'يرجى تحديد السعة القصوى' : null,
                        ),
                        const SizedBox(height: 20),

                        ElevatedButton(
                          onPressed: () async {
                            if (formKey.currentState!.validate()) {
                              final finalType = selectedType == 'أخرى'
                                  ? customTypeController.text
                                  : selectedType;

                              final finalPen = PenModel(
                                id: pen?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                                name: nameController.text,
                                type: finalType,
                                maxCapacity: int.parse(capacityController.text),
                                currentCount: pen?.currentCount ?? 0,
                              );

                              if (isEdit) {
                                await penProv.updatePen(finalPen);
                              } else {
                                await penProv.addPen(finalPen);
                              }

                              if (context.mounted) {
                                Navigator.pop(context);
                              }
                            }
                          },
                          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryGreen),
                          child: Text(isEdit ? 'حفظ التعديلات' : 'إضافة الشبك'),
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

  // Delete pen confirmation
  void _showDeleteConfirm(BuildContext context, PenModel pen, PenProvider penProv) {
    showDialog(
      context: context,
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('تأكيد حذف الشبك', style: TextStyle(fontFamily: 'Cairo')),
            content: Text('هل أنت متأكد من رغبتك في حذف الشبك "${pen.name}"؟ تنبيه: لن يتم حذف الحيوانات المرتبطة به، بل سيتوجب عليك إعادة تعيين شبوكها لاحقاً.'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
              ElevatedButton(
                onPressed: () async {
                  await penProv.deletePen(pen.id);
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
}
