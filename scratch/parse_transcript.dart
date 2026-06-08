// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

void main() async {
  final file = File(r'C:\Users\DELL\.gemini\antigravity\brain\039aa991-4daa-49ef-b8dd-f03627872d61\.system_generated\logs\transcript.jsonl');
  if (!await file.exists()) {
    print('File does not exist');
    return;
  }
  
  final lines = await file.readAsLines();
  print('Total lines: ${lines.length}');
  
  for (int i = 0; i < lines.length; i++) {
    try {
      final json = jsonDecode(lines[i]);
      if (json['type'] == 'USER_INPUT') {
        print('=== USER INPUT AT STEP $i (Index: ${json['step_index']}) ===');
        print(json['content']);
        print('========================================\n');
      }
    } catch (e) {
      // ignore
    }
  }
}
