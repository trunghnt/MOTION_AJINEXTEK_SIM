# Ajinextek Motion Simulator — Hướng dẫn cài đặt và sử dụng cho người mới

Tài liệu này dành cho người vừa nhận source code và chưa biết gì về dự án. Làm lần lượt từng bước từ mục 1 đến mục 6 là có thể chạy được chương trình C++ đầu tiên trên bộ mô phỏng. Các mục sau là tham khảo.

---

## 0. Đây là gì?

Ứng dụng MATLAB mô phỏng bộ điều khiển chuyển động **Ajinextek** (board PCI-N804, thư viện AXL 5.1.0.3). Ứng dụng có hai phần:

| Phần | Công dụng |
|---|---|
| **Simulator** | Bảng điều khiển, mô hình 3D, bảng trạng thái và đồ thị vị trí/vận tốc/gia tốc/mô-men của hệ cơ khí mô phỏng |
| **Code IDE** | Soạn, biên dịch (MinGW-w64) và chạy chương trình C/C++ của bạn. Chương trình gọi API Ajinextek thật (`AxmMovePos`, `AxmHomeSetStart`…) nhưng gọi vào bản mô phỏng, nên không cần phần cứng |

Có 4 hệ cơ khí để chọn: **a** vít me 1 trục, **b** gantry XYZ, **c** bàn xoay + trục pick-up, **d** bàn xoay + robot SCARA. Có 18 bài tập lập trình kèm README và code mẫu.

Cơ chế hoạt động ngắn gọn: chương trình của bạn nạp `AXL.dll` giả lập. DLL này gửi lời gọi hàm qua TCP (`127.0.0.1`, cổng 55200) tới MATLAB, nơi mô hình servo–cơ khí chạy với bước 1 ms. Kết quả trả về cho chương trình và hiển thị trên giao diện.

---

## 1. Yêu cầu hệ thống

| Hạng mục | Yêu cầu |
|---|---|
| Hệ điều hành | Windows 10/11 64-bit |
| MATLAB | **R2025a** (phiên bản đã dùng để phát triển và kiểm thử) |
| Trình biên dịch C++ | **MinGW-w64** (mục 3). Không đi kèm gói cài, phải tự tải |
| Python 3 | **Không cần** để dùng ứng dụng. Chỉ cần nếu muốn sinh lại shim/cheat sheet/bài tập (mục 9) |
| Phần cứng Ajinextek | Không cần |
| Mạng | Không cần Internet khi chạy. Giao diện chạy offline. Chỉ có kết nối nội bộ `127.0.0.1` |

Lưu ý chưa xác minh: tôi chưa kiểm tra phiên bản MATLAB khác R2025a và chưa kiểm tra yêu cầu toolbox tối thiểu. Ứng dụng dùng `uihtml`, `tcpserver` và JVM có sẵn của MATLAB. Nếu gặp lỗi thiếu hàm `tcpserver`, gõ `ver` trong MATLAB để xem toolbox đã cài.

---

## 2. Cấu trúc thư mục (chỉ những phần bạn cần biết)

```
Ajinextek_Sim_v2/
├── AjinextekSim.m      <- điểm vào: gõ AjinextekSim trong MATLAB
├── app/+axsim/         <- mã MATLAB (mô hình servo, board, server TCP, giao diện)
├── web/                <- giao diện HTML/JS (Three.js, CodeMirror), chạy offline
├── runtime/            <- AXL.dll giả lập + libAXL.dll.a dùng khi build
├── template/           <- dự án mẫu cho 4 hệ cơ khí
├── exercises/          <- 18 bài tập (README + code mẫu)
├── lib/Ajinextek/AXL/  <- SDK của hãng (header, README)
├── document/           <- tài liệu hãng (PDF) và tài liệu dự án
├── tools/              <- công cụ sinh mã/đóng gói; nơi đặt mingw64
├── tests/              <- kịch bản kiểm thử
└── dist/AjinextekSim.mlappinstall   <- gói cài đặt
```

---

## 3. Cài trình biên dịch MinGW-w64

Code IDE cần `g++.exe` để biên dịch chương trình của bạn. Ứng dụng tìm theo thứ tự:

1. Biến môi trường `AXSIM_MINGW` (thư mục chứa `bin\g++.exe`)
2. Thư mục `tools\mingw64` trong source
3. `g++` có trong `PATH`

**Cách khuyến nghị (cho bản chạy từ source):**

1. Tải bản **WinLibs** (https://winlibs.com), loại *x86_64, UCRT, POSIX threads, SEH*, GCC **16.2.0**. Đây là bản đã dùng để kiểm thử (`g++ (MinGW-W64 x86_64-ucrt-posix-seh, built by Brecht Sanders, r3) 16.2.0`). Bản khác chưa được kiểm thử.
2. Giải nén sao cho có đường dẫn `Ajinextek_Sim_v2\tools\mingw64\bin\g++.exe`.
3. Kiểm tra: mở PowerShell tại thư mục dự án và chạy

```powershell
.\tools\mingw64\bin\g++.exe --version
```

Kết quả hiện dòng bắt đầu bằng `g++.exe (MinGW-W64 ...) 16.2.0`.

**Nếu cài bằng file `.mlappinstall`:** gói không chứa trình biên dịch và thư mục cài của MATLAB không phải nơi nên giải nén vào. Giải nén MinGW ở một thư mục tuỳ ý (ví dụ `C:\mingw64`) rồi đặt biến môi trường người dùng `AXSIM_MINGW=C:\mingw64`. Khởi động lại MATLAB sau khi đặt biến. Hoặc dùng `setenv('AXSIM_MINGW','C:\mingw64')` ngay trong MATLAB trước khi chạy ứng dụng.

---

## 4. Chạy ứng dụng

### Cách A. Chạy trực tiếp từ source (dễ nhất)

Trong MATLAB:

```matlab
cd 'E:\đường\dẫn\tới\Ajinextek_Sim_v2'
AjinextekSim
```

Cửa sổ "Ajinextek Motion Simulator" xuất hiện sau vài giây.

Tuỳ chọn cổng TCP (khi cổng 55200 đang bị chiếm): `AjinextekSim('Port', 55201)`. Cổng này là phía ứng dụng. Chương trình C++ được IDE chạy sẽ tự nhận đúng cổng.

### Cách B. Cài bằng gói `.mlappinstall`

1. Trong MATLAB, thẻ **APPS** → **Install App** → chọn `dist\AjinextekSim.mlappinstall` (hoặc nhấp đúp file).
2. Mở app từ thẻ APPS, hoặc gõ `AjinextekSim` trong Command Window.
3. Làm bước đặt `AXSIM_MINGW` ở mục 3.

### Kiểm tra ứng dụng khởi động tốt

- Hai thẻ **Simulator** và **Code IDE** xuất hiện.
- Thanh phía trên có các nhãn `client: none` và `library: closed` (chưa có chương trình nào kết nối). Đó là trạng thái bình thường.
- Bộ chọn hệ cơ khí ghi "a. Ball-screw axis (1 axis)".
- Mô hình 3D hiển thị. Đồng hồ `t = … s` đang tăng.

---

## 5. Bài thử đầu tiên: điều khiển bằng bảng điều khiển (không cần code)

1. Mở thẻ **Simulator**.
2. Ở thẻ **Servo & safety** (cột trái), nhấn **Servo ON**. Dòng *Servo ready* ở cột phải chuyển xanh.
3. Ở thẻ **Motion command**:
   - Mode = Absolute, **Position = 100**, Velocity = 50, Accel/Decel = 500
   - Nhấn **Move**.
4. Xe trượt trên mô hình 3D đi tới vị trí 100 mm. Đồ thị cập nhật. *In motion* sáng khi đang chạy.
5. Thử **Jog +** (giữ chuột để chạy, nhả để dừng), **Stop**, **E-Stop**.
6. Thử **Home search**: xe đi tìm cảm biến home (vùng 100–120 mm) rồi đặt bộ đếm về 0.

Điều cần nhớ:
- Mặc định **1 đơn vị = 1 mm** (với trục xoay là 1°). Dòng *Unit scale* dưới ô Velocity hiển thị quy đổi hiện hành.
- **Nếu Servo OFF**, bộ đếm lệnh vẫn chạy nhưng cơ khí đứng yên. Ứng dụng sẽ báo cảnh báo. Có nút **Servo ON + Move** để làm cả hai việc.
- Nếu chương trình C++ của bạn đặt lại Unit/Pulse (`AxmMotSetMoveUnitPerPulse`), các số trên bảng điều khiển sẽ tính theo đơn vị đó.

---

## 6. Bài thử thứ hai: chạy chương trình C++ trên bộ mô phỏng

1. Mở thẻ **Code IDE**.
2. Cột trái là cây dự án. Dự án khởi đầu tên **Starter** (bản sao của `template\screw`), gồm `README.md` và `src\main.cpp`. Nhấp `README.md` để đọc các bước hướng dẫn, nhấp `src\main.cpp` để xem code.
3. Nhấn **Build & Run** (F5):
   - Thẻ *Build output* hiện nhật ký biên dịch.
   - Nếu có lỗi, thẻ *Problems* liệt kê, nhấp vào dòng để nhảy tới vị trí lỗi trong editor.
   - Nếu biên dịch thành công, chương trình chạy; kết quả `printf` hiện ở *Program output*.
4. Chuyển sang thẻ **Simulator** trong lúc chương trình chạy: cơ khí chuyển động theo lệnh của code. Nhãn `client: connected`, `library: open` và bảng **API monitor** (cột phải) hiển thị từng lời gọi hàm và mã trả về.
5. Nút **Stop** dừng chương trình. Trục giữ nguyên trạng thái, giống bộ điều khiển thật.

Các nút khác: **Check** (F7) kiểm tra cú pháp, **Build** (F6) chỉ biên dịch, **Save**.

Dự án của bạn được lưu ở `Documents\AjinextekSimProjects\<tên hệ>\<tên dự án>`. Có thể tạo dự án mới, đổi tên, xoá file ngay trong cây dự án.

---

## 7. Dùng các hệ cơ khí và bài tập

- **Đổi hệ cơ khí:** dùng hộp chọn ở thanh trên cùng (a, b, c, d). Cây dự án chuyển sang dự án mẫu của hệ đó.
- **Bài tập:** hộp **Exercises…** trên thanh công cụ. Chọn một bài để mở dự án có sẵn `README.md` (đề bài, hàm cần dùng, kết quả mong đợi) và code khởi đầu. Hệ cơ khí tự chuyển theo bài. Danh sách 18 bài nằm trong `exercises\index.json`. Chưa có chấm điểm tự động.
- **Cheat sheet API:** trong Code IDE có bảng tra các hàm AXL/AXM (tên hàm, tham số, chức năng, ví dụ, tiếng Việt). Có 1126 hàm; 182 hàm có mô tả theo tài liệu hãng, các hàm còn lại chỉ có chữ ký.
- **Mức mô phỏng của từng hàm** (màu trong API monitor): xanh = mô phỏng đầy đủ; vàng = chỉ lưu/trả tham số; đỏ = không hỗ trợ (trả mã 1054, ví dụ EtherCAT).

Cách bố trí giao diện: kéo thanh chia giữa các vùng để đổi kích thước, menu **View** để ẩn/hiện từng vùng.

---

## 8. Dùng code của bạn ngoài IDE

Nếu muốn dùng trình soạn thảo/build riêng, build chương trình với thư viện giả lập (đường dẫn thay theo thư mục dự án):

```
g++ -std=c++17 -I <gốc>\lib\Ajinextek\AXL\include\c-cpp main.cpp -L <gốc>\runtime -lAXL -o app.exe
```

Khi chạy:
1. Mở ứng dụng simulator trong MATLAB (để server TCP lắng nghe).
2. Đặt `AXSIM_PORT` nếu bạn dùng cổng khác 55200.
3. Đặt `<gốc>\runtime` vào `PATH` hoặc copy `AXL.dll` cạnh `app.exe`.
4. Chạy `app.exe`.

Header của hãng phải biên dịch như **C++** (có tham số mặc định). Để chạy cùng mã nguồn trên phần cứng thật, link `lib\Ajinextek\AXL\binaries\x64\link\AXL.lib` và dùng `AXL.dll` + driver của hãng thay cho bản giả lập. Không cần sửa mã.

---

## 9. Dành cho người phát triển tiếp

| Việc | Lệnh | Cần |
|---|---|---|
| Kiểm thử nhanh một trục | trong MATLAB: `run('tests/smoke_axis.m')` | MATLAB |
| Kiểm thử end-to-end (vít me) | `run('tests/run_e2e.m')`; cần `build\e2e_main.exe` đã biên dịch từ `tests\e2e_main.cpp`. Kết quả kỳ vọng ở cuối: `E2E PASSED` | MATLAB + MinGW |
| Kiểm thử tích hợp giao diện | `run('tests/test_app2.m')`, nhật ký ở `build\test_app2.log` | MATLAB + MinGW |
| Sinh lại shim `AXL.dll` | `powershell -File tools\build_runtime.ps1` | Python 3 + MinGW |
| Sinh lại cheat sheet / bài tập | `tools\build_cheatsheet.py`, `tools\gen_exercises.py` | Python 3, `pdftotext` |
| Đóng gói | trong MATLAB: `run('tools/package_app.m')` → `dist\AjinextekSim.mlappinstall` | MATLAB |

Các tài liệu đọc tiếp, theo thứ tự:

1. `document\USER_GUIDE.md`: hướng dẫn sử dụng chi tiết.
2. `document\ARCHITECTURE.md`: thiết kế đã được duyệt (kiến trúc, mô hình vật lý, giả định).
3. `document\PROPOSAL_P1_MACHINES.md`: thông số đề xuất của hệ b, c, d.
4. `document\AI_TECH_DOC_BRIEF.md`: hồ sơ tổng hợp toàn bộ hệ thống (để đưa cho công cụ viết tài liệu kỹ thuật).
5. PDF của hãng trong `document\` và `lib\Ajinextek\AXL\README.md`.

Quy ước nhãn trong mã và tài liệu: `[ARCH]` = đã duyệt trong thiết kế; `[ADDED]` = thông số kỹ thuật do người phát triển thêm (không phải dữ liệu hãng, chỉnh được); `[GIẢ ĐỊNH]` = chưa đối chiếu với phần cứng thật; `[ECAT-UVERIFIED]` = EtherCAT, không mô phỏng.

---

## 10. Xử lý sự cố

| Hiện tượng | Nguyên nhân thường gặp | Cách xử lý |
|---|---|---|
| Báo "No C++ compiler found" khi Build | Chưa có MinGW hoặc ứng dụng không thấy | Làm mục 3; kiểm tra `g++ --version`; với bản cài `.mlappinstall` phải đặt `AXSIM_MINGW` |
| Lỗi "Only one usage of each socket address…" khi mở app | Cổng 55200 đang bị tiến trình khác giữ (ví dụ một MATLAB/ứng dụng chạy sót) | Đóng ứng dụng cũ bằng `delete(app)` hoặc đóng cửa sổ, hoặc chạy `AjinextekSim('Port', 55201)` |
| `client: none` mãi sau khi Run | Chương trình chưa chạy hoặc thoát ngay | Xem *Program output* và mã thoát hiển thị cạnh nút Stop |
| Chương trình báo hàm trả `1053` | Chưa gọi `AxlOpen` | Thêm `AxlOpen(7)` ở đầu chương trình |
| Hàm trả `1054` | Hàm không được mô phỏng (EtherCAT, firmware…) | Xem mục 7 về mức mô phỏng |
| Hàm trả `4152` | Trục đang chuyển động | Chờ xong hoặc dừng trục. Có thể do bạn vừa ra lệnh từ bảng điều khiển cùng trục với chương trình |
| Lệnh từ bảng điều khiển làm trục gần như không nhúc nhích | Chương trình đã đặt Unit/Pulse khác, hoặc Servo OFF | Đọc dòng *Unit scale* trong thẻ Motion command; bật Servo ON |
| Cảnh báo "Servo is OFF…" | Đang ra lệnh khi servo tắt | Bật Servo ON (hoặc dùng *Servo ON + Move*) |
| Báo alarm 24 | Sai lệch bám vượt ngưỡng (vận tốc/gia tốc quá cao, chạm cản) | Nhấn **Alarm reset**, giảm vận tốc/gia tốc |
| Báo alarm 99 | Va chạm cơ khí (hệ b gantry, hệ c/d) | **Clear collision**/**Alarm reset**, lùi trục, kiểm tra lại quỹ đạo |
| Đồng hồ ghi `(lag N)` | MATLAB bận, bước mô phỏng bị bỏ lỡ | Đóng bớt cửa sổ/ứng dụng nặng |
| Giao diện trắng, không hiển thị 3D | Trình duyệt nhúng không khởi tạo được WebGL | Cập nhật driver đồ hoạ; khởi động lại MATLAB |
| Build lỗi `undefined reference to AxlOpen…` | Biên dịch như C, hoặc thiếu `-lAXL` | Dùng đuôi `.cpp`; dùng IDE hoặc lệnh ở mục 8 |

Khi cần dừng hoàn toàn: đóng cửa sổ ứng dụng (chương trình C++ đang chạy sẽ bị dừng theo) hoặc gõ `delete(app)` nếu bạn khởi chạy bằng `app = AjinextekSim`.

---

## 11. Giới hạn cần biết

- Mô phỏng một board PCI-N804 ảo (8 trục) và một hệ cơ khí tại một thời điểm; chỉ một chương trình khách kết nối.
- Mô hình servo–cơ khí đơn giản (không có độ rơ, đàn hồi, nhiễu encoder). Thông số hệ b, c, d là giá trị đề xuất, không phải số đo thiết bị thật.
- Không dùng để xác nhận an toàn máy hay nghiệm thu thiết bị.
- Danh sách đầy đủ các giả định chưa kiểm chứng với phần cứng thật nằm ở mục B.7 của `document\AI_TECH_DOC_BRIEF.md`.
