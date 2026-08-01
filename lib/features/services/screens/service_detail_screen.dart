  import 'dart:io';
  import 'dart:typed_data'; // for Uint8List
  import 'package:flutter/material.dart';
  import 'package:flutter/services.dart'; // for rootBundle
  import 'package:flutter_riverpod/flutter_riverpod.dart';
  import 'package:intl/intl.dart';
  import 'package:dio/dio.dart';
  import 'package:path_provider/path_provider.dart';
  import 'package:open_file/open_file.dart';
  import 'package:rudra_autmobiles/features/vehicles/models/vehicle_model.dart';
  import '../../../core/services/pdf_service.dart';
  import '../../../features/vehicles/providers/vehicle_provider.dart';
  import '../models/service_model.dart';
  import 'edit_service_screen.dart';

  class ServiceDetailScreen extends ConsumerStatefulWidget {
    final Service service;
    const ServiceDetailScreen({super.key, required this.service});

    @override
    ConsumerState<ServiceDetailScreen> createState() => _ServiceDetailScreenState();
  }

  class _ServiceDetailScreenState extends ConsumerState<ServiceDetailScreen> {
    bool _isGeneratingInvoice = false;

    @override
    Widget build(BuildContext context) {
      final theme = Theme.of(context);
      final vehicleAsync = ref.watch(vehicleByIdProvider(widget.service.vehicleId));

      return Scaffold(
        appBar: AppBar(
          title: const Text('Service Detail'),
          backgroundColor: theme.colorScheme.surface,
          foregroundColor: theme.colorScheme.onSurface,
          actions: [
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => EditServiceScreen(service: widget.service),
                  ),
                );
                if (result == true && mounted) {
                  setState(() {});
                }
              },
            ),
          ],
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
                  _buildInfoRow('Date Arrival', DateFormat('dd/MM/yyyy').format(widget.service.dateArrival)),
                  _buildInfoRow('Date Departure', widget.service.dateDeparture != null
                      ? DateFormat('dd/MM/yyyy').format(widget.service.dateDeparture!)
                      : 'N/A'),
                  _buildInfoRow('Work Done', widget.service.workDone),
                  _buildInfoRow('Labour Charges', '${widget.service.labourCharges.toStringAsFixed(2)}'),
                  _buildInfoRow('Total', '${widget.service.total.toStringAsFixed(2)}'),
                  if (widget.service.remarks != null && widget.service.remarks!.isNotEmpty)
                    _buildInfoRow('Remarks', widget.service.remarks!),
                ],
              ),
              const SizedBox(height: 16),
              if (widget.service.parts.isNotEmpty)
                _buildInfoCard(
                  context,
                  title: 'Parts Used',
                  children: widget.service.parts.map((p) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('${p.name} × ${p.quantity}'),
                          Text('${(p.price * p.quantity).toStringAsFixed(2)}'),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              const SizedBox(height: 16),
              if (widget.service.imageUrls.isNotEmpty)
                _buildInfoCard(
                  context,
                  title: 'Images (tap to view full screen)',
                  children: [
                    SizedBox(
                      height: 150,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: widget.service.imageUrls.length,
                        itemBuilder: (ctx, i) => GestureDetector(
                          onTap: () => _showFullScreenImage(
                            context,
                            widget.service.imageUrls,
                            i,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                widget.service.imageUrls[i],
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
        floatingActionButton: _isGeneratingInvoice
            ? const FloatingActionButton(
          onPressed: null,
          child: CircularProgressIndicator(color: Colors.white),
        )
            : FloatingActionButton.extended(
          onPressed: () => _generateAndOpenInvoice(context, vehicleAsync as AsyncValue<Vehicle?>),
          icon: const Icon(Icons.receipt_long),
          label: const Text('Invoice'),
          backgroundColor: theme.colorScheme.primary,
        ),
      );
    }

    // --- Full‑screen image viewer ---
    void _showFullScreenImage(BuildContext context, List<String> images, int initialIndex) {
      showDialog(
        context: context,
        barrierDismissible: true,
        builder: (ctx) => FullScreenImageViewer(
          images: images,
          initialIndex: initialIndex,
        ),
      );
    }

    // --- Invoice generation & open ---
    Future<void> _generateAndOpenInvoice(BuildContext context, AsyncValue<Vehicle?> vehicleAsync) async {
      setState(() => _isGeneratingInvoice = true);

      try {
        final ByteData stampData = await rootBundle.load('assets/images/stamp.png');
        final Uint8List stampBytes = stampData.buffer.asUint8List();

        final vehicle = vehicleAsync.value;
        if (vehicle == null) throw Exception('Vehicle not found.');

        final customer = await ref.read(customerByIdProvider(vehicle.customerId).future);
        if (customer == null) throw Exception('Customer not found.');

        final partsList = widget.service.parts.map((p) {
          return {
            'name': p.name,
            'quantity': p.quantity,
            'price': p.price,
          };
        }).toList();

        final timestamp = DateTime.now().millisecondsSinceEpoch % 10000;
        final invoiceNumber = 'INV-${DateTime.now().year}-${timestamp.toString().padLeft(4, '0')}';

        final file = await PdfService.generateInvoice(
          invoiceNumber: invoiceNumber,
          date: DateTime.now(),
          garageName: 'Rudra Automobiles',
          garageAddress: 'Nearshiva Ganga cement pipe factory, Haroli, Maharashtra 416419',
          garagePhone: '08888069460',
          customerName: customer['name'] ?? 'N/A',
          customerPhone: customer['phone'] ?? 'N/A',
          customerAddress: customer['address'] ?? 'N/A',
          vehicleNumber: vehicle.carNumber,
          vehicleMake: vehicle.make ?? 'N/A',
          vehicleModel: vehicle.model ?? 'N/A',
          workDone: widget.service.workDone,
          parts: partsList,
          labourCharges: widget.service.labourCharges,
          total: widget.service.total,
          remarks: widget.service.remarks,
          stampImage: stampBytes,
          garageInstaAccount: 'rudra_autogarage_',
        );

        final result = await OpenFile.open(file.path);
        if (result.type != ResultType.done && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not open the invoice.'), backgroundColor: Colors.orange),
          );
        }

        if (mounted) setState(() => _isGeneratingInvoice = false);
      } catch (e) {
        if (mounted) {
          setState(() => _isGeneratingInvoice = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error generating invoice: $e'), backgroundColor: Colors.red),
          );
        }
      }
    }

    // --- UI helpers ---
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

  // ----- Full‑screen image viewer (unchanged) -----
  class FullScreenImageViewer extends StatefulWidget {
    final List<String> images;
    final int initialIndex;
    const FullScreenImageViewer({
      super.key,
      required this.images,
      required this.initialIndex,
    });

    @override
    State<FullScreenImageViewer> createState() => _FullScreenImageViewerState();
  }

  class _FullScreenImageViewerState extends State<FullScreenImageViewer> {
    late PageController _pageController;
    late int _currentIndex;
    bool _isSaving = false;

    @override
    void initState() {
      super.initState();
      _currentIndex = widget.initialIndex;
      _pageController = PageController(initialPage: widget.initialIndex);
    }

    @override
    void dispose() {
      _pageController.dispose();
      super.dispose();
    }

    @override
    Widget build(BuildContext context) {
      return Dialog(
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.transparent,
        child: Container(
          color: Colors.black,
          child: Stack(
            children: [
              PageView.builder(
                controller: _pageController,
                itemCount: widget.images.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentIndex = index;
                  });
                },
                itemBuilder: (context, index) {
                  return Center(
                    child: InteractiveViewer(
                      panEnabled: true,
                      scaleEnabled: true,
                      minScale: 0.5,
                      maxScale: 4.0,
                      child: Image.network(
                        widget.images[index],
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
                  );
                },
              ),
              Positioned(
                top: 40,
                left: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${_currentIndex + 1} / ${widget.images.length}',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ),
              Positioned(
                top: 40,
                right: 16,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white, size: 32),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              Positioned(
                bottom: 40,
                right: 16,
                child: FloatingActionButton.extended(
                  onPressed: _isSaving ? null : () => _saveAndOpenImage(context),
                  icon: _isSaving
                      ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                      : const Icon(Icons.open_in_browser),
                  label: _isSaving ? const Text('Saving...') : const Text('Open & Save'),
                  backgroundColor: Colors.blue,
                ),
              ),
            ],
          ),
        ),
      );
    }

    Future<void> _saveAndOpenImage(BuildContext context) async {
      setState(() => _isSaving = true);

      try {
        final imageUrl = widget.images[_currentIndex];
        final response = await Dio().get(
          imageUrl,
          options: Options(responseType: ResponseType.bytes),
        );

        if (response.statusCode != 200) {
          throw Exception('Failed to download image');
        }

        final tempDir = await getTemporaryDirectory();
        final fileName = 'service_image_${DateTime.now().millisecondsSinceEpoch}.jpg';
        final file = File('${tempDir.path}/$fileName');
        await file.writeAsBytes(response.data as List<int>);

        final result = await OpenFile.open(file.path);

        if (mounted) setState(() => _isSaving = false);

        if (result.type == ResultType.done && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Image opened – you can save it from the gallery')),
          );
        } else if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not open the image.'), backgroundColor: Colors.red),
          );
        }
      } catch (e) {
        if (mounted) {
          setState(() => _isSaving = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
          );
        }
      }
    }
  }