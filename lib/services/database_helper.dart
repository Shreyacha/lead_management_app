// lib/services/database_helper.dart
import 'dart:async';
import 'package:mini_lead_manager/models/lead.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();
  static Database? _db;
  DatabaseHelper._privateConstructor();

  Future<Database> get database async => _db ??= await _initDB();

  Future<Database> _initDB() async {
    final dir = await getApplicationDocumentsDirectory();
    final path = join(dir.path, 'leads.db');
    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  FutureOr<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE leads(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        contact TEXT NOT NULL,
        notes TEXT,
        status TEXT NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');
  }

  Future<int> insertLead(LeadModel lead) async {
    final db = await database;
    return await db.insert('leads', lead.toMap());
  }

  Future<List<LeadModel>> getAllLeads() async {
    final db = await database;
    final maps = await db.query('leads', orderBy: 'createdAt DESC');
    return maps.map((m) => LeadModel.fromMap(m)).toList();
  }

  Future<int> updateLead(LeadModel lead) async {
    final db = await database;
    return await db.update('leads', lead.toMap(), where: 'id = ?', whereArgs: [lead.id]);
  }

  Future<int> deleteLead(int id) async {
    final db = await database;
    return await db.delete('leads', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<LeadModel>> getLeadsByStatus(String status) async {
    if (status == 'All') return getAllLeads();
    final db = await database;
    final maps = await db.query(
      'leads',
      where: 'status = ?',
      whereArgs: [status],
      orderBy: 'createdAt DESC',
    );
    return maps.map((m) => LeadModel.fromMap(m)).toList();
  }

  Future<List<LeadModel>> searchLeads(String q) async {
    final db = await database;
    final maps = await db.query(
      'leads',
      where: 'name LIKE ? OR contact LIKE ?',
      whereArgs: ['%$q%', '%$q%'],
      orderBy: 'createdAt DESC',
    );
    return maps.map((m) => LeadModel.fromMap(m)).toList();
  }


  Future<LeadModel?> getLeadById(int id) async {
    final db = await database;
    final maps = await db.query(
      'leads',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return LeadModel.fromMap(maps.first);
  }
}
