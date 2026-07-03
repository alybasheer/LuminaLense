import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:LuminaLense/viewmodels/auth_viewmodel.dart';
import 'package:LuminaLense/viewmodels/extract_viewmodel.dart';

class ExtractsScreen extends StatefulWidget {
  const ExtractsScreen({super.key});
  @override
  State<ExtractsScreen> createState() => _ExtractsScreenState();
}

class _ExtractsScreenState extends State<ExtractsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = context.read<AuthViewModel>().currentUser?.id;
      if (userId != null) context.read<ExtractViewModel>().getUserExtracts(userId: userId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FF),
      appBar: AppBar(
        title: const Text('Extracts', style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF1a1a2e))),
        backgroundColor: Colors.transparent, elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF1a1a2e)),
        actions: [
          Consumer<ExtractViewModel>(
            builder: (_, vm, __) => vm.extracts.isNotEmpty
              ? TextButton(
                  onPressed: () { for (var e in vm.extracts) vm.deleteExtract(extractId: e.id); },
                  child: const Text('Clear all', style: TextStyle(color: Colors.red, fontSize: 13)))
              : const SizedBox(),
          ),
        ],
      ),
      body: Consumer<ExtractViewModel>(
        builder: (context, vm, _) {
          if (vm.isLoading) return const Center(child: CircularProgressIndicator(color: Color(0xFF4f8ef7)));
          if (vm.extracts.isEmpty) return _emptyState();
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: vm.extracts.length,
            itemBuilder: (context, index) {
              final extract = vm.extracts[index];
              final isCompleted = extract.status == 'completed';
              final ts = extract.createdAt;
              return Dismissible(
                key: Key(extract.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 20),
                  decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(16)),
                  child: const Icon(Icons.delete_rounded, color: Colors.red),
                ),
                onDismissed: (_) { vm.deleteExtract(extractId: extract.id); },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: Colors.white, borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.withOpacity(0.08)),
                  ),
                  child: Column(children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: isCompleted ? Colors.green.withOpacity(0.05) : Colors.orange.withOpacity(0.05),
                        borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16)),
                      ),
                      child: Row(children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isCompleted ? Colors.green.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10)),
                          child: Icon(isCompleted ? Icons.check_circle_rounded : Icons.pending_rounded,
                            color: isCompleted ? Colors.green : Colors.orange, size: 18),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Text(extract.title,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Color(0xFF1a1a2e)),
                          maxLines: 1, overflow: TextOverflow.ellipsis)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: isCompleted ? Colors.green.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20)),
                          child: Text(isCompleted ? 'Complete' : 'Pending',
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600,
                              color: isCompleted ? Colors.green : Colors.orange)),
                        ),
                      ]),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(
                          (extract.content is Map && (extract.content as Map).containsKey('text'))
                            ? (extract.content as Map)['text'].toString()
                            : extract.content.toString(),
                          maxLines: 2, overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade600, height: 1.5)),
                        const SizedBox(height: 8),
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Text('${ts.day}/${ts.month}/${ts.year}',
                            style: TextStyle(fontSize: 11, color: Colors.grey.shade400)),
                          if (!isCompleted)
                            GestureDetector(
                              onTap: () { vm.completeExtract(extractId: extract.id); },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(color: const Color(0xFF4f8ef7).withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                                child: const Text('Mark Complete', style: TextStyle(fontSize: 11, color: Color(0xFF4f8ef7), fontWeight: FontWeight.w600)),
                              ),
                            ),
                        ]),
                      ]),
                    ),
                  ]),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _emptyState() => Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    Container(width: 80, height: 80, decoration: BoxDecoration(color: const Color(0xFF7c5cbf).withOpacity(0.08), shape: BoxShape.circle),
      child: const Icon(Icons.image_search_rounded, size: 40, color: Color(0xFF7c5cbf))),
    const SizedBox(height: 16),
    const Text('No extracts yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Color(0xFF1a1a2e))),
    const SizedBox(height: 8),
    Text('Capture text to create extracts', style: TextStyle(fontSize: 13, color: Colors.grey.shade400)),
  ]));
}
