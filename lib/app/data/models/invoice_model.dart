class InvoiceModel {
  final String roomName;
  final String tenantName;
  final double roomPrice;
  final double electricFee;
  final double waterFee;
  final double serviceFee;
  final double totalAmount;
  final bool isPaid;

  InvoiceModel({
    required this.roomName,
    required this.tenantName,
    required this.roomPrice,
    required this.electricFee,
    required this.waterFee,
    required this.serviceFee,
    required this.totalAmount,
    this.isPaid = false,
  });
}
