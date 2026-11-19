import 'package:flutter_test/flutter_test.dart';
import 'package:projects/main.dart';

void main() {
  testWidgets('Kiểm tra tải ứng dụng Quản lý phòng trọ', (WidgetTester tester) async {
    // Khởi chạy ứng dụng QuanLyPhongTroApp
    await tester.pumpWidget(const QuanLyPhongTroApp());

    // Kiểm tra xem tiêu đề ứng dụng có xuất hiện không
    expect(find.text('Quản Lý Phòng Trọ'), findsWidgets);
  });
}