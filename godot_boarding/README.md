# Dark Angels — Boarding Action

Prototype Godot mới cho hướng biệt đội đột kích chiến hạm. Project độc lập trong
thư mục này; không cần Flutter. Đây là bản kiểm tra gameplay 2D với hình vẽ bằng
mã, chưa phải bản 3D/isometric hoặc đồ họa hoàn thiện.

## Chạy

Dùng Godot **4.5.1 Standard**: Import file `project.godot`, mở project rồi nhấn F6
ở `main.tscn` hoặc F5. Không cần bản .NET. Chơi bằng chuột và bàn phím.

Nhấn **BREACH THE HULL** để bắt đầu. Điều khiển 1 trong 3 Marine, hai người còn
lại tự bám theo và hỗ trợ hỏa lực. Bật nguồn ở reactor, kích hoạt uplink tại
command sanctum, giữ trong vùng 25 giây, rồi đưa tất cả người còn sống về điểm
đột nhập. Mũi tên vàng chỉ mục tiêu hiện tại. Nhấn E tại terminal để tương tác.

| Điều khiển | Hành động |
| --- | --- |
| WASD / chuột trái | Di chuyển / giữ để bắn |
| 1–3 hoặc Tab | Chuyển Marine |
| Space hoặc Esc | Tạm dừng chiến thuật / tiếp tục |
| Chuột phải trên sàn | Ra lệnh di chuyển cho Marine đang chọn |
| Chuột phải trên địch | Cả đội ưu tiên mục tiêu khi trong tầm nhìn |
| H / F | Giữ vị trí / cả đội tập hợp và bỏ mục tiêu ưu tiên |
| R / G | Nạp đạn / lựu đạn tại con trỏ |
| E | Dùng terminal / cứu đồng đội nằm gần |
| Con lăn | Zoom |

Tạm dừng đóng băng mô phỏng, đạn, thời gian nạp đạn và đồng hồ nhiệm vụ.
Trong lúc dừng vẫn đổi Marine và đặt lệnh di chuyển được. WASD hủy lệnh di
chuyển của Marine đang điều khiển. Có 3 lựu đạn, 3 medkit; băng đạn 18 viên,
nạp lại không giới hạn. Địch và đồng đội không bắn xuyên vách/khối che chắn.
Cứu người bằng E được ưu tiên trước terminal khi cùng ở gần.

## Xác minh và giới hạn

Workflow `Boarding Action prototype` import bằng Godot, chạy test luật chơi,
chụp màn hình thật bằng renderer rồi export Windows. Xem Actions để biết kết quả;
chưa có kết quả CI thì chưa thể coi build đã thành công. Môi trường tác giả chưa
chạy được Godot vì yêu cầu tải engine bị hủy phê duyệt mạng.

```bash
godot --headless --path . --editor --import
godot --headless --path . --script tests/smoke.gd
```

Nếu workflow thành công, tải artifact `BoardingAction-Windows`, giải nén đầy đủ
và mở `BoardingAction.exe` cùng file `.pck`. Cần chơi thử trên Windows để đánh giá
cảm giác bắn, camera, mức khó và hiệu năng. Chưa có save game, nâng cấp trang bị,
AI chiến thuật nâng cao, animation sprite hoàn chỉnh hay cân bằng được playtest.
Âm thanh `assets/attack.wav` được kế thừa từ repo gốc.
