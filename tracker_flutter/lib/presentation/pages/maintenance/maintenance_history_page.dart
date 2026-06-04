import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../providers/providers.dart';

class MaintenanceHistoryPage extends ConsumerStatefulWidget {
  final String vehicleId;
  const MaintenanceHistoryPage({super.key, required this.vehicleId});

  @override
  ConsumerState<MaintenanceHistoryPage> createState() => _MaintenanceHistoryPageState();
}

class _MaintenanceHistoryPageState extends ConsumerState<MaintenanceHistoryPage> {
  DateTime? _startDate;
  DateTime? _endDate;
  final _df = DateFormat('dd/MM/yyyy', 'fr_MA');
  final _fmt = NumberFormat('#,##0.00', 'fr_MA');

  @override
  Widget build(BuildContext context) {
    final maintenanceAsync = ref.watch(maintenanceRepositoryProvider).getMaintenanceEntries(widget.vehicleId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('HISTORIQUE'),
        actions: [
          IconButton(
            icon: const Icon(Icons.date_range_rounded, color: Color(0xFF0D47A1)),
            onPressed: () async {
              final range = await showDateRangePicker(
                context: context,
                firstDate: DateTime(2020),
                lastDate: DateTime.now(),
              );
              if (range != null) {
                setState(() {
                  _startDate = range.start;
                  _endDate = range.end;
                });
              }
            },
          ),
          if (_startDate != null)
            IconButton(
              icon: const Icon(Icons.clear_rounded, color: Colors.redAccent),
              onPressed: () => setState(() {
                _startDate = null;
                _endDate = null;
              }),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: StreamBuilder(
        stream: maintenanceAsync,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Erreur: ${snapshot.error}'));
          }

          var entries = snapshot.data ?? [];
          
          if (_startDate != null && _endDate != null) {
            entries = entries.where((e) => 
              e.date.isAfter(_startDate!) && e.date.isBefore(_endDate!.add(const Duration(days: 1)))
            ).toList();
          }

          if (entries.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history_rounded, size: 64, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  Text('Aucun historique trouvé', style: TextStyle(color: Colors.grey[500])),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: entries.length,
            itemBuilder: (context, index) {
              final entry = entries[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: Colors.teal.shade50, borderRadius: BorderRadius.circular(16)),
                        child: Icon(Icons.build_circle_rounded, color: Colors.teal.shade700),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(entry.categoryName, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                                Text('${_fmt.format(entry.amount)} MAD', style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.teal)),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(_df.format(entry.date), style: TextStyle(color: Colors.grey[500], fontSize: 12, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 12),
                            Text(entry.description, style: TextStyle(color: Colors.grey[700], fontSize: 14)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
