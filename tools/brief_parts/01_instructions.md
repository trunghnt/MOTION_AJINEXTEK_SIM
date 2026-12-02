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
