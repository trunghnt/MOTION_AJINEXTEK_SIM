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
