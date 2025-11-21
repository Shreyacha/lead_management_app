// lib/widgets/lead_tile.dart
import 'package:flutter/material.dart';
import '/models/lead.dart';

class LeadTile extends StatelessWidget {
  final LeadModel lead;
  const LeadTile({Key? key, required this.lead}) : super(key: key);

  Color _statusColor(BuildContext context) {
    switch (lead.status) {
      case 'Contacted':
        return Colors.orange;
      case 'Converted':
        return Colors.green;
      case 'Lost':
        return Colors.red;
      default:
        return Theme.of(context).colorScheme.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(context);
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: color.withOpacity(0.15),
        child: Text(lead.name.isNotEmpty ? lead.name[0].toUpperCase() : '?', style: TextStyle(color: color)),
      ),
      title: Text(lead.name, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(lead.contact),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(lead.status, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
