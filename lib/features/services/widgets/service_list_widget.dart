import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/service_provider.dart';
import '../screens/service_detail_screen.dart';

class ServiceListWidget extends ConsumerStatefulWidget {
  final String vehicleId;
  const ServiceListWidget({super.key, required this.vehicleId});

  @override
  ConsumerState<ServiceListWidget> createState() => _ServiceListWidgetState();
}

class _ServiceListWidgetState extends ConsumerState<ServiceListWidget> {
  bool _cleanupTriggered = false;

  @override
  Widget build(BuildContext context) {
    final servicesAsync = ref.watch(serviceListProvider(widget.vehicleId));
    final theme = Theme.of(context);

    // Trigger cleanup ONCE when this widget is first built
    if (!_cleanupTriggered) {
      _cleanupTriggered = true;
      // Fire the cleanup – we don't await it, so it runs in the background
      ref.read(serviceCleanupProvider(widget.vehicleId).future).catchError((e) {
        // Ignore errors – they won't affect the UI
        debugPrint('Cleanup error: $e');
      });
    }

    return servicesAsync.when(
      data: (services) {
        // ----- Filter: keep only services from the last 365 days -----
        final oneYearAgo = DateTime.now().subtract(const Duration(days: 365));
        final filteredServices = services.where((s) {
          final serviceDate = DateTime(s.dateArrival.year, s.dateArrival.month, s.dateArrival.day);
          final cutoff = DateTime(oneYearAgo.year, oneYearAgo.month, oneYearAgo.day);
          return serviceDate.isAfter(cutoff) || serviceDate.isAtSameMomentAs(cutoff);
        }).toList();

        if (filteredServices.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.history, size: 80, color: theme.colorScheme.primary.withValues(alpha: 0.3)),
                const SizedBox(height: 16),
                Text(
                  services.isEmpty
                      ? 'No services recorded yet.'
                      : 'No services from the last year.',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  services.isEmpty
                      ? 'Tap the + button to add a service.'
                      : 'Older services have been automatically deleted.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: filteredServices.length,
          itemBuilder: (context, index) {
            final service = filteredServices[index];
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 6),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.1),
                  child: Text(
                    DateFormat('dd').format(service.dateArrival),
                    style: TextStyle(color: theme.colorScheme.primary),
                  ),
                ),
                title: Text(
                  service.workDone,
                  style: theme.textTheme.titleMedium,
                ),
                subtitle: Text(
                  '₹${service.total.toStringAsFixed(2)}  •  ${DateFormat('dd/MM/yyyy').format(service.dateArrival)}',
                  style: theme.textTheme.bodySmall,
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () => _showDeleteDialog(context, ref, service.id),
                      tooltip: 'Delete this service',
                    ),
                    const Icon(Icons.chevron_right),
                  ],
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ServiceDetailScreen(service: service),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text('Error loading services', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(err.toString(), style: TextStyle(color: Colors.red)),
          ],
        ),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, WidgetRef ref, String serviceId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Service?'),
        content: const Text('This action cannot be undone.'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await ref.read(serviceDeleteProvider.notifier).deleteService(serviceId);
              if (ctx.mounted) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  const SnackBar(content: Text('Service deleted successfully.')),
                );
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}