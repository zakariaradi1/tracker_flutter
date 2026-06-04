import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/providers.dart';

class VehiclesListPage extends ConsumerWidget {
  const VehiclesListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vehiclesAsync = ref.watch(vehiclesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Véhicules'),
      ),
      body: vehiclesAsync.when(
        data: (vehicles) => vehicles.isEmpty
            ? Center(
                child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.directions_car_outlined, size: 64, color: Colors.grey),
                          const SizedBox(height: 16),
                          const Text('Aucun véhicule enregistré'),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () => context.push('/vehicles/add'),
                            style: ElevatedButton.styleFrom(minimumSize: const Size(200, 50)),
                            child: const Text('Ajouter un véhicule'),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: vehicles.length,
                      itemBuilder: (context, index) {

                  final vehicle = vehicles[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: const CircleAvatar(
                        child: Icon(Icons.directions_car),
                      ),
                      title: Text('${vehicle.brand} ${vehicle.model}'),
                      subtitle: Text('${vehicle.licensePlate} • ${vehicle.year}'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        // Action possible : Voir détails ou éditer
                      },
                    ),
                  );
                },
              ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Erreur: $e')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/vehicles/add'),
        child: const Icon(Icons.add),
      ),
    );
  }
}
