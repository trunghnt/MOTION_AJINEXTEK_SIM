## B.5 Hướng dẫn sử dụng

### B.5.1 Điều kiện và cài đặt `[SD]`

| Hạng mục | Yêu cầu |
|---|---|
| Hệ điều hành / phần mềm | Windows x64; MATLAB R2025a |
| Trình biên dịch (chỉ để dùng Code IDE) | MinGW-w64 GCC: (a) giải nén bản WinLibs x86_64 *posix-seh-ucrt* sao cho có `<thư mục ứng dụng>\tools\mingw64\bin\g++.exe`; hoặc (b) đặt biến môi trường `AXSIM_MINGW` trỏ tới thư mục `mingw64`; hoặc (c) cài Add-On "MATLAB Support for MinGW-w64" của MathWorks rồi đặt thư mục `bin` vào PATH; hoặc (d) bất kỳ `g++` nào có trong PATH |
| Tường lửa | Mô phỏng chỉ lắng nghe `127.0.0.1:55200` (cổng nội bộ); nếu được hỏi, cho phép MATLAB |
| Giấy phép | Add-On MinGW của MathWorks miễn phí với người dùng MATLAB có bản quyền; WinLibs/MinGW-w64 là phần mềm mã nguồn mở (GPL kèm GCC Runtime Library Exception); chương trình do người dùng biên dịch không bị ràng buộc GPL (xem tệp giấy phép đi kèm bộ biên dịch) |

Cài đặt: mở `AjinextekSim.mlappinstall` trong MATLAB (nhấp đúp ở Current Folder) hoặc `matlab.apputil.install('AjinextekSim.mlappinstall')`; ứng dụng xuất hiện ở thẻ **Apps**. Khởi động: nhấp biểu tượng ứng dụng hoặc gõ `AjinextekSim` (từ thư mục ứng dụng). Tùy chọn: `AjinextekSim('Port', <số cổng>)`.

### B.5.2 Bố cục giao diện `[SD]`

| Vùng | Nội dung |
|---|---|
| Thanh tiêu đề | Tên sản phẩm; **bộ chọn hệ cơ khí** (a–d); tab **Simulator** / **Code IDE**; huy hiệu `client` (có chương trình đang kết nối), `library` (đã `AxlOpen` chưa), thời gian mô phỏng (kèm số bước trễ nếu có) |
| Thanh công cụ (dùng chung hai tab) | **Save**, **Check**, **Build**, **Build & Run**, **Stop**, trạng thái chạy, danh sách **Exercises**, tên dự án, menu **View**, nút **Output** (ẩn/hiện khay output) |
| Khay Output | Tab *Build output*, *Problems* (kèm số lỗi), *Program output*, nút Clear |

### B.5.3 Tab Simulator `[SD]`

**Cột trái — bảng điều khiển (tác động lên trục đang chọn):**

| Thẻ | Chức năng |
|---|---|
| Axis (chỉ hệ nhiều trục) | Chọn trục; *Servo ON all* / *Servo OFF all*. Bảng điều khiển, đồ thị và bảng trạng thái theo trục được chọn |
| Thẻ dụng cụ của máy | Gantry: van keo, laser, độ nghiêng bề mặt, làm sạch kính, xóa va chạm. Pick-up / SCARA: đóng/mở gripper, khôi phục phôi (và khay), xóa va chạm |
| Digital I/O (module 0) | 8 bit DI và 8 bit DO (nhấp để đảo); máy cập nhật các bit cảm biến thuộc quyền của nó |
| MPG hand-wheel | Quay tay quay MPG ±1, ±10 xung (tác động tới trục được cấp phép bằng `AxmMPGSetEnable`) |
| Servo & safety | Servo ON/OFF, Alarm reset, ngõ vào E-STOP (chốt) |
| Motion command | Chế độ tuyệt đối/tương đối, vị trí, vận tốc, gia tốc, giảm tốc; **Move**, **Stop**, **E-Stop**; **Jog −/+** (giữ nút); **Home search**; **Zero positions** |
| Limit configuration | Mức tích cực limit +/−, kiểu dừng, mức cảm biến home, giới hạn mềm + hai giá trị và kiểu dừng |
| Motion control parameters | Unit và Pulse, profile vận tốc, jerk %, chế độ vị trí, đơn vị gia tốc, Max/Min velocity |
| Home search configuration | Chiều, tín hiệu, pha Z, 4 vận tốc, 2 gia tốc, thời gian xóa, offset |
| Mechanics (editable model) | Sửa thông số cơ khí của trục đang chọn: bước vít, hành trình, khối lượng, mô-men đỉnh, quán tính rotor, ma sát, xung/vòng, độ lợi servo, ngưỡng sai lệch, tham số vật bị đẩy; **Apply**, **Defaults** |

**Giữa — cảnh 3D và đồ thị.** Cảnh 3D: kéo chuột để xoay, cuộn để phóng/thu; nút *Reset view*, *Follow* (camera đi theo), *Reset object* (chỉ hệ vít me). HUD hiển thị trục, vị trí lệnh/thực, sai lệch, vận tốc, mô-men. Bốn đồ thị (vị trí, vận tốc, gia tốc, mô-men) cửa sổ 10 s, theo trục đang chọn, đơn vị mm hoặc độ.

**Cột phải — trạng thái.** *All axes* (vị trí, trạng thái, cờ +L/−L/H từng trục); *System status* (servo, alarm, limit, home, in-position, đang chạy, vị trí lệnh/thực, sai lệch, vận tốc lệnh, mô-men, các từ trạng thái dạng hex, kết quả home, Unit/Pulse, lực tiếp xúc ở hệ vít me); *API monitor* (lời gọi gần nhất kèm mã trả về; xanh = mô phỏng đầy đủ, vàng = chỉ lưu tham số, đỏ = không hỗ trợ).

**Quy trình ví dụ — thử một chuyển động bằng tay:** (1) chọn trục; (2) bấm *Servo ON*; (3) nếu cần, *Home search*; (4) nhập vị trí, vận tốc, gia tốc → *Move*; (5) quan sát cảnh 3D và đồ thị; (6) *Stop* hoặc *E-Stop* để dừng; nếu có alarm, bấm *Alarm reset*.

### B.5.4 Tab Code IDE `[LT][SD]`

| Vùng/chức năng | Cách dùng |
|---|---|
| Cây tệp (trái) | Nhấp để mở tệp; chuột phải để đổi tên/xóa (xóa khi để trống ô nhập rồi xác nhận); *+ File*, *+ Folder*, *↻*; *New project* tạo dự án từ template của máy hiện tại; *Open project* chọn một thư mục dự án |
| Trình soạn thảo | CodeMirror: tô màu C++, ngoặc tự đóng, `Ctrl-F` tìm, `Ctrl-/` chú thích; tab nhiều tệp, dấu ● là chưa lưu |
| Save / Check / Build / Build & Run / Stop | `Ctrl-S` lưu mọi tệp đã sửa; **Check** (`F7`) kiểm tra cú pháp không liên kết; **Build** (`F6`); **Build & Run** (`F5`) biên dịch rồi "nạp" và chạy trên bộ điều khiển mô phỏng; **Stop** dừng chương trình (trạng thái trục giữ nguyên như bộ điều khiển thật) |
| Problems | Danh sách lỗi/cảnh báo; nhấp để nhảy tới dòng; dòng lỗi được tô nền và có dấu ở lề |
| Program output | Kết quả `printf` của chương trình (không đệm) |
| README preview | Hiển thị README của dự án |
| Cột phải | **Cheat sheet** (tra API tiếng Việt) và **Live system** (trạng thái trục và API monitor thu nhỏ) |

**Lưu ý lập trình:** header vendor chỉ biên dịch bằng C++ — dùng tệp `.cpp`. Mọi dự án nằm trong `Documents\AjinextekSimProjects\<máy>\<dự án>`.

### B.5.5 Cheat sheet API `[LT][SD]`

1. Mở tab Code IDE, cột phải, tab *Cheat sheet*.
2. Gõ từ khóa (tên hàm hoặc từ trong chức năng); lọc theo nhóm (ví dụ `AxmMove`, `AxmSignal`) hoặc chọn *Có mô tả (tài liệu)*.
3. Nhấp một hàm để xem: chữ ký, mức mô phỏng, chức năng, bảng biến (kiểu, hướng vào/ra, ý nghĩa), giá trị trả về, mô tả, ví dụ.
4. Nút **Chèn ví dụ vào editor**, **Chèn lời gọi hàm**, **Sao chép**.
5. Hàm không có trong hai tài liệu vendor chỉ có chữ ký (ghi rõ trong mục).

### B.5.6 Bài tập lập trình `[SD][LT]`

1. Chọn bài trong danh sách **Exercises** (thanh công cụ): ứng dụng tự chuyển sang hệ cơ khí của bài, tạo dự án `Ex<NN>_<tên>` và mở `README.md`.
2. Đọc mục tiêu, tiêu chí đạt, bảng hàm API (kèm số trang tài liệu) và gợi ý.
3. Điền các khối `TODO` trong `src\main.cpp`; dùng Cheat sheet để tra hàm.
4. **Build & Run**; đối chiếu kết quả ở *Program output*, cảnh 3D và bảng trạng thái với tiêu chí đạt.
5. Danh sách 18 bài ở bảng B.6.9. Không có chấm điểm tự động.

### B.5.7 Dùng chương trình ngoài IDE `[LT]`

```text
g++ -std=c++17 -I <ứng dụng>\lib\Ajinextek\AXL\include\c-cpp main.cpp -L <ứng dụng>\runtime -lAXL -o app.exe
set AXSIM_PORT=55200        (tùy chọn)
```
Đặt `runtime\AXL.dll` cạnh `app.exe` và chạy khi ứng dụng mô phỏng đang mở. **Chuyển sang phần cứng thật:** liên kết với `lib\Ajinextek\AXL\binaries\x64\link\AXL.lib` và dùng `AXL.dll` của vendor (cần driver Ajinextek); không đổi mã nguồn. Giao thức văn bản ở bảng B.6.5 cho phép viết ứng dụng khách bằng ngôn ngữ khác.

### B.5.8 Bố cục: kéo, ẩn, thu gọn `[SD]`

- **Thanh chia**: kéo các thanh mỏng giữa bảng điều khiển / cảnh 3D / cột trạng thái, giữa cảnh 3D và đồ thị, giữa cây tệp / editor / cột phải, và phía trên khay Output. **Nhấp đúp** một thanh chia để ẩn/hiện vùng bên cạnh.
- **Menu View**: bật/tắt từng vùng (bảng điều khiển, cột trạng thái, đồ thị, cây tệp, cột phải, khay Output), từng đồ thị trong bốn đồ thị; *Collapse all* / *Expand all* các thẻ; *Reset layout*.
- Nhấp tiêu đề thẻ để gập/mở. Bố cục được ghi nhớ (nếu trình duyệt nhúng cho phép lưu trữ cục bộ).

### B.5.9 Xử lý sự cố `[SD][LT]`

| Hiện tượng | Nguyên nhân thường gặp | Cách xử lý |
|---|---|---|
| Build báo không tìm thấy trình biên dịch | Chưa cài MinGW-w64 / chưa đặt `AXSIM_MINGW` | Cài theo B.5.1 |
| Lỗi biên dịch trong `AXM.h` ("expected ')' before '='") | Biên dịch bằng C thay vì C++ | Đổi đuôi tệp thành `.cpp` |
| Chương trình in "cannot reach simulator" | Ứng dụng chưa chạy hoặc khác cổng | Mở ứng dụng; kiểm tra `AXSIM_PORT` / tham số `Port` |
| Lời gọi trả 1053 | Chưa gọi `AxlOpen` | Gọi `AxlOpen(7)` trước |
| Lời gọi trả 1054 | Hàm mức 3 (EtherCAT, firmware…) | Không hỗ trợ trong mô phỏng |
| Lệnh chuyển động trả 4152 | Trục đang chạy | Chờ `AxmStatusReadInMotion` = 0 hoặc dừng trục |
| Lệnh trả 4113 / 4254 / 4255 | Vận tốc ngoài giới hạn / Unit = 0 / gia tốc không hợp lệ | Kiểm tra `AxmMotSetMoveUnitPerPulse`, `AxmMotSetMaxVel` và tham số lệnh |
| Trục không chạy dù lệnh thành công | Servo chưa bật, alarm, hoặc limit tích cực do cấu hình sai mức | `AxmSignalServoOn`, đọc `AxmStatusReadMechanical`, kiểm tra mức limit (mặc định tiếp điểm B) |
| Alarm 24 | Sai lệch bám vượt ngưỡng (gia tốc quá lớn hoặc vật cản) | Giảm gia tốc/vận tốc; *Alarm reset* |
| Alarm 99 | Va chạm cơ khí (Z chạm kính ở gantry; hạ Z khi bàn xoay đang quay ở pick-up) | *Alarm reset* và *Clear collision*; sửa trình tự chương trình |
| Số bước trễ (lag) tăng | MATLAB quá tải (đang build, đang vẽ…) | Đợi, hoặc đóng bớt ứng dụng khác |
| Cổng 55200 đã bị dùng | Còn tiến trình MATLAB/ứng dụng cũ | Đóng tiến trình cũ hoặc dùng `AjinextekSim('Port', ...)` |

---
