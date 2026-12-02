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
{{TREE}}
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
