import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:LuminaLense/viewmodels/auth_viewmodel.dart';
import 'package:LuminaLense/viewmodels/history_viewmodel.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = context.read<AuthViewModel>().currentUser?.id;
      if (userId != null) context.read<HistoryViewModel>().getHistory(userId: userId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FF),
      appBar: AppBar(
        title: const Text('History', style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF1a1a2e))),
        backgroundColor: Colors.transparent, elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF1a1a2e)),
        actions: [
          Consumer<HistoryViewModel>(
            builder: (_, vm, __) => vm.history.isNotEmpty
              ? TextButton(
                  onPressed: () => _showClearDialog(context, vm),
                  child: const Text('Clear all', style: TextStyle(color: Colors.red, fontSize: 13)))
              : const SizedBox(),
          ),
        ],
      ),
      body: Consumer<HistoryViewModel>(
        builder: (context, vm, _) {
          if (vm.isLoading) return const Center(child: CircularProgressIndicator(color: Color(0xFF4f8ef7)));
          if (vm.history.isEmpty) return _emptyState();
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: vm.history.length,
            itemBuilder: (context, index) {
              final entry = vm.history[index];
              final ts = entry.createdAt;
              return Dismissible(
                key: Key(entry.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 20),
                  decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(16)),
                  child: const Icon(Icons.delete_rounded, color: Colors.red),
                ),
                onDismissed: (_) {
                  vm.deleteHistoryEntry(id: entry.id);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Deleted')));
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: Colors.white, borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.withOpacity(0.08)),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    leading: Container(
                      width: 42, height: 42,
                      decoration: BoxDecoration(color: const Color(0xFF4f8ef7).withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                      child: Icon(_getIcon(entry.action), color: const Color(0xFF4f8ef7), size: 20),
                    ),
                    title: Text(entry.action.toUpperCase(),
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Color(0xFF1a1a2e))),
                    subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const SizedBox(height: 4),
                      Text(entry.data.toString(), maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                      const SizedBox(height: 4),
                      Text('${ts.day}/${ts.month}/${ts.year} at ${ts.hour}:${ts.minute.toString().padLeft(2,'0')}',
                        style: TextStyle(fontSize: 11, color: Colors.grey.shade400)),
                    ]),
                    trailing: Icon(Icons.chevron_right_rounded, color: Colors.grey.shade300),
                    onTap: () => _showDetail(context, entry),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _emptyState() => Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    Container(width: 80, height: 80, decoration: BoxDecoration(color: const Color(0xFF4f8ef7).withOpacity(0.08), shape: BoxShape.circle),
      child: const Icon(Icons.history_rounded, size: 40, color: Color(0xFF4f8ef7))),
    const SizedBox(height: 16),
    const Text('No history yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Color(0xFF1a1a2e))),
    const SizedBox(height: 8),
    Text('Your translations will appear here', style: TextStyle(fontSize: 13, color: Colors.grey.shade400)),
  ]));

  IconData _getIcon(String action) {
    switch (action.toLowerCase()) {
      case 'translate': return Icons.translate_rounded;
      case 'extract': return Icons.image_search_rounded;
      default: return Icons.history_rounded;
    }
  }

  void _showDetail(BuildContext context, dynamic entry) {
    showDialog(context: context, builder: (context) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(entry.action.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w700)),
      content: SingleChildScrollView(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        Text('Data:', style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: 8),
        Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(10)),
          child: Text(entry.data is Map ? (entry.data as Map).toString() : entry.data.toString(), style: const TextStyle(fontSize: 13))),
        const SizedBox(height: 12),
        Text('Time: ${entry.createdAt}', style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
      ])),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
    ));
  }

  void _showClearDialog(BuildContext context, HistoryViewModel vm) {
    showDialog(context: context, builder: (context) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Clear History', style: TextStyle(fontWeight: FontWeight.w700)),
      content: const Text('Are you sure you want to clear all history?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        TextButton(onPressed: () {
          final userId = context.read<AuthViewModel>().currentUser?.id;
          if (userId != null) vm.clearHistory(userId: userId);
          Navigator.pop(context);
        }, child: const Text('Clear', style: TextStyle(color: Colors.red))),
      ],
    ));
  }
}
