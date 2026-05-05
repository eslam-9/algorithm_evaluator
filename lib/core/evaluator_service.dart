import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';

class EvaluatorService {
  Future<Map<String, dynamic>> runPythonScript(
    bool isAuto,
    String code,
    String array,
    int maxN,
  ) async {
    final tempDir = await getTemporaryDirectory();
    final codeFile = File('${tempDir.path}/user_code.py');
    await codeFile.writeAsString(code);

    final pythonAssets = [
      'models.py',
      'measurement.py',
      'analysis.py',
      'comparison.py',
      'main.py',
    ];

    for (final assetName in pythonAssets) {
      final script = await rootBundle.loadString('assets/$assetName');
      final file = File('${tempDir.path}/$assetName');
      await file.writeAsString(script);
    }

    final evaluatorFile = File('${tempDir.path}/main.py');

    final args = [
      evaluatorFile.path,
      '--mode',
      isAuto ? 'auto' : 'manual',
      '--code_path',
      codeFile.path,
    ];

    if (isAuto) {
      args.addAll(['--max_n', maxN.toString()]);
    } else {
      args.addAll(['--array', array]);
    }

    final process = await Process.run('python', args);

    if (process.exitCode != 0) {
      throw Exception('Python execution failed:\n${process.stderr}');
    }

    return jsonDecode(process.stdout as String);
  }
}
