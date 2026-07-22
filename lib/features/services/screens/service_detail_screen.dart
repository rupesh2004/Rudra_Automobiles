import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/service_model.dart';

class ServiceDetailScreen extends StatelessWidget {
  final Service service;
  const ServiceDetailScreen({super.key, required this.service});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Service Detail'),
        backgroundColor: theme.colorScheme.surface,
        foregroundColor: theme.colorScheme.onSurface,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Service details
            _buildInfoCard(
              context,
              title: 'Service Information',
              children: [
                _buildInfoRow('Date Arrival', DateFormat('dd/MM/yyyy').format(service.dateArrival)),
                _buildInfoRow('Date Departure', service.dateDeparture != null
                    ? DateFormat('dd/MM/yyyy').format(service.dateDeparture!)
                    : 'N/A'),
                _buildInfoRow('Work Done', service.workDone),
                _buildInfoRow('Labour Charges', '₹${service.labourCharges.toStringAsFixed(2)}'),
                _buildInfoRow('Total', '₹${service.total.toStringAsFixed(2)}'),
                if (service.remarks != null && service.remarks!.isNotEmpty)
                  _buildInfoRow('Remarks', service.remarks!),
              ],
            ),
            const SizedBox(height: 16),
            // Parts
            if (service.parts.isNotEmpty)
              _buildInfoCard(
                context,
                title: 'Parts Used',
                children: service.parts.map((p) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('${p.name} × ${p.quantity}'),
                        Text('₹${(p.price * p.quantity).toStringAsFixed(2)}'),
                      ],
                    ),
                  );
                }).toList(),
              ),
            const SizedBox(height: 16),
            // Images
            if (service.imageUrls.isNotEmpty)
              _buildInfoCard(
                context,
                title: 'Images',
                children: [
                  SizedBox(
                    height: 150,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: service.imageUrls.length,
                      itemBuilder: (ctx, i) => Padding(
                        padding: const EdgeInsets.all(4),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            service.imageUrls[i],
                            width: 150,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Print bill – we'll implement in a later phase
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Print bill feature coming soon!')),
          );
        },
        icon: const Icon(Icons.print),
        label: const Text('Print Bill'),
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

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: TextStyle(fontSize: 14, color: Colors.grey[600])),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }
}