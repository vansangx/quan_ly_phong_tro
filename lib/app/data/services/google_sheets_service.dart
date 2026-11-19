import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/invoice_model.dart';

class GoogleSheetsService {
  static const String _webAppUrl = "https://script.google.com/macros/s/AKfycbwvCianyRhZLo4Egxr0P_UTFkq-kJTWZiJtgritFQVdhCLVsVe7x-a67aEeOh0c5kJU/exec";

  static Future<bool> exportInvoiceToGoogleSheet(InvoiceModel invoice, String adminId) async {
    try {
      final Map<String, dynamic> data = {
        "adminId": adminId, // Gửi ID chủ trọ để Google Sheet phân loại
        "date": DateTime.now().toString(),
        "roomName": invoice.roomName,
        "tenantName": invoice.tenantName,
        "roomPrice": invoice.roomPrice,
        "electricFee": invoice.electricFee,
        "waterFee": invoice.waterFee,
        "serviceFee": invoice.serviceFee,
        "totalAmount": invoice.totalAmount,
        "status": invoice.isPaid ? "Đã thanh toán" : "Chưa thanh toán"
      };

      final response = await http.post(
        Uri.parse(_webAppUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(data),
      );

      print("Google Sheets Response Status: \${response.statusCode}");
      return response.statusCode == 200 || response.statusCode == 302;
    } catch (e) {
      print("Error exporting to Google Sheets: \$e");
      return false;
    }
  }
}
