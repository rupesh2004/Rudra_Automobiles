import 'dart:io';
import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';

class PdfService {
  static Future<File> generateInvoice({
    required String invoiceNumber,
    required DateTime date,
    required String garageName,
    required String garageAddress,
    required String garagePhone,
    required String customerName,
    required String customerPhone,
    required String customerAddress,
    required String vehicleNumber,
    required String vehicleMake,
    required String vehicleModel,
    required String workDone,
    required List<Map<String, dynamic>> parts,
    required double labourCharges,
    required double total,
    required String? remarks,
    Uint8List? logoImage,
    Uint8List? stampImage,
    String? garageInstaAccount, // <-- NEW
  }) async {
    final pdf = pw.Document();

    final primary = PdfColors.blue;
    final secondary = PdfColors.grey700;
    final borderColor = PdfColors.grey300;

    pdf.addPage(
      pw.Page(
        margin: const pw.EdgeInsets.all(20),
        build: (pw.Context context) {
          return pw.Container(
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: primary, width: 2),
              borderRadius: pw.BorderRadius.circular(8),
            ),
            padding: const pw.EdgeInsets.all(16),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // --- Header (always text, never replaced) ---
                pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    // Left side: logo (optional) + brand text
                    pw.Row(
                      children: [
                        if (logoImage != null)
                          pw.Image(
                            pw.MemoryImage(logoImage),
                            width: 50,
                            height: 50,
                            fit: pw.BoxFit.contain,
                          ),
                        if (logoImage != null) pw.SizedBox(width: 8),
                        pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                              'RUDRA',
                              style: pw.TextStyle(
                                fontSize: 32,
                                fontWeight: pw.FontWeight.bold,
                                color: primary,
                                letterSpacing: 2,
                              ),
                            ),
                            pw.Text(
                              'AUTOMOBILES',
                              style: pw.TextStyle(
                                fontSize: 18,
                                fontWeight: pw.FontWeight.bold,
                                color: primary,
                                letterSpacing: 1,
                              ),
                            ),
                            pw.Text(
                              'CARE FOR YOUR DRIVE',
                              style: pw.TextStyle(
                                fontSize: 12,
                                fontWeight: pw.FontWeight.bold,
                                color: secondary,
                                letterSpacing: 1,
                              ),
                            ),
                            pw.SizedBox(height: 4),
                            pw.Text(
                              garageAddress,
                              style: pw.TextStyle(fontSize: 10, color: secondary),
                            ),
                            pw.Text(
                              'Phone: $garagePhone',
                              style: pw.TextStyle(fontSize: 10, color: secondary),
                            ),
                            // ----- NEW: Instagram handle (if provided) -----
                            if (garageInstaAccount != null && garageInstaAccount.isNotEmpty)
                              pw.Text(
                                'Instagram: @$garageInstaAccount',
                                style: pw.TextStyle(fontSize: 10, color: secondary),
                              ),
                          ],
                        ),
                      ],
                    ),
                    // Right side: Invoice label
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Container(
                          padding: const pw.EdgeInsets.all(8),
                          decoration: pw.BoxDecoration(
                            color: primary,
                            borderRadius: pw.BorderRadius.circular(4),
                          ),
                          child: pw.Text(
                            'INVOICE',
                            style: pw.TextStyle(
                              fontSize: 18,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColors.white,
                            ),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          '# $invoiceNumber',
                          style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
                        ),
                        pw.Text(
                          'Date: ${DateFormat('dd/MM/yyyy').format(date)}',
                          style: pw.TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
                pw.Divider(thickness: 2, color: primary),
                pw.SizedBox(height: 12),

                // --- Customer & Vehicle ---
                pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            'Customer Details',
                            style: pw.TextStyle(
                              fontWeight: pw.FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          pw.SizedBox(height: 4),
                          pw.Text('Name: $customerName'),
                          pw.Text('Phone: $customerPhone'),
                          pw.Text('Address: $customerAddress'),
                        ],
                      ),
                    ),
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            'Vehicle Details',
                            style: pw.TextStyle(
                              fontWeight: pw.FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          pw.SizedBox(height: 4),
                          pw.Text('Number: $vehicleNumber'),
                          pw.Text('Make: $vehicleMake'),
                          pw.Text('Model: $vehicleModel'),
                        ],
                      ),
                    ),
                  ],
                ),
                pw.SizedBox(height: 12),

                // --- Service Details ---
                pw.Text(
                  'Service Details',
                  style: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text('Work Done: $workDone'),
                pw.SizedBox(height: 8),

                // --- Parts Table ---
                pw.Table(
                  border: pw.TableBorder.all(color: borderColor, width: 0.5),
                  children: [
                    pw.TableRow(
                      decoration: pw.BoxDecoration(color: PdfColors.grey100),
                      children: [
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(6),
                          child: pw.Text('Part', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(6),
                          child: pw.Text('Qty', style: pw.TextStyle(fontWeight: pw.FontWeight.bold), textAlign: pw.TextAlign.center),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(6),
                          child: pw.Text('Price', style: pw.TextStyle(fontWeight: pw.FontWeight.bold), textAlign: pw.TextAlign.right),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(6),
                          child: pw.Text('Total', style: pw.TextStyle(fontWeight: pw.FontWeight.bold), textAlign: pw.TextAlign.right),
                        ),
                      ],
                    ),
                    ...parts.asMap().entries.map((entry) {
                      final index = entry.key;
                      final part = entry.value;
                      final isEven = index % 2 == 0;
                      return pw.TableRow(
                        decoration: pw.BoxDecoration(
                          color: isEven ? PdfColors.grey50 : PdfColors.white,
                        ),
                        children: [
                          pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text(part['name'] as String)),
                          pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('${part['quantity']}', textAlign: pw.TextAlign.center)),
                          pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('${part['price']}', textAlign: pw.TextAlign.right)),
                          pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('${(part['price'] as double) * (part['quantity'] as int)}', textAlign: pw.TextAlign.right)),
                        ],
                      );
                    }),
                  ],
                ),
                pw.SizedBox(height: 8),

                // --- Labour & Total ---
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.end,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text(
                          'Labour Charges: $labourCharges',
                          style: pw.TextStyle(fontSize: 12),
                        ),
                        pw.SizedBox(height: 4),
                        pw.Text(
                          'Total: $total',
                          style: pw.TextStyle(
                            fontSize: 18,
                            fontWeight: pw.FontWeight.bold,
                            color: primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                if (remarks != null && remarks.isNotEmpty)
                  pw.Padding(
                    padding: const pw.EdgeInsets.only(top: 8),
                    child: pw.Text(
                      'Remarks: $remarks',
                      style: pw.TextStyle(
                        fontSize: 12,
                        fontStyle: pw.FontStyle.italic,
                      ),
                    ),
                  ),
                pw.Divider(thickness: 1, color: borderColor),
                pw.SizedBox(height: 8),

                // --- Footer: Thank you + Stamp ---
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Expanded(
                      child: pw.Text(
                        'Thank you for your business!',
                        style: pw.TextStyle(
                          fontSize: 12,
                          fontStyle: pw.FontStyle.italic,
                          color: secondary,
                        ),
                      ),
                    ),
                    if (stampImage != null)
                      pw.Image(
                        pw.MemoryImage(stampImage),
                        width: 80,
                        height: 80,
                      ),
                  ],
                ),
                pw.SizedBox(height: 4),
                pw.Center(
                  child: pw.Text(
                    '$garageAddress | Phone: $garagePhone',
                    style: pw.TextStyle(
                      fontSize: 9,
                      color: secondary,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/invoice_$invoiceNumber.pdf');
    await file.writeAsBytes(await pdf.save());
    return file;
  }
}