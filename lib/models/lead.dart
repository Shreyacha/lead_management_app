// lib/models/lead.dart
class LeadModel {
  int? id;
  String name;
  String contact;
  String? notes;
  String status; // New, Contacted, Converted, Lost
  DateTime createdAt;

  LeadModel({
    this.id,
    required this.name,
    required this.contact,
    this.notes,
    this.status = 'New',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory LeadModel.fromMap(Map<String, dynamic> map) => LeadModel(
    id: map['id'] as int?,
    name: map['name'] as String,
    contact: map['contact'] as String,
    notes: map['notes'] as String?,
    status: map['status'] as String,
    createdAt: DateTime.parse(map['createdAt'] as String),
  );

  Map<String, dynamic> toMap() {
    final m = <String, dynamic>{
      'name': name,
      'contact': contact,
      'notes': notes,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
    };
    if (id != null) m['id'] = id;
    return m;
  }

  LeadModel copyWith({
    int? id,
    String? name,
    String? contact,
    String? notes,
    String? status,
    DateTime? createdAt,
  }) {
    return LeadModel(
      id: id ?? this.id,
      name: name ?? this.name,
      contact: contact ?? this.contact,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
