# Còi cảnh báo GPIO5 — firmware 1.16.0 / 2.0.3-demo

## Chức năng

| Điều kiện | Nhịp còi | Dừng khi |
|---|---|---|
| Sai PIN đủ ngưỡng, mặc định **lần thứ 5** | Hai bíp ngắn mỗi giây | Hết khóa nhập PIN 30 giây hoặc chủ cửa chọn xử lý trên app |
| Cảm biến xác nhận cửa mở liên tục đủ thời gian cài đặt | Một bíp nhắc mỗi 1,5 giây | Cảm biến xác nhận cửa đóng |

PIN trên TFT và bàn phím HX-543 dùng cùng bộ đếm. Chỉ một lượt gửi PIN đủ 6 số mới được xác thực; nhập đúng trước khi bị khóa sẽ xóa số lần sai liên tiếp. PIN quản trị cũng dùng cơ chế giới hạn thử sai hiện có. Cảnh báo bắt đầu **ngay khi chạm ngưỡng**, không đợi lần thứ 6 ở cấu hình mặc định 5.

Cảnh báo mở cửa theo dõi trạng thái vật lý của cảm biến, kể cả cửa mở sẵn lúc thiết bị vừa sẵn sàng hoặc không có lệnh mở khóa trước đó. Đóng cửa sẽ bắt đầu lại một khoảng theo dõi mới cho lần mở tiếp theo. Không tự điều khiển servo từ chức năng còi.

Nếu vừa có sai PIN vừa có cửa mở lâu, nhịp sai PIN được ưu tiên. Đóng cửa không xóa cảnh báo PIN còn trong 30 giây; hết khóa PIN nhưng cửa vẫn mở lâu thì còi tiếp tục theo nhịp cửa mở.

## Cài trong app

Mở **cửa đang sở hữu → Cài đặt thiết bị → Hẹn giờ**:

1. **Cảnh báo khi cửa mở quá:** 10–600 giây, mặc định phía backend 60 giây.
2. **Cảnh báo và khóa PIN sau số lần sai:** 1–10 lần, mặc định 5.
3. Bấm **Lưu cài đặt**.
4. Chờ **Đã đồng bộ** và dòng xác nhận gồm thời gian mở cửa, ngưỡng sai PIN. App chỉ xác nhận khi nhận được các giá trị thiết bị đã báo lại, không chỉ dựa vào lưu thành công trên máy chủ.

Ngưỡng được lưu trên chip để dùng khi mất Wi-Fi/MQTT. Lần thay đổi mới trong app cần thiết bị nối lại để nhận cấu hình. Hạ ngưỡng khi số lần sai hiện tại đã đủ ngưỡng mới sẽ kích hoạt khóa/còi; tăng ngưỡng không hủy một phiên khóa 30 giây đang diễn ra.

Còi không chạy khi chip chưa nhận chủ/chưa hoàn tất thiết lập, đang hiệu chỉnh phần cứng, reset, OTA hoặc có lỗi bộ nhớ. Từ 1.16.0 / 2.0.3-demo, cảnh báo sai PIN trên app có **Cửa vẫn an toàn** và **Tạm thời khóa cửa**: cả hai tắt chuông, lựa chọn đầu cho nhập PIN lại, lựa chọn sau bật tạm khóa. Chỉ chuyển Đã xử lý sau ACK từ chip. Xem [luồng xử lý cảnh báo PIN](XU_LY_CANH_BAO_PIN.md). Các nút Đã xem/Đã xử lý của cảnh báo khác không gửi lệnh tắt còi.

Backend dùng cùng ngưỡng `pinFailureLimit` cho cảnh báo sai PIN trên app. Cảnh báo lịch sử backend giữ quy tắc đếm trong 5 phút; bộ đếm khóa/còi trên cửa dùng số lần sai liên tiếp. Đây là hai khoảng theo dõi khác nhau, không phải lệnh app trực tiếp bật còi.

## Chân điều khiển

**GPIO5**, active-HIGH, không trùng TFT/cảm ứng, RC522, UART vân tay, servo, reed hoặc HX-543 trong sơ đồ hiện tại. Còi chủ động được bật/tắt theo nhịp, không cần chiếm kênh PWM của servo.

Ở lượt thử bàn, người dùng xác nhận nối **còi (+) → GPIO5, còi (−) → GND** và đã nghe tiếng còi. GPIO này vẫn chỉ cung cấp mức 3.3V; lượt thử không đo dòng tiêu thụ hoặc xác nhận khả năng chịu tải lâu dài. Với còi dùng nguồn 5V qua driver, GPIO5 là tín hiệu điều khiển, nguồn driver và ESP32 dùng GND chung; xem [phần cứng và sơ đồ chân](../hardware/README.md).
