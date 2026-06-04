import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../providers/providers.dart';
import '../../../data/models/vehicle_model.dart';
import '../../../data/models/fuel_entry_model.dart';

class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});
  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  final _fmt = NumberFormat('#,##0.00', 'fr_MA');

  @override
  Widget build(BuildContext context) {
    final vehicles = ref.watch(vehiclesProvider);
    final stats = ref.watch(dashboardStatsProvider);
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('TABLEAU DE BORD'),
        actions: [
          IconButton(
            icon: const Icon(Icons.directions_car_rounded, color: Color(0xFF0D47A1)),
            onPressed: () => context.go('/vehicles'),
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
            onPressed: () async => await FirebaseAuth.instance.signOut(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(dashboardStatsProvider),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Bonjour, ${user?.email?.split('@').first ?? 'Conducteur'} 👋',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF1A237E)),
            ),
            const SizedBox(height: 4),
            Text(
              'Voici le résumé de vos activités',
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
            const SizedBox(height: 24),

            stats.when(
              loading: () => const Center(child: Padding(
                padding: EdgeInsets.all(40),
                child: CircularProgressIndicator(),
              )),
              error: (e, _) => Text('Erreur: $e'),
              data: (s) => Column(
                children: [
                  _MainStatCard(
                    label: 'Dépenses Totales',
                    value: '${_fmt.format(s.total)} MAD',
                    color: const Color(0xFF1A237E),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _SmallStatCard(
                        label: 'Carburant',
                        value: '${_fmt.format(s.totalFuel)}',
                        icon: Icons.local_gas_station_rounded,
                        color: Colors.orange[700]!,
                      ),
                      const SizedBox(width: 16),
                      _SmallStatCard(
                        label: 'Maintenance',
                        value: '${_fmt.format(s.totalMaintenance)}',
                        icon: Icons.build_circle_rounded,
                        color: Colors.teal[700]!,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  if (s.total > 0) ...[
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Répartition des Dépenses', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(height: 24),
                          SizedBox(
                            height: 180,
                            child: PieChart(
                              PieChartData(
                                sections: [
                                  PieChartSectionData(
                                    value: s.totalFuel,
                                    title: '${s.fuelPercent.toStringAsFixed(0)}%',
                                    color: Colors.orange[400],
                                    radius: 60,
                                    titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                  ),
                                  PieChartSectionData(
                                    value: s.totalMaintenance,
                                    title: '${s.maintenancePercent.toStringAsFixed(0)}%',
                                    color: Colors.teal[400],
                                    radius: 60,
                                    titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                  ),
                                ],
                                sectionsSpace: 2,
                                centerSpaceRadius: 40,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _Legend(color: Colors.orange[400]!, label: 'Gasoil'),
                              const SizedBox(width: 24),
                              _Legend(color: Colors.teal[400]!, label: 'Entretien'),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ],
              ),
            ),

            const Text('VÉHICULES RÉCENTS', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.2, fontSize: 13, color: Colors.grey)),
            const SizedBox(height: 12),
            vehicles.when(
              loading: () => const LinearProgressIndicator(),
              error: (e, _) => Text('Erreur: $e'),
              data: (list) => list.isEmpty
                  ? _EmptyVehicles()
                  : Column(
                      children: list.take(3).map((v) => _VehicleCard(vehicle: v)).toList(),
                    ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class _MainStatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MainStatCard({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: color.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 14)),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}

class _SmallStatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _SmallStatCard({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade100),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 12),
            Text(value, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: color)),
            Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;
  const _Legend({required this.color, required this.label});
  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
      const SizedBox(width: 8),
      Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
    ]);
  }
}

class _VehicleCard extends StatelessWidget {
  final VehicleModel vehicle;
  const _VehicleCard({required this.vehicle});
  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: Colors.grey.shade100)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: const Color(0xFF0D47A1).withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
          child: const Icon(Icons.directions_car_rounded, color: Color(0xFF0D47A1)),
        ),
        title: Text('${vehicle.brand} ${vehicle.model}', style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(vehicle.licensePlate),
        trailing: PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert_rounded),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          onSelected: (val) {
            if (val == 'fuel') {
              context.push('/fuel/add?vehicleId=${vehicle.id}');
            } else if (val == 'maintenance') {
              context.push('/maintenance/add?vehicleId=${vehicle.id}');
            } else if (val == 'history') {
              context.push('/maintenance/history?vehicleId=${vehicle.id}');
            }
          },
          itemBuilder: (_) => [
            const PopupMenuItem(
              value: 'fuel',
              child: ListTile(
                leading: Icon(Icons.local_gas_station_rounded, color: Colors.orange),
                title: Text('Ajouter Plein', style: TextStyle(fontSize: 14)),
                contentPadding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
              ),
            ),
            const PopupMenuItem(
              value: 'maintenance',
              child: ListTile(
                leading: Icon(Icons.build_circle_rounded, color: Colors.teal),
                title: Text('Maintenance', style: TextStyle(fontSize: 14)),
                contentPadding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
              ),
            ),
            const PopupMenuItem(
              value: 'history',
              child: ListTile(
                leading: Icon(Icons.history_rounded, color: Colors.blue),
                title: Text('Historique', style: TextStyle(fontSize: 14)),
                contentPadding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyVehicles extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
      child: Column(
        children: [
          Icon(Icons.directions_car_filled_outlined, size: 48, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text('Aucun véhicule', style: TextStyle(color: Colors.grey[600])),
          const SizedBox(height: 16),
          TextButton(onPressed: () => context.push('/vehicles/add'), child: const Text('Ajouter maintenant')),
        ],
      ),
    );
  }
}
