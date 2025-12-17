import 'dart:io';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

class ReceiptScannerService {
  final _textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
  final _imagePicker = ImagePicker();

  Future<String?> scanReceipt() async {
    try {
      final XFile? image = await _imagePicker.pickImage(source: ImageSource.camera);
      if (image == null) return null;

      final inputImage = InputImage.fromFilePath(image.path);
      final RecognizedText recognizedText = await _textRecognizer.processImage(inputImage);

      return recognizedText.text;
    } catch (e) {
      print('Error scanning receipt: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>> parseReceipt(String text) async {
    // Basic Regex Parsing (Offline fallback)
    // 1. Find Amount (Look for largest number with currency symbol)
    // 2. Find Date
    // 3. Find Merchant (First line usually)
    
    double? amount;
    DateTime? date;
    String merchant = "Unknown Merchant";

    final lines = text.split('\n');
    if (lines.isNotEmpty) {
      merchant = lines.first.trim();
    }

    // Regex for money: $12.34, 12.34 USD, etc.
    final moneyRegex = RegExp(r'[\$¥€]?\s?(\d+\.\d{2})');
    double maxAmount = 0.0;

    for (var line in lines) {
      final match = moneyRegex.firstMatch(line);
      if (match != null) {
        try {
          final val = double.parse(match.group(1)!);
          if (val > maxAmount) maxAmount = val;
        } catch (_) {}
      }
    }
    if (maxAmount > 0) amount = maxAmount;

    // Regex for date: YYYY-MM-DD, MM/DD/YYYY, etc.
    // Simple implementation for now
    final dateRegex = RegExp(r'(\d{4}-\d{2}-\d{2})|(\d{2}/\d{2}/\d{4})');
    final dateMatch = dateRegex.firstMatch(text);
    if (dateMatch != null) {
      // Parsing logic would go here, simplified for now
      date = DateTime.now(); 
    }

    return {
      'merchant': merchant,
      'amount': amount,
      'date': date,
      'rawText': text,
    };
  }

  void dispose() {
    _textRecognizer.close();
  }
}
