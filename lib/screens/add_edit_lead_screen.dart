// lib/screens/add_edit_lead_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '/models/lead.dart';
import '/providers/lead_provider.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

class AddEditLeadScreen extends StatefulWidget {
  final LeadModel? lead;
  const AddEditLeadScreen({Key? key, this.lead}) : super(key: key);

  @override
  State<AddEditLeadScreen> createState() => _AddEditLeadScreenState();
}

class _AddEditLeadScreenState extends State<AddEditLeadScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl, _contactCtrl, _notesCtrl;
  final AudioPlayer _audio = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.lead?.name ?? '');
    _contactCtrl = TextEditingController(text: widget.lead?.contact ?? '');
    _notesCtrl = TextEditingController(text: widget.lead?.notes ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _contactCtrl.dispose();
    _notesCtrl.dispose();
    _audio.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    // haptic
    HapticFeedback.mediumImpact();
    // play click sound (silent failure okay)
    try {
      await _audio.play(AssetSource('sounds/click.mp3'));
    } catch (_) {}

    final provider = Provider.of<LeadProvider>(context, listen: false);
    if (widget.lead == null) {
      final lead = LeadModel(
        name: _nameCtrl.text.trim(),
        contact: _contactCtrl.text.trim(),
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      );
      await provider.addLead(lead);
      if (mounted) Navigator.of(context).pop(true);
    } else {
      final updated = widget.lead!.copyWith(
        name: _nameCtrl.text.trim(),
        contact: _contactCtrl.text.trim(),
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      );
      await provider.updateLead(updated);
      if (mounted) Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.lead != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Lead' : 'Add Lead')),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Form(
          key: _formKey,
          child: Container(
            margin: const EdgeInsets.all(5),
            child: Column(children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Name',),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Name required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _contactCtrl,
                decoration: const InputDecoration(labelText: 'Contact (phone/email)',),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Contact required' : null,
              ),
              const SizedBox(height: 12),
              Container(
                margin: const EdgeInsets.all(5),
                child: TextFormField(
                  controller: _notesCtrl,
                  maxLines: 4,
                  decoration: const InputDecoration(labelText: 'Notes (optional)', border: OutlineInputBorder(),),
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _save,
                  child: Text(isEdit ? 'Update' : 'Save'),
                ),
              )
            ]),
          ),
        ),
      ),
    );
  }
}
