// lib/services/export_service.dart
import 'dart:convert';
import 'dart:io';
import 'package:mini_lead_manager/models/lead.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:open_filex/open_filex.dart';

class ExportService {
  static Future<String> exportLeadsToJson(List<LeadModel> leads) async {
    // Ask Storage Permission
    final status = await Permission.storage.request();
    if (!status.isGranted) {
      throw Exception("Storage permission denied");
    }

    // Convert List → JSON text
    final jsonData =
    jsonEncode(leads.map((lead) => lead.toMap()).toList());

    // Get Download Directory
    Directory? dir = Directory("/storage/emulated/0/Download");

    if (!await dir.exists()) {
      dir = await getExternalStorageDirectory();
    }

    final filePath =
        "${dir!.path}/lead_export_${DateTime.now().millisecondsSinceEpoch}.json";

    // Save File
    final file = File(filePath);
    await file.writeAsString(jsonData);

    // Open file automatically
    await OpenFilex.open(filePath);

    return filePath;
  }
}
