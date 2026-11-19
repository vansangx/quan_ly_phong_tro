import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'formatters.dart';
import '../../app/data/models/room_model.dart';

class ContractHelper {
  static String generateContractContent(RoomModel room) {
    final now = DateTime.now();
    final startDate = room.contractStartDate != null ? AppFormatters.formatDate(room.contractStartDate!) : '.../.../20...';
    final endDate = room.contractEndDate != null ? AppFormatters.formatDate(room.contractEndDate!) : '.../.../20...';
    final price = AppFormatters.formatCurrency(room.price);
    final deposit = room.depositAmount != null ? AppFormatters.formatCurrency(room.depositAmount!) : '0 ₫';

    return '''
      CỘNG HÒA XÃ HỘI CHỦ NGHĨA VIỆT NAM
            Độc lập - Tự do - Hạnh phúc
            ---------***---------

                                      TP. Hồ Chí Minh, ngày ${now.day} tháng ${now.month} năm ${now.year}

                     HỢP ĐỒNG THUÊ PHÒNG TRỌ

- Căn cứ Bộ luật Dân sự số 91/2015/QH13 ngày 24/11/2015;
- Căn cứ Luật Nhà ở số 65/2014/QH13 ngày 25/11/2014;
- Căn cứ nhu cầu và sự thỏa thuận của các bên.

Tại địa chỉ: 1170 Lê Hồng Phong, phường Thủ Dầu Một, Thành phố Hồ Chí Minh.
Chúng tôi gồm:

BÊN A (BÊN CHO THUÊ):
Ông/Bà: TÔ VĂN SANG
Số CCCD: 0742030025. Cấp ngày: 17/09/2021.
Số điện thoại: 0855871050

BÊN B (BÊN THUÊ):
Ông/Bà: ${room.tenantName ?? '................................................................'}
Số điện thoại: ${room.tenantPhone ?? '.........................................................'}
Số CCCD: ${room.tenantIdCard ?? '................................................................'}

Hai bên cùng thống nhất ký kết hợp đồng thuê phòng với các điều khoản sau đây:

Điều 1. Đối tượng và nội dung hợp đồng
1. Bên A đồng ý cho bên B thuê phòng số: ${room.roomNumber} tại địa chỉ nêu trên.
2. Mục đích thuê: Để ở.

Điều 2. Thời hạn thuê
Hợp đồng có giá trị từ ngày $startDate đến ngày $endDate. 
Sau khi hết hạn hợp đồng, tùy theo tình hình thực tế hai bên sẽ thỏa thuận ký kết tiếp.

Điều 3. Giá thuê và phương thức thanh toán
1. Giá thuê phòng là: $price / tháng (Bằng chữ: .......................................).
2. Tiền đặt cọc: $deposit. Số tiền này sẽ được hoàn trả cho bên B sau khi thanh lý hợp đồng và trừ đi các chi phí hư hỏng (nếu có).
3. Phương thức thanh toán: Chuyển khoản hoặc tiền mặt vào ngày đầu mỗi tháng.

Điều 4. Chi phí dịch vụ
1. Tiền điện: 3.500 đ/kWh (tính theo chỉ số đồng hồ).
2. Tiền nước: 15.000 đ/m3 (tính theo chỉ số đồng hồ).
3. Các dịch vụ khác (nếu có) theo quy định của nhà trọ.

Điều 5. Quyền và nghĩa vụ của hai bên
1. Bên A có trách nhiệm đảm bảo quyền sử dụng phòng cho bên B và bảo trì các hư hỏng kết cấu.
2. Bên B phải chấp hành các quy định về an ninh trật tự, phòng cháy chữa cháy và vệ sinh chung.
3. Bên B không được tự ý sửa chữa kết cấu phòng khi chưa có sự đồng ý của bên A.

Điều 6. Cam kết chung
1. Hai bên cam kết thực hiện đúng các điều khoản trong hợp đồng.
2. Mọi thay đổi phải được báo trước ít nhất 30 ngày.
3. Hợp đồng được lập thành 02 bản có giá trị pháp lý như nhau, mỗi bên giữ 01 bản.

            BÊN CHO THUÊ                                BÊN THUÊ
         (Ký và ghi rõ họ tên)                      (Ký và ghi rõ họ tên)



              TÔ VĂN SANG
''';
  }

  static Future<File> generateWordContract(RoomModel room) async {
    final content = generateContractContent(room);
    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}/Hop_Dong_Phong_${room.roomNumber}.doc');
    return await file.writeAsString(content);
  }
}
