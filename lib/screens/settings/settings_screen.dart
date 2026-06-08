import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/database/database_service.dart';
import '../../core/theme/app_theme.dart';
import '../../models/animal.dart';
import '../../models/finance.dart';
import '../../models/operation.dart';
import '../../models/pen.dart';
import '../../models/worker.dart';
import '../../providers/animal_provider.dart';
import '../../providers/finance_provider.dart';
import '../../providers/operation_provider.dart';
import '../../providers/pen_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/worker_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final settingsProv = Provider.of<SettingsProvider>(context);
    final isDark = settingsProv.isDarkMode;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('الإعدادات وقاعدة البيانات'),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Section 1: Appearance & Locale
            _buildSectionHeader('تخصيص التطبيق والواجهة'),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('الوضع الداكن (Dark Mode)', style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.bold)),
                    subtitle: const Text('تغيير مظهر التطبيق إلى الألوان الليلية المريحة للعين', style: TextStyle(fontSize: 11)),
                    value: isDark,
                    activeThumbColor: AppTheme.primaryGreen,
                    onChanged: (val) {
                      settingsProv.updateDarkMode(val);
                    },
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    title: const Text('تسجيل الدخول بالبصمة', style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.bold)),
                    subtitle: const Text('تفعيل بصمة أصبع الهاتف للمصادقة السريعة', style: TextStyle(fontSize: 11)),
                    value: settingsProv.isFingerprintEnabled,
                    activeThumbColor: AppTheme.primaryGreen,
                    onChanged: (val) {
                      settingsProv.updateFingerprint(val);
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    title: const Text('لغة التطبيق', style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.bold)),
                    subtitle: Text(settingsProv.language == 'ar' ? 'العربية' : 'English', style: const TextStyle(fontSize: 11)),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => _showLanguageDialog(context, settingsProv),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Section 2: Account details
            _buildSectionHeader('أمان الحساب'),
            Card(
              child: ListTile(
                leading: const Icon(Icons.lock_outline, color: AppTheme.primaryGreen),
                title: const Text('تغيير كلمة المرور', style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.bold)),
                subtitle: const Text('تعديل كلمة المرور المحلية لمدير الحلال', style: TextStyle(fontSize: 11)),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => _showChangePasswordDialog(context, settingsProv),
              ),
            ),
            const SizedBox(height: 20),

            // Section 3: Database operations
            _buildSectionHeader('إدارة البيانات والنسخ الاحتياطي'),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.cloud_upload_outlined, color: Colors.blue),
                    title: const Text('تصدير نسخة احتياطية (Backup)', style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.bold)),
                    subtitle: const Text('حفظ قاعدة بيانات التطبيق ومشاركتها كملف خارجي (.json)', style: TextStyle(fontSize: 11)),
                    onTap: () => _handleExportBackup(context),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.cloud_download_outlined, color: Colors.green),
                    title: const Text('استيراد نسخة احتياطية (Restore)', style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.bold)),
                    subtitle: const Text('استعادة قاعدة البيانات من ملف خارجي تم تصديره سابقاً', style: TextStyle(fontSize: 11)),
                    onTap: () => _handleImportBackup(context),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.delete_forever_outlined, color: Colors.red),
                    title: const Text('تهيئة قاعدة البيانات (مسح كامل)', style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.bold, color: Colors.red)),
                    subtitle: const Text('حذف كافة البيانات المسجلة بالكامل وإعادة تشغيل التطبيق', style: TextStyle(fontSize: 11)),
                    onTap: () => _showResetConfirmDialog(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(right: 8.0, bottom: 8.0),
      child: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.primaryGreen),
      ),
    );
  }

  // Language Dialog
  void _showLanguageDialog(BuildContext context, SettingsProvider settingsProv) {
    showDialog(
      context: context,
      builder: (context) {
        String currentLang = settingsProv.language;
        return Directionality(
          textDirection: TextDirection.rtl,
          child: StatefulBuilder(
            builder: (context, setDialogState) {
              return AlertDialog(
                title: const Text('لغة التطبيق', style: TextStyle(fontFamily: 'Cairo')),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    RadioListTile<String>(
                      title: const Text('العربية', style: TextStyle(fontFamily: 'Cairo')),
                      value: 'ar',
                      // ignore: deprecated_member_use
                      groupValue: currentLang,
                      // ignore: deprecated_member_use
                      onChanged: (v) {
                        setDialogState(() => currentLang = v!);
                        settingsProv.updateLanguage(v!);
                        Navigator.pop(context);
                      },
                    ),
                    RadioListTile<String>(
                      title: const Text('English', style: TextStyle(fontFamily: 'Cairo')),
                      value: 'en',
                      // ignore: deprecated_member_use
                      groupValue: currentLang,
                      // ignore: deprecated_member_use
                      onChanged: (v) {
                        setDialogState(() => currentLang = v!);
                        settingsProv.updateLanguage(v!);
                        Navigator.pop(context);
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  // Change Password Dialog
  void _showChangePasswordDialog(BuildContext context, SettingsProvider settingsProv) {
    _passwordController.clear();
    showDialog(
      context: context,
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('تغيير كلمة المرور', style: TextStyle(fontFamily: 'Cairo')),
            content: Form(
              key: _formKey,
              child: TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'كلمة المرور الجديدة'),
                validator: (v) => v!.length < 3 ? 'يجب ألا تقل كلمة المرور عن 3 أحرف' : null,
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
              ElevatedButton(
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    await settingsProv.updatePassword(_passwordController.text);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('تم تغيير كلمة المرور بنجاح', style: TextStyle(fontFamily: 'Cairo'))),
                      );
                      Navigator.pop(context);
                    }
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryGreen),
                child: const Text('حفظ'),
              ),
            ],
          ),
        );
      },
    );
  }

  // Export DB backup
  Future<void> _handleExportBackup(BuildContext context) async {
    try {
      final animals = DatabaseService.animalsBox.values.toList();
      final pens = DatabaseService.pensBox.values.toList();
      final workers = DatabaseService.workersBox.values.toList();
      final finance = DatabaseService.financeBox.values.toList();
      final operations = DatabaseService.operationsBox.values.toList();

      final backup = {
        'animals': animals.map((a) => {
          'id': a.id,
          'nameOrNumber': a.nameOrNumber,
          'category': a.category,
          'type': a.type,
          'ageMonths': a.ageMonths,
          'gender': a.gender,
          'color': a.color,
          'healthStatus': a.healthStatus,
          'price': a.price,
          'addedDate': a.addedDate.toIso8601String(),
          'penName': a.penName,
          'notes': a.notes,
          'isSold': a.isSold,
          'isDead': a.isDead,
          'isSlaughtered': a.isSlaughtered,
        }).toList(),
        'pens': pens.map((p) => {
          'id': p.id,
          'name': p.name,
          'type': p.type,
          'maxCapacity': p.maxCapacity,
          'currentCount': p.currentCount,
        }).toList(),
        'workers': workers.map((w) => {
          'id': w.id,
          'name': w.name,
          'nationality': w.nationality,
          'phone': w.phone,
          'salary': w.salary,
          'tasks': w.tasks,
          'hireDate': w.hireDate.toIso8601String(),
          'rating': w.rating,
          'attendance': w.attendance,
          'expenses': w.expenses,
        }).toList(),
        'finance': finance.map((f) => {
          'id': f.id,
          'type': f.type,
          'category': f.category,
          'amount': f.amount,
          'date': f.date.toIso8601String(),
          'description': f.description,
        }).toList(),
        'operations': operations.map((o) => {
          'id': o.id,
          'type': o.type,
          'date': o.date.toIso8601String(),
          'animalId': o.animalId,
          'penId': o.penId,
          'details': o.details,
          'cost': o.cost,
        }).toList(),
      };

      final jsonString = jsonEncode(backup);
      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/halal_backup.json');
      await file.writeAsString(jsonString);

      await Share.shareXFiles([XFile(file.path)], text: 'نسخة احتياطية لقاعدة بيانات نظام إدارة الحلال');
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('فشل تصدير النسخة الاحتياطية: $e', style: const TextStyle(fontFamily: 'Cairo'))),
        );
      }
    }
  }

  // Import DB Backup
  Future<void> _handleImportBackup(BuildContext context) async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );

      if (result != null && result.files.single.path != null) {
        final file = File(result.files.single.path!);
        final bytes = await file.readAsBytes();
        final jsonStr = utf8.decode(bytes, allowMalformed: true);
        final Map<String, dynamic> data = jsonDecode(jsonStr);

        // Clear and restore Hive boxes
        final animalsBox = DatabaseService.animalsBox;
        await animalsBox.clear();
        if (data['animals'] != null) {
          for (var item in data['animals']) {
            await animalsBox.put(item['id'], AnimalModel(
              id: item['id'],
              nameOrNumber: item['nameOrNumber'],
              category: item['category'],
              type: item['type'],
              ageMonths: item['ageMonths'],
              gender: item['gender'],
              color: item['color'],
              healthStatus: item['healthStatus'],
              price: item['price']?.toDouble() ?? 0.0,
              addedDate: DateTime.parse(item['addedDate']),
              penName: item['penName'],
              notes: item['notes'],
              isSold: item['isSold'] ?? false,
              isDead: item['isDead'] ?? false,
              isSlaughtered: item['isSlaughtered'] ?? false,
            ));
          }
        }

        final pensBox = DatabaseService.pensBox;
        await pensBox.clear();
        if (data['pens'] != null) {
          for (var item in data['pens']) {
            await pensBox.put(item['id'], PenModel(
              id: item['id'],
              name: item['name'],
              type: item['type'],
              maxCapacity: item['maxCapacity'] ?? 30,
              currentCount: item['currentCount'] ?? 0,
            ));
          }
        }

        final workersBox = DatabaseService.workersBox;
        await workersBox.clear();
        if (data['workers'] != null) {
          for (var item in data['workers']) {
            await workersBox.put(item['id'], WorkerModel(
              id: item['id'],
              name: item['name'],
              nationality: item['nationality'],
              phone: item['phone'],
              salary: item['salary']?.toDouble() ?? 0.0,
              tasks: item['tasks'],
              hireDate: DateTime.parse(item['hireDate']),
              rating: item['rating']?.toDouble() ?? 5.0,
              attendance: Map<String, bool>.from(item['attendance'] ?? {}),
              expenses: item['expenses']?.toDouble() ?? 0.0,
            ));
          }
        }

        final financeBox = DatabaseService.financeBox;
        await financeBox.clear();
        if (data['finance'] != null) {
          for (var item in data['finance']) {
            await financeBox.put(item['id'], FinanceModel(
              id: item['id'],
              type: item['type'],
              category: item['category'],
              amount: item['amount']?.toDouble() ?? 0.0,
              date: DateTime.parse(item['date']),
              description: item['description'],
            ));
          }
        }

        final operationsBox = DatabaseService.operationsBox;
        await operationsBox.clear();
        if (data['operations'] != null) {
          for (var item in data['operations']) {
            await operationsBox.put(item['id'], DailyOperationModel(
              id: item['id'],
              type: item['type'],
              date: DateTime.parse(item['date']),
              animalId: item['animalId'],
              penId: item['penId'],
              details: item['details'],
              cost: item['cost']?.toDouble(),
            ));
          }
        }

        if (context.mounted) {
          // Refresh state of all providers
          Provider.of<AnimalProvider>(context, listen: false).loadAnimals();
          Provider.of<PenProvider>(context, listen: false).loadPens();
          Provider.of<WorkerProvider>(context, listen: false).loadWorkers();
          Provider.of<FinanceProvider>(context, listen: false).loadTransactions();
          Provider.of<OperationProvider>(context, listen: false).loadOperations();
          
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('تم استعادة قاعدة البيانات بنجاح', style: TextStyle(fontFamily: 'Cairo'))),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('فشل استيراد قاعدة البيانات: $e', style: const TextStyle(fontFamily: 'Cairo'))),
        );
      }
    }
  }

  // Reset confirmation Dialog
  void _showResetConfirmDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('تنبيه: مسح كامل البيانات', style: TextStyle(fontFamily: 'Cairo', color: Colors.red)),
            content: const Text('هل أنت متأكد من رغبتك في حذف قاعدة البيانات بالكامل؟ سيتم مسح كافة الحيوانات، الشبوك، العمال، المعاملات، وسجل العمليات، ولا يمكن استرجاعها إلا بوجود ملف نسخة احتياطية.'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
              ElevatedButton(
                onPressed: () async {
                  await DatabaseService.animalsBox.clear();
                  await DatabaseService.pensBox.clear();
                  await DatabaseService.workersBox.clear();
                  await DatabaseService.financeBox.clear();
                  await DatabaseService.operationsBox.clear();
                  
                  if (context.mounted) {
                    Provider.of<AnimalProvider>(context, listen: false).loadAnimals();
                    Provider.of<PenProvider>(context, listen: false).loadPens();
                    Provider.of<WorkerProvider>(context, listen: false).loadWorkers();
                    Provider.of<FinanceProvider>(context, listen: false).loadTransactions();
                    Provider.of<OperationProvider>(context, listen: false).loadOperations();

                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('تم تهيئة قاعدة البيانات بنجاح', style: TextStyle(fontFamily: 'Cairo'))),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: const Text('نعم، امسح كل شيء'),
              ),
            ],
          ),
        );
      },
    );
  }
}
