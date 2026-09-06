# DarkAngels: Crusader — bản nâng cấp giao diện

Đây là mã nguồn Flutter + Flame đã sửa, chưa phải bản game biên dịch sẵn.
Bản nâng cấp nằm trên nhánh `codex/crusade-visual-rebuild`.
Nếu tải từ GitHub, hãy chọn nhánh này trước khi tải ZIP hoặc clone.
Nhánh master chỉ có bản nâng cấp sau khi pull request được merge.

## Chạy trên Windows

1. Cài Flutter 3.38.10, thêm Flutter vào PATH và chuẩn bị bộ công cụ build
   Windows theo tài liệu Flutter. Kiểm tra bằng `flutter doctor`.
2. Mở `RUN_WINDOWS.cmd` để tải các thư viện theo lockfile và chạy game.
3. Mở `BUILD_WINDOWS.cmd` để phân tích mã, chạy test rồi tạo bản Release.
   Nếu thành công, script sẽ mở thư mục chứa game. Khi sao chép bản Release,
   giữ toàn bộ DLL và thư mục data bên cạnh file executable.

Trên hệ điều hành khác, chạy `flutter pub get --enforce-lockfile`, sau đó
`flutter run -d chrome` để thử bản web.

## Phần đã thay đổi

- Menu, strategium, chọn nhiệm vụ và briefing dùng chung tông xanh đậm,
  màu đồng, chữ ngà và font đóng gói trong game.
- Bố cục thích ứng với màn hình nhỏ; đội hình chuyển thành ngăn kéo.
- Thanh lệnh dưới chiến trường, phím tắt, nút căn bản đồ và tập trung quân.
- Thanh máu/AP và hiệu ứng sát thương dựa trên thay đổi trạng thái thực.
- Chặn phản hồi thành công khi lệnh thất bại, Overwatch lặp lại và kỹ năng
  khi hết AP; giữ trang bị armory khi bắt đầu nhiệm vụ.

## Trạng thái kiểm tra

Đã kiểm tra cú pháp Dart, định dạng, đường dẫn asset/font và whitespace diff.
Chưa chạy xong Flutter analyze, Flutter test hoặc build: môi trường thực hiện
không hoàn tất được bước tải thư viện. Chưa có ảnh chụp giao diện đã render
hoặc bản Windows Release mới được xác nhận.

Các test gameplay và giao diện nằm trong `test/`. Test giao diện dự kiến xuất
ảnh vào `build/review/` khi chạy thành công. Workflow
`.github/workflows/crusade-build.yml` đã được chuẩn bị nhưng chưa chạy trên
GitHub tại thời điểm ghi tài liệu. Xem trạng thái Checks trên pull request
để biết kết quả mới nhất; sự có mặt của test/workflow không chứng minh build thành công.

## Điều khiển

| Phím | Lệnh |
| --- | --- |
| 1–9 / Tab | Chọn quân / chuyển quân còn AP |
| Q / W / E / R | Di chuyển / bắn / cận chiến / kỹ năng |
| O / B / X | Overwatch / beacon / đặt bom |
| F / Space / Esc | Tập trung quân / kết thúc lượt / tạm dừng |
| Kéo chuột giữa hoặc kéo cảm ứng | Di chuyển camera |
| Con lăn | Zoom |

Art, sprite và luật chiến thuật cốt lõi được kế thừa từ dự án gốc.
