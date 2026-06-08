import 'dart:io';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class ExportHelper {
  // Export data to Excel (.xlsx) sheet and share it
  static Future<void> exportToExcel({
    required String fileName,
    required List<String> headers,
    required List<List<dynamic>> rows,
  }) async {
    var excel = Excel.createExcel();
    // Use the first available sheet (Sheet1 by default)
    final sheetName = excel.sheets.keys.isNotEmpty ? excel.sheets.keys.first : 'Sheet1';
    Sheet sheetObject = excel[sheetName];

    // Add headers
    for (var col = 0; col < headers.length; col++) {
      var cell = sheetObject.cell(CellIndex.indexByColumnRow(columnIndex: col, rowIndex: 0));
      cell.value = TextCellValue(headers[col]);
    }

    // Add rows
    for (var rowIdx = 0; rowIdx < rows.length; rowIdx++) {
      var rowData = rows[rowIdx];
      for (var colIdx = 0; colIdx < rowData.length; colIdx++) {
        var cell = sheetObject.cell(CellIndex.indexByColumnRow(columnIndex: colIdx, rowIndex: rowIdx + 1));
        var val = rowData[colIdx];
        if (val is double) {
          cell.value = DoubleCellValue(val);
        } else if (val is int) {
          cell.value = IntCellValue(val);
        } else if (val is bool) {
          cell.value = BoolCellValue(val);
        } else {
          cell.value = TextCellValue(val?.toString() ?? '');
        }
      }
    }

    var fileBytes = excel.save();
    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}/$fileName.xlsx');
    await file.writeAsBytes(fileBytes!);

    await Share.shareXFiles([XFile(file.path)], text: 'تقرير $fileName');
  }
}
