# BỘ HỒ SƠ ĐẦU VÀO ĐỂ VIẾT TÀI LIỆU KỸ THUẬT
## Sản phẩm: Ajinextek Motion Simulator v2 (MATLAB R2025a)

| Mục | Nội dung |
|---|---|
| Tên file | `AI_TECH_DOC_BRIEF.md` (file duy nhất cần gửi cho công cụ AI) |
| Ngày lập hồ sơ | 02-12-2026 |
| Phiên bản sản phẩm mô tả | v2 (gói `AjinextekSim.mlappinstall`), SDK Ajinextek AXL 5.1.0.3 |
| Ngôn ngữ của tài liệu cần viết | Tiếng Việt; tên hàm, biến, file, thuật ngữ chuẩn giữ nguyên tiếng Anh |
| Cách dùng file này | Phần A là **chỉ thị cho người viết** (công cụ AI). Phần B là **dữ liệu nguồn** đã kiểm chứng từ mã nguồn dự án. Toàn bộ tài liệu cần viết phải dựa trên Phần B. |

---

# PHẦN A. CHỈ THỊ CHO CÔNG CỤ AI VIẾT TÀI LIỆU

## A.1 Nhiệm vụ

Hãy viết **một tài liệu kỹ thuật hoàn chỉnh** (khuyến nghị xuất ra Microsoft Word `.docx`, có thể kèm PDF) mô tả sản phẩm "Ajinextek Motion Simulator v2" theo đúng cấu trúc ở mục A.2, định dạng ở mục A.4 và nguyên tắc nội dung ở mục A.5. Chỉ sử dụng thông tin có trong file này; không tra cứu hay bổ sung thông tin ngoài.

## A.2 Cấu trúc bắt buộc của tài liệu cần viết

Tài liệu phải có đúng các phần sau, theo đúng thứ tự (đánh số chương theo hệ 1, 1.1, 1.1.1):

| Phần | Tiêu đề chương | Nội dung bắt buộc | Dữ liệu nguồn trong file này |
|---|---|---|---|
| 0 | Trang bìa, bảng kiểm soát tài liệu, **Mục lục**, danh mục hình, danh mục bảng | Bìa (tên tài liệu, mã, phiên bản, ngày, đơn vị); bảng lịch sử sửa đổi; mục lục tự động nhiều cấp | Mục B.0 |
| 1 | **Kiến trúc hệ thống** | 1.1 **Overview**: sơ đồ khối (Block Diagram) toàn bộ hệ thống và diễn giải từng khối. 1.2 **Kiến trúc theo cây thư mục**: cây thư mục thực tế, vai trò từng thư mục/tệp, quan hệ phụ thuộc. | B.1 và B.2 |
| 2 | **Bản chất kỹ thuật** (theo từng tính năng, từng module) | Với mỗi module: mục đích, giao diện vào/ra, nguyên lý/mô hình toán, tham số chính, điều kiện biên và giới hạn, quan hệ với module khác. | B.3 |
| 3 | **Luồng hoạt động, giải thuật** | Các lưu đồ (Flowchart) và sơ đồ trạng thái/tuần tự kèm diễn giải từng bước, công thức, mã giả. | B.4 |
| 4 | **Hướng dẫn sử dụng** | Cài đặt, khởi động, cách dùng từng tính năng và từng công cụ của sản phẩm (Simulator, Code IDE, Cheat sheet, Bài tập, Bố cục), quy trình làm việc mẫu, xử lý sự cố. | B.5 |
| 5 | **Bảng tra** | Các bảng tra cứu: thuật ngữ/keyword, nhóm cụm tham số, cấu hình, API lập trình, mã trả về, từ điển bit trạng thái, giao thức, danh sách bài tập, danh sách file, giả định/giới hạn. | B.6 |
| Phụ lục | Tài liệu tham chiếu, thuật ngữ viết tắt | Danh sách tài liệu nguồn, từ điển viết tắt | B.7 |

Người đọc mục tiêu: **kỹ sư thiết kế** (quan tâm kiến trúc, mô hình, giới hạn), **kỹ sư lập trình** (quan tâm API, giao thức, mã nguồn, cách mở rộng) và **người sử dụng** (quan tâm thao tác). Vì vậy:

- Đầu tài liệu (sau mục lục) thêm bảng **"Hướng dẫn đọc theo đối tượng"**: mỗi đối tượng nên đọc chương/mục nào trước (ví dụ: người sử dụng → Chương 4 và Chương 5; kỹ sư lập trình → Chương 1, 2, 3, 5; kỹ sư thiết kế → Chương 1, 2, 3 và mục giới hạn).
- Ở mỗi mục lớn, ghi nhãn đối tượng chính trong ngoặc vuông ngay sau tiêu đề: `[TK]` thiết kế, `[LT]` lập trình, `[SD]` sử dụng (có thể nhiều nhãn).

## A.3 Hình vẽ và lưu đồ

- Mọi sơ đồ trong Phần B được cung cấp dưới dạng **mã Mermaid** (khối ```` ```mermaid ````). Hãy **dựng thành hình ảnh** (PNG hoặc SVG, độ phân giải đủ đọc khi in A4) bằng Mermaid CLI/Mermaid Live hoặc vẽ lại bằng công cụ khác (draw.io, Visio) **đúng nội dung** — không thêm, bớt hoặc đổi nghĩa các khối/bước/điều kiện.
- Mỗi hình có số hiệu và chú thích dưới hình: `Hình <chương>.<số>. <tên hình>` và dòng `Nguồn: <file hoặc mục tham chiếu>`.
- Mỗi hình phải được **diễn giải bằng văn bản** ngay phía trước hoặc phía sau (nêu vai trò từng khối/bước và thứ tự).
- Sơ đồ khối tổng quan phải đặt ở đầu mục 1.1; các lưu đồ đặt ở Chương 3, mỗi lưu đồ kèm bảng "Bước — Mô tả — Điều kiện/Công thức" nếu cần.
- Nếu một hình quá rộng cho khổ dọc A4, tách thành hai hình có đánh dấu nối (ví dụ "tiếp theo ở Hình 3.4b") thay vì thu nhỏ đến mức không đọc được.

## A.4 Quy định định dạng văn bản (bắt buộc)

| Hạng mục | Quy định |
|---|---|
| Font chữ | **Times New Roman** cho toàn bộ nội dung |
| Cỡ chữ | **13** cho nội dung chính |
| Dãn dòng | **1,5** (1.5 lines) |
| Căn lề văn bản | **Căn đều hai bên** (Justified) |
| Trình bày chung | Theo chuẩn văn bản kỹ thuật: đánh số chương/mục nhiều cấp, tiêu đề rõ ràng, đoạn văn mạch lạc, thuật ngữ nhất quán, đơn vị SI, số hiệu hình/bảng, tham chiếu chéo, mục lục tự động |

Các điểm sau **không** được người đặt yêu cầu quy định, nên áp dụng theo thông lệ văn bản kỹ thuật và ghi rõ trong "Ghi chú trình bày" ở cuối bảng kiểm soát tài liệu để người đặt yêu cầu có thể đổi:

1. **Tiêu đề** (heading): vẫn Times New Roman cỡ 13, **in đậm**; chương cấp 1 viết HOA; phân biệt cấp bằng đánh số và kiểu chữ (đậm / đậm nghiêng), không đổi font.
2. **Bảng**: Times New Roman, nội dung trong ô căn trái (cột số căn phải), dãn dòng đơn (1,0) để bảng gọn; hàng tiêu đề in đậm, lặp lại ở đầu trang khi bảng dài; chú thích đặt phía trên bảng: `Bảng <chương>.<số>. <tên bảng>`; nguồn đặt dưới bảng. Nếu người đặt yêu cầu áp dụng đúng cỡ 13/1,5 cho cả bảng thì làm theo.
3. **Mã nguồn và tên file/hàm trong dòng**: dùng font đơn cách (Courier New cỡ 11, dãn dòng đơn) để giữ thẳng hàng; đây là ngoại lệ có chủ đích so với "toàn bộ Times New Roman". Khối mã đặt trong khung có nền xám nhạt.
4. **Khổ giấy và lề**: A4 dọc; lề trái 3,0 cm, các lề còn lại 2,0 cm (thông lệ văn bản tiếng Việt); đánh số trang ở chân trang, căn giữa.
5. **Phương trình**: đánh số `(<chương>.<số>)` căn phải; biến giải thích ngay bên dưới.

## A.5 Nguyên tắc nội dung (bắt buộc)

1. **Chính xác và truy vết nguồn.** Mọi thông tin đưa vào tài liệu phải lấy từ file này. Với mỗi bảng, hình, số liệu quan trọng, ghi nguồn (đường dẫn file trong dự án hoặc mục B.x). Không tự thêm thông số, hành vi, tên hàm, số trang hay số liệu chưa có trong file.
2. **Không suy diễn.** Thông tin không có trong file thì ghi rõ "chưa có trong hồ sơ nguồn" hoặc đưa vào danh sách câu hỏi cần xác nhận ở cuối tài liệu; **không tự giả định**.
3. **Giữ nguyên nhãn độ tin cậy.** Các mục gắn nhãn `[GIẢ ĐỊNH]` (giả định chưa xác minh với phần cứng thật), `[ADDED]` (giá trị mặc định kỹ thuật do người phát triển thêm, không phải dữ liệu của Ajinextek), `[ECAT-UVERIFIED]` (EtherCAT không được mô phỏng, chưa kiểm chứng) phải được giữ nguyên và giải thích ở lần xuất hiện đầu tiên.
4. **Không tuyên bố vượt phạm vi.** Không viết rằng sản phẩm "tương thích hoàn toàn với phần cứng thật", "đạt chứng nhận" hay tương đương; sản phẩm là **bộ mô phỏng** có mô hình đơn giản hóa (xem mục B.7).
5. **Phân biệt rõ ba mức mô phỏng API** (mức 1 mô phỏng đầy đủ, mức 2 chỉ lưu tham số, mức 3 không hỗ trợ) mỗi khi nói về API.
6. **Thuật ngữ nhất quán.** Dùng đúng thuật ngữ và viết tắt trong mục B.6.1; lần đầu xuất hiện viết đầy đủ kèm viết tắt trong ngoặc.
7. **Đối chiếu số liệu.** Các số liệu lặp lại ở nhiều chỗ (số hàm API, số bài tập, tham số mặc định) phải giống nhau trong toàn tài liệu.
8. **Văn phong**: khách quan, ngắn gọn nhưng đủ ý, thì hiện tại, tránh quảng cáo; mỗi đoạn một ý chính; liệt kê bằng bảng hoặc danh sách khi có từ ba mục song song.
9. **Mỗi chương** mở đầu bằng 2–4 câu nêu phạm vi và kết thúc (nếu cần) bằng tóm tắt/điểm cần nhớ.

## A.6 Kích thước và độ sâu gợi ý

| Chương | Độ dài gợi ý (trang A4, cỡ 13, dãn dòng 1,5) |
|---|---|
| 0. Bìa, mục lục, danh mục | 4–5 |
| 1. Kiến trúc hệ thống | 8–12 |
| 2. Bản chất kỹ thuật | 25–35 |
| 3. Luồng hoạt động, giải thuật | 15–22 |
| 4. Hướng dẫn sử dụng | 12–18 |
| 5. Bảng tra | 15–25 |
| Phụ lục | 2–4 |

Độ dài chỉ là gợi ý; ưu tiên đủ và đúng hơn ngắn gọn.

## A.7 Danh sách kiểm tra trước khi giao

- [ ] Có đủ các phần ở A.2, đúng thứ tự, mục lục tự động cập nhật được.
- [ ] Mọi hình Mermaid đã được dựng thành hình có số hiệu, chú thích, nguồn và đoạn diễn giải.
- [ ] Font Times New Roman 13, dãn dòng 1,5, căn đều (trừ ngoại lệ đã ghi ở A.4).
- [ ] Mọi số liệu/tên hàm/tham số khớp với Phần B; không có thông tin ngoài hồ sơ.
- [ ] Các nhãn `[GIẢ ĐỊNH]`, `[ADDED]`, `[ECAT-UVERIFIED]` được giữ và giải thích.
- [ ] Có bảng "Hướng dẫn đọc theo đối tượng" và nhãn `[TK]/[LT]/[SD]`.
- [ ] Có danh sách "Nội dung cần xác nhận" (từ mục B.7) ở cuối tài liệu.
- [ ] Có bảng thuật ngữ, danh mục hình/bảng, tài liệu tham chiếu.

---

# PHẦN B. DỮ LIỆU NGUỒN CỦA HỆ THỐNG

> Quy ước nguồn: ký hiệu `Nguồn:` chỉ đường dẫn tương đối từ thư mục gốc dự án `Ajinextek_Sim_v2\`. Nhãn `[GIẢ ĐỊNH]`, `[ADDED]`, `[ECAT-UVERIFIED]` được giải thích ở mục B.7.

## B.0 Thông tin tài liệu và sản phẩm

| Mục | Giá trị |
|---|---|
| Tên sản phẩm | Ajinextek Motion Simulator v2 |
| Dạng phát hành | Gói ứng dụng MATLAB `dist\AjinextekSim.mlappinstall` (cài bằng `matlab.apputil.install`) |
| Nền tảng | MATLAB R2025a, Windows x64 |
| Thư viện vendor được mô phỏng | Ajinextek AXL SDK 5.1.0.3 (các hàm `Axl*`, `Axm*`, `Axd*`, `Axa*`, `Axc*`, `Axs*`, `Axp*`) |
| Tài liệu vendor đã dùng | "AXL Library User Manual Rev. 2.0" (hàm cơ sở `Axl*`) và "AXM Library Reference" (hàm chuyển động `Axm*`) trong thư mục `document\` |
| Board mô phỏng | PCI-N804 ảo: 8 trục phát xung, vòng hở (open loop), 1 module vào/ra số (32 ngõ vào, 32 ngõ ra) |
| Số hệ cơ khí | 4 (vít me 1 trục; gantry XYZ; bàn xoay + trục pick-up; bàn xoay + robot SCARA) |
| Số hàm API xuất ra bởi DLL giả lập | 1 126 |
| Số hàm API có mô tả tiếng Việt trong cheat sheet | 182 (trên 1 126) |
| Số bài tập lập trình | 18 |
| Trình biên dịch dùng cho IDE | MinGW-w64 (WinLibs GCC 16.2.0, mingw-w64 14.0.0, UCRT) |
| Thư viện web (nhúng, chạy offline) | Three.js r147 (MIT), CodeMirror 5.65.16 (MIT) |
| Ngày lập hồ sơ | 02-12-2026 |

## B.1 Tổng quan sản phẩm

### B.1.1 Mục đích

Ajinextek Motion Simulator v2 là ứng dụng MATLAB dùng để **điều khiển mô phỏng và kiểm thử lập trình** hệ thống điều khiển chuyển động của hãng Ajinextek khi **chưa có hoặc không cần phần cứng thật**. Người lập trình viết chương trình C++ dùng đúng API Ajinextek (AXL/AXM), biên dịch và chạy ngay trong ứng dụng; chương trình điều khiển một **board PCI-N804 ảo** và một **cơ cấu cơ khí ảo** được quan sát bằng mô hình 3D, đồ thị và bảng trạng thái.

Nguồn: `README.md`, `lib\Ajinextek\AXL\README.md` (mục "Simulation boundary": SDK không có board ảo; bộ mô phỏng đặt lớp thay thế phía sau cùng tên hàm).

### B.1.2 Chức năng chính

| Nhóm | Chức năng |
|---|---|
| Mô phỏng | Mô hình servo + cơ khí theo bước cố định 1 ms; bộ phát quỹ đạo trapezoid / S-curve; tín hiệu limit, home, alarm, in-position; tìm gốc (home search); nội suy đường thẳng, cung tròn, xoắn ốc, hàng đợi liên tục; gantry, hộp số điện tử, trigger, tay quay MPG, CRC |
| Giao diện mô phỏng (tab Simulator) | Bảng điều khiển theo trục, cảnh 3D (Three.js), đồ thị vị trí / vận tốc / gia tốc / mô-men, bảng trạng thái, theo dõi lời gọi API, thẻ vào/ra số, bảng tất cả các trục |
| Giao diện lập trình (tab Code IDE) | Cây thư mục dự án, trình soạn thảo mã C++ (CodeMirror), Check / Build / Build & Run / Stop, bảng lỗi (Problems), cửa sổ xuất chương trình, xem README, Cheat sheet API tiếng Việt |
| Học tập | 18 bài tập lập trình có README và mã mẫu, độ khó tăng dần, gắn với từng hệ cơ khí |
| Tiện ích | Chọn hệ cơ khí; thanh công cụ dùng chung hai tab; bố cục kéo/ẩn/thu gọn; đóng gói `.mlappinstall` |

### B.1.3 Những gì sản phẩm **không** là

- Không phải bộ giả lập sai khác nhỏ (bit-exact) của firmware Ajinextek; hành vi các hàm mô phỏng đã được hiện thực theo mô tả trong hai tài liệu vendor, nơi tài liệu im lặng thì ghi rõ giả định (mục B.7).
- Không mô phỏng EtherCAT (các hàm `AxlECat*` trả mã 1054) `[ECAT-UVERIFIED]`.
- Chỉ mô phỏng **một board** và **một cơ cấu cơ khí tại một thời điểm**.
- Không có chấm điểm tự động cho bài tập (mới có README + mã mẫu).

---

## B.2 Kiến trúc hệ thống

### B.2.1 Sơ đồ khối tổng quan (Block Diagram)

```mermaid
flowchart LR
  U["Người dùng<br/>(kỹ sư / học viên)"]

  subgraph WEB["Giao diện web trong uihtml (web/app.html)"]
    direction TB
    W1["Tab Simulator<br/>bảng điều khiển - cảnh 3D - đồ thị - trạng thái"]
    W2["Tab Code IDE<br/>cây thư mục - editor - bảng lỗi - cheat sheet"]
    W3["Thanh công cụ dùng chung<br/>Save / Check / Build / Run / Stop - chọn máy - chọn bài tập"]
  end

  subgraph ML["Tiến trình MATLAB R2025a (app/+axsim)"]
    direction TB
    APP["App<br/>uifigure + uihtml<br/>xử lý sự kiện, gửi frame 30 Hz"]
    SIM["Sim<br/>vòng lặp mô phỏng bước 1 ms<br/>bám đồng hồ thật"]
    SRV["Server<br/>tcpserver 127.0.0.1:55200"]
    BRD["Board<br/>bo mạch PCI-N804 ảo<br/>điều phối API 3 mức"]
    AXS["Axis x 8 + Plant<br/>quỹ đạo - tín hiệu - home<br/>servo + cơ khí"]
    CRD["Coord<br/>nội suy, hàng đợi liên tục"]
    FOL["Gantry / Link / MPG<br/>Trigger / CRC"]
    MCH["Machine<br/>Screw - Gantry - Pickup - Scara<br/>dụng cụ, chốt an toàn, cảm biến"]
    WS["Workspace<br/>dự án, build, chạy, bài tập"]
  end

  subgraph EXT["Công cụ và chương trình bên ngoài"]
    direction TB
    GCC["MinGW-w64 g++<br/>(tools/mingw64)"]
    EXE["app.exe<br/>chương trình C++ của người dùng"]
    DLL["AXL.dll giả lập (shim)<br/>1126 hàm cùng tên và chữ ký với vendor"]
  end

  subgraph DATA["Dữ liệu tĩnh"]
    direction TB
    API["shim/api_table.txt<br/>bảng mô tả API"]
    TPL["template/ và exercises/<br/>dự án mẫu và 18 bài tập"]
    CHT["web/data/cheatsheet.js<br/>cheat sheet tiếng Việt"]
  end

  U -->|thao tác| WEB
  WEB <-->|"sự kiện JSON (sendEventToMATLAB / sendEventToHTMLSource)"| APP
  APP --> SIM
  APP --> WS
  SIM -->|"mỗi bước 1 ms"| BRD
  BRD --> AXS
  BRD --> CRD
  BRD --> FOL
  BRD --> MCH
  CRD --> AXS
  FOL --> AXS
  MCH --> AXS
  WS -->|"gọi g++"| GCC
  GCC -->|"tạo"| EXE
  WS -->|"chạy, đọc output"| EXE
  EXE -->|"liên kết động"| DLL
  DLL <-->|"1 dòng văn bản / lời gọi, TCP"| SRV
  SRV --> BRD
  BRD -.->|"đọc khi khởi động"| API
  WS -.->|"sao chép"| TPL
  WEB -.->|"nạp"| CHT
```

Hình B.2.1 — Sơ đồ khối tổng quan. Nguồn: `app\+axsim\*.m`, `shim\axl_shim.cpp`, `web\app.html`.

### B.2.2 Diễn giải các khối

| Khối | Vai trò | Mã nguồn |
|---|---|---|
| Giao diện web | Hiển thị và nhận thao tác; không chứa logic mô phỏng. Gửi lệnh bằng sự kiện `cmd` / `ide`, nhận `frame`, `params`, … | `web\app.html`, `web\js\*.js`, `web\css\app.css` |
| `App` | Tạo cửa sổ `uifigure` chứa một `uihtml`, định tuyến sự kiện, chạy bộ định thời giao diện 33 ms để gửi khung dữ liệu và thăm dò kết quả build/chương trình | `app\+axsim\App.m` |
| `Sim` | Sở hữu `Board`, `Server`, `Machine`; chạy vòng mô phỏng, ghi telemetry của trục đang chọn; nhận lệnh giao diện (`uiCmd`) | `app\+axsim\Sim.m` |
| `Server` | Nhận lệnh từ `AXL.dll` giả lập qua TCP, phân tích, gọi `Board.dispatch`, gửi trả lời; giữ các lời gọi chặn (blocking) đến khi hoàn thành | `app\+axsim\Server.m` |
| `Board` | Mô hình bo mạch: 8 trục, 1 module vào/ra số, các hệ tọa độ nội suy, gantry/link/MPG/trigger/CRC; điều phối API theo ba mức; thực hiện một bước thời gian | `app\+axsim\Board.m` |
| `Axis`, `Plant` | Mỗi trục: bộ sinh quỹ đạo, tín hiệu, máy trạng thái home; `Plant` là servo + cơ khí 1 chiều | `app\+axsim\Axis.m`, `Plant.m` |
| `Coord` | Hệ tọa độ nội suy (đường thẳng, cung tròn, xoắn ốc, hàng đợi liên tục) | `app\+axsim\Coord.m` |
| `Machine` và 4 lớp con | Cấu hình từng trục của hệ cơ khí, dụng cụ (van keo, laser, gripper, probe), chốt an toàn cơ khí, cảm biến vào/ra số | `app\+axsim\Machine.m`, `+machines\*.m`, `Machines.m` |
| `Workspace` | Dự án C++ của người dùng, build bất đồng bộ bằng g++, phân tích lỗi, chạy chương trình, quản lý bài tập | `app\+axsim\Workspace.m` |
| `AXL.dll` giả lập (shim) | Xuất đúng 1 126 hàm của SDK; mỗi lời gọi được tuần tự hóa thành một dòng văn bản gửi qua TCP | sinh bởi `tools\gen_shim.py` → `shim\axl_shim.cpp`, `shim\axl_shim.def`; nhị phân `runtime\AXL.dll` |

### B.2.3 Tiến trình, luồng dữ liệu và thời gian

| Nội dung | Mô tả |
|---|---|
| Tiến trình | (1) MATLAB (giao diện, mô phỏng, server); (2) `g++` khi build (tiến trình con Java `ProcessBuilder`); (3) `app.exe` của người dùng khi chạy (tiến trình con, nạp `AXL.dll` giả lập) |
| Đường điều khiển | `app.exe` → `AXL.dll` → TCP `127.0.0.1:55200` (có thể đổi bằng tham số `Port` của `AjinextekSim` và biến môi trường `AXSIM_PORT` phía chương trình) → `Server` → `Board` → `Axis`/`Plant` |
| Đường giao diện | Giao diện web ⇄ `App` bằng sự kiện `uihtml`; `App` gọi `Sim`/`Workspace` |
| Bước mô phỏng | Bước cố định `cfg.dt = 1 ms`, tối đa 200 bước bù cho mỗi lần gọi bộ định thời (bộ định thời `fixedRate`, chu kỳ 10 ms); thời gian mô phỏng **bám đồng hồ thật**; số bước bị bỏ do chậm được đếm vào `lagSteps` |
| Chu kỳ giao diện | Bộ định thời 33 ms (`fixedSpacing`): gửi `frame` (snapshot, các mẫu đồ thị mới, nhật ký API), thăm dò build, thăm dò chương trình đang chạy |
| Telemetry | Vòng đệm 6 000 mẫu của trục đang chọn, ghi mỗi 10 bước (10 ms): thời gian, vị trí, vị trí thực, vị trí lệnh, vận tốc, gia tốc, mô-men, vị trí vật |
| Đa client | Một chương trình C++ kết nối tại một thời điểm; khi chương trình thoát, trạng thái thư viện bị đóng (`opened = false`) nhưng trạng thái phần cứng mô phỏng giữ nguyên |

### B.2.4 Kiến trúc theo cây thư mục

Cây dưới đây được **sinh tự động từ thư mục dự án** (đã lược bỏ thư mục sinh ra khi build, trình biên dịch nhúng và các thư mục con lặp lại của SDK/thư viện web). Số trong ngoặc là số tệp trong thư mục đã được lược.

```text
Ajinextek_Sim_v2/
├── app/   # Mã MATLAB: package axsim
│   └── +axsim/
│       ├── +machines/
│       ├── App.m
│       ├── Axis.m
│       ├── Board.m
│       ├── Config.m
│       ├── Coord.m
│       ├── Machine.m
│       ├── Machines.m
│       ├── Plant.m
│       ├── Server.m
│       ├── Sim.m
│       └── Workspace.m
├── document/   # Tài liệu vendor và tài liệu dự án
│   ├── [COMMAND_MANUAL] AXL_REF.pdf
│   ├── [MOTION_LIBRARY] AXM_REF.pdf
│   ├── AI_TECH_DOC_BRIEF.md
│   ├── ARCHITECTURE.md
│   ├── PROPOSAL_P1_MACHINES.md
│   ├── TECHNICAL_DOCUMENT.docx
│   ├── TECHNICAL_DOCUMENT.md
│   └── USER_GUIDE.md
├── exercises/   # 18 bài tập (README + mã mẫu)
│   └── NN-slug/ ×18   # README.md + main.cpp
├── lib/   # SDK vendor (header, README)
├── runtime/   # DLL AXL.dll, thư viện nhập, runtime C++
│   ├── AXL.dll
│   ├── axsim_runtime.cpp
│   └── libAXL.dll.a
├── shim/   # Bảng API và mã sinh DLL giả lập
│   ├── api_table.json
│   ├── api_table.txt
│   ├── axl_shim.cpp
│   └── axl_shim.def
├── template/   # Mẫu dự án C++ cho 4 hệ cơ khí
│   ├── gantry/
│   │   ├── src/
│   │   └── README.md
│   ├── pickup/
│   │   ├── src/
│   │   └── README.md
│   ├── scara/
│   │   ├── src/
│   │   └── README.md
│   └── screw/
│       ├── src/
│       └── README.md
├── tests/   # Kịch bản kiểm thử
│   ├── dbg1.m
│   ├── dbg2.m
│   ├── dbg3.m
│   ├── dbg_coord.m
│   ├── dbg_helix.m
│   ├── dbg_panel.m
│   ├── dbg_panel2.m
│   ├── dbg_panel3.m
│   ├── dbg_probe.m
│   ├── dbg_servo.m
│   ├── dump_frames.m
│   ├── e2e_gantry.cpp
│   ├── e2e_main.cpp
│   ├── probe_ui.m
│   ├── run_e2e.m
│   ├── run_e2e_gantry.m
│   ├── run_machine.m
│   ├── smoke_axis.m
│   ├── test_app.m
│   ├── test_app2.m
│   └── test_install.m
├── tools/   # Công cụ sinh mã, đóng gói, bộ biên dịch
│   ├── brief_parts/
│   │   ├── 01_instructions.md
│   │   ├── 02_overview_architecture.md
│   │   ├── 03_technical.md
│   │   ├── 04_flows.md
│   │   ├── 05_usage.md
│   │   └── 06_lookup.md
│   ├── _board_new.txt
│   ├── build_cheatsheet.py
│   ├── build_runtime.ps1
│   ├── extract_cheatsheet.py
│   ├── format_technical_doc.ps1
│   ├── gen_brief.py
│   ├── gen_exercises.py
│   ├── gen_shim.py
│   ├── package_app.m
│   ├── patch_hud.py
│   ├── patch_mock.py
│   ├── patch_panel_p1.py
│   ├── patch_scenes_p5.py
│   ├── patch_ui_p0.py
│   ├── patch_ui_p4.py
│   └── patch_ui_p4b.py
├── web/   # Giao diện HTML/JS (uihtml)
│   ├── css/   # Kiểu giao diện
│   │   └── app.css
│   ├── data/   # Dữ liệu cheat sheet / mock
│   │   ├── cheatsheet.js
│   │   └── mock_frames.js
│   ├── js/   # Mô-đun JavaScript
│   │   ├── bridge.js
│   │   ├── cheat.js
│   │   ├── ide.js
│   │   ├── layout.js
│   │   ├── machines.js
│   │   ├── main.js
│   │   ├── panel.js
│   │   ├── plots.js
│   │   └── scene3d.js
│   ├── app.html
│   └── probe.html
├── AjinextekSim.m
└── README.md
```

Hình B.2.2 / Bảng B.2.1 — Cây thư mục. Nguồn: thư mục dự án.

#### Vai trò thư mục và tệp chính

| Đường dẫn | Vai trò | Ai chỉnh sửa |
|---|---|---|
| `AjinextekSim.m` | Điểm vào ứng dụng: thêm `app\` vào path, tạo `axsim.App` | Lập trình |
| `app\+axsim\` | Toàn bộ mã MATLAB (package `axsim`) | Lập trình |
| `app\+axsim\+machines\` | Bốn hệ cơ khí: `Screw.m`, `Gantry.m`, `Pickup.m`, `Scara.m` | Lập trình / thiết kế |
| `app\+axsim\Config.m` | Bảng tham số vật lý mặc định của một trục (xem B.6.3) | Thiết kế |
| `web\` | Giao diện: `app.html`, `css\app.css`, `js\*.js`, `data\cheatsheet.js`, `data\mock_frames.js`, `vendor\` (Three.js, CodeMirror) | Lập trình |
| `shim\` | `api_table.txt` / `api_table.json` (bảng mô tả hàm), `axl_shim.cpp`, `axl_shim.def` (sinh tự động) | Không sửa tay |
| `runtime\` | `AXL.dll`, `libAXL.dll.a` (DLL giả lập + thư viện nhập), `axsim_runtime.cpp` (chèn vào mọi bản build: output không đệm) | Sinh bởi `tools\build_runtime.ps1` |
| `lib\Ajinextek\AXL\` | SDK vendor: header C/C++, thư viện nhập/DLL thật (x86, x64), binding ngôn ngữ khác, README | Không sửa |
| `template\<máy>\` | Dự án mẫu cho từng máy: `README.md`, `src\main.cpp` | Thiết kế |
| `exercises\NN-slug\` | 18 bài tập: `meta.json`, `README.md`, `src\main.cpp`; `exercises\index.json` | Sinh bởi `tools\gen_exercises.py` |
| `document\` | Hai tài liệu vendor (PDF), `ARCHITECTURE.md`, `USER_GUIDE.md`, `PROPOSAL_P1_MACHINES.md`, tài liệu kỹ thuật | Tài liệu |
| `tools\` | Công cụ phát triển: `gen_shim.py`, `build_runtime.ps1`, `extract_cheatsheet.py`, `build_cheatsheet.py`, `gen_exercises.py`, `package_app.m`, `gen_brief.py`; trình biên dịch `mingw64\` (không phân phối kèm) | Lập trình |
| `tests\` | Kiểm thử tự động và chương trình thử (xem B.3.13) | Kiểm thử |
| `dist\` | Gói `AjinextekSim.mlappinstall` | Sinh bởi `tools\package_app.m` |
| `build\` | Tệp sinh ra khi build/thử (ảnh chụp, log, exe thử) — không thuộc sản phẩm | — |

### B.2.5 Phụ thuộc giữa các thành phần

| Thành phần | Phụ thuộc vào | Ghi chú |
|---|---|---|
| `AjinextekSim.m` | `app\+axsim\App.m` | |
| `App` | `Sim`, `Workspace`, `Machines`, `web\app.html` | |
| `Sim` | `Config`, `Board`, `Server`, `Machines` | `Sim.setMachine` thay `Board` và cập nhật `Server.board` |
| `Board` | `Axis`, `Coord`, `Machine`, `shim\api_table.txt` | Bảng API được nạp khi khởi tạo |
| `Axis` | `Plant`, `Config` | |
| Giao diện web | `bridge.js` (cầu nối uihtml) ← `scene3d.js`, `machines.js`, `plots.js`, `panel.js`, `ide.js`, `cheat.js`, `layout.js`, `main.js` | Thứ tự nạp script xem `web\app.html` |
| Chương trình người dùng | `runtime\AXL.dll` (giả lập) hoặc `lib\...\AXL.dll` (thật) | Cùng mã nguồn, đổi thư viện liên kết |
| Build IDE | MinGW-w64 `g++` (`tools\mingw64`, biến `AXSIM_MINGW`, hoặc PATH) | Xem B.3.10 |

---

## B.3 Bản chất kỹ thuật theo từng tính năng, module

### B.3.1 DLL giả lập (shim) và bộ sinh `gen_shim.py`

**Mục đích.** Cho phép chương trình C++ viết theo SDK Ajinextek chạy **không cần sửa mã** trên bộ mô phỏng: DLL giả lập xuất cùng tên và cùng chữ ký với `AXL.dll` thật; thay vì điều khiển phần cứng, mỗi lời gọi được gửi tới MATLAB.

**Sinh mã.** `tools\gen_shim.py` (công cụ lúc phát triển, cần Python; người dùng cuối không cần) đọc toàn bộ header `lib\Ajinextek\AXL\include\c-cpp\*.h`, bỏ chú thích, tìm khai báo dạng `<kiểu> __stdcall <Tên>(<tham số>);`, loại trùng tên, được **1 126 hàm**. Mỗi tham số được phân loại:

| Loại | Điều kiện nhận dạng | Cách truyền |
|---|---|---|
| `int` | `long, DWORD, WORD, BYTE, int, BOOL, short`, các kiểu liệt kê `IPCOMMAND`, `QICOMMAND` | Một số nguyên (`%lld`) |
| `dbl` | `double, float` | Một số thực (`%.17g`) |
| `ptr` | Con trỏ tới kiểu vô hướng (`long*, DWORD*, WORD*, BYTE*, int*, BOOL*, double*, LPDWORD`…) | Gửi số phần tử rồi từng giá trị (tham số vào); nhận lại cùng số phần tử (tham số ra). Số phần tử = 1, hoặc độ dài mảng (xem bên dưới) |
| `str_in` | `char*` có tên bắt đầu bằng `szFile` hoặc `szUserLog` | Chuỗi mã hex, `-` nếu rỗng |
| `str_out` | Các `char*`/`PTCHAR` khác | Chuỗi vào mã hex; nhận lại chuỗi hex, cắt tối đa `size-1` ký tự nếu có tham số kích thước, nếu không tối đa 28 ký tự |
| `opaque` | `HWND`, hàm callback, `HANDLE*`, cấu trúc, `void*` | **Không truyền** |

Độ dài mảng: một tham số số nguyên có tên kết thúc bằng `Num|Size|Count|Cnt|Len|Length` (khi chỉ có đúng một tham số như vậy) làm độ dài cho các con trỏ trong hàm; các hàm nội suy không truyền độ dài có quy tắc riêng: `AxmCircle{Center,Point,Radius,Angle}Move` luôn 2 phần tử; `AxmLineMove` và `AxmLineMoveEx2` dùng **số trục của hệ tọa độ** do `AxmContiSetAxisMap` đã khai báo (shim ghi nhớ `g_coordSize[lCoord]`). Các họ hàm phần cứng riêng (EtherCAT `AxlECat*`, `AxlM3*`, firmware/flash, truy cập theo bit PDO, `*CommandData*`, `*SetCommand*`) bị đánh dấu `opaque` để tránh đọc/ghi vượt bộ nhớ.

**Thân hàm sinh ra.** Dựng thông điệp (`Msg`), gửi, chờ trả lời (`Reply`), ghi giá trị ra con trỏ, trả mã trả về đọc **đầu tiên** trong trả lời. Kết nối TCP (Winsock) mở lười ở lời gọi đầu tiên tới `127.0.0.1:<AXSIM_PORT hoặc 55200>`, bật `TCP_NODELAY`, thời gian chờ nhận 10 s. Nếu không kết nối được, hàm trả `1001` và in một lần thông báo ra `stderr`.

**Đóng gói.** `g++ -shared -static` với `-lws2_32`; xuất hàm bằng tệp `.def` (tên không trang trí); DLL đặt tên `AXL.dll` để chương trình có thể liên kết với DLL giả lập hoặc DLL thật **chỉ bằng cách đổi thư viện liên kết**. Nguồn: `tools\gen_shim.py`, `tools\build_runtime.ps1`, `shim\axl_shim.cpp`.

### B.3.2 Máy chủ TCP và điều phối API (`Server`, `Board`)

**Server.** `tcpserver` lắng nghe `127.0.0.1:55200`; mỗi kết nối nhận từng dòng (ký tự kết thúc LF). Dùng bảng `shim\api_table.txt` (một dòng/hàm: tên, nhóm, kiểu trả về, danh sách tham số `loại,tên,phần tử,đếm`) để phân tích dòng thành cấu trúc `p` có trường là tên tham số. Sau khi `Board.dispatch` trả `rc` và `p` đã chứa giá trị ra, `Server.format` dựng dòng trả lời (xem B.6.5). Các lời gọi **chặn** (`AxmMovePos`, `AxmMoveMultiPos`) được `Board` đánh dấu `pending__`; `Server` giữ chúng trong danh sách và `poll()` (gọi mỗi chu kỳ mô phỏng) chỉ gửi trả lời khi `Board.blockDone` cho biết các trục đã xong phát xung. Khi kết nối đóng: xóa danh sách chờ và `Board.onDisconnect` (thư viện coi là đã đóng).

**Board.dispatch — ba mức mô phỏng.**

1. Hàm không có trong bảng → trả `1054`, mức 3.
2. Thư viện chưa mở (`AxlOpen` chưa gọi) và hàm thuộc họ `Axl/Axm/Axd/Axa/Axc` (trừ `AxlOpen`, `AxlOpenNoReset`, `AxlIsOpened`, `AxlClose`) → trả `1053`.
3. Lệnh `AxmMove*`, `AxmHome*`, `AxmOverride*` gửi tới **trục tớ (slave) của gantry đang bật** → bỏ qua, trả `0` (theo mô tả AXM_REF tr. 621).
4. Có handler `h_<Tên>` → **mức 1** (mô phỏng đầy đủ).
5. Tên khớp mẫu mức 3 (`^(AxlM3|AxlECat|AxlScan|AxlRescan|AxlGetExternal|AxlSetSendBoard|AxlSetLock|AxlGetLock|.*FirmwareUpdate|.*FoeUpload|.*Firmware|AxsPort|AxsInfo)`) → `1054`.
6. Còn lại → **mức 2**: kho tham số chung. Hàm có `Set/Get/Read` trong tên: khóa = tên đã thay chữ đầu tiên `Set|Get|Read` bằng `X`, kèm số nguyên đầu tiên (thường là số trục/module); hàm Set lưu các tham số vào (số nguyên/thực) ngoài tham số đầu; hàm Get/Read trả lại theo thứ tự (mặc định 0, chuỗi rỗng). Hàm khác: trả thành công, tham số ra bằng 0.

Mỗi lời gọi được ghi vào nhật ký (tối đa 300 mục: thời gian mô phỏng, tên, mã trả về, mức) để giao diện hiển thị "API monitor". Hàm mức 1 được viết dưới dạng phương thức `h_<Tên>(obj, e, p)` của `Board`; tên tham số trong `p` **phải đúng tên trong header** (ví dụ `dpCapPotition`, `uMPGnumerator` — chính tả của vendor); 154 handler đã được đối chiếu tự động với bảng API.

**Mã trả về hiện thực**: xem B.6.4.

### B.3.3 Trục: bộ sinh quỹ đạo, tín hiệu, home (`Axis`)

**Đơn vị.** Mỗi trục có số xung–đơn vị người dùng theo `AxmMotSetMoveUnitPerPulse(axis, dUnit, lPulse)`: `vị trí[unit] = xung × dUnit / lPulse`. Hệ số quy đổi sang mm cơ khí: `kmm = (lead_mm / pulses_per_rev) × pulse / unit` [mm/đơn vị] (`pulses_per_rev` = số xung lệnh mỗi vòng động cơ, mặc định 10 000). Giá trị mặc định tham số chuyển động theo tài liệu AXM: Unit/Pulse = 1.0/1, `MinVel` = 1, `MaxVel` = 700 000, chế độ profile = 4, chế độ vị trí = tuyệt đối (0), đơn vị gia tốc = unit/s² (0). `[ADDED]` Riêng trục có cơ khí được khởi tạo với Unit = `lead_mm`, Pulse = `pulses_per_rev` (1 đơn vị = 1 mm hoặc 1°) để control panel dùng được ngay; trục lý tưởng giữ 1.0/1; chương trình người dùng ghi đè bằng `AxmMotSetMoveUnitPerPulse`. Control panel cảnh báo khi ra lệnh lúc Servo OFF và có nút `Servo ON + Move`.

**Lệnh chuyển động vị trí** (`startPos`, dùng cho `AxmMoveStartPos`, `AxmMovePos`, `AxmMoveToAbsPos`, …). Kiểm tra tham số: `Unit = 0` → `4254`; `vận tốc ≤ 0` hoặc `> MaxVel` → `4113`; gia tốc/giảm tốc `≤ 0` → `4255`; trục đang chuyển động/đang home → `4152`. Đích = giá trị tuyệt đối, hoặc `vị trí lệnh hiện tại + khoảng dịch` nếu chế độ tương đối. Nếu đơn vị gia tốc là "giây" thì `a = v / t`. Với các chế độ profile đối xứng (0, 2, 3) giảm tốc = gia tốc.

**Bộ sinh quỹ đạo (trapezoid, mức bước).** Mỗi bước `dt`, với `remain = (đích − gp)·dir`, `v` là độ lớn vận tốc, `dec` giảm tốc:
- Nếu đang giảm tốc hoặc `remain ≤ v²/(2·dec)`: vào pha giảm tốc; dùng giảm tốc hiệu dụng `decE = v²/(2·remain)` để dừng đúng đích (bù sai số rời rạc); kết thúc (cắt đúng đích) khi `remain ≤ 1e-9·max(1,|đích|)`, hoặc `v−decE·dt ≤ 0`, hoặc bước tiếp theo vượt `remain`.
- Ngược lại: tăng tốc `v ← min(v + acc·dt, vmax)` (hoặc giảm về `vmax` nếu đang vượt).
- Quãng đường mỗi bước = `v·dt` (cắt không vượt `remain`).

**Chế độ vận tốc** (`AxmMoveVel`): `v` tiến về vận tốc mục tiêu có dấu với `acc` khi tăng, `dec` khi giảm hoặc đảo chiều; dừng khi mục tiêu bằng 0 và `|v| < dec·dt`.

**Làm trơn S-curve.** Với chế độ profile ≥ 2 (quasi-S, S đối xứng, S bất đối xứng), chuỗi quãng đường mỗi bước đi qua **bộ lọc trung bình trượt** độ rộng `W = round(accelJerk/100 × (vmax/acc) / dt)` mẫu (tối đa 4 000; `accelJerk` mặc định 50 %, `[GIẢ ĐỊNH]`). Bộ lọc bảo toàn tổng quãng đường và làm trơn gia tốc; trục chỉ coi là xong khi bộ lọc đã xả hết. Profile 0 và 1 (trapezoid) không lọc.

**Dừng.** `AxmMoveStop(axis, dec)` và `AxmMoveSStop`: giảm tốc về 0 (bit kết thúc 0x800); `AxmMoveEStop`: dừng ngay xung (bit 0x400) và hủy home đang chạy (kết quả home `0x11`).

**Ghi đè (override).** `AxmOverrideVel`: đổi vận tốc tối đa khi đang chạy; `AxmOverrideAccelVelDecel`: đổi gia tốc, giảm tốc, vận tốc; `AxmOverridePos`: đổi đích — nếu cùng chiều hoặc đang đứng thì cập nhật đích, nếu ngược chiều thì giảm tốc dừng rồi chạy tới đích mới.

**Tín hiệu và mức tích cực.** Hàm `active(trig, level, wiringNC)`: `level` 0 = tiếp điểm B (tích cực khi tiếp điểm mở), 1 = tiếp điểm A (tích cực khi đóng), 2 = không dùng, theo `AxmSignalSetLimit` trong tài liệu AXM. Cảm biến mô phỏng **được đấu NC** (limit, alarm) hoặc **NO** (home): `trig` = cảm biến bị tác động; kết quả tích cực = `trig` nếu (`level` B và dây NC) hoặc (`level` A và dây NO), ngược lại là `¬trig`. Hệ quả: cấu hình mặc định (limit mức B) hoạt động đúng, cấu hình sai mức khiến limit **luôn tích cực** như thiết bị thật. Mặc định: limit mức B (0), home mức A (1), alarm mức B, in-position không dùng (2, băng 0,01 mm), E-stop không dùng.

**Servo.** `AxmSignalServoOn` đặt lệnh; sau trễ `servo_on_delay` = 20 ms trục `servoReady`, ổ servo xóa bộ đếm sai lệch. Cảnh báo sai lệch quá mức: khi servo bật và `|st − s| > err_limit_mm` (mặc định 10) → alarm mã 24. Hệ cơ khí có thể đặt cảnh báo va chạm mã 99 (gantry, pick-up). Alarm làm trục tắt servo; `AxmSignalServoAlarmReset` xóa và xóa sai lệch.

**Bảo vệ khi chuyển động** (mỗi bước): limit tích cực theo chiều đang chạy → dừng khẩn hoặc giảm tốc theo `uStopMode` (bit kết thúc 0x1 hoặc 0x2); giới hạn mềm (`AxmSignalSetSoftLimit`, theo vị trí lệnh) → bit 0x10/0x20 (khẩn) hoặc 0x40/0x80 (giảm tốc); alarm tích cực → bit 0x100; ngõ vào E-stop → bit 0x200.

**Tìm gốc (home).** Tham số theo `AxmHomeSetMethod(axis, lHmDir, uHomeSignal, uZphas, dHomeClrTime, dHomeOffset)` (`lHmDir` 1 = chiều dương, 0 = chiều âm theo mô tả AXM tr. 63) và `AxmHomeSetVel(axis, VelFirst, VelSecond, VelThird, VelLast, AccFirst, AccSecond)` (mặc định 100, 100, 20, 1; gia tốc 400, 400). Máy trạng thái (tiến độ báo qua `AxmHomeGetRate`): **bước 1** (10 %) chạy chiều tìm kiếm tốc độ `VelFirst` tới khi tín hiệu home tích cực rồi giảm tốc dừng; **bước 2** (35 %) chạy ngược chiều `VelSecond` tới khi rời tín hiệu rồi dừng; **bước 3** (60 %) chạy lại chiều tìm kiếm `VelThird`, **chốt vị trí cạnh** khi tín hiệu tích cực rồi dừng; nếu `uZphas ≠ 0`: **bước Z** (75 %) tìm cạnh pha Z ở `VelLast`; sau cùng **quay về vị trí đã chốt cộng `dHomeOffset`** (90 %), chờ `dHomeClrTime` ms rồi đặt bộ đếm lệnh và bộ đếm thực về 0 (100 %). Kết quả (`AxmHomeGetResult`): `0x01` thành công, `0x02` đang tìm, `0x11` bị ngắt, `0x13` lỗi ổ (alarm), `0x14`/`0x15` chạm limit âm/dương không phải tín hiệu home, `0x18` servo tắt. Tài liệu AXM mô tả quy trình **5 bước** (home 1–3, Z xuống, Z lên) — hiện thực rút gọn, bước Z làm một lần `[GIẢ ĐỊNH]`.

**Dò tín hiệu và chốt vị trí** (`AxmMoveSignalSearch`, `AxmMoveSignalCapture` + `AxmMoveGetCapturePos`). Chạy vận tốc có dấu; mỗi bước đọc tín hiệu `lDetectSignal` (0 = limit +, 1 = limit −, 4 = home, 5 = pha Z, ≥ 6 = ngõ vào đa năng `UniInput` bit `lDetectSignal−6`); **phát hiện cạnh** (so với trạng thái bước trước): `lSignalEdge` 1 = cạnh lên, 0 = cạnh xuống. Khi có cạnh: chốt vị trí (`lTarget` 0 = vị trí lệnh, 1 = vị trí thực), đặt bit kết thúc 0x40000, dừng khẩn (`lSignalMethod` 0) hoặc giảm tốc (1).

**Chế độ phát ngoài.** Khi một bộ điều phối khác cấp lượng dịch cho trục (nội suy, tớ gantry/link, MPG) thì trục bỏ qua bộ sinh quỹ đạo của chính nó trong bước đó (`extActive`, `extDcmd`, `extBusy`), nhưng vẫn qua toàn bộ phần servo/cơ khí và bảo vệ.

Nguồn: `app\+axsim\Axis.m`.

### B.3.4 Servo và cơ khí (`Plant`)

Mô hình một chiều (đơn vị vị trí mm hoặc "độ" cho trục quay), tích phân nửa ẩn với **4 bước con** mỗi bước mô phỏng (`h = dt/4`).

Ký hiệu: `s` vị trí, `v` vận tốc, `st` mục tiêu servo (tích phân của xung lệnh theo mm), `r = lead·10⁻³/(2π)` [m/rad], `Jtot = rotor_J + screw_J + load_kg·r²/eff`.

1. Mục tiêu servo tăng theo lượng xung đã phát: `st ← st + Δ/4` mỗi bước con.
2. Sai lệch `e = st − s`; vận tốc tham chiếu `vref = kpp·e + ff·vff`, với `vff = Δ/dt`.
3. Lỗi vận tốc theo trục động cơ `ω_err = (vref − v)·10⁻³/r`.
4. Điều khiển PI vận tốc: `kv = Jtot·vel_bw`, `ki = kv·vel_bw/4`; tích phân `I ← clamp(I + ki·ω_err·h, ±τpeak)`; mô-men `τ = clamp(kv·ω_err + I, ±τpeak)`; không servo thì `τ = 0`, `I = 0`.
5. Ma sát: `F = fc·tanh(v/vs) + fv·v` [N] (`v` mm/s, `fv` N·s/mm).
6. Hai đầu chặn cứng (lò xo–giảm chấn): nếu `s < 0`: `Fc += k_stop·(−s)·10⁻³ + c_stop·max(−v·10⁻³, 0)`; nếu `s > stroke` đối xứng.
7. Trọng lực khi `vertical`: `Fg = load_kg·g` (chiều dương lên trên).
8. Vật bị đẩy (chỉ `has_obj`): tiếp xúc một chiều `rel = s − xo > 0` → `Fo = max(k_contact·rel·10⁻³ + c_contact·(v − vo), 0)`; ma sát vật `μ·m·g·tanh(vo/10⁻³)`; tường cuối tại `stroke + 100 mm`.
9. Động lực học: `a = r·(τ − r·(F − Fc + Fg)/eff)/Jtot` [m/s²]; `v ← v + a·h`; `s ← s + v·h`.
10. Phanh giữ (`brake`): servo tắt thì `v = 0`.
11. Mô-men trung bình trên 4 bước con dùng để vẽ đồ thị; lực tiếp xúc hiển thị ở bảng trạng thái.

Cảm biến cơ khí: limit âm/dương tác động khi `s ≤ lim_neg_mm` / `s ≥ lim_pos_mm`, có trễ nhả `sensor_hyst_mm` = 0,5 mm; home dog `home_a_mm ≤ s ≤ home_b_mm` (với `home_period_mm > 0` là mốc lặp theo chu kỳ — dùng cho trục quay); chỉ số pha Z = `floor((s − z0_mm)/lead_mm)` (đổi chỉ số = đi qua một mốc Z).

**Trục "lý tưởng".** Các trục không có cơ khí (axis ≥ số trục vật lý của hệ) dùng `Plant` ở chế độ `ideal`: vị trí bằng đúng mục tiêu servo, mô-men 0.

**Trục quay.** `rotary = true`: không có chặn cứng/limit; đơn vị là độ; quán tính tải `J_tải` được quy đổi qua hộp số tỉ số `N`: `load_kg = J_tải/(N²·r²)` với `r` tính từ `lead_mm` (độ/vòng động cơ). `screw_J = 0` cho trục quay.

Nguồn: `app\+axsim\Plant.m`, `Config.m`.

### B.3.5 Hệ tọa độ nội suy (`Coord`)

Theo AXM_REF tr. 504 (Interpolation) và tr. 545 (Continuous Interpolation).

- **Ánh xạ trục**: `AxmContiSetAxisMap(coord, size, axes)` sắp xếp tăng dần; trục thấp nhất là **trục chủ** (master). Tối đa 64 hệ tọa độ.
- **Chế độ đăng ký**: giữa `AxmContiBeginNode` và `AxmContiEndNode`, các lời gọi `AxmLineMove`, `AxmCircle*Move`, `AxmHelix*Move` chỉ **lưu node** vào hàng đợi (điểm đầu node = điểm cuối node trước); `AxmContiStart(coord, profileSet, angle)` mới chạy. Ngoài cặp Begin/End, lời gọi chạy ngay (hàng đợi một node). `AxmContiWriteClear` xóa; `AxmContiIsMotion`, `AxmContiGetNodeNum`, `AxmContiGetTotalNodeNum`, `AxmContiReadFree`, `AxmContiReadIndex` truy vấn.
- **Hình học node**: đường thẳng nhiều trục (điểm cuối tuyệt đối hoặc tương đối theo `AxmContiSetAbsRelMode`); cung tròn trong hai trục: theo **tâm + điểm cuối + chiều** (`DIR_CCW` = 0, `DIR_CW` = 1), theo **điểm giữa + điểm cuối** (`lArcCircle` 0 = cung, 1 = đường tròn đầy đủ; tâm tính từ ba điểm), theo **bán kính + điểm cuối + chiều + cung ngắn/dài** (`uShortDistance` 0 = cung ngắn, 1 = cung dài), theo **tâm + góc quét** (độ); **xoắn ốc**: cung trong hai trục đầu của hệ + dịch tuyến tính trục thứ ba (`dZPos`), độ dài đường = `√(độ dài cung² + dz²)`. Cung là điểm đầu = vị trí lệnh hiện tại; nếu điểm đầu trùng điểm cuối thì là đường tròn đầy đủ.
- **Quỹ đạo theo độ dài cung** `s`: trapezoid trên **tổng độ dài hàng đợi**; vận tốc mục tiêu theo node đang chạy; **không dừng giữa các node** (vận tốc đổi theo giới hạn gia tốc/giảm tốc giữa các node); giảm tốc chỉ ở cuối hàng đợi (`decE = v²/(2·remain)` như trục đơn). Bộ lọc S-curve áp dụng theo cấu hình của **trục chủ** (profile ≥ 2).
- **Phát lệnh cho trục**: mỗi bước, vị trí mục tiêu của các trục tại `s` được tính từ hình học node; lượng dịch so với bước trước được gán `extDcmd` cho từng trục (đơn vị người dùng của từng trục).
- **Bảo vệ**: alarm hoặc ngõ vào E-stop của bất kỳ trục nào trong hệ → hủy và đánh dấu bit kết thúc; `AxmMoveSStop`/`AxmMoveEStop`/`AxmMoveStop` gọi trên trục chủ dừng cả hệ.
- **Hạn chế**: `AxmContiStart` chế độ 0/1/2 dùng chung một thuật toán `[GIẢ ĐỊNH]`; độ lệch hình học thực tế chủ yếu do sai số bám của các servo độc lập (xem B.3.4).

Nguồn: `app\+axsim\Coord.m`.

### B.3.6 Gantry, hộp số điện tử, tay quay MPG, trigger, CRC (`Board`)

| Chức năng | Hiện thực |
|---|---|
| **Gantry** (`AxmGantrySetEnable/GetEnable/SetDisable`, AXM tr. 621) | Khi bật: đồng bộ **bộ đếm** của trục tớ với trục chủ (+ offset), không sinh chuyển động; mỗi bước, trục tớ nhận đúng `lastDcmd` của trục chủ; lệnh chuyển động gửi cho trục tớ bị bỏ qua; servo tớ bám lệnh servo trục chủ. Lệch cơ khí ban đầu giữa hai trục **không** được triệt tiêu (chỉ đồng bộ bộ đếm) |
| **Hộp số điện tử** (`AxmLinkSetMode/GetMode/ResetMode`, tr. 498) | Trục tớ nhận `ratio × lastDcmd` của trục chủ (`ratio ≥ 0`) |
| **Tay quay MPG** (`AxmMPGSetEnable/SetRatio/GetRatio/Reset`, tr. 643–652) | `AxmMPGSetEnable` cấp phép trục; xung đầu ra = `counts × (num + 1) × den / 4096 × khoảng dịch mỗi xung`; hàng đợi xung được tiêu thụ với tốc độ `vận tốc × dt`. Giao diện có nút MPG ±1, ±10 |
| **Trigger** (`AxmTriggerSetTimeLevel`, `SetAbsPeriod`, `SetBlock`, `OnlyAbs`, `OneShot`, `SetReset`, tr. 595–619) | Ba chế độ: chu kỳ tuyệt đối, khối (đầu–cuối–chu kỳ), danh sách vị trí; so sánh vị trí **thực** giữa hai bước; mỗi lần phát sinh một sự kiện `[thời gian, trục, vị trí]` vào `trigEvents`, đếm vào `trigCount`. Chân vật lý và độ rộng xung chưa được mô hình hóa; sự kiện được máy gantry dùng để khắc laser |
| **CRC** (`AxmCrcSetMaskLevel/GetMaskLevel/SetOutput/GetOutput`, tr. 633–637) | Khi cho phép (mức ≠ 2) và xung CRC bật: xóa bộ đếm sai lệch của servo (`st ← s`) |
| **Di chuyển đa trục** (`AxmMoveStartMultiPos`, `AxmMoveMultiPos`, `AxmMoveStartMultiVel`) | Chỉ khởi động nếu **mọi trục đều rảnh**; sau đó các trục chạy đồng thời với quỹ đạo riêng; `AxmMoveMultiPos` chặn tới khi xong xung |

### B.3.7 Các hệ cơ khí (`Machine`)

Lớp cơ sở `axsim.Machine` định nghĩa: tên trục, đơn vị, cấu hình từng trục (`axisCfgs`), `tick(board, dt)` (logic dụng cụ, chạy mỗi bước **sau** các trục), `snapshot(board)` (dữ liệu cho cảnh 3D), `uiCmd(board, c)` (lệnh giao diện riêng của máy), `drainTrail`. `Machines()` trả danh sách; `Machines('id')` tạo đối tượng. Các trục sau số trục vật lý là trục lý tưởng.

**Hệ a — Vít me 1 trục (`screw`).** Trục 0: vít me bước 10 mm/vòng, hành trình 500 mm, tải 5 kg, vật bị đẩy 2 kg bắt đầu tại 300 mm; vị trí bật nguồn 250 mm (bộ đếm 0); limit tại 5 và 495 mm (NC); home dog 100–120 mm (NO). Các giá trị khác xem bảng B.6.3.

**Hệ b — Gantry XYZ (`gantry`).** Bốn trục vật lý (0 X, 1 Y, 2 Z đứng, 3 X2 tớ của X), bảng B.3.1:

| Trục | Bước vít me (mm/vòng) | Hành trình (mm) | Khối lượng (kg) | Vị trí bật nguồn (mm) | Limit âm / dương (mm) | Home dog (mm) | Khác |
|---|---|---|---|---|---|---|---|
| 0 X | 20 | 400 | 12 | 200 | 5 / 395 | 20–30 | — |
| 1 Y | 10 | 300 | 6 | 150 | 5 / 295 | 20–30 | — |
| 2 Z | 5 | 100 | 2 | 60 | 1 / 95 | 10–15 | thẳng đứng, có phanh |
| 3 X2 | 20 | 400 | 12 | 200 | 5 / 395 | 20–30 | tớ của X khi bật gantry |

Dụng cụ và logic (`Gantry.m`): **đầu dò chạm** (probe) gắn Z: đóng khi `z ≤ bề mặt + 0,2 mm` → ngõ vào đa năng IN2 của trục 2 (tín hiệu dò số 6) và bit DI0; **bề mặt kính** `z_bm(x,y) = 2,0 + tan(0,3°)(x−200) + tan(0,2°)(y−150)` mm (độ nghiêng chỉnh được); **kính** điện thoại 150×70×1 mm tại X 125–275, Y 115–185; **va chạm** khi đầu dưới thấp hơn nền hơn 1,5 mm → alarm 99 trên Z; **van keo** = DO0, vết keo được ghi mỗi 5 ms khi van mở và đầu cao hơn bề mặt 0,1–8 mm; **laser** liên tục = DO1 (ghi vết trong vùng kính), mỗi sự kiện trigger khắc một chấm. Hiển thị vết keo (cam) và chấm laser (đỏ) trong cảnh 3D.

**Hệ c — Bàn xoay + trục pick-up (`pickup`).** Trục 0 bàn xoay (độ, vô hạn vòng; hộp số 1:10 → 36°/vòng động cơ, mô-men đỉnh 3,8 N·m; quán tính tải 0,02 kg·m² quy đổi; mốc home 10–14° lặp mỗi 360°); trục 1 Z pick-up (bước 10 mm/vòng, hành trình 80 mm, 1,5 kg, bật nguồn 70 mm, thẳng đứng có phanh, home dog 60–66). 6 trạm cách nhau 60°; trạm n ở dưới tay gắp khi góc bàn ≈ −60·n° (sai số ≤ 2°); ban đầu trạm 0, 2, 4 có phôi. Gripper = DO0, đóng/mở sau 150 ms. Nhận/đặt phôi khi Z ≤ 8 + 1 mm tại trạm đang dưới tay gắp (đặt chỉ khi trạm trống; mở gripper giữa không trung làm rơi phôi). **Chốt an toàn**: nếu Z < 40 mm khi tốc độ bàn xoay > 2°/s → va chạm, alarm 99 trên trục Z. Vào/ra: DO0 gripper; DI0 có phôi dưới tay gắp; DI1 gripper đóng; DI2 gripper mở; DI3 Z ở trên (≥ 40 mm).

**Hệ d — Bàn xoay + robot SCARA (`scara`).** Năm trục: 0 bàn xoay (như hệ c), 1 J1, 2 J2 (7,2°/vòng động cơ, hộp số 1:50, mô-men đỉnh 3,8 N·m, hành trình 260° quanh vị trí bật nguồn → bộ đếm ±125° bởi limit tại 5° và 255°, quán tính tải 0,35 và 0,12 kg·m²), 3 Z (bước 10 mm/vòng, hành trình 100 mm, 1,2 kg, bật nguồn 80 mm), 4 J4 (quay đầu gắp, 36°/vòng, quán tính 0,002 kg·m²). Hình học: gốc robot tại (0,0); `L1 = 200 mm`, `L2 = 150 mm`; đầu công tác `x = L1·cosθ1 + L2·cos(θ1+θ2)`, `y = L1·sinθ1 + L2·sin(θ1+θ2)`; θ = bộ đếm (độ), 0 = tay duỗi theo +X. Bàn xoay tâm (200, −100), bán kính trạm 60 mm (trạm 0 tại (260, −100) khi góc 0); khay 3×2 với ô (hàng r, cột c) tâm (210 + 40c, 100 + 40r) mm. Gripper = DO0 (150 ms); nhận phôi khi gripper đóng, Z ≤ 8+1 mm và đầu công tác cách phôi ≤ 6 mm; đặt vào ô trống khi mở gripper, Z thấp và cách tâm ô < 6 mm (nếu không: tính là rơi). DI0 phôi tại trạm nhận, DI1 gripper đóng. Hàm EtherCAT không được hỗ trợ `[ECAT-UVERIFIED]`.

Lưu ý: tất cả tham số hệ b, c, d là **mặc định kỹ thuật do người phát triển đề xuất và đã được chủ dự án duyệt** (xem `document\PROPOSAL_P1_MACHINES.md`), chỉnh được trong thẻ Mechanics (một phần) hoặc `Config.m`; không phải dữ liệu của Ajinextek `[ADDED]`.

### B.3.8 Vòng mô phỏng và back-end giao diện (`Sim`, `App`)

- **`Sim`**: bộ định thời `fixedRate` 10 ms; mỗi lần gọi tính `n = floor(t_thật/dt) − số bước đã chạy`, chạy `n` bước (tối đa 200), ghi telemetry mỗi 10 bước, rồi gọi `Server.poll()` để trả lời các lời gọi chặn đã xong. `setMachine(id)` tạo `Machine` và `Board` mới, thay vào `Server`, đặt lại bộ đệm.
- **Snapshot** (`Sim.snapshot`): thời gian, hệ cơ khí, trục đang chọn (số, tên, đơn vị), vị trí/vận tốc/mô-men/lệnh, cờ trạng thái (servo, alarm, limit, home, in-position, đang chạy, E-stop), các từ trạng thái (drive, end, mechanical), kết quả home, đơn vị Unit/Pulse, trạng thái kết nối/thư viện, số lời gọi API, số bước trễ, `di`, `do`, tóm tắt từng trục (`axes`) và dữ liệu riêng của máy (`ext`).
- **Lệnh giao diện** (`uiCmd`): chọn trục; bật/tắt servo (một trục hoặc tất cả); xóa alarm; ngõ vào E-stop và nút E-stop (tác động mọi trục và hệ nội suy); di chuyển tuyệt đối/tương đối; jog; dừng; home; đặt về 0; MPG; bật/tắt bit DI/DO; cấu hình giới hạn, tham số chuyển động, tham số home; sửa cơ khí của trục (`setCfg`, kiểm tra hợp lệ: bước vít, hành trình > 50, khối lượng, xung/vòng, khối lượng vật dương); lệnh riêng của máy (van keo, laser, độ nghiêng, xóa vết, gripper, khôi phục phôi, xóa va chạm).
- **`App`**: sự kiện giao diện (xem B.6.6); bộ định thời 33 ms gửi `frame`; xử lý chuyển máy (tạo lại `Board`, đổi thư mục dự án, gửi tham số/cây tệp) và mở bài tập; thăm dò kết quả build/chương trình.

### B.3.9 Giao diện web

| Tệp | Chức năng |
|---|---|
| `web\app.html` | Cấu trúc trang: thanh tiêu đề (chọn máy, tab, huy hiệu trạng thái), thanh công cụ dùng chung (Save/Check/Build/Build & Run/Stop, chọn bài tập, View, Output), tab Simulator (cột điều khiển – cảnh 3D – đồ thị – cột trạng thái), tab Code IDE (cây tệp – editor – cheat sheet/live system), khay Output |
| `web\css\app.css` | Giao diện nền sáng (biến màu `--bg, --panel, --acc…`), bố cục co giãn, thanh chia, menu View |
| `web\js\bridge.js` | Cầu nối: `setup(htmlComponent)` do `uihtml` gọi; `Bridge.send/on`; chế độ **mock** khi mở trong trình duyệt thường (phục vụ kiểm tra giao diện) |
| `web\js\scene3d.js` | Lõi WebGL (Three.js r147): renderer, ánh sáng, môi trường, camera, cơ chế đăng ký máy (`register`, `setMachine`), cảnh hệ a (vít me) |
| `web\js\machines.js` | Cảnh 3D hệ b (gantry), c (bàn xoay + pick-up), d (SCARA): dựng mô hình thủ tục, hàm `update(snapshot)` |
| `web\js\plots.js` | Bốn đồ thị canvas (vị trí, vận tốc, gia tốc, mô-men) cửa sổ 10 s, tự co giãn trục, đơn vị theo trục đang chọn |
| `web\js\panel.js` | Bảng điều khiển theo trục (servo, lệnh chuyển động, jog, home, limit, tham số chuyển động, home, cơ khí), thẻ riêng từng máy, thẻ vào/ra số, MPG, bảng trạng thái, bảng tất cả các trục, API monitor |
| `web\js\ide.js` | Trình soạn thảo CodeMirror, cây tệp, các thao tác dự án, Check/Build/Run, bảng lỗi, xem README (bộ dựng Markdown tối giản) |
| `web\js\cheat.js`, `web\data\cheatsheet.js` | Cheat sheet: tìm kiếm, lọc theo nhóm, chi tiết hàm, chèn ví dụ vào editor |
| `web\js\layout.js` | Thanh chia kéo được, ẩn/hiện vùng, menu View, gập thẻ, lưu bố cục |
| `web\js\main.js` | Nối các module; chuyển tab; xử lý sự kiện từ MATLAB; chế độ mock |

### B.3.10 Back-end IDE và bài tập (`Workspace`)

- **Dự án**: thư mục `Documents\AjinextekSimProjects\<máy>\<dự án>`; lần đầu tạo dự án `Starter` từ `template\<máy>\`; dự án mới sao chép template của máy hiện tại.
- **Tìm trình biên dịch** theo thứ tự: biến môi trường `AXSIM_MINGW` (`<thư mục>\bin\g++.exe`), `tools\mingw64\bin\g++.exe`, `g++` trên PATH.
- **Build** (bất đồng bộ, tiến trình con): `g++ -std=c++17 -Wall -Wextra -fdiagnostics-color=never -I <include SDK> -I <dự án>\include -I <dự án>\src <mọi .cpp> runtime\axsim_runtime.cpp -g -O0 -L runtime -lAXL -static-libgcc -static-libstdc++ -o build\app.exe`; sao chép `runtime\AXL.dll` vào thư mục `build` của dự án. **Check** dùng `-fsyntax-only`. Header vendor chỉ biên dịch được bằng **C++** (dùng tham số mặc định).
- **Phân tích lỗi**: biểu thức chính quy `^(.+?):(\d+):(\d+): (fatal error|error|warning): (.*)$` trên log; lỗi liên kết `undefined reference` được gộp thành lỗi không dòng; đường dẫn đổi về tương đối dự án.
- **Chạy chương trình**: tiến trình con với biến `AXSIM_PORT`; đầu ra chuyển vào tệp `build\run_output.txt` và được đọc tăng dần; `axsim_runtime.cpp` chèn vào mọi bản build để `stdout/stderr` không đệm; nút Stop hủy tiến trình.
- **Bài tập**: `exercises()` đọc `exercises\index.json`; `openExercise(id)` chuyển máy rồi tạo dự án `Ex<ID>` từ `exercises\<id>\` (README + `src`) nếu chưa có.

### B.3.11 Cheat sheet API tiếng Việt

Quy trình tạo (công cụ lúc phát triển):

1. `tools\extract_cheatsheet.py`: chuyển hai PDF vendor sang văn bản (`pdftotext -layout`), tách **184 mục hàm có mô tả** (nhận dạng bằng tiêu đề hàm theo sau là mục "Purpose"), lấy mục đích, chữ ký C++, bảng tham số (bố cục PDF bị đảo cột nên giữ dạng thô), mã trả về, mô tả, ví dụ C++, số trang (từ mục lục PDF) → `build\cheat\raw_functions.json`, chia 6 lô.
2. Dịch sang tiếng Việt bởi **mô hình ngôn ngữ** (6 tác vụ song song, theo lược đồ: mục đích, tham số kèm hướng vào/ra, mã trả về, mô tả, ví dụ giữ nguyên mã và dịch chú thích) → `build\cheat\vi_*.json`. **Bản dịch chưa được chuyên gia đọc lại từng hàm.**
3. `tools\build_cheatsheet.py`: ghép với bảng API (1 126 hàm) và gán mức mô phỏng (1/2/3) → `web\data\cheatsheet.js`. Hàm không có trong hai tài liệu chỉ hiển thị chữ ký (header). Hiệu chỉnh khi tài liệu mâu thuẫn header: `AxlGetLibVersion` mã 1053 lấy theo header (`AXT_RT_NOT_OPEN`; `AXT_RT_ERROR_VERSION_READ` = 1151).

Giới hạn đã biết: một số bảng trong PDF lệch cột nên phần dịch ghép theo thứ tự và suy luận (ví dụ `AxmCrcSetMaskLevel`, `AxmGantrySetEnable`, `AxmMPGGetRatio`, `AxmMotSetPulseOutMethod`); ví dụ gốc của vendor có lỗi cú pháp ở một số hàm (ví dụ `AxmInterruptSetAxis` gọi 4 đối số trong khi chữ ký có 5) được giữ nguyên.

### B.3.12 Hệ thống bài tập

18 bài tập độ khó tăng dần (danh sách ở bảng B.6.9), sinh bằng `tools\gen_exercises.py`. Mỗi bài gồm: `meta.json` (id, số, tiêu đề, máy, mức), `README.md` (mục tiêu, tiêu chí đạt, bảng hàm API kèm số trang tài liệu, gợi ý, cách làm), `src\main.cpp` (khung có sẵn phần khởi tạo của máy tương ứng và các khối `TODO`). Bài 8 tuân theo quy trình **5 bước** của tài liệu AXM (không phải 7). Bài 17 (SCARA) gắn nhãn `[ECAT-UVERIFIED]`. Chấm tự động chưa có (chủ dự án chọn "chỉ README + mã mẫu").

### B.3.13 Đóng gói, kiểm thử và hiện trạng

**Đóng gói** (`tools\package_app.m`): dùng `com.mathworks.toolbox.apps.services.AppsPackagingService` (cơ sở của `matlab.apputil.package`): chuẩn bị thư mục tạm chứa `AjinextekSim.m`, `app\`, `web\`, `runtime\`, `template\`, `exercises\`, `shim\` (gồm nguồn đã sinh), `lib\...\include` và `binaries\x64`, `document\`, `tools\` (hai tệp), `README.md`; đặt tệp chính; tạo `dist\AjinextekSim.mlappinstall` (khoảng 13 MB, 139 tệp). Trình biên dịch MinGW **không** nằm trong gói (người dùng cài riêng: giải nén WinLibs vào `tools\mingw64`, hoặc đặt `AXSIM_MINGW`, hoặc Add-On MinGW của MathWorks).

**Kiểm thử có trong repository** (`tests\`):

| Tệp | Nội dung | Kết quả đã quan sát |
|---|---|---|
| `smoke_axis.m` | Trục + plant không qua server: di chuyển 50 mm | Hội tụ đúng 50 mm |
| `run_e2e.m` + `e2e_main.cpp` | Chương trình C++ → shim → MATLAB (hệ vít me): khởi tạo, Unit/Pulse, home, move chặn/không chặn, limit, DIO, hàm mức 3 | **ĐẠT** |
| `run_e2e_gantry.m` + `e2e_gantry.cpp` | Hệ gantry: PTP đa trục, nội suy đường thẳng/cung/xoắn ốc, hàng đợi, gantry, link, probe, trigger | Các chức năng chạy đúng; một kiểm tra dung sai bán kính vòng tròn từng trượt do sai số bám nên đã nới ngưỡng (28–32 mm); **chưa chạy lại sau khi nới** |
| `run_machine.m` | Chạy chương trình mẫu của từng máy (`tpl_gantry/pickup/scara.exe`) và in trạng thái máy | Gantry tới (120, 40) mm; bàn xoay: chuyển được 1 phôi (placed = 1, dropped = 0); SCARA: đặt được 1 phôi vào khay |
| `test_app.m`, `test_app2.m` | Toàn ứng dụng: khởi động UI, check/build/chạy chương trình mẫu qua IDE; v2: danh sách máy, 18 bài tập, mở bài 11 chuyển máy, build/chạy, chuyển lần lượt 4 máy | **ĐẠT** |
| `test_install.m` | Cài sạch từ `.mlappinstall`, chạy chương trình mẫu, gỡ cài | Đạt với bản v1; **chưa chạy lại cho bản v2** |
| `dump_frames.m` | Xuất trạng thái thật của ba máy thành `web\data\mock_frames.js` để kiểm tra giao diện bằng dữ liệu thật | Dùng để rà lỗi hiển thị |
| `dbg_*.m`, `probe_ui.m` | Script gỡ lỗi | — |

Kiểm tra cú pháp (`g++ -fsyntax-only`) của 22 chương trình (18 bài tập + 4 template): đạt. Ảnh chụp giao diện được thực hiện bằng Edge headless ở chế độ mock; chưa chụp trong cửa sổ MATLAB thật.

---

## B.4 Luồng hoạt động và giải thuật (Flowchart)

> Mỗi sơ đồ Mermaid dưới đây phải được dựng thành hình (xem A.3) và có đoạn diễn giải. Các bảng "Bước" đi kèm là nội dung diễn giải gợi ý (có thể trình bày lại bằng văn xuôi nhưng không đổi nghĩa).

### B.4.1 Khởi động ứng dụng

```mermaid
flowchart TD
  A["Người dùng gọi AjinextekSim"] --> B["Thêm app/ vào MATLAB path"]
  B --> C["axsim.App(root)"]
  C --> D["axsim.Sim: Config, Machines('screw')<br/>Board nạp shim/api_table.txt<br/>Server mở tcpserver 127.0.0.1:55200"]
  D --> E["axsim.Workspace: tìm g++,<br/>setMachine('screw'), tạo dự án Starter nếu chưa có"]
  E --> F["Tạo uifigure + uihtml nạp web/app.html"]
  F --> G["Sim.start: bộ định thời mô phỏng 10 ms<br/>App: bộ định thời giao diện 33 ms"]
  F --> H["Trang web gọi setup(htmlComponent)<br/>gửi sự kiện ready"]
  H --> I["App gửi: machines, exercises, params, ideTree"]
  I --> J["Giao diện dựng bảng điều khiển, cảnh 3D, cây tệp"]
  G --> K["Vòng lặp hoạt động (B.4.2 và B.4.12)"]
  J --> K
```

Hình B.4.1 — Khởi động. Nguồn: `AjinextekSim.m`, `app\+axsim\App.m`, `web\js\bridge.js`.

| Bước | Mô tả |
|---|---|
| 1–2 | `AjinextekSim` xác định thư mục gốc từ vị trí tệp, thêm `app\` vào path |
| 3–4 | `Sim` tạo `Config` mặc định, hệ `screw`, `Board` (nạp bảng API), `Server` (mở cổng) |
| 5 | `Workspace` tìm trình biên dịch (biến `AXSIM_MINGW`, `tools\mingw64`, PATH), chọn dự án mới nhất của máy hoặc tạo `Starter` |
| 6 | Cửa sổ 1600×900; `uihtml` nạp `web\app.html`; thay đổi kích thước cửa sổ tự co giãn |
| 7–9 | Sau `ready`, `App` gửi danh sách máy, 18 bài tập, tham số trục 0, cây tệp dự án |

### B.4.2 Một bước mô phỏng (`Board.tick`)

```mermaid
flowchart TD
  S(["Bước mô phỏng dt = 1 ms"]) --> R["Đặt extBusy = false cho mọi trục"]
  R --> C["Mỗi hệ tọa độ: Coord.tick<br/>(cấp extDcmd cho các trục trong hệ)"]
  C --> M["mpgTick: tiêu thụ hàng đợi xung MPG"]
  M --> N["Với mỗi trục KHÔNG là tớ gantry/link: Axis.tick"]
  N --> G["Trục tớ gantry: extDcmd = lastDcmd của trục chủ"]
  G --> L["Trục tớ link: extDcmd = ratio x lastDcmd của trục chủ"]
  L --> F["Với mỗi trục tớ: Axis.tick"]
  F --> T["trigTick: kiểm tra các điều kiện trigger"]
  T --> H["Machine.tick: logic dụng cụ, cảm biến vào/ra số, chốt an toàn"]
  H --> E(["Hết bước"])
```

Hình B.4.2 — Thứ tự trong một bước. Nguồn: `app\+axsim\Board.m` (hàm `tick`).

`Axis.tick(dt)` gồm: cập nhật cảm biến (limit có trễ, home, pha Z) → trạng thái servo (trễ bật, alarm sai lệch) → `protect()` (limit/mềm/alarm/E-stop) → `homeTick` → kết thúc dò tín hiệu (nếu có) → lượng dịch lệnh (`extDcmd` nếu `extActive`, nếu không thì `pulseStep`: bộ sinh quỹ đạo + lọc S-curve) → cập nhật bộ đếm lệnh → `Plant.advance` → bộ đếm thực, mô-men.

### B.4.3 Một lời gọi API từ chương trình C++

```mermaid
sequenceDiagram
  participant P as app.exe (chương trình người dùng)
  participant D as AXL.dll giả lập
  participant S as Server (MATLAB)
  participant B as Board.dispatch
  participant X as Handler / Axis
  P->>D: AxmMoveStartPos(0, 100, 200, 2000, 2000)
  D->>D: Tuần tự hóa thành một dòng văn bản
  D->>S: TCP: AxmMoveStartPos 0 100 200 2000 2000
  S->>S: Phân tích theo api_table.txt thành cấu trúc p
  S->>B: dispatch(name, p)
  B->>X: h_AxmMoveStartPos(e, p)
  X-->>B: rc (0 hoặc mã lỗi), p đã điền tham số ra
  B-->>S: rc, p, mức
  alt Lời gọi chặn (AxmMovePos / AxmMoveMultiPos)
    S->>S: Đưa vào danh sách chờ, poll mỗi chu kỳ
    S-->>D: Trả lời khi các trục đã xong xung
  else Lời gọi thường
    S-->>D: TCP: rc [giá trị ra ...]
  end
  D-->>P: Ghi giá trị ra vào con trỏ, trả rc
```

Hình B.4.3 — Chuỗi một lời gọi API. Nguồn: `shim\axl_shim.cpp`, `app\+axsim\Server.m`, `Board.m`.

### B.4.4 Điều phối API ba mức (`Board.dispatch`)

```mermaid
flowchart TD
  A["Nhận name, p"] --> B{"name có trong bảng API?"}
  B -- "Không" --> R1["rc = 1054 (mức 3)"]
  B -- "Có" --> C{"Thư viện đã mở hoặc là AxlOpen / AxlIsOpened / AxlClose?"}
  C -- "Không (họ Axl, Axm, Axd, Axa, Axc)" --> R2["rc = 1053"]
  C -- "Có" --> D{"Lệnh Move, Home, Override tới trục tớ gantry đang bật?"}
  D -- "Có" --> R3["Bỏ qua, rc = 0"]
  D -- "Không" --> E{"Có handler h_name?"}
  E -- "Có" --> R4["Gọi handler (mức 1)"]
  E -- "Không" --> F{"Tên khớp mẫu mức 3?"}
  F -- "Có" --> R5["rc = 1054 (mức 3)"]
  F -- "Không" --> G["Kho tham số chung (mức 2):<br/>Set lưu, Get đọc lại, khác trả thành công"]
  R1 --> Z["Ghi nhật ký API"]
  R2 --> Z
  R3 --> Z
  R4 --> Z
  R5 --> Z
  G --> Z
```

Hình B.4.4 — Quy tắc chọn mức mô phỏng. Nguồn: `app\+axsim\Board.m`.

### B.4.5 Giải thuật bộ sinh quỹ đạo cho lệnh vị trí

```mermaid
flowchart TD
  A["startPos(pos, vel, acc, dec)"] --> B{"Unit = 0?"}
  B -- "Có" --> E1["rc = 4254"]
  B -- "Không" --> C{"vel không nằm trong (0, MaxVel]?"}
  C -- "Có" --> E2["rc = 4113"]
  C -- "Không" --> D{"acc hoặc dec không dương?"}
  D -- "Có" --> E3["rc = 4255"]
  D -- "Không" --> F{"Trục đang chuyển động hoặc đang home?"}
  F -- "Có" --> E4["rc = 4152"]
  F -- "Không" --> G["Đích = tuyệt đối hoặc lệnh hiện tại + khoảng dịch<br/>Đặt acc/dec theo đơn vị gia tốc và profile<br/>Khởi tạo bộ lọc S-curve (W mẫu)"]
  G --> H(["Mỗi bước: pulseStep"])
  H --> I["remain = (đích - gp) x dir<br/>stopD = v^2 / (2 dec)"]
  I --> J{"Đang giảm tốc hoặc remain nhỏ hơn hoặc bằng stopD?"}
  J -- "Có" --> K["Giảm tốc: decE = v^2 / (2 remain)<br/>vn = v - decE x dt"]
  K --> L{"remain gần 0, hoặc vn nhỏ hơn hoặc bằng 0,<br/>hoặc vn x dt lớn hơn hoặc bằng remain?"}
  L -- "Có" --> M["Cắt đúng đích, kết thúc di chuyển"]
  L -- "Không" --> N["v = vn; bước = v x dt"]
  J -- "Không" --> O["Tăng tốc về vmax:<br/>v = min(v + acc x dt, vmax)<br/>bước = v x dt (không vượt remain)"]
  N --> P["Bước đi qua bộ lọc trung bình trượt (nếu profile từ 2 trở lên)"]
  O --> P
  M --> P
  P --> Q["Bộ đếm lệnh += bước lọc; servo nhận lượng dịch"]
```

Hình B.4.5 — Bộ sinh quỹ đạo. Nguồn: `app\+axsim\Axis.m` (`startPos`, `genStep`, `pulseStep`).

Công thức chính (đánh số theo chương khi trình bày):

| Công thức | Ý nghĩa |
|---|---|
| `stopD = v² / (2·dec)` | Quãng đường cần để dừng với giảm tốc danh định |
| `decE = v² / (2·remain)` | Giảm tốc hiệu dụng đảm bảo dừng đúng đích dù bước rời rạc |
| `W = round( accelJerk/100 × (vmax/acc) / dt )` | Độ rộng cửa sổ trung bình trượt (mẫu) cho S-curve |
| `ds_ra[k] = (1/W) Σ ds_vào[k−i]` (i = 0…W−1) | Làm trơn quãng đường; bảo toàn tổng quãng đường |

### B.4.6 Vòng điều khiển servo và cơ khí (`Plant.advance`)

```mermaid
flowchart LR
  A["Xung lệnh của bước<br/>(lượng dịch Δ, mm)"] --> B["Mục tiêu servo<br/>st = st + Δ/4"]
  B --> C["Sai lệch e = st - s"]
  C --> D["Tham chiếu vận tốc<br/>vref = kpp e + ff vff"]
  D --> E["Lỗi vận tốc trục động cơ<br/>ω_err = (vref - v) / r"]
  E --> F["PI vận tốc:<br/>τ = clamp( kv ω_err + I )"]
  F --> G["Động lực học<br/>a = r ( τ - r (F - Fc + Fg)/eff ) / Jtot"]
  G --> H["v = v + a h; s = s + v h"]
  H --> I["Cảm biến: limit, home, pha Z<br/>Chặn cứng, vật bị đẩy, phanh"]
  H -->|"phản hồi (vị trí s, vận tốc v)"| C
  I --> J["Bộ đếm thực = (s - sRef) / kmm"]
  J --> K["Alarm nếu |st - s| lớn hơn err_limit"]
```

Hình B.4.6 — Vòng servo (lặp 4 bước con mỗi bước mô phỏng). Nguồn: `app\+axsim\Plant.m`.

### B.4.7 Máy trạng thái tìm gốc (home)

```mermaid
stateDiagram-v2
  [*] --> Nhan: AxmHomeSetStart (servo sẵn sàng)
  Nhan: Chuẩn bị (kết quả 0x02, 0 %)
  Nhan --> S1: bắt đầu
  S1: Bước 1 (10 %): chạy VelFirst về chiều tìm kiếm
  S1 --> S1stop: tín hiệu home tích cực
  S1stop: Giảm tốc dừng
  S1stop --> S2: đã dừng
  S2: Bước 2 (35 %): chạy ngược VelSecond tới khi rời tín hiệu
  S2 --> S2stop: tín hiệu không còn tích cực
  S2stop --> S3: đã dừng
  S3: Bước 3 (60 %): chạy VelThird, chốt vị trí cạnh
  S3 --> S3stop: tín hiệu tích cực
  S3stop --> Z: uZphas khác 0 và đã dừng
  S3stop --> Ret: uZphas bằng 0 và đã dừng
  Z: Bước Z (75 %): tìm cạnh pha Z ở VelLast
  Z --> Ret: gặp mốc Z, giảm tốc dừng
  Ret: Về vị trí đã chốt + dHomeOffset (90 %)
  Ret --> Wait: đến nơi
  Wait: Chờ dHomeClrTime ms
  Wait --> Xong: hết thời gian
  Xong: Đặt bộ đếm lệnh và thực về 0, kết quả 0x01, 100 %
  Xong --> [*]
  S1 --> Loi: alarm / servo tắt / chạm limit khác
  S2 --> Loi
  S3 --> Loi
  Z --> Loi
  Loi: Kết thúc lỗi (0x13, 0x18, 0x14, 0x15), 100 %
  Loi --> [*]
```

Hình B.4.7 — Trạng thái home. Nguồn: `app\+axsim\Axis.m` (`startHome`, `homeTick`).

### B.4.8 Dò tín hiệu và chốt vị trí

```mermaid
flowchart TD
  A["AxmMoveSignalCapture(axis, vel, acc, signal, edge, target, method)"] --> B["Kiểm tra tham số (giống lệnh vận tốc)"]
  B --> C["Ghi nhớ trạng thái tín hiệu hiện tại (sgPrev)"]
  C --> D["Chạy vận tốc có dấu (chế độ search)"]
  D --> E{"Mỗi bước: đọc tín hiệu s"}
  E --> F{"Cạnh lên (edge 1): s và không sgPrev<br/>Cạnh xuống (edge 0): không s và sgPrev?"}
  F -- "Không" --> G["sgPrev = s, tiếp tục"]
  G --> E
  F -- "Có" --> H["Chốt vị trí: target 0 = lệnh, 1 = thực<br/>Đặt bit kết thúc 0x40000"]
  H --> I{"method"}
  I -- "0" --> J["Dừng khẩn"]
  I -- "1" --> K["Giảm tốc dừng"]
  J --> L["AxmMoveGetCapturePos trả vị trí đã chốt"]
  K --> L
```

Hình B.4.8 — Dò tín hiệu. Nguồn: `app\+axsim\Axis.m` (`startSearch`, `tick`).

### B.4.9 Nội suy và hàng đợi liên tục

```mermaid
flowchart TD
  A["AxmContiSetAxisMap(coord, n, trục)"] --> B["Coord: sắp xếp trục, trục thấp nhất là chủ"]
  B --> C{"Gọi AxmLineMove / AxmCircle*Move / AxmHelix*Move"}
  C --> D{"Đang giữa AxmContiBeginNode và AxmContiEndNode?"}
  D -- "Có" --> E["Dựng node (điểm đầu = điểm cuối node trước)<br/>Đưa vào hàng đợi"]
  E --> C
  D -- "Không" --> F["Hàng đợi một node, chạy ngay"]
  C --> G["AxmContiStart: chạy hàng đợi"]
  F --> H
  G --> H["Tính tổng độ dài Ltot, đặt s = 0, v = 0"]
  H --> I["Mỗi bước: cập nhật v theo trapezoid trên độ dài cung<br/>(vận tốc mục tiêu = của node đang chạy)"]
  I --> J["ds -> bộ lọc S-curve (nếu có) -> s"]
  J --> K["Vị trí mục tiêu các trục = hình học node tại s"]
  K --> L["extDcmd mỗi trục = vị trí mục tiêu - vị trí bước trước"]
  L --> M{"s đạt Ltot và bộ lọc đã xả?"}
  M -- "Không" --> I
  M -- "Có" --> N["Kết thúc: running = false"]
  I --> P{"Alarm / E-stop trên trục trong hệ, hoặc SStop / EStop trên trục chủ?"}
  P -- "Có" --> Q["Hủy (khẩn) hoặc giảm tốc về cuối"]
```

Hình B.4.9 — Nội suy. Nguồn: `app\+axsim\Coord.m`.

### B.4.10 Phát lệnh cho trục tớ (gantry, link) và MPG

```mermaid
flowchart LR
  A["Trục chủ: Axis.tick -> lastDcmd"] --> B{"Quan hệ"}
  B -- "Gantry" --> C["Trục tớ: extDcmd = lastDcmd"]
  B -- "Link (tỉ số k)" --> D["Trục tớ: extDcmd = k x lastDcmd"]
  C --> E["Axis.tick của trục tớ (servo, cơ khí, bảo vệ)"]
  D --> E
  F["Nút MPG: counts"] --> G["Hàng đợi q += counts x (num+1) x den / 4096 x khoảng dịch"]
  G --> H["mpgTick: bước = min(|q|, vận tốc x dt)"]
  H --> I["extDcmd của trục được cấp phép MPG"]
```

Hình B.4.10 — Trục tớ và MPG. Nguồn: `app\+axsim\Board.m`.

### B.4.11 Build và chạy chương trình trong IDE

```mermaid
flowchart TD
  A["Người dùng bấm Build & Run (F5)"] --> B["Giao diện lưu mọi tệp đã sửa (ide: save)"]
  B --> C["App.startBuild -> Workspace.startBuild('build')"]
  C --> D{"Tìm thấy g++ và có tệp .cpp?"}
  D -- "Không" --> X1["Thông báo lỗi ở khay Output"]
  D -- "Có" --> E["Sao chép AXL.dll giả lập vào build/<br/>Chạy g++ (tiến trình con), log ra build_log.txt"]
  E --> F["Bộ định thời giao diện thăm dò: tiến trình đã kết thúc?"]
  F --> G["Phân tích log: lỗi, cảnh báo, lỗi liên kết"]
  G --> H{"Thành công?"}
  H -- "Không" --> X2["Gửi ideBuild: Problems + đánh dấu dòng trong editor"]
  H -- "Có" --> I["Workspace.startProgram: chạy app.exe với AXSIM_PORT"]
  I --> J["Chương trình gọi API qua AXL.dll giả lập (B.4.3)"]
  J --> K["Thăm dò output run_output.txt, gửi ideRunOut"]
  K --> L{"Chương trình còn chạy?"}
  L -- "Có" --> K
  L -- "Không" --> M["Gửi ideRunState (mã thoát)"]
```

Hình B.4.11 — Build và chạy. Nguồn: `app\+axsim\Workspace.m`, `App.m`, `web\js\ide.js`.

### B.4.12 Chu kỳ giao diện (khung dữ liệu 33 ms)

```mermaid
flowchart TD
  A["Bộ định thời giao diện 33 ms"] --> B["Lấy mẫu telemetry mới (drain)"]
  B --> C["snapshot của Sim + nhật ký API 60 mục + vết keo/laser mới (nếu có)"]
  C --> D["sendEventToHTMLSource: frame"]
  D --> E["pollBuild: build xong thì gửi ideBuild; chạy chương trình nếu là Run"]
  E --> F["pollProgram: gửi ideRunOut, ideRunState"]
  F --> G["Trình duyệt: cập nhật bảng trạng thái, đồ thị, cảnh 3D, API monitor"]
```

Hình B.4.12 — Chu kỳ giao diện. Nguồn: `app\+axsim\App.m` (`onTimer`), `web\js\main.js`.

### B.4.13 Chuyển hệ cơ khí và mở bài tập

```mermaid
flowchart TD
  A["Chọn máy trong danh sách, hoặc chọn bài tập"] --> B{"Máy khả dụng?"}
  B -- "Không" --> X["Thông báo: chưa khả dụng"]
  B -- "Có" --> C["Sim.setMachine: tạo Machine mới và Board mới,<br/>cập nhật Server.board, xóa bộ đệm telemetry"]
  C --> D["Workspace.setMachine: thư mục dự án của máy"]
  D --> E{"Là bài tập?"}
  E -- "Có" --> F["Workspace.openExercise: tạo dự án Ex... từ exercises/<id>/ nếu chưa có"]
  E -- "Không" --> G["Chọn dự án mới nhất của máy hoặc tạo Starter từ template/<máy>/"]
  F --> H["Gửi: machines, ideProject, ideTree, params, mở README.md"]
  G --> H
  H --> I["Giao diện: đổi cảnh 3D (Scene3D.setMachine), dựng lại bảng điều khiển, xóa đồ thị"]
```

Hình B.4.13 — Chuyển máy / mở bài tập. Nguồn: `app\+axsim\App.m`, `Sim.m`, `Workspace.m`, `web\js\main.js`.

### B.4.14 Quy trình sinh dữ liệu lúc phát triển

```mermaid
flowchart LR
  subgraph SHIM["Sinh DLL giả lập"]
    A1["lib/.../include/c-cpp/*.h"] --> A2["tools/gen_shim.py"]
    A2 --> A3["shim/axl_shim.cpp, axl_shim.def,<br/>api_table.json, api_table.txt"]
    A3 --> A4["tools/build_runtime.ps1 (g++)"]
    A4 --> A5["runtime/AXL.dll, libAXL.dll.a"]
  end
  subgraph CHEAT["Sinh cheat sheet"]
    B1["document/*.pdf"] --> B2["tools/extract_cheatsheet.py (pdftotext)"]
    B2 --> B3["build/cheat/raw_functions.json, batch_N.json"]
    B3 --> B4["Dịch tiếng Việt bởi mô hình ngôn ngữ -> vi_N.json"]
    B4 --> B5["tools/build_cheatsheet.py (+ api_table.json, Board.m)"]
    B5 --> B6["web/data/cheatsheet.js"]
  end
  subgraph EX["Sinh bài tập"]
    C1["tools/gen_exercises.py (+ raw_functions.json)"] --> C2["exercises/NN-slug/ và index.json"]
  end
  subgraph PKG["Đóng gói"]
    D1["tools/package_app.m"] --> D2["dist/AjinextekSim.mlappinstall"]
  end
  A5 --> D1
  B6 --> D1
  C2 --> D1
```

Hình B.4.14 — Dòng dữ liệu lúc phát triển. Nguồn: các tệp `tools\*`.

---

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

## B.6 Bảng tra

### B.6.1 Thuật ngữ và từ khóa (keyword)

| Thuật ngữ | Ý nghĩa trong tài liệu |
|---|---|
| AXL | Thư viện/API cấp bo mạch của Ajinextek (`Axl*`: khởi tạo, thông tin board) |
| AXM | Nhóm API chuyển động (`Axm*`): tham số, tín hiệu, trạng thái, home, di chuyển, nội suy… |
| AXD / AXA / AXC / AXS / AXP | Nhóm API vào/ra số / analog / bộ đếm / cổng nối tiếp / khác — chỉ `Axd*` vào/ra số được mô phỏng mức 1 một phần |
| PCI-N804 | Board điều khiển chuyển động 8 trục phát xung, vòng hở (theo tài liệu AXM) |
| Open loop (vòng hở) | Board phát xung lệnh; vòng điều khiển vị trí nằm ở ổ servo |
| Shim | DLL trung gian giữ tên/chữ ký hàm của vendor, chuyển lời gọi tới bộ mô phỏng |
| Mức mô phỏng 1 / 2 / 3 | Mô phỏng đầy đủ / chỉ lưu tham số / không hỗ trợ (mã 1054) |
| Unit/Pulse | Cặp (`dUnit`, `lPulse`): `lPulse` xung ứng với `dUnit` đơn vị người dùng |
| Bộ đếm lệnh / bộ đếm thực | Vị trí lệnh (tích phân xung đã phát) / vị trí từ encoder, đơn vị người dùng |
| Vị trí cơ khí | Tọa độ vật lý (mm hoặc độ) từ đầu chặn âm (hệ a, b) — khác bộ đếm |
| Profile vận tốc | Dạng tăng/giảm tốc: trapezoid hoặc S-curve (mã 0–4) |
| S-curve / jerk | Dạng chữ S làm trơn gia tốc; jerk (%) là phần của quãng tăng/giảm tốc được làm trơn |
| Tiếp điểm A / B (NO / NC) | A: thường mở, tích cực khi đóng; B: thường đóng, tích cực khi mở |
| Limit / giới hạn mềm | Cảm biến hành trình cứng ±; giới hạn theo vị trí lệnh (phần mềm) |
| Home / dog / pha Z | Gốc máy; vật chắn kích hoạt cảm biến home; tín hiệu mốc một lần/vòng của encoder |
| Servo ON / Alarm / In-position | Cấp phép ổ servo; báo lỗi ổ; báo đến vị trí |
| Sai lệch bám (following error) | Vị trí lệnh − vị trí thực |
| Override | Đổi vận tốc/vị trí đích khi trục đang chạy |
| CRC (Remaining Pulse Clear) | Xung xóa bộ đếm xung/độ lệch còn lại của ổ servo |
| MPG | Tay quay phát xung điều khiển trục bằng tay |
| Trigger | Phát xung ra tại các vị trí/chu kỳ định trước |
| Gantry (cổng trục) | Hai trục chủ–tớ đồng bộ cùng dẫn động một trục cơ khí |
| Link / hộp số điện tử | Trục tớ chạy theo trục chủ với tỉ số |
| Hệ tọa độ nội suy | Tập trục ánh xạ để chạy đường thẳng/cung/xoắn ốc đồng thời |
| Hàng đợi nội suy liên tục (Conti) | Chuỗi node chạy liền mạch không dừng giữa node |
| Probe / Capture | Đầu dò chạm; chốt vị trí tại cạnh tín hiệu |
| SCARA | Robot khớp xoay phẳng 4 bậc tự do (J1, J2 xoay; Z tịnh tiến; J4 xoay đầu gắp) |
| Động học ngược (IK) | Tính góc khớp từ tọa độ đầu công tác |
| EtherCAT / `[ECAT-UVERIFIED]` | Giao thức bus công nghiệp; không mô phỏng, chưa kiểm chứng |
| `[ADDED]` | Giá trị mặc định kỹ thuật do người phát triển thêm (không phải dữ liệu vendor) |
| `[GIẢ ĐỊNH]` | Hành vi/tham số chưa xác minh với phần cứng thật |
| Snapshot / frame / telemetry | Ảnh chụp trạng thái / gói dữ liệu gửi giao diện / mẫu đồ thị |
| `uihtml` | Thành phần MATLAB nhúng trang HTML và trao đổi sự kiện hai chiều |
| Mock | Chế độ mở trang web độc lập để xem giao diện với dữ liệu giả hoặc dữ liệu đã lưu |
| MinGW-w64 | Bộ biên dịch GCC cho Windows dùng cho Code IDE |

### B.6.2 Nhóm cụm tham số

| Nhóm | Tham số / API chính | Chú thích |
|---|---|---|
| Tham số chuyển động | Unit/Pulse; `MinVel`, `MaxVel`; profile; chế độ tuyệt đối/tương đối; đơn vị gia tốc; jerk tăng/giảm tốc | `AxmMotSet/Get…` |
| Tín hiệu | Mức limit +/−, kiểu dừng; giới hạn mềm; mức home; mức alarm; in-position; E-stop; servo on; vào/ra đa năng | `AxmSignal…` |
| Trạng thái | In-motion, từ trạng thái dẫn động, từ kết thúc, từ cơ khí, vận tốc, sai lệch, quãng đã đi, vị trí lệnh/thực, mô-men | `AxmStatus…` |
| Home | Chiều, tín hiệu, pha Z, thời gian xóa, offset; 4 vận tốc, 2 gia tốc; kết quả, tiến độ | `AxmHome…` |
| Di chuyển | Vị trí một trục; vận tốc (jog); đa trục; dò/chốt tín hiệu; dừng (giảm tốc, SStop, EStop) | `AxmMove…` |
| Override | Vận tốc, vị trí, gia tốc–vận tốc–giảm tốc | `AxmOverride…` |
| Nội suy | Ánh xạ trục, đường thẳng, cung (4 kiểu), xoắn ốc (4 kiểu), hàng đợi liên tục | `AxmContiSetAxisMap`, `AxmLineMove`, `AxmCircle*`, `AxmHelix*`, `AxmConti*` |
| Đồng bộ | Gantry, Link, MPG, Trigger, CRC | `AxmGantry…`, `AxmLink…`, `AxmMPG…`, `AxmTrigger…`, `AxmCrc…` |
| Vào/ra số | Module 0: 32 vào, 32 ra; đọc/ghi bit, word, dword | `Axdi…`, `Axdo…`, `AxdInfo…` |
| Thông tin | Số board, số trục, module, phiên bản thư viện, mã lỗi | `AxlGetBoardCount`, `AxmInfo…` |
| Cơ khí mô phỏng | Bước vít, hành trình, khối lượng, quán tính, ma sát, độ lợi servo, ngưỡng sai lệch, giới hạn, home dog | Bảng B.6.3 |

### B.6.3 Cấu hình: tham số vật lý mặc định của một trục (`Config.m`)

Bảng sinh tự động từ `app\+axsim\Config.m`. Cột "Nhãn": `ARCH` = đã duyệt trong thiết kế (`document\ARCHITECTURE.md`); `ADDED` = bổ sung kỹ thuật, không phải dữ liệu vendor. Giá trị áp dụng cho hệ **a (vít me)**; các hệ khác ghi đè một số tham số (xem B.3.7).

| Tham số | Giá trị mặc định | Đơn vị | Nhãn | Ý nghĩa |
|---|---|---|---|---|
| `dt` | `1e-3` | s | ARCH | simulation step |
| `substeps` | `4` |  | ADDED | physics sub-steps per simulation step |
| `lead_mm` | `10` | mm/rev | ARCH | ball-screw lead |
| `stroke_mm` | `500` | mm | ARCH | stroke |
| `load_kg` | `5` | kg | ARCH | carriage + pusher mass |
| `rated_W` | `400` | W | ARCH | servo rated power |
| `rated_rpm` | `3000` | rpm | ARCH | servo rated speed |
| `tau_rated` | `400 / (3000 * 2 * pi / 60)` | N*m |  | rated torque = P / omega |
| `tau_peak` | `3 * 400 / (3000 * 2 * pi / 60)` |  | ADDED | peak torque = 3 x rated |
| `enc_bits` | `20` | bit/rev | ARCH | encoder resolution |
| `fc` | `0.1` | N | ARCH | Coulomb friction |
| `fv` | `0.01` | N*s/mm | ARCH | viscous friction |
| `vs` | `1` | mm/s | ADDED | Coulomb smoothing velocity |
| `rotor_J` | `0.5e-4` | kg*m^2 | ADDED | servo rotor inertia |
| `screw_J` | `0.74e-4` | kg*m^2 | ADDED | screw inertia (20 mm dia x 600 mm steel) |
| `eff` | `0.9` |  | ADDED | screw efficiency |
| `pulses_per_rev` | `10000` |  | ADDED | command pulses per motor rev (drive electronic gear) |
| `kpp` | `40` | 1/s | ADDED | servo position-loop gain |
| `vel_bw` | `300` | rad/s | ADDED | servo velocity-loop bandwidth |
| `ff` | `1.0` |  | ADDED | velocity feed-forward ratio |
| `err_limit_mm` | `10` | mm | ADDED | excessive-deviation alarm threshold |
| `start_mm` | `250` | mm | ADDED | power-on carriage position (mechanical) |
| `lim_neg_mm` | `5` | mm | ADDED | -limit sensor trips at/below this position |
| `lim_pos_mm` | `495` | mm | ADDED | +limit sensor trips at/above this position |
| `home_a_mm` | `100` | mm | ADDED | home dog start |
| `home_b_mm` | `120` | mm | ADDED | home dog end |
| `z0_mm` | `0` | mm | ADDED | encoder Z-phase origin (one Z per lead) |
| `sensor_hyst_mm` | `0.5` | mm | ADDED | limit-switch hysteresis (release distance) |
| `lim_wiring_nc` | `true` |  | ADDED | limit sensors wired normally-closed (B contact default of AxmSignalSetLimit) |
| `home_wiring_nc` | `false` |  | ADDED | home sensor wired normally-open |
| `alarm_wiring_nc` | `true` |  | ADDED | servo alarm output wired normally-closed |
| `k_stop` | `1e6` | N/m | ADDED | hard-stop stiffness |
| `c_stop` | `2000` | N*s/m | ADDED | hard-stop damping |
| `has_obj` | `true` |  | ADDED | false: no pushed object (machines other than the ball-screw one) |
| `obj_kg` | `2` | kg | ADDED | pushed object mass |
| `obj_mu` | `0.3` |  | ADDED | object/surface friction coefficient |
| `obj_x_mm` | `300` | mm | ADDED | object back-face start position |
| `obj_w_mm` | `50` | mm | ADDED | object width |
| `k_contact` | `2e5` | N/m | ADDED | pusher/object contact stiffness |
| `c_contact` | `200` | N*s/m | ADDED | pusher/object contact damping |
| `home_period_mm` | `0` |  | ADDED | >0: periodic home mark (rotary axes: one mark per period) |
| `vertical` | `false` |  | ADDED | true: gravity acts on the axis (+ position is up) |
| `brake` | `false` |  | ADDED | true: holding brake when the servo is off |
| `rotary` | `false` |  | ADDED | true: endless axis (no hard stops / limits), unit = degrees |
| `servo_on_delay` | `0.02` | s | ADDED | servo ready delay after Servo-ON |

### B.6.4 Mã trả về và từ điển bit trạng thái

**Mã trả về do bộ mô phỏng sinh ra** (theo bảng mã lỗi trong `AXHS.h` và tài liệu AXM):

| Mã | Tên (header) | Ý nghĩa trong mô phỏng |
|---|---|---|
| 0 | `AXT_RT_SUCCESS` | Thành công |
| 1001 | `AXT_RT_OPEN_ERROR` | Shim không kết nối được bộ mô phỏng (hoặc lỗi xử lý nội bộ) |
| 1002 | `AXT_RT_OPEN_ALREADY` | `AxlOpen` khi thư viện đã mở |
| 1053 | `AXT_RT_NOT_OPEN` | Gọi hàm khi thư viện chưa mở |
| 1054 | `AXT_RT_NOT_SUPPORT_VERSION` | Hàm mức 3: bộ mô phỏng không hỗ trợ |
| 1102 | `AXT_RT_INVALID_MODULE_POS` | Vị trí module không hợp lệ (`AxmInfoGetFirstAxisNo`) |
| 3101 | `AXT_RT_DIO_INVALID_MODULE_NO` | Số module vào/ra không hợp lệ |
| 4101 | `AXT_RT_MOTION_INVALID_AXIS_NO` | Số trục không tồn tại |
| 4113 | `AXT_RT_MOTION_INVALID_VELOCITY` | Vận tốc không hợp lệ (≤ 0 hoặc > `MaxVel`) |
| 4152 | `AXT_RT_MOTION_ERROR_IN_MOTION` | Trục/hệ tọa độ đang chuyển động |
| 4253 | `AXT_RT_MOTION_VELOCITY_OUTOFBOUND` | Vận tốc home ngoài giới hạn |
| 4254 | `AXT_RT_MOTION_MOVE_UNIT_IS_ZERO` | Unit bằng 0 |
| 4255 | `AXT_RT_MOTION_SETTING_ERROR` | Gia tốc/giảm tốc hoặc cài đặt không hợp lệ |

Mã alarm của ổ (do bộ mô phỏng đặt, không phải mã vendor): 24 = sai lệch bám quá ngưỡng; 99 = va chạm cơ khí của hệ b/c.

**`AxmStatusReadMotion` — từ trạng thái dẫn động** (`AXT_MOTION_QIDRIVE_STATUS_DEF`, các bit hiện thực):

| Bit | Giá trị | Ý nghĩa |
|---|---|---|
| 0 | 0x1 | BUSY (đang chạy) |
| 1 | 0x2 | DOWN (giảm tốc) |
| 2 | 0x4 | CONST (vận tốc không đổi) |
| 3 | 0x8 | UP (tăng tốc) |
| 4 | 0x10 | Đang chạy liên tục (jog) |
| 5 | 0x20 | Đang chạy theo khoảng cách định trước |
| 7 | 0x80 | Đang tìm gốc |
| 8 | 0x100 | Đang dò tín hiệu |
| 11 | 0x800 | Chiều chạy âm |
| 12 | 0x1000 | Chờ tín hiệu INP (in-position) sau khi hết xung |
| 15 | 0x8000 | Đang phát xung |

**`AxmStatusReadStop` — từ trạng thái kết thúc** (`AXT_MOTION_QIEND_STATUS_DEF`):

| Giá trị | Ý nghĩa |
|---|---|
| 0x1 / 0x2 | Dừng do limit + / limit − |
| 0x10 / 0x20 | Dừng khẩn do giới hạn mềm + / − |
| 0x40 / 0x80 | Dừng giảm tốc do giới hạn mềm + / − |
| 0x100 | Dừng do alarm servo |
| 0x200 | Dừng do ngõ vào E-stop |
| 0x400 | Dừng do lệnh `AxmMoveEStop` |
| 0x800 | Dừng do lệnh `AxmMoveStop` / `AxmMoveSStop` |
| 0x20000 (bit 17) | Home kết thúc thành công |
| 0x40000 (bit 18) | Dò tín hiệu kết thúc thành công |
| 0x10000000 (bit 28) | Chiều chạy gần nhất là âm |

**`AxmStatusReadMechanical` — từ tín hiệu cơ khí** (`AXT_MOTION_QIMECHANICAL_SIGNAL_DEF`):

| Bit | Giá trị | Ý nghĩa |
|---|---|---|
| 0 | 0x1 | Limit + (kiểu dừng khẩn) tích cực |
| 1 | 0x2 | Limit − (dừng khẩn) tích cực |
| 2 | 0x4 | Limit + (dừng giảm tốc) tích cực |
| 3 | 0x8 | Limit − (dừng giảm tốc) tích cực |
| 4 | 0x10 | Alarm |
| 5 | 0x20 | In-position |
| 6 | 0x40 | Ngõ vào E-stop |
| 7 | 0x80 | Cảm biến home |
| 8 | 0x100 | Pha Z (vừa đi qua mốc) |

**`AxmHomeGetResult`:** 0x00 chưa chạy; 0x01 `HOME_SUCCESS`; 0x02 `HOME_SEARCHING`; 0x11 bị ngắt; 0x13 lỗi ổ; 0x14 chạm limit âm; 0x15 chạm limit dương; 0x18 servo tắt.

### B.6.5 Giao thức giữa DLL giả lập và bộ mô phỏng

| Hạng mục | Quy định |
|---|---|
| Truyền tải | TCP, `127.0.0.1`, cổng mặc định 55200 (biến môi trường `AXSIM_PORT` phía chương trình; tham số `Port` phía ứng dụng); một yêu cầu = một dòng văn bản kết thúc `LF`; một trả lời = một dòng |
| Yêu cầu | `<TênHàm> <tok1> <tok2> …` theo thứ tự tham số: `int` → số nguyên; `dbl` → số thực `%.17g`; `ptr` → *số phần tử* rồi từng giá trị (con trỏ NULL: số phần tử 0); `str_in`/`str_out` → chuỗi hex (hai ký tự mỗi byte) hoặc `-` nếu rỗng; tham số `opaque` không truyền |
| Trả lời | `<rc> <giá trị ra …>`: với mỗi con trỏ có số phần tử > 0 trả lại đúng số phần tử; mỗi `str_out` trả một chuỗi hex hoặc `-` |
| Đọc rc | Đọc **trước** các giá trị ra |
| Chuỗi ra | Cắt tối đa `size−1` ký tự (có tham số kích thước) hoặc 28 ký tự |
| Chặn | `AxmMovePos`, `AxmMoveMultiPos`: trả lời chỉ gửi khi các trục đã xong phát xung |
| Lỗi | Không kết nối/đứt kết nối/quá hạn 10 s: hàm trả 1001 |
| Bảng mô tả | `shim\api_table.txt`: mỗi dòng `Tên<TAB>Nhóm<TAB>Kiểu trả về<TAB>loại,tên,kiểu phần tử,tham số đếm;…` |

### B.6.6 Sự kiện giữa giao diện web và MATLAB (`uihtml`)

**Từ giao diện → MATLAB** (`htmlComponent.sendEventToMATLAB`):

| Sự kiện | Dữ liệu | Xử lý |
|---|---|---|
| `ready` | `{}` | `App` gửi `machines`, `exercises`, `params`, `ideTree` |
| `cmd` | `{name, axis, …}` | `name` ∈ `selectAxis, servo, servoAll, alarmReset, estopInput, move (mode,pos,vel,acc,dec), jog (dir,vel,acc,dec), jogStop (dec), stop (dec), estop, home, zero, resetObject, mpg (counts), diBit (bit,on), doBit (bit,on), setLimits, setParams, setHome, setCfg (cfg), defaultCfg, machine (id), exercise (id)` và lệnh riêng máy: `valve (on), laserBit (on), setTilt (tx,ty), clearTrail, clearCrash, gripper (on), resetPieces` |
| `ide` | `{op, …}` | `op` ∈ `list, open (path), save (path,text), new (kind,path), rename (from,to), delete (path), newProject (name), openProject, build, check, run, stop` |

**Từ MATLAB → giao diện** (`sendEventToHTMLSource`):

| Sự kiện | Dữ liệu |
|---|---|
| `machines` | `{list[{id,title,available}], current}` |
| `exercises` | `{list[{id,number,title,machine,level}]}` |
| `params` | `{axis{…}, cfg{…}, machine, sel, axisNames, axisUnits}` |
| `frame` | `{snap{…}, rows[[t,vị trí,thực,lệnh,vận tốc,gia tốc,mô-men,vị trí vật]…], log[[t,tên,rc,mức]…], trail?{reset,glue[[x,y,z]…],laser[…]}}` |
| `toast` | `{text}` |
| `ideTree` | `{root,name,nodes[{path,type,depth}]}` |
| `ideFile`, `ideSaved`, `ideClosed`, `ideProject`, `openFile` | tệp/đường dẫn dự án |
| `ideBuild` | `{ok, log, problems[{file,line,col,sev,msg}]}` |
| `ideRunOut`, `ideRunState` | `{text}`; `{running, exitCode}` |

### B.6.7 Bảng tra API lập trình theo mức mô phỏng

Tổng số hàm trong bảng API của shim: **1126**; mức 1 có handler riêng: **154**; còn lại là mức 2 (lưu/trả thành công) hoặc mức 3 (mã 1054). Cheat sheet có 1126 mục, 182 mục có mô tả từ tài liệu AXM/AXL.

**Mức 1 — các hàm có handler** (sinh tự động từ `Board.m`, nhóm theo tiền tố):

| Nhóm | Số hàm | Các hàm |
|---|---|---|
| `Axd*` | 9 | `AxdiReadInportBit`, `AxdiReadInportDword`, `AxdiReadInportWord`, `AxdoReadOutportBit`, `AxdoReadOutportDword`, `AxdoReadOutportWord`, `AxdoWriteOutportBit`, `AxdoWriteOutportDword`, `AxdoWriteOutportWord` |
| `AxdInfo*` | 3 | `AxdInfoGetInputCount`, `AxdInfoGetModuleCount`, `AxdInfoGetOutputCount` |
| `Axl*` | 9 | `AxlClose`, `AxlGetBoardCount`, `AxlGetLibVersion`, `AxlGetReturnCodeInfo`, `AxlInterruptDisable`, `AxlInterruptEnable`, `AxlIsOpened`, `AxlOpen`, `AxlOpenNoReset` |
| `AxmCircle*` | 4 | `AxmCircleAngleMove`, `AxmCircleCenterMove`, `AxmCirclePointMove`, `AxmCircleRadiusMove` |
| `AxmConti*` | 13 | `AxmContiBeginNode`, `AxmContiEndNode`, `AxmContiGetAbsRelMode`, `AxmContiGetAxisMap`, `AxmContiGetNodeNum`, `AxmContiGetTotalNodeNum`, `AxmContiIsMotion`, `AxmContiReadFree`, `AxmContiReadIndex`, `AxmContiSetAbsRelMode`, `AxmContiSetAxisMap`, `AxmContiStart`, `AxmContiWriteClear` |
| `AxmCrc*` | 4 | `AxmCrcGetMaskLevel`, `AxmCrcGetOutput`, `AxmCrcSetMaskLevel`, `AxmCrcSetOutput` |
| `AxmGantry*` | 3 | `AxmGantryGetEnable`, `AxmGantrySetDisable`, `AxmGantrySetEnable` |
| `AxmHelix*` | 4 | `AxmHelixAngleMove`, `AxmHelixCenterMove`, `AxmHelixPointMove`, `AxmHelixRadiusMove` |
| `AxmHome*` | 10 | `AxmHomeGetMethod`, `AxmHomeGetRate`, `AxmHomeGetResult`, `AxmHomeGetSignalLevel`, `AxmHomeGetVel`, `AxmHomeReadSignal`, `AxmHomeSetMethod`, `AxmHomeSetSignalLevel`, `AxmHomeSetStart`, `AxmHomeSetVel` |
| `AxmInfo*` | 8 | `AxmInfoGetAxis`, `AxmInfoGetAxisCount`, `AxmInfoGetAxisEx`, `AxmInfoGetAxisStatus`, `AxmInfoGetBoardFirstAxisNo`, `AxmInfoGetFirstAxisNo`, `AxmInfoIsInvalidAxisNo`, `AxmInfoIsMotionModule` |
| `AxmLine*` | 2 | `AxmLineMove`, `AxmLineMoveEx2` |
| `AxmLink*` | 3 | `AxmLinkGetMode`, `AxmLinkResetMode`, `AxmLinkSetMode` |
| `AxmMot*` | 16 | `AxmMotGetAbsRelMode`, `AxmMotGetAccelJerk`, `AxmMotGetAccelUnit`, `AxmMotGetDecelJerk`, `AxmMotGetMaxVel`, `AxmMotGetMinVel`, `AxmMotGetMoveUnitPerPulse`, `AxmMotGetProfileMode`, `AxmMotSetAbsRelMode`, `AxmMotSetAccelJerk`, `AxmMotSetAccelUnit`, `AxmMotSetDecelJerk`, `AxmMotSetMaxVel`, `AxmMotSetMinVel`, `AxmMotSetMoveUnitPerPulse`, `AxmMotSetProfileMode` |
| `AxmMove*` | 15 | `AxmMoveEStop`, `AxmMoveGetCapturePos`, `AxmMoveMultiPos`, `AxmMovePos`, `AxmMoveSStop`, `AxmMoveSignalCapture`, `AxmMoveSignalSearch`, `AxmMoveStartMultiPos`, `AxmMoveStartMultiVel`, `AxmMoveStartPos`, `AxmMoveStartPosEx`, `AxmMoveStop`, `AxmMoveStopEx`, `AxmMoveToAbsPos`, `AxmMoveVel` |
| `AxmOverride*` | 4 | `AxmOverrideAccelVelDecel`, `AxmOverridePos`, `AxmOverrideSetMaxVel`, `AxmOverrideVel` |
| `AxmSignal*` | 24 | `AxmSignalGetInpos`, `AxmSignalGetLimit`, `AxmSignalGetServoAlarm`, `AxmSignalGetSoftLimit`, `AxmSignalGetStop`, `AxmSignalIsServoOn`, `AxmSignalReadInpos`, `AxmSignalReadInput`, `AxmSignalReadInputBit`, `AxmSignalReadLimit`, `AxmSignalReadOutput`, `AxmSignalReadOutputBit`, `AxmSignalReadServoAlarm`, `AxmSignalReadSoftLimit`, `AxmSignalReadStop`, `AxmSignalServoAlarmReset`, `AxmSignalServoOn`, `AxmSignalSetInpos`, `AxmSignalSetLimit`, `AxmSignalSetServoAlarm`, `AxmSignalSetSoftLimit`, `AxmSignalSetStop`, `AxmSignalWriteOutput`, `AxmSignalWriteOutputBit` |
| `AxmStatus*` | 13 | `AxmStatusGetActPos`, `AxmStatusGetCmdPos`, `AxmStatusReadDriveDistance`, `AxmStatusReadInMotion`, `AxmStatusReadMechanical`, `AxmStatusReadMotion`, `AxmStatusReadPosError`, `AxmStatusReadServoAlarm`, `AxmStatusReadStop`, `AxmStatusReadTorque`, `AxmStatusReadVel`, `AxmStatusSetActPos`, `AxmStatusSetCmdPos` |
| `AxmTrigger*` | 6 | `AxmTriggerOneShot`, `AxmTriggerOnlyAbs`, `AxmTriggerSetAbsPeriod`, `AxmTriggerSetBlock`, `AxmTriggerSetReset`, `AxmTriggerSetTimeLevel` |
| `Khác*` | 4 | `AxmMPGGetRatio`, `AxmMPGReset`, `AxmMPGSetEnable`, `AxmMPGSetRatio` |

**Mức 2 — nhóm hàm lưu tham số / trả thành công:** mọi hàm còn lại không thuộc mức 1 và mức 3, ví dụ các họ `AxmInterrupt*`, `AxmVirtual*`, `AxmMot*` chưa có handler riêng (đa số cặp `Set/Get`), `AxmCompensation*`, `AxmEcam*`, `AxmAdv*`, `AxmBlending*`, `AxmSpline*`, `AxmSeq*`, các hàm `Axa*`, `Axc*`, `AxdSetFirmware…` không thuộc mẫu mức 3 và các hàm `Axd*` ngoài nhóm đã hiện thực. Hàm `Set` lưu giá trị, `Get/Read` trả giá trị đã lưu (mặc định 0); hàm khác trả `0`.

**Mức 3 — mẫu tên không hỗ trợ (trả 1054):** `^(AxlM3|AxlECat|AxlScan|AxlRescan|AxlGetExternal|AxlSetSendBoard|AxlSetLock|AxlGetLock|.*FirmwareUpdate|.*FoeUpload|.*Firmware|AxsPort|AxsInfo)`; hàm không có trong bảng API cũng trả 1054.

**Hằng và kiểu liệt kê thường dùng** (từ `AXHS.h`, `AXM.h`):

| Nhóm | Giá trị |
|---|---|
| Mức tín hiệu (`uLevel`, `uPositiveLevel`…) | 0 = tiếp điểm B (thường đóng), 1 = tiếp điểm A (thường mở), 2 = không dùng, 3 = giữ nguyên (`LOW`, `HIGH`, `UNUSED`, `USED`) |
| Kiểu dừng (`uStopMode`) | 0 `EMERGENCY_STOP`, 1 `SLOWDOWN_STOP` |
| Profile (`AxmMotSetProfileMode`) | 0 `SYM_TRAPEZOIDE_MODE`, 1 `ASYM_TRAPEZOIDE_MODE`, 2 `QUASI_S_CURVE_MODE`, 3 `SYM_S_CURVE_MODE`, 4 `ASYM_S_CURVE_MODE` |
| Vị trí (`AxmMotSetAbsRelMode`) | 0 `POS_ABS_MODE`, 1 `POS_REL_MODE` |
| Đơn vị gia tốc | 0 unit/s², 1 giây |
| Chiều cung/xoắn ốc (`uCWDir`) | 0 `DIR_CCW`, 1 `DIR_CW`; `uShortDistance` 0 cung ngắn, 1 cung dài; `lArcCircle` 0 cung, 1 đường tròn |
| Tín hiệu dò/home (`lDetectSignal`, `uHomeSignal`) | 0 `PosEndLimit`, 1 `NegEndLimit`, 4 `HomeSensor`, 5 `EncodZPhase`, 6… `UniInput02…` |
| Cạnh (`lSignalEdge`) | 0 cạnh xuống, 1 cạnh lên |
| `AxmContiStart.dwProfileset` | 0 theo tốc độ chỉ định, 1 tăng/giảm tốc theo node, 2 tự động (dùng `lAngle`) |
| `AxlOpen` | tham số IRQ (7); PCI tự gán IRQ |
| `AxmInfoIsMotionModule` | `STATUS_EXIST` (1) khi có module chuyển động |

### B.6.8 Bảng tra hệ cơ khí: trục, đơn vị, Unit/Pulse khuyến nghị, vào/ra

| Hệ | Trục (số: tên, đơn vị) | Unit/Pulse dùng trong mã mẫu | Vào/ra số (module 0) |
|---|---|---|---|
| a. Vít me | 0: Screw, mm | `(1.0, 1000)` → 1 unit = 1 mm | Vào/ra đa năng của trục; DIO tùy ý |
| b. Gantry | 0: X, 1: Y, 2: Z, 3: X2 (mm) | X, X2: `(1.0, 500)`; Y: `(1.0, 1000)`; Z: `(1.0, 2000)` | DI0 = probe; DO0 = van keo; DO1 = laser liên tục; trục 2 IN2 = probe (tín hiệu dò 6) |
| c. Bàn xoay + pick-up | 0: Table (độ), 1: Z pick-up (mm) | Bàn xoay `(36.0, 10000)`; Z `(10.0, 10000)` | DO0 = gripper đóng; DI0 = có phôi; DI1 = đóng; DI2 = mở; DI3 = Z ở trên |
| d. Bàn xoay + SCARA | 0: Table, 1: J1, 2: J2, 3: Z, 4: J4 (độ; Z: mm) | Bàn xoay, J4: `(36.0, 10000)`; J1, J2: `(7.2, 10000)`; Z: `(10.0, 10000)` | DO0 = gripper; DI0 = có phôi ở trạm nhận; DI1 = gripper đóng |

Tất cả: 10 000 xung lệnh mỗi vòng động cơ; bộ đếm = 0 tại vị trí bật nguồn.

### B.6.9 Danh sách 18 bài tập

Sinh tự động từ `exercises\index.json` và `exercises\*\README.md`.

| # | Thư mục | Tên bài | Hệ | Mức |
|---|---|---|---|---|
| 1 | `exercises\01-init-axis-info` | Init the AXL library & query the hardware configuration (Khởi tạo thư viện AXL & truy vấn cấu hình phần cứng) | b. Gantry | 1 |
| 2 | `exercises\02-servo-parameters` | Servo axis electro-mechanical parameters: Unit/Pulse & velocity limits (Thiết lập thông số cơ-điện trục Servo) | a. Vít me | 1 |
| 3 | `exercises\03-protection-signals` | Mechanical protection signals, soft limits, servo-on & alarm (Tín hiệu bảo vệ cơ khí, giới hạn mềm, servo on/alarm) | a. Vít me | 1 |
| 4 | `exercises\04-axis-io` | Universal axis I/O: bit and word access (Điều khiển ngõ vào/ra đa năng trên trục) | a. Vít me | 1 |
| 5 | `exercises\05-ptp-profiles` | Point-to-point move: trapezoid vs asymmetric S-curve (Điều khiển dịch chuyển điểm tới điểm) | a. Vít me | 1 |
| 6 | `exercises\06-jog-stop-estop` | Jog velocity move, decelerating stop and emergency stop (Chạy vận tốc liên tục, MoveStop & EStop) | a. Vít me | 2 |
| 7 | `exercises\07-touch-probe-capture` | Touch-probe signal search and hard position latch (Dò tín hiệu chạm & chốt vị trí cứng) | b. Gantry | 2 |
| 8 | `exercises\08-homing-sequence` | Machine homing: the 5-step sequence of the AXM manual (Quy trình dò gốc tọa độ máy nhiều bước) | a. Vít me | 2 |
| 9 | `exercises\09-dynamics-monitor` | Monitor dynamics, following error and the mechanical signal dictionary (Giám sát trạng thái động lực học, sai số bám) | a. Vít me | 2 |
| 10 | `exercises\10-multi-axis-ptp` | Simultaneous multi-axis PTP move (Điều khiển đa trục đồng thời) | b. Gantry | 3 |
| 11 | `exercises\11-interpolation` | Linear, circular and helical interpolation (Nội suy đường thẳng, cung tròn và đường xoắn ốc 3D) | b. Gantry | 3 |
| 12 | `exercises\12-conti-queue` | High-speed continuous interpolation queue / look-ahead (Hàng đợi nội suy liên tục tốc độ cao) | b. Gantry | 3 |
| 13 | `exercises\13-override-crc` | Real-time velocity/position override and CRC pulse (Ghi đè vận tốc/vị trí thời gian thực & xung xóa sai lệch CRC) | a. Vít me | 3 |
| 14 | `exercises\14-gantry-link-trigger-mpg` | Gantry master-slave, electronic gear, trigger output and MPG hand-wheel (Đồng bộ cổng trục, Link, trigger & MPG) | b. Gantry | 3 |
| 15 | `exercises\15-glue-dispenser` | Industrial application 1: CNC glue dispenser for a phone glass outline (Máy tra keo biên dạng kính điện thoại) | b. Gantry | 4 |
| 16 | `exercises\16-rotary-indexer-pick-place` | Industrial application 2: 6-station rotary indexer with interlocked pick-and-place (Bàn xoay chia độ 6 vị trí & tay gắp liên động) | c. Bàn xoay + pick-up | 4 |
| 17 | `exercises\17-scara-tray-3x2` | Industrial application 3: SCARA 4-DOF placing parts into a 3x2 tray [ECAT-UVERIFIED] (Robot SCARA xếp phôi vào khay 3x2) | d. Bàn xoay + SCARA | 4 |
| 18 | `exercises\18-probe-tilt-laser` | Industrial application 4: 3-point touch-probe tilt compensation and position-synchronised laser marking (Dò chạm 3 điểm bù nghiêng & khắc laser) | b. Gantry | 4 |

### B.6.10 Biến môi trường, cổng, đường dẫn

| Tên | Vai trò |
|---|---|
| `AXSIM_PORT` | Cổng TCP mà DLL giả lập kết nối (mặc định 55200); `Workspace` đặt khi chạy chương trình |
| `AXSIM_MINGW` | Thư mục `mingw64` của bộ biên dịch |
| `USERPROFILE` | Gốc thư mục `Documents\AjinextekSimProjects` (nếu không có thư mục Documents thì dùng thư mục tạm) |
| `AjinextekSim('Port', n)` | Cổng phía ứng dụng |
| `<dự án>\build\app.exe`, `build_log.txt`, `run_output.txt` | Tệp sinh khi build/chạy |

### B.6.11 Công cụ phát triển

| Công cụ | Vai trò | Ghi chú |
|---|---|---|
| `tools\gen_shim.py` | Sinh `shim\*` từ header vendor | Python 3 |
| `tools\build_runtime.ps1` | Sinh lại và biên dịch DLL giả lập | cần MinGW-w64 |
| `tools\extract_cheatsheet.py` | Trích 184 mục hàm từ hai PDF | `pdftotext` |
| `tools\build_cheatsheet.py` | Ghép cheat sheet và mức mô phỏng | |
| `tools\gen_exercises.py` | Sinh 18 bài tập | dùng `build\cheat\raw_functions.json` để ghi số trang |
| `tools\package_app.m` | Tạo `.mlappinstall` | |
| `tools\gen_brief.py` | Sinh tệp hồ sơ này | |
| `tools\patch_*.py`, `tools\_board_new.txt` | Tập lệnh chỉnh sửa một lần (lưu để truy vết) | không cần cho vận hành |

---

## B.7 Giới hạn, giả định và nội dung cần xác nhận

### B.7.1 Giải thích nhãn

| Nhãn | Ý nghĩa |
|---|---|
| `[GIẢ ĐỊNH]` | Hành vi hoặc giá trị chưa xác minh với phần cứng/firmware thật |
| `[ADDED]` | Giá trị mặc định kỹ thuật do người phát triển bổ sung (không phải dữ liệu của Ajinextek); chỉnh được |
| `[ECAT-UVERIFIED]` | Phần liên quan EtherCAT: không được mô phỏng, chưa kiểm chứng |

### B.7.2 Giới hạn của sản phẩm

1. Mô phỏng chỉ **một board** (PCI-N804 ảo, 8 trục) và **một hệ cơ khí tại một thời điểm**; chỉ một chương trình khách kết nối.
2. Các trục không có cơ khí là trục lý tưởng (bộ đếm bám lệnh tức thì).
3. Mô hình servo–cơ khí một chiều, tham số tập trung; không mô phỏng độ rơ, đàn hồi truyền động, từ trường/dòng điện, nhiễu encoder.
4. Hàm mức 2 chỉ lưu tham số, không có hiệu ứng vật lý; mức 3 trả 1054.
5. Hộp số, quán tính… của hệ b/c/d là giá trị đề xuất (`[ADDED]`), không phải số liệu thiết bị thật.
6. Nội suy: độ lệch hình học thực tế phụ thuộc sai số bám của các servo độc lập (đo được cỡ 0,5–2,4 mm ở 100 mm/s khi lấy mẫu qua TCP, gồm cả sai số do đọc hai trục ở hai thời điểm khác nhau).
7. Thời gian mô phỏng bám đồng hồ thật nên có jitter của bộ định thời MATLAB; số bước trễ được hiển thị.
8. Mô hình 3D tạo bằng mã (thủ tục), không phải mô hình CAD thật.
9. Bản dịch Cheat sheet do mô hình ngôn ngữ thực hiện, chưa đọc lại từng hàm; một số bảng PDF gốc bị lệch cột nên phần dịch ghép theo thứ tự (xem B.3.11).
10. Ứng dụng không phải công cụ để xác nhận an toàn máy hoặc nghiệm thu thiết bị.

### B.7.3 Giả định cần xác nhận với vendor/phần cứng `[GIẢ ĐỊNH]`

| # | Nội dung |
|---|---|
| 1 | Mã module báo cáo: 2 module `AXT_SMC_4V04` (0x06), mỗi module 4 trục cho một board PCI-N804 (`AxmInfoGetAxis` trả board 0, module `⌊axis/4⌋`, ID 6) |
| 2 | Jerk S-curve mặc định 50 % (tài liệu chỉ nêu đơn vị %) |
| 3 | `AxmStatusReadTorque` không được mô tả trong tài liệu: bộ mô phỏng trả mô-men theo N·m |
| 4 | Trình tự home: tài liệu mô tả 5 bước; hiện thực gồm 3 bước chính, một bước Z duy nhất, quay về mốc đã chốt (+ offset) rồi xóa bộ đếm — chưa so với firmware |
| 5 | `AxmContiStart` ba chế độ (0/1/2) dùng chung một thuật toán |
| 6 | Trigger: chưa mô hình hóa chân phát, độ rộng xung, ngắt; sự kiện sinh khi vị trí thực đi qua điểm đặt |
| 7 | MPG: công thức xung theo mô tả trong tài liệu; ý nghĩa tham số khoảng dịch được đơn giản hóa |
| 8 | CRC: chỉ xóa độ lệch servo khi bật |
| 9 | Gantry: chỉ đồng bộ bộ đếm và dịch chuyển; `uSlHomeUse`, dải offset chưa dùng; chưa mô phỏng quy trình home gantry |
| 10 | Mã alarm 24 (sai lệch) và 99 (va chạm) là mã nội bộ minh họa |
| 11 | Quy ước cảm biến NC (limit, alarm) / NO (home) và giá trị mặc định mức tín hiệu |
| 12 | Hệ SCARA: giới hạn khớp ±125° và trình tự nhận/đặt phôi theo dung sai 6 mm |

### B.7.4 Câu hỏi cần xác nhận (đưa vào cuối tài liệu)

1. Thông số cơ khí thật của thiết bị cần mô phỏng (hệ b, c, d) để thay các giá trị `[ADDED]`.
2. Mã module/board và số trục thực tế cần báo cáo qua `AxmInfo*`.
3. Có cần chấm điểm tự động cho 18 bài tập không (hiện chưa có).
4. Có cần mô phỏng EtherCAT cho bài 17 không (hiện không hỗ trợ).
5. Yêu cầu định dạng bảng/mã nguồn trong tài liệu: giữ ngoại lệ ở A.4 hay áp dụng đúng Times New Roman 13 / dãn dòng 1,5 cho toàn bộ.

---

## B.8 Tài liệu tham chiếu

| # | Tài liệu | Ghi chú |
|---|---|---|
| 1 | Ajinextek, *AXL Library User Manual*, Rev. 2.0 (tệp `document\[COMMAND_MANUAL] … Base_REF_AXL_ENG.pdf`) | Hàm `Axl*`, khởi tạo, đánh số trục |
| 2 | Ajinextek, *AXM Library Reference* (tệp `document\[MOTION_LIBRARY] … AXM_REF_ENG.pdf`) | Hàm `Axm*`; số trang trích dẫn trong tài liệu này lấy theo mục lục của PDF |
| 3 | Ajinextek AXL SDK 5.1.0.3: header `lib\Ajinextek\AXL\include\c-cpp\*.h`, `lib\Ajinextek\AXL\README.md` | Chữ ký hàm, mã trả về (`AXHS.h`), ranh giới mô phỏng |
| 4 | Tài liệu dự án: `document\ARCHITECTURE.md`, `USER_GUIDE.md`, `PROPOSAL_P1_MACHINES.md` | Quyết định thiết kế đã duyệt, thông số đề xuất cho hệ b, c, d |
| 5 | Three.js r147 (MIT) — `web\vendor\three` | Đồ họa 3D |
| 6 | CodeMirror 5.65.16 (MIT) — `web\vendor\codemirror` | Trình soạn thảo |
| 7 | WinLibs GCC 16.2.0 / mingw-w64 14.0.0 (UCRT) | Trình biên dịch dùng cho IDE (không phân phối kèm) |
| 8 | Tài liệu MATLAB R2025a (`uihtml`, `tcpserver`, đóng gói ứng dụng) | Nền tảng; không được đối chiếu lại trong hồ sơ này |
