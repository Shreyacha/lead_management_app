// lib/screens/lead_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '/models/lead.dart';
import 'package:provider/provider.dart';
import '/providers/lead_provider.dart';
import '/screens/add_edit_lead_screen.dart';

class LeadDetailScreen extends StatefulWidget {
  final LeadModel lead;
  const LeadDetailScreen({Key? key, required this.lead}) : super(key: key);

  @override
  State<LeadDetailScreen> createState() => _LeadDetailScreenState();
}

class _LeadDetailScreenState extends State<LeadDetailScreen> {
  LeadModel? liveLead;

  @override
  void initState() {
    super.initState();
    liveLead = widget.lead;
    // fetch fresh copy from DB to ensure we show latest
    _refresh();
  }

  Future<void> _refresh() async {
    final provider = Provider.of<LeadProvider>(context, listen: false);
    final latest = await provider.getById(widget.lead.id!);
    if (latest != null) {
      setState(() => liveLead = latest);
    }
  }

  Color _statusColor(String status, BuildContext context) {
    switch (status) {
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
    final df = DateFormat.yMMMd().add_jm();
    // If liveLead is null (deleted) show fallback
    if (liveLead == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Lead Details')),
        body: const Center(child: Text('Lead not found')),
      );
    }

    final status = liveLead!.status;
    final color = _statusColor(status, context);

    return Scaffold(
      appBar: AppBar(title: const Text('Lead Details'), actions: [
        IconButton(
          icon: const Icon(Icons.edit),
          onPressed: () async {
            // open edit screen, then refresh when popped
            await Navigator.of(context).push(MaterialPageRoute(builder: (_) => AddEditLeadScreen(lead: liveLead)));
            await _refresh();
          },
        ),
        IconButton(
          icon: const Icon(Icons.delete,color: Colors.red,),
          onPressed: () async {
            final ok = await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('Delete lead?'),
                content: const Text('This cannot be undone.'),
                actions: [
                  TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
                  TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Delete')),
                ],
              ),
            );
            if (ok == true) {
              await Provider.of<LeadProvider>(context, listen: false).deleteLead(liveLead!.id!);
              if (Navigator.of(context).canPop()) Navigator.of(context).pop();
            }
          },
        )
      ]),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          ListTile(
            leading: CircleAvatar(
              radius: 28,
              backgroundColor: color.withOpacity(0.14),
              child: Text(liveLead!.name.isNotEmpty ? liveLead!.name[0].toUpperCase() : '?', style: TextStyle(color: color, fontSize: 22)),
            ),
            title: Text(liveLead!.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            subtitle: Text(liveLead!.contact),
          ),
          const SizedBox(height: 12),
          Row(children: [
            const Text('Status:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(width: 8),
            // status chip with dynamic color
            Chip(
              label: Text(liveLead!.status),
              backgroundColor: color.withOpacity(0.12),
              labelStyle: TextStyle(color: color, fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            PopupMenuButton<String>(
              onSelected: (s) async {
                await Provider.of<LeadProvider>(context, listen: false).setStatus(liveLead!, s);
                await _refresh(); // refresh local lead after update
              },
              itemBuilder: (_) => Provider.of<LeadProvider>(context, listen: false)
                  .statusOptions
                  .where((s) => s != 'All') // do not show 'All'
                  .map((s) => PopupMenuItem(value: s, child: Text(s)))
                  .toList(),
              child: const Icon(Icons.more_vert),
            ),
          ]),
          const SizedBox(height: 12),
          Align(alignment: Alignment.centerLeft, child: const Text('Notes:', style: TextStyle(fontWeight: FontWeight.bold))),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(12),
            width: double.infinity,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.grey.shade300)),
            child: Text(liveLead!.notes ?? 'No notes added.'),
          ),
          const Spacer(),
          Align(alignment: Alignment.centerLeft, child: Text('Created: ${df.format(liveLead!.createdAt)}')),
        ]),
      ),
    );
  }
}
