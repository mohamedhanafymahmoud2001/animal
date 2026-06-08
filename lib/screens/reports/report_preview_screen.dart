import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;

import '../../core/theme/app_theme.dart';

/// شاشة معاينة التقرير قبل التصدير
class ReportPreviewScreen extends StatefulWidget {
  final String title;
  final List<String> headers;
  final List<List<dynamic>> rows;
  final VoidCallback onExportExcel;
  final VoidCallback? onShare;
  /// الملخص السفلي: مفتاح → قيمة
  final Map<String, String>? summary;

  const ReportPreviewScreen({
    super.key,
    required this.title,
    required this.headers,
    required this.rows,
    required this.onExportExcel,
    this.onShare,
    this.summary,
  });

  @override
  State<ReportPreviewScreen> createState() => _ReportPreviewScreenState();
}

class _ReportPreviewScreenState extends State<ReportPreviewScreen> {
  final _searchController = TextEditingController();
  List<List<dynamic>> _filtered = [];

  @override
  void initState() {
    super.initState();
    _filtered = widget.rows;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applySearch(String query) {
    final q = query.toLowerCase();
    setState(() {
      _filtered = q.isEmpty
          ? widget.rows
          : widget.rows.where((row) {
              return row.any((cell) => cell.toString().toLowerCase().contains(q));
            }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final totalRecords = _filtered.length;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.title),
          actions: [
            if (widget.onShare != null)
              IconButton(
                icon: const Icon(Icons.share),
                tooltip: 'مشاركة',
                onPressed: widget.onShare,
              ),
            TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              onPressed: widget.onExportExcel,
              icon: const Icon(Icons.table_view, size: 18),
              label: const Text('Excel', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        body: Column(
          children: [
            // ── شريط البحث ─────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              color: Theme.of(context).cardColor,
              child: TextField(
                controller: _searchController,
                onChanged: _applySearch,
                decoration: InputDecoration(
                  hintText: 'بحث داخل التقرير...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () { _searchController.clear(); _applySearch(''); },
                        )
                      : null,
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                ),
              ),
            ),

            // ── شريط الإحصائيات ─────────────────────────────────────────
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: AppTheme.primaryGreen.withValues(alpha: 0.08),
              child: Row(
                children: [
                  Icon(Icons.info_outline, size: 16, color: AppTheme.primaryGreen),
                  const SizedBox(width: 8),
                  Text('إجمالي السجلات: $totalRecords',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  const Spacer(),
                  Text(intl.DateFormat('yyyy/MM/dd').format(DateTime.now()),
                    style: const TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            ),

            // ── الجدول ────────────────────────────────────────────────────
            Expanded(
              child: _filtered.isEmpty
                  ? _buildEmptyState()
                  : SingleChildScrollView(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          headingRowColor: WidgetStateProperty.all(
                            isDark ? Colors.grey.shade800 : AppTheme.primaryGreen.withValues(alpha: 0.1),
                          ),
                          columnSpacing: 24,
                          headingTextStyle: const TextStyle(
                            fontFamily: 'Cairo',
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                          dataTextStyle: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 12,
                          ),
                          border: TableBorder.all(
                            color: Colors.grey.withValues(alpha: 0.2),
                            width: 0.5,
                          ),
                          columns: widget.headers
                              .map((h) => DataColumn(label: Text(h)))
                              .toList(),
                          rows: _filtered.asMap().entries.map((entry) {
                            final idx = entry.key;
                            final row = entry.value;
                            return DataRow(
                              color: WidgetStateProperty.resolveWith((states) {
                                if (idx.isOdd) {
                                  return isDark
                                      ? Colors.white.withValues(alpha: 0.03)
                                      : Colors.grey.withValues(alpha: 0.04);
                                }
                                return null;
                              }),
                              cells: row.map((cell) => DataCell(
                                Text(cell.toString(), overflow: TextOverflow.ellipsis),
                              )).toList(),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
            ),

            // ── ملخص سفلي ────────────────────────────────────────────────
            if (widget.summary != null && widget.summary!.isNotEmpty)
              _buildSummaryFooter(widget.summary!),
          ],
        ),

        // ── أزرار التصدير والمشاركة ──────────────────────────────────────
        bottomNavigationBar: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 8, offset: const Offset(0, -2))],
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: widget.onShare,
                  icon: const Icon(Icons.share),
                  label: const Text('مشاركة', style: TextStyle(fontFamily: 'Cairo')),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: BorderSide(color: AppTheme.primaryGreen),
                    foregroundColor: AppTheme.primaryGreen,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: widget.onExportExcel,
                  icon: const Icon(Icons.table_view),
                  label: const Text('تصدير Excel', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade700,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryFooter(Map<String, String> summary) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: AppTheme.primaryGreen.withValues(alpha: 0.06),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('ملخص التقرير', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: summary.entries.map((e) => _summaryChip(e.key, e.value)).toList(),
          ),
        ],
      ),
    );
  }

  Widget _summaryChip(String key, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.primaryGreen.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$key: ', style: const TextStyle(fontSize: 12, color: Colors.grey)),
          Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 64, color: Colors.grey),
          SizedBox(height: 12),
          Text('لا توجد نتائج مطابقة للبحث.', style: TextStyle(color: Colors.grey, fontSize: 16)),
        ],
      ),
    );
  }
}
