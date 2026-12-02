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
