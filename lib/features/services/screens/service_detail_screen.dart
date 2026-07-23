import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/service_model.dart';

class ServiceDetailScreen extends StatelessWidget {
  final Service service;
  const ServiceDetailScreen({super.key, required this.service});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Service Detail'),
        backgroundColor: theme.colorScheme.surface,
        foregroundColor: theme.colorScheme.onSurface,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
            if (service.imageUrls.isNotEmpty)
              _buildInfoCard(
                context,
                title: 'Images (tap to view full screen)',
                children: [
                  SizedBox(
                    height: 150,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: service.imageUrls.length,
                      itemBuilder: (ctx, i) => GestureDetector(
                        onTap: () => _showFullScreenImage(context, service.imageUrls[i]),
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              service.imageUrls[i],
                              width: 150,
                              fit: BoxFit.cover,
                              loadingBuilder: (context, child, loadingProgress) {
                                if (loadingProgress == null) return child;
                                return Container(
                                  width: 150,
                                  height: 150,
                                  color: Colors.grey[300],
                                  child: const Center(child: CircularProgressIndicator()),
                                );
                              },
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  width: 150,
                                  height: 150,
                                  color: Colors.grey[300],
                                  child: const Icon(Icons.broken_image, color: Colors.grey),
                                );
                              },
                            ),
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
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Print bill feature coming soon!')),
          );
        },
        icon: const Icon(Icons.print),
        label: const Text('Print Bill'),
      ),
    );
  }

  void _showFullScreenImage(BuildContext context, String imageUrl) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => FullScreenImageViewer(imageUrl: imageUrl),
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

// ----- Full‑screen image viewer with Close and Save (download to device) -----
class FullScreenImageViewer extends StatefulWidget {
  final String imageUrl;
  const FullScreenImageViewer({super.key, required this.imageUrl});

  @override
  State<FullScreenImageViewer> createState() => _FullScreenImageViewerState();
}

class _FullScreenImageViewerState extends State<FullScreenImageViewer> {
  bool _isSaving = false;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: EdgeInsets.zero,
      backgroundColor: Colors.transparent,
      child: Container(
        color: Colors.black,
        child: Stack(
          children: [
            Center(
              child: InteractiveViewer(
                panEnabled: true,
                scaleEnabled: true,
                minScale: 0.5,
                maxScale: 4.0,
                child: Image.network(
                  widget.imageUrl,
                  fit: BoxFit.contain,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return const Center(child: CircularProgressIndicator());
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(Icons.error, color: Colors.white, size: 64);
                  },
                ),
              ),
            ),
            // Close button (top‑right)
            Positioned(
              top: 40,
              right: 16,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 32),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            // Save button (bottom‑right)
            Positioned(
              bottom: 40,
              right: 16,
              child: FloatingActionButton.extended(
                onPressed: _isSaving ? null : () => _saveImageToGallery(context),
                icon: _isSaving
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.save_alt),
                label: _isSaving ? const Text('Saving...') : const Text('Save'),
                backgroundColor: Colors.blue,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveImageToGallery(BuildContext context) async {
    setState(() => _isSaving = true);

    try {
      // 1. Request storage permission (Android)
      if (Platform.isAndroid) {
        final status = await Permission.storage.request();
        if (!status.isGranted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Storage permission denied. Cannot save image.')),
          );
          setState(() => _isSaving = false);
          return;
        }
      }

      // 2. Download the image bytes
      final response = await Dio().get(
        widget.imageUrl,
        options: Options(responseType: ResponseType.bytes),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to download image');
      }

      // 3. Get the external storage directory (or app's documents if external not available)
      Directory? dir;
      if (Platform.isAndroid) {
        dir = await getExternalStorageDirectory(); // typically /storage/emulated/0/Android/data/...
        // For user-accessible downloads, we need to use a different path – we'll use the app's files dir.
      }
      // Use app's document directory (accessible via file manager on Android 11+ if using scoped storage)
      final appDir = await getApplicationDocumentsDirectory();
      final fileName = 'service_image_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final savedFile = File('${appDir.path}/$fileName');
      await savedFile.writeAsBytes(response.data as List<int>);

      // 4. Show success
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Image saved to ${savedFile.path}')),
      );
    } catch (e) {
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }
}