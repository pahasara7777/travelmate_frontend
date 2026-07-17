// lib/pdf_export.dart
//
// Turns the itinerary into a nicely formatted PDF and downloads it.
//
// On Chrome, this triggers a normal browser file download.
// On a phone, it opens the native share sheet so the traveller can
// save it to Files, Google Drive, WhatsApp, email, etc.

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'api_service.dart';

class PdfExporter {
  static const _primaryHex = 0xFF1A3C34;
  static const _lightBgHex = 0xFFF7F8FA;
  static const _tagBgHex = 0xFFE1F5EE;

  // Same day-splitting logic used across the app.
  static List<Map<String, String>> _parseDays(String text) {
    List<Map<String, String>> result = [];
    final regex = RegExp(
      r'\*{0,2}DAY\s+(\d+)\s*:\s*\*{0,2}',
      caseSensitive: false,
    );
    final matches = regex.allMatches(text).toList();

    if (matches.isEmpty) {
      result.add({'title': 'Day 1', 'content': text});
      return result;
    }

    for (int i = 0; i < matches.length; i++) {
      final match = matches[i];
      final start = match.end;
      final end = i + 1 < matches.length ? matches[i + 1].start : text.length;
      final block = text.substring(start, end).trim();
      final lines = block.split('\n');
      final title = lines.first.trim();
      final content = lines.skip(1).join('\n').trim();
      result.add({
        'title': 'Day ${i + 1}: $title',
        'content': content.isNotEmpty ? content : block,
      });
    }
    return result;
  }

  static pw.Widget _tag(String text) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: pw.BoxDecoration(
        color: PdfColor.fromInt(_tagBgHex),
        borderRadius: pw.BorderRadius.circular(10),
      ),
      child: pw.Text(
        text,
        style: pw.TextStyle(fontSize: 9, color: PdfColor.fromInt(_primaryHex)),
      ),
    );
  }

  static List<pw.Widget> _buildDayLines(String content) {
    final lines = content.split('\n').where((l) => l.trim().isNotEmpty).toList();
    final widgets = <pw.Widget>[];

    for (final line in lines) {
      final t = line.trim();
      String label = '';
      String rest = t;

      if (t.toLowerCase().startsWith('morning:')) {
        label = 'Morning';
        rest = t.substring(8).trim();
      } else if (t.toLowerCase().startsWith('afternoon:')) {
        label = 'Afternoon';
        rest = t.substring(10).trim();
      } else if (t.toLowerCase().startsWith('evening:')) {
        label = 'Evening';
        rest = t.substring(8).trim();
      } else if (t.toLowerCase().startsWith('local tip:')) {
        label = 'Local Tip';
        rest = t.substring(10).trim();
      }

      if (label.isNotEmpty) {
        widgets.add(
          pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 5),
            child: pw.RichText(
              text: pw.TextSpan(
                children: [
                  pw.TextSpan(
                    text: '$label: ',
                    style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
                  ),
                  pw.TextSpan(text: rest, style: const pw.TextStyle(fontSize: 10)),
                ],
              ),
            ),
          ),
        );
      } else {
        widgets.add(
          pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 5),
            child: pw.Text(t, style: const pw.TextStyle(fontSize: 10)),
          ),
        );
      }
    }

    return widgets;
  }

  /// Builds the PDF and triggers a download (web) or share sheet
  /// (mobile). Call this from a button's onPressed.
  static Future<void> exportAndDownload({
    required String itinerary,
    required int days,
    required String budget,
    required List<String> interests,
    required String travelWith,
    required String startingLocation,
    required List<WeatherDay> weatherData,
  }) async {
    final doc = pw.Document();
    final daysList = _parseDays(itinerary);
    final primary = PdfColor.fromInt(_primaryHex);
    final lightBg = PdfColor.fromInt(_lightBgHex);

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        header: (context) {
          if (context.pageNumber != 1) return pw.SizedBox();
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'TravelMate LK',
                style: pw.TextStyle(
                  fontSize: 12,
                  color: primary,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 4),
              pw.Text(
                'Your $days-Day Sri Lanka Adventure',
                style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold),
              ),
              pw.SizedBox(height: 6),
              pw.Text(
                'Starting from $startingLocation',
                style: const pw.TextStyle(fontSize: 11),
              ),
              pw.SizedBox(height: 10),
              pw.Row(
                children: [
                  _tag('$days days'),
                  pw.SizedBox(width: 6),
                  _tag(budget),
                  pw.SizedBox(width: 6),
                  _tag(travelWith),
                ],
              ),
              pw.SizedBox(height: 6),
              pw.Text(
                'Interests: ${interests.join(", ")}',
                style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
              ),
              pw.Divider(height: 24, color: PdfColors.grey300),
            ],
          );
        },
        footer: (context) => pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
            'Page ${context.pageNumber} of ${context.pagesCount}',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey500),
          ),
        ),
        build: (context) {
          return [
            for (int i = 0; i < daysList.length; i++)
              pw.Container(
                margin: const pw.EdgeInsets.only(bottom: 14),
                padding: const pw.EdgeInsets.all(12),
                decoration: pw.BoxDecoration(
                  color: lightBg,
                  borderRadius: pw.BorderRadius.circular(8),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      daysList[i]['title'] ?? '',
                      style: pw.TextStyle(
                        fontSize: 13,
                        fontWeight: pw.FontWeight.bold,
                        color: primary,
                      ),
                    ),
                    pw.SizedBox(height: 6),
                    ..._buildDayLines(daysList[i]['content'] ?? ''),
                  ],
                ),
              ),
          ];
        },
      ),
    );

    final bytes = await doc.save();
    await Printing.sharePdf(bytes: bytes, filename: 'travelmate_itinerary.pdf');
  }
}
