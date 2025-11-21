// lib/providers/lead_provider.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:mini_lead_manager/models/lead.dart';
import 'package:mini_lead_manager/services/database_helper.dart';
import 'package:mini_lead_manager/services/export_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
// import 'package:open_file/open_file.dart';

class LeadProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;
  List<LeadModel> _leads = [];
  String _filterStatus = 'All';
  bool _isDark = false;
  bool _loading = false;

  // base statuses always included
  final List<String> _baseStatuses = ['New', 'Contacted', 'Converted', 'Lost'];

  LeadProvider() {
    _loadTheme();
    loadLeads();
  }

  // Getters
  List<LeadModel> get leads => _leads;
  String get filterStatus => _filterStatus;
  bool get isDark => _isDark;
  bool get loading => _loading;

  // dynamic status options = All + base + any other statuses from DB
  List<String> get statusOptions {
    final s = <String>{..._baseStatuses};
    for (final l in _leads) {
      if (l.status.trim().isNotEmpty) s.add(l.status);
    }
    final list = ['All'] + s.toList();
    // ensure stable order: All, New, Contacted, Converted, Lost, then others
    final ordered = <String>['All'];
    for (final b in _baseStatuses) {
      if (s.contains(b) && !ordered.contains(b)) ordered.add(b);
    }
    for (final item in list) {
      if (!ordered.contains(item)) ordered.add(item);
    }
    return ordered;
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    _isDark = prefs.getBool('isDark') ?? false;
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    _isDark = !_isDark;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDark', _isDark);
    notifyListeners();
  }

  Future<void> loadLeads() async {
    _setLoading(true);
    _leads = await _db.getAllLeads();
    _setLoading(false);
  }

  Future<void> addLead(LeadModel lead) async {
    await _db.insertLead(lead);
    // preserve current filter: if filtered, reload filter; else full reload
    if (_filterStatus == 'All') {
      await loadLeads();
    } else {
      await filterByStatus(_filterStatus);
    }
  }

  Future<void> updateLead(LeadModel lead) async {
    await _db.updateLead(lead);
    if (_filterStatus == 'All') {
      await loadLeads();
    } else {
      await filterByStatus(_filterStatus);
    }
  }

  Future<void> deleteLead(int id) async {
    await _db.deleteLead(id);
    if (_filterStatus == 'All') {
      await loadLeads();
    } else {
      await filterByStatus(_filterStatus);
    }
  }

  /// Get a single lead by id from DB (useful for showing live data in details screen)
  Future<LeadModel?> getById(int id) async {
    // simple implementation: reload all leads then find by id
    final all = await _db.getAllLeads();
    try {
      return all.firstWhere((l) => l.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<void> setStatus(LeadModel lead, String status) async {
    final updated = lead.copyWith(status: status);
    await updateLead(updated);
  }

  Future<void> filterByStatus(String status) async {
    _filterStatus = status;
    _setLoading(true);
    if (status == 'All') {
      _leads = await _db.getAllLeads();
    } else {
      _leads = await _db.getLeadsByStatus(status);
    }
    _setLoading(false);
    notifyListeners();
  }

  Future<void> search(String q) async {
    if (q.trim().isEmpty) {
      // after clearing search, preserve filter
      if (_filterStatus == 'All') {
        await loadLeads();
      } else {
        await filterByStatus(_filterStatus);
      }
      return;
    }
    _setLoading(true);
    // search respects current filter if not 'All' by filtering search results
    final raw = await _db.searchLeads(q);
    if (_filterStatus == 'All') {
      _leads = raw;
    } else {
      _leads = raw.where((l) => l.status == _filterStatus).toList();
    }
    _setLoading(false);
    notifyListeners();
  }

  // /// Export the currently visible leads (respecting current filter/search) to JSON and open it
  // Future<void> exportJsonAndOpen() async {
  //   final path = await ExportService.exportLeadsToJson(_leads);
  //   // open file using open_file package
  //   await OpenFile.open(path);
  // }

  Future<String> exportJson() async {
    return await ExportService.exportLeadsToJson(_leads);
  }

  void _setLoading(bool v) {
    _loading = v;
    notifyListeners();
  }
}

