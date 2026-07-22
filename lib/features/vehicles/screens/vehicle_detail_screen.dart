import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/widgets/service_list_widget.dart';
import '../../services/screens/add_service_screen.dart';
import '../models/vehicle_model.dart';
import '../providers/vehicle_provider.dart';

class VehicleDetailScreen extends ConsumerStatefulWidget {
  final Vehicle vehicle;
  const VehicleDetailScreen({super.key, required this.vehicle});

  @override
  ConsumerState<VehicleDetailScreen> createState() => _VehicleDetailScreenState();
}

class _VehicleDetailScreenState extends ConsumerState<VehicleDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      setState(() {}); // rebuild FAB when tab changes
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final customerAsync = ref.watch(customerByIdProvider(widget.vehicle.customerId));

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.vehicle.carNumber),
        elevation: 0,
        backgroundColor: theme.colorScheme.surface,
        foregroundColor: theme.colorScheme.onSurface,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.info), text: 'Details'),
            Tab(icon: Icon(Icons.history), text: 'Services'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildDetailsTab(context, customerAsync),
          ServiceListWidget(vehicleId: widget.vehicle.id),
        ],
      ),
      floatingActionButton: _tabController.index == 1
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddServiceScreen(vehicleId: widget.vehicle.id),
                  ),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text('Add Service'),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Widget _buildDetailsTab(BuildContext context, AsyncValue<Map<String, dynamic>?> customerAsync) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoCard(
            context,
            title: 'Vehicle Details',
            children: [
              _buildInfoRow(Icons.confirmation_number, 'Car Number', widget.vehicle.carNumber),
              _buildInfoRow(Icons.build, 'Make', widget.vehicle.make ?? 'N/A'),
              _buildInfoRow(Icons.model_training, 'Model', widget.vehicle.model ?? 'N/A'),
              _buildInfoRow(Icons.calendar_today, 'Year', widget.vehicle.year?.toString() ?? 'N/A'),
            ],
          ),
          const SizedBox(height: 16),
          customerAsync.when(
            data: (customer) {
              if (customer == null || customer.isEmpty) {
                return _buildInfoCard(
                  context,
                  title: 'Customer Details',
                  children: const [Text('No customer linked to this vehicle.')],
                );
              }
              return _buildInfoCard(
                context,
                title: 'Customer Details',
                children: [
                  _buildInfoRow(Icons.person, 'Owner Name', customer['name'] ?? 'N/A'),
                  _buildInfoRow(Icons.phone, 'Phone', customer['phone'] ?? 'N/A'),
                  _buildInfoRow(Icons.location_on, 'Address', customer['address'] ?? 'Not provided'),
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, stack) => _buildInfoCard(
              context,
              title: 'Customer Details',
              children: [Text('Could not load customer data: $err', style: TextStyle(color: Colors.red))],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context, {required String title, required List<Widget> children}) {
    final theme = Theme.of(context);
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}