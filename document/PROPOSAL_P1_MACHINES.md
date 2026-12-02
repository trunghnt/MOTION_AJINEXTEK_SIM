# Đề xuất P1–P3: các hệ cơ khí mới và bộ bài tập (CHỜ DUYỆT)

Trạng thái: **đã được duyệt và đã triển khai (P1-P3)**; bài 8 theo 5 bước của tài liệu AXM (không phải 7). Các giá trị dưới đây là *giá trị kỹ thuật mặc định do người thiết kế đề xuất*,
không phải dữ liệu của Ajinextek; mọi giá trị sẽ chỉnh được trên giao diện (giống hệ vít me).
Nguồn hành vi API: AXM_REF (mục Interpolation tr. 504, Continuous Interpolation tr. 545, Trigger tr. 595, Gantry tr. 621,
CRC tr. 632, MPG tr. 641; Home Search Drive tr. 61). Các mục này sẽ được đọc kỹ trước khi lập trình từng nhóm hàm.

## 1. Bản đồ bài tập → hệ cơ khí → trục

Board mô phỏng giữ nguyên PCI-N804 (8 trục). Quy ước số trục:

| Hệ | Trục | Ý nghĩa |
|----|------|---------|
| a. Vít me | 0 | vít me 1 trục (đã có) |
| b. Gantry XYZ | 0 = X (master), 1 = Y, 2 = Z, 3 = X2 (slave của X, cho bài 14) | cổng giao đôi X |
| c. Bàn xoay + pick-up | 0 = bàn xoay (chia độ), 1 = Z pick-up (lên/xuống), 2 = kẹp (đóng/mở, I/O) | |
| d. Bàn xoay + SCARA | 0 = bàn xoay, 1 = J1, 2 = J2, 3 = Z, 4 = J4 (xoay đầu gắp) | SCARA 4 bậc tự do |

| Bài | Hệ | Hàm API chính (tài liệu) |
|-----|----|--------------------------|
| 1 Init & Axis Info | b | `AxlOpen`, `AxmInfo*` |
| 2 Unit/Pulse, giới hạn vận tốc | a | `AxmMotSetMoveUnitPerPulse`, `AxmMotSetMaxVel/MinVel` |
| 3 Bảo vệ, soft limit, servo on/alarm | a | `AxmSignalSetLimit/SetSoftLimit/ServoOn/ServoAlarmReset` |
| 4 I/O đa năng trên trục | a | `AxmSignalReadInput/WriteOutput` (bit, word) |
| 5 PTP trapezoid vs S-curve | a | `AxmMotSetProfileMode`, `AxmMoveStartPos` |
| 6 Jog, MoveStop, EStop | a | `AxmMoveVel`, `AxmMoveStop`, `AxmMoveEStop` |
| 7 Touch probe, chốt vị trí | b | `AxmMoveSignalCapture`, `AxmMoveGetCapturePos` |
| 8 Homing nhiều bước | a | `AxmHomeSet*` (số bước: xem câu hỏi Q1) |
| 9 Giám sát động lực học | a | `AxmStatusRead*` |
| 10 PTP đa trục | b | `AxmMoveStartMultiPos` / `AxmMoveMultiPos` |
| 11 Nội suy Line/Circle/Helix | b | `AxmLineMove`, `AxmCircle*Move`, `AxmHelix*Move` |
| 12 Hàng đợi nội suy liên tục | b | `AxmContiSetAxisMap`, `AxmContiBeginNode/EndNode`, `AxmContiStart` |
| 13 Override on-the-fly, CRC | a | `AxmOverride*`, `AxmCrc*` |
| 14 Gantry, Link, Trigger, MPG | b | `AxmGantrySetEnable`, `AxmLinkSetMode`, `AxmTrigger*`, `AxmMpg*` |
| 15 Tra keo kính điện thoại | b | nội suy + ngõ ra trigger |
| 16 Bàn xoay chia độ 6 vị trí + gắp | c | PTP + I/O liên động |
| 17 SCARA xếp phôi khay 3×2 `[ECAT-UVERIFIED]` | d | AXM thường; lệnh EtherCAT chỉ là stub UNVERIFIED |
| 18 Dò chạm 3 điểm + khắc laser | b | `AxmMoveSignalSearch/Capture`, trigger |

Bài 1 dùng hệ b: chỉ cần truy vấn (`AxmInfoGetAxisCount` = 8, trục 0–3 có cơ khí).

## 2. Bảng thông số mặc định đề xuất

### b. Gantry XYZ

| Tham số | Giá trị đề xuất |
|---------|-----------------|
| Hành trình X / Y / Z | 400 / 300 / 100 mm |
| Bước vít me X, Y, Z | 20 / 10 / 5 mm/vòng |
| Servo X, Y, Z | 400 W, 3000 rpm (như hệ a) |
| Khối lượng di động | X (cổng) 12 kg, Y 6 kg, Z 2 kg |
| X2 (slave của X) | cùng thông số X, lệch cơ khí ban đầu 0 mm |
| Cảm biến | ±limit tại 5 mm từ hai đầu mỗi trục; home dog tại 20 mm (X,Y), 10 mm (Z) |
| Đầu dò chạm (touch probe) | gắn đầu trục Z, ngõ vào số, chạm mặt phôi |
| Bàn phôi | mặt phẳng ở Z = 0 (mặt bàn); phôi kính 150 × 70 × 1 mm ở giữa bàn |
| Đầu tra keo / laser | ngõ ra số điều khiển van tra keo / laser theo vị trí |
| Mặt phôi nghiêng (bài 18) | mặt phẳng ẩn nghiêng 0,3° quanh X và 0,2° quanh Y (chỉnh được) |

### c. Bàn xoay chia độ + pick-up

| Tham số | Giá trị đề xuất |
|---------|-----------------|
| Bàn xoay | servo 200 W + hộp số 1:10, vô hạn vòng, 6 vị trí (60°/vị trí), quán tính tải 0,02 kg·m² |
| Trục Z pick-up | hành trình 80 mm, bước vít me 10 mm, khối lượng 1,5 kg |
| Kẹp | xi lanh/kẹp điện đóng–mở bằng 1 ngõ ra, cảm biến đóng/mở = 2 ngõ vào, thời gian đóng 150 ms |
| Phôi | 6 phôi hình trụ Ø 20 mm trên bàn xoay, 1 phôi mỗi vị trí; liên động: chỉ hạ Z khi bàn xoay dừng |

### d. Bàn xoay + SCARA

| Tham số | Giá trị đề xuất |
|---------|-----------------|
| SCARA | link 1 = 200 mm, link 2 = 150 mm; J1, J2 ±130°; Z hành trình 100 mm; J4 vô hạn |
| Truyền động | servo 200 W + hộp số 1:50 (J1, J2), 100 W trực tiếp (Z, J4) (mô phỏng qua trục AXM) |
| Khay | khay 3 × 2, bước 40 mm, đặt cách tâm đế 250 mm |
| Bàn xoay | như hệ c (nguồn phôi) |
| EtherCAT | không mô phỏng giao thức; trục là trục AXM thường, mọi lệnh `AxlECat*` trả `1054` kèm nhãn UNVERIFIED |

## 3. Kế hoạch triển khai

1. **P1a** Tổng quát hóa lõi: `Machine` chọn số trục và mô hình vật lý; scene 3D theo máy.
2. **P1b** Hệ b + các hàm API mới: PTP đa trục, nội suy (Line/Circle/Helix), hàng đợi liên tục, Gantry, Link, Trigger, MPG, CRC, Signal Capture.
3. **P2** Hệ c, d.
4. **P3** Bộ 18 bài tập: mỗi bài = thư mục có `README.md` (mục tiêu, yêu cầu, tham chiếu trang tài liệu) + `main.cpp` có sẵn khung `TODO`, gắn vào đúng máy.
   Chấm tự động chưa làm (đã thống nhất: trước mắt chỉ README + code mẫu).

## 4. Câu hỏi còn mở (không tự giả định)

| # | Câu hỏi |
|---|---------|
| Q1 | Bài 8 "dò gốc 7 bước": tôi sẽ đối chiếu *Home Search Drive* (tr. 61). Nếu tài liệu có số bước khác 7, tôi sẽ báo lại và đề xuất cách đặt tên bài (ví dụ "multi-step"). |
| Q2 | Bài 10 dùng hệ b nhưng tài liệu có cả `AxmMoveStartMultiPos` và `AxmMoveMultiPos`; bài sẽ dạy cả hai nếu cả hai có trong tài liệu. Đồng ý? |
| Q3 | Bảng thông số ở mục 2 có đồng ý không, hay cần chỉnh giá trị nào? |
| Q4 | Hệ d: bàn xoay dùng chung với hệ c (cùng thông số), chỉ thay tay gắp bằng SCARA — đồng ý? |
