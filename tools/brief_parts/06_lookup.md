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

{{CONFIG_TABLE}}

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

{{STATS}}

**Mức 1 — các hàm có handler** (sinh tự động từ `Board.m`, nhóm theo tiền tố):

{{HANDLERS}}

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

{{EXERCISES}}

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
