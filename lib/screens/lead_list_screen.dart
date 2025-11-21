// lib/screens/lead_list_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '/providers/lead_provider.dart';
import 'package:mini_lead_manager/screens/add_edit_lead_screen.dart';
import 'package:mini_lead_manager/screens/lead_detail_screen.dart';
import 'package:mini_lead_manager/widgets/lead_tile.dart';
import 'package:lottie/lottie.dart';

class LeadListScreen extends StatefulWidget {
  const LeadListScreen({Key? key}) : super(key: key);

  @override
  State<LeadListScreen> createState() => _LeadListScreenState();
}

class _LeadListScreenState extends State<LeadListScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  final List<String> _statuses = ['All', 'New', 'Contacted', 'Converted', 'Lost'];

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<LeadProvider>(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lead Manager'),
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            tooltip: 'Export JSON',
            onPressed: () async {
              try {
                final path = await provider.exportJson();
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Exported: $path')));
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Export failed: $e')));
              }
            },
          ),
          IconButton(
            icon: Icon(provider.isDark ? Icons.dark_mode : Icons.light_mode),
            onPressed: () => provider.toggleTheme(),
            tooltip: 'Toggle theme',
          ),
          PopupMenuButton<String>(
            onSelected: (s) => provider.filterByStatus(s),
            itemBuilder: (_) => _statuses.map((s) => PopupMenuItem(value: s, child: Text(s))).toList(),
            icon: const Icon(Icons.filter_list),
            tooltip: 'Filter',
          ),
        ],
      ),
      body: Column(
        children: [
          _buildHeader(),
          _buildSearch(),
          _buildChips(provider),
          const SizedBox(height: 8),
          Expanded(
            child: provider.loading
                ? const Center(child: CircularProgressIndicator())
                : _buildList(provider),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final added = await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AddEditLeadScreen()));
          if (added == true) {
            // show success animation in bottom sheet
            showModalBottomSheet(
              context: context,
              backgroundColor: Colors.transparent,
              builder: (_) => Container(
                padding: const EdgeInsets.all(20),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Lottie.asset('assets/lottie/success.json', width: 140, repeat: false),
                  const SizedBox(height: 8),
                  const Text('Lead added', style: TextStyle(fontWeight: FontWeight.bold)),
                ]),
              ),
            );
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: Row(children: [
        ClipOval(
          child: Image.asset(
            'assets/images/logo.png',
            width: 40,
            height: 40,
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(width: 12),
        const Text('Leads', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      ]),
    );
  }

  Widget _buildSearch() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: TextField(
        controller: _searchCtrl,
        decoration: InputDecoration(
          hintText: 'Search by name or contact',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: IconButton(
            icon: const Icon(Icons.clear),
            onPressed: () {
              _searchCtrl.clear();
              Provider.of<LeadProvider>(context, listen: false).loadLeads();
            },
          ),
          border: const OutlineInputBorder(),
        ),
        onChanged: (v) => Provider.of<LeadProvider>(context, listen: false).search(v),
      ),
    );
  }

  Widget _buildChips(LeadProvider provider) {
    return SizedBox(
      child: Container(
        margin: const EdgeInsets.only(top: 10),
        height: 46,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          children: _statuses.map((s) {
            final selected = s == provider.filterStatus;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(s),
                selected: selected,
                onSelected: (_) => provider.filterByStatus(s),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildList(LeadProvider provider) {
    final leads = provider.leads;
    if (leads.isEmpty) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ClipOval(
            child: Image.asset(
              'assets/images/logo.png',
              width: 120,
              height: 120,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 12),
          const Text('No leads yet.\nTap + to add a lead.', textAlign: TextAlign.center),
        ]),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: leads.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (ctx, i) {
        final lead = leads[i];
        return InkWell(
          onTap: () async {
            await Navigator.of(context).push(MaterialPageRoute(builder: (_) => LeadDetailScreen(lead: lead)));
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            child: LeadTile(lead: lead),
          ),
        );
      },
    );
  }
}
