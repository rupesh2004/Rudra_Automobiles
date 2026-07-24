import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:dio/dio.dart';
import '../../../core/services/cloudinary_service.dart';
import '../models/service_model.dart';
import '../providers/service_provider.dart';

class EditServiceScreen extends ConsumerStatefulWidget {
  final Service service;
  const EditServiceScreen({super.key, required this.service});

  @override
  ConsumerState<EditServiceScreen> createState() => _EditServiceScreenState();
}

class _EditServiceScreenState extends ConsumerState<EditServiceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _workDoneController = TextEditingController();
  final _remarksController = TextEditingController();
  final _labourController = TextEditingController();

  DateTime _dateArrival = DateTime.now();
  DateTime? _dateDeparture;

  final List<Part> _parts = [];
  final List<File> _selectedImages = [];
  List<String> _uploadedImageUrls = [];

  bool _isLoading = false;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    final s = widget.service;
    _dateArrival = s.dateArrival;
    _dateDeparture = s.dateDeparture;
    _workDoneController.text = s.workDone;
    _labourController.text = s.labourCharges.toString();
    _remarksController.text = s.remarks ?? '';
    _parts.addAll(s.parts);
    _uploadedImageUrls = List.from(s.imageUrls);
  }

  @override
  void dispose() {
    _workDoneController.dispose();
    _remarksController.dispose();
    _labourController.dispose();
    super.dispose();
  }

  // ----- Image picker & compressor (same as AddServiceScreen) -----
  Future<void> _pickImages() async {
    final picker = ImagePicker();
    final picked = await picker.pickMultiImage(limit: 4 - _selectedImages.length);
    if (picked.isEmpty) return;

    final compressedFiles = <File>[];
    for (var xFile in picked) {
      final file = File(xFile.path);
      final compressed = await _compressImage(file);
      if (compressed != null) compressedFiles.add(compressed);
    }

    setState(() {
      _selectedImages.addAll(compressedFiles);
    });
  }

  Future<File?> _compressImage(File file) async {
    try {
      final bytes = await file.readAsBytes();
      img.Image? image = img.decodeImage(bytes);
      if (image == null) return null;

      // Resize to max 1024px
      const maxSize = 1024;
      int w = image.width;
      int h = image.height;
      if (w > maxSize || h > maxSize) {
        double scale = maxSize / (w > h ? w : h);
        w = (w * scale).toInt();
        h = (h * scale).toInt();
        image = img.copyResize(image, width: w, height: h);
      }

      // Encode with quality 75
      int quality = 75;
      List<int> compressedBytes = img.encodeJpg(image, quality: quality);
      int size = compressedBytes.length;

      // Reduce quality until ≤512KB
      while (size > 512 * 1024 && quality > 20) {
        quality -= 10;
        image = img.decodeImage(Uint8List.fromList(compressedBytes));
        if (image == null) break;
        compressedBytes = img.encodeJpg(image, quality: quality);
        size = compressedBytes.length;
      }

      // If still too large, resize further
      if (size > 512 * 1024) {
        image = img.decodeImage(Uint8List.fromList(compressedBytes));
        if (image != null) {
          int newW = (image.width * 0.7).toInt();
          int newH = (image.height * 0.7).toInt();
          image = img.copyResize(image, width: newW, height: newH);
          compressedBytes = img.encodeJpg(image, quality: quality);
        }
      }

      // Save to temporary file
      final tempDir = await getTemporaryDirectory();
      final path = '${tempDir.path}/${DateTime.now().millisecondsSinceEpoch}.jpg';
      final outFile = File(path);
      await outFile.writeAsBytes(compressedBytes);
      return outFile;
    } catch (e) {
      print('Compression error: $e');
      return null;
    }
  }

  // ----- Upload new images (same as AddServiceScreen) -----
  Future<bool> _uploadImages() async {
    if (_selectedImages.isEmpty) return true;
    setState(() => _isLoading = true);

    final cloudinary = CloudinaryService();
    final urls = <String>[];

    try {
      final folder = 'services/${widget.service.vehicleId.replaceAll(' ', '')}';
      for (var file in _selectedImages) {
        final bytes = await file.readAsBytes();
        final url = await cloudinary.uploadImage(
          bytes,
          file.path.split('/').last,
          folder: folder,
        );
        urls.add(url);
      }
      setState(() {
        _uploadedImageUrls.addAll(urls);
        _selectedImages.clear();
        _isLoading = false;
      });
      return true;
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Upload error: $e'), backgroundColor: Colors.red),
      );
      return false;
    }
  }

  // ----- Part management -----
  void _addPart() {
    showDialog(
      context: context,
      builder: (ctx) => _PartDialog(
        onSave: (name, qty, price) {
          setState(() {
            _parts.add(Part(name: name, quantity: qty, price: price));
          });
        },
      ),
    );
  }

  void _removePart(int index) {
    setState(() => _parts.removeAt(index));
  }

  double _calculateTotal() {
    final partsTotal = _parts.fold(0.0, (sum, p) => sum + (p.price * p.quantity));
    final labour = double.tryParse(_labourController.text) ?? 0.0;
    return partsTotal + labour;
  }

  // ----- Update Service -----
  Future<void> _updateService() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedImages.isNotEmpty) {
      final success = await _uploadImages();
      if (!success) return;
    }

    final updatedService = Service(
      id: widget.service.id,
      vehicleId: widget.service.vehicleId,
      dateArrival: _dateArrival,
      dateDeparture: _dateDeparture,
      workDone: _workDoneController.text.trim(),
      parts: _parts,
      labourCharges: double.tryParse(_labourController.text) ?? 0.0,
      total: _calculateTotal(),
      remarks: _remarksController.text.trim().isEmpty ? null : _remarksController.text.trim(),
      imageUrls: _uploadedImageUrls,
    );

    setState(() => _isUpdating = true);
    await ref.read(serviceAddProvider.notifier).updateService(updatedService);
    setState(() => _isUpdating = false);

    if (mounted) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Service'),
        actions: [
          IconButton(
            icon: _isUpdating
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save),
            onPressed: _isUpdating ? null : _updateService,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Date Arrival
              ListTile(
                title: Text('Date Arrival *', style: theme.textTheme.bodyMedium),
                subtitle: Text(DateFormat('dd/MM/yyyy').format(_dateArrival)),
                trailing: IconButton(
                  icon: const Icon(Icons.calendar_today),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _dateArrival,
                      firstDate: DateTime(2000),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) setState(() => _dateArrival = picked);
                  },
                ),
              ),
              // Date Departure
              ListTile(
                title: Text('Date Departure (optional)', style: theme.textTheme.bodyMedium),
                subtitle: Text(_dateDeparture != null
                    ? DateFormat('dd/MM/yyyy').format(_dateDeparture!)
                    : 'Not set'),
                trailing: IconButton(
                  icon: const Icon(Icons.calendar_today),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _dateDeparture ?? DateTime.now(),
                      firstDate: _dateArrival,
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) setState(() => _dateDeparture = picked);
                  },
                ),
              ),
              const SizedBox(height: 16),
              // Work Done
              TextFormField(
                controller: _workDoneController,
                decoration: const InputDecoration(labelText: 'Work Done *'),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              // Parts
              Row(
                children: [
                  Expanded(
                    child: Text('Parts', style: theme.textTheme.titleMedium),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: _addPart,
                  ),
                ],
              ),
              if (_parts.isNotEmpty)
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _parts.length,
                  itemBuilder: (ctx, i) {
                    final p = _parts[i];
                    return ListTile(
                      title: Text(p.name),
                      subtitle: Text('Qty: ${p.quantity} × ₹${p.price} = ₹${p.price * p.quantity}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _removePart(i),
                      ),
                    );
                  },
                ),
              const SizedBox(height: 16),
              // Labour
              TextFormField(
                controller: _labourController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Labour Charges (₹)'),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 16),
              // Total
              Text(
                'Total: ₹${_calculateTotal().toStringAsFixed(2)}',
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 16),
              // Remarks
              TextFormField(
                controller: _remarksController,
                decoration: const InputDecoration(labelText: 'Remarks (optional)'),
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              // Existing images
              if (_uploadedImageUrls.isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Existing Images', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 100,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _uploadedImageUrls.length,
                        itemBuilder: (ctx, i) => Padding(
                          padding: const EdgeInsets.all(4),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              _uploadedImageUrls[i],
                              width: 100,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(Icons.broken_image),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              // New images
              Row(
                children: [
                  Expanded(child: Text('Add New Images (max 4)', style: theme.textTheme.bodyLarge)),
                  if (_selectedImages.length < 4)
                    IconButton(
                      icon: const Icon(Icons.camera_alt),
                      onPressed: _pickImages,
                    ),
                ],
              ),
              if (_selectedImages.isNotEmpty)
                SizedBox(
                  height: 100,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _selectedImages.length,
                    itemBuilder: (ctx, i) => Padding(
                      padding: const EdgeInsets.all(4),
                      child: Image.file(_selectedImages[i], width: 80, fit: BoxFit.cover),
                    ),
                  ),
                ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isUpdating ? null : _updateService,
                child: _isUpdating
                    ? const CircularProgressIndicator()
                    : const Text('Update Service'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ----- Part Dialog (same as AddServiceScreen) -----
class _PartDialog extends StatefulWidget {
  final Function(String name, int qty, double price) onSave;
  const _PartDialog({required this.onSave});

  @override
  State<_PartDialog> createState() => _PartDialogState();
}

class _PartDialogState extends State<_PartDialog> {
  final _nameCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Part'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Name')),
          TextField(controller: _qtyCtrl, decoration: const InputDecoration(labelText: 'Quantity'), keyboardType: TextInputType.number),
          TextField(controller: _priceCtrl, decoration: const InputDecoration(labelText: 'Price (₹)'), keyboardType: TextInputType.number),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: () {
            final name = _nameCtrl.text.trim();
            if (name.isEmpty) return;
            final qty = int.tryParse(_qtyCtrl.text) ?? 1;
            final price = double.tryParse(_priceCtrl.text) ?? 0.0;
            widget.onSave(name, qty, price);
            Navigator.pop(context);
          },
          child: const Text('Add'),
        ),
      ],
    );
  }
}