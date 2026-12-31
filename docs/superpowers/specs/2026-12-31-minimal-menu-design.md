# Menu tối giản cho Phigros++: bản mô tả thiết kế

Ngày 31/12/2026. Trạng thái: **bạn đã duyệt**, gồm cả bản tablet vừa khung máy (mục 3 và mục 5) và phần nền động (mục 3, "Nền và bảng chọn nền"). Kế hoạch làm: [2026-12-31-minimal-menu.md](../plans/2026-12-31-minimal-menu.md). Chưa viết dòng code mod nào.

Bản xem trước bấm thử được: https://claude.ai/artifact/YS7V3MWLNLwXaiKC4gCm7w (trang "Bản chốt"). Khi chữ ở đây và hình khác nhau về vị trí, kiểu dáng, lấy hình làm chuẩn.

Chỗ nào ghi **[mình chọn]** là quyết định của mình, bạn chưa nói tới. Thấy không ổn thì cứ sửa.

## 1. Làm để làm gì

Menu gốc xếp mọi collection thành một dải dài. Muốn tìm một bài, người chơi phải mở từng collection ra lục. Mod này gom chapter thành vài nhóm, và cho lọc, nhảy nhanh trong danh sách bài, để tìm được bài mà không phải lục.

Người dùng là người chơi Phigros++ nói chung, trên điện thoại nằm ngang (hai ngón cái) và trên tablet.

**Cần đạt**

1. Từ menu tới một bài bất kỳ chỉ qua ba lần chạm: nhóm, chapter, bài. Nhóm đang mở sẵn thì còn hai.
2. Danh sách dài vẫn tìm nhanh, nhờ thước, bộ lọc và ô tìm.
3. Nhìn thoáng, hiện đại, vẫn ra chất Phigros: mảng nghiêng, ảnh bìa, chữ trắng.
4. Bản alpha chơi được thật trong game.

**Không làm trong bản alpha**

- Không đổi màn chơi, màn kết quả, màn Settings của game.
- Không thiết kế lại màn chọn bài riêng của Chapter 8. Chạm Chapter 8 thì mở màn gốc của nó.
- Không gộp chapter và danh sách bài vào một màn.
- Không cần mạng, không xin quyền mạng.

**Coi là hỏng, dù chạy được**

- Người chơi mất một chức năng của game hoặc của mod khác mà không còn đường nào tới.
- Kẹt ở một màn không thoát ra được.
- Bấm Play mà vào nhầm bài hoặc nhầm độ khó.
- Nút to thô trên điện thoại hoặc bé tí trên tablet.

## 2. Những gì bạn đã chốt

- Hai màn riêng: chạm chapter rồi mới chọn bài.
- Chapter gom theo nhóm. Chạm nhóm thì nó phóng to như game gốc và hiện chapter theo lưới.
- Menu chính kiểu **Lát**.
- Danh sách bài kiểu **Thước + Bảng lọc**.
- Nút **Settings** có ở cả hai màn.
- Các nút mod gom vào một menu riêng, và menu này nở theo số nút mod có trong game.
- Trên tablet, các thành phần phải vừa đúng khung màn hình.
- Nền động của game nằm sau cả hai màn, và có một menu để người chơi chọn nền.
- Danh sách bài và nút mod cùng một kiểu với menu.

## 3. Menu chính

![Menu chính](2026-12-31-minimal-menu/menu.png)

**Các lát.** Năm nhóm: Main story, Side story, Collab, Artist, Library. Một nhóm mở rộng, bốn nhóm còn lại là lát hẹp có tên và số chapter. Chạm lát hẹp thì nó mở ra, lát cũ khép lại, trong khoảng 0,3 giây.

**Lưới chapter.** Điện thoại 3 cột. Tablet thì số cột và chiều cao ô tính theo số chapter để lưới lấp kín lát đang mở. Nhiều quá không vừa thì cuộn dọc. Mỗi ô có ảnh bìa, tên chapter và số bài. Chapter mở lần trước có viền trắng, và menu mở sẵn ở nhóm của nó.

**Chapter đang khóa** có biểu tượng khóa. Chạm vào thì làm đúng như game gốc **[mình chọn]**.

**Library** gồm:

| Ô | Mở ra |
|---|---|
| All songs | chapter All Songs có sẵn của game |
| Singles | chapter Singles của game |
| Starred | All songs với bộ lọc Starred bật sẵn (xem mục 7) |
| Fan charts | chapter fan chart của Phigros++, nếu máy có |

**Thanh dưới.** Bên trái là Full menu và Background. Bên phải là Mods và Settings.

- **Full menu** hiện lại menu gốc của game, còn nguyên mọi thứ. Trên đó có một nút để quay về menu mới. Chapter mở từ đây dùng **danh sách bài gốc** **[mình chọn]**, nhờ vậy những thứ màn mới chưa có vẫn tới được, ví dụ trang Favourites và nút `ToggleSimulate` của game (mình đoán là Challenge Mode).
- **Settings** mở đúng màn Settings của game, có đủ các tab của mod.

### Menu Mods

![Menu các nút mod](2026-12-31-minimal-menu/menu-mods.png)

Chạm Mods thì một bảng nghiêng hiện lên ngay trên nút đó, phần còn lại tối đi. Trong bảng là mọi nút mà các mod gắn cạnh nút Settings của game. Chạm một nút thì chạy đúng nút thật và bảng đóng lại. Chạm Mods lần nữa hoặc chạm ra ngoài cũng đóng.

- Bảng lấy những nút đang có thật mỗi lần vào menu, nên cài thêm hay gỡ mod thì nó tự đổi.
- **Bảng nở theo số nút**, cỡ nút không đổi:

![Bảng Mods với 2, 9, 12 và 24 nút](2026-12-31-minimal-menu/menu-mods-many.png)

| | Điện thoại | Tablet |
|---|---|---|
| Đầu tiên nở lên trên, ba nút một hàng | tới 9 nút (3 hàng) | tới 12 nút (4 hàng) |
| Sau đó nở sang trái, mỗi lần một cột | tới khoảng 18 nút | tới khoảng 32 nút |
| Nhiều hơn nữa | cuộn ngang, cột cuối ló ra một phần để biết còn nữa | cuộn ngang |

- Nút xếp từ góc dưới phải, theo đúng thứ tự game xếp từ nút Settings trở ra. Nút thêm vào cuối dãy thì các nút trước nó không đổi hàng, đổi cột.
- Tên nút: game chỉ cho biết biểu tượng, không cho biết tên. Mod nhận ra bốn nút của Phigros++ qua biểu tượng: Rooms, Fan charts, Editor, Ranking. Mod ngoài thì phải có trong bảng tên kèm theo; chưa có thì chỉ hiện biểu tượng, vẽ to hơn **[mình chọn]**.
- Không có nút nào thì ẩn luôn nút Mods **[mình chọn]**.
- Cái giá phải trả: vào một mod tốn thêm một lần chạm so với hàng nút bày sẵn.

### Nền và bảng chọn nền

![Bảng chọn nền, đang chọn Grid](2026-12-31-minimal-menu/background.png)

Game có đúng ba loại nền động, như bạn đoán:

| Tên trong mod | Là nền nào | Game tự hiện khi | Có ở màn |
|---|---|---|---|
| Lights | các đốm sáng tròn trôi | chưa qua Chapter 8 | chapter và danh sách bài |
| Grid | lưới tam giác | đã qua Chapter 8 | chapter và danh sách bài |
| Special grid | một lưới tam giác khác | đã mở một mục của Chapter 9 | chỉ danh sách bài |

Nguồn là hai bản phân tích công khai của Phigros 4.0.1, đọc được tên vật thể và điều kiện hiện. **Chưa kiểm trên máy.** Mình cũng chưa tìm thấy ảnh nào của Special grid nên chưa biết nó trông ra sao. Hình Special grid trong bản xem trước là hình tạm.

**Bảng chọn.** Chạm Background thì một dải ô nghiêng hiện lên ngay trên nút đó. Có năm ô: Same as game, Lights, Grid, Special grid, None. Chạm ô nào thì nền phía sau đổi ngay và bảng vẫn mở để thử tiếp. Chạm Background lần nữa hoặc chạm ra ngoài thì đóng.

- **Same as game** là mặc định: hiện đúng nền mà game đang hiện cho người chơi đó.
- **None** chỉ còn ảnh mờ, không có gì chuyển động. Dành cho máy yếu hoặc ai thấy rối mắt.
- Một lựa chọn dùng cho cả hai màn, và còn có trong Settings (mục 6).
- Ai cũng chọn được cả ba nền, dù chưa qua Chapter 8 hay 9 **[mình chọn]**. Nền chỉ để nhìn, không mở khóa gì trong game. Điểm trừ: người chưa chơi tới sẽ thấy trước hai nền đó.
- Special grid chỉ có ở màn danh sách bài của game. Vì vậy mỗi lần mở game, menu hiện tạm Grid cho tới khi người chơi vào danh sách bài lần đầu.
- Loại nào mod không lấy được trên máy thì ẩn ô của nó **[mình chọn]**.

**Vị trí.** Nền nằm trên ảnh của các lát và dưới ô chapter, chữ, nút. Danh sách bài có thêm một lớp tối mỏng giữa nền và chữ. Nửa phải của danh sách bài vẫn là ảnh bìa, không có nền động.

![Danh sách bài với nền Grid](2026-12-31-minimal-menu/background-songs.png)

Mod dùng **bản sao** nền của chính game nên hình và chuyển động giống game. Bản gốc không bị sửa.

## 4. Danh sách bài

![Danh sách bài](2026-12-31-minimal-menu/songs.png)

**Bên trái: thước và danh sách**

- Thước chỉ có những mức đang có bài. Vạch dài hay ngắn theo số bài.
- Chạm một mức thì danh sách nhảy tới đó. Cuộn danh sách thì thước chạy theo.
- Nút trên thước đổi cách xếp: By level, By name, By grade.
  - By level: mỗi chart một dòng, khó nhất ở trên.
  - By name và By grade: mỗi bài một dòng, dùng độ khó đang chọn; bài không có độ khó đó thì dùng độ khó cao nhất hợp bộ lọc.
- Mỗi dòng có ảnh bìa, tên bài, nhạc sĩ, độ khó kèm hằng số, và hạng. Chưa chơi thì ghi New. Bài đang chọn nền trắng.

**Bộ lọc**

| Điều kiện | Nghĩa là |
|---|---|
| Khoảng cấp độ | chạm một cột trên biểu đồ để lấy mức đó, chạm thêm cột khác để nới khoảng; cột cao nhất lấy theo bài khó nhất trong máy |
| EZ, HD, IN, AT | chỉ các độ khó đã chọn |
| Not played | chưa có thành tích |
| No FC | chưa full combo, gồm cả bài chưa chơi |
| Below V | chưa đạt hạng V, gồm cả bài chưa chơi |
| Starred | bài đã gắn sao |
| Raises RKS | chơi đủ tốt thì RKS tăng ít nhất 0,01, gồm cả bài chưa chơi |

- Chọn nhiều điều kiện thì bài phải hợp tất cả. Riêng độ khó: hợp một trong các ô đã chọn là đủ.
- Bộ lọc đang bật hiện thành nhãn có dấu × ở thanh trên. Không đủ chỗ thì gộp thành "+N".
- Bảng lọc có Clear all. Nút đóng trên điện thoại là Show kèm số bài còn lại, trên tablet là Close vì danh sách vẫn thấy bên cạnh.
- Lọc ra không còn bài nào thì ghi rõ và có nút xóa lọc.
- Tắt bộ lọc thì quay lại bài đã chọn trước đó.
- Vào chapter khác thì bộ lọc về trống. Cách xếp thì được nhớ.

**Raises RKS** tính như sau: chart đáng giá `hằng số × ((độ chính xác − 55) / 45)²`, dưới 70% là 0. RKS là tổng 27 chart tốt nhất và 3 chart 100% tốt nhất, chia 30. Dòng bài ghi "Needs x%, now y%". Bài cần hơn 100% thì không hiện. Bản alpha chỉ tính phần 27 chart, chưa tính phần 3 chart 100% **[mình chọn]**.

**Bên phải: bài đang chọn**

- Ảnh bìa, tên, nhạc sĩ, thành tích tốt nhất, sao, các độ khó, và nút Play.
- Giữ nguyên Mirror, Practice, Modifiers, Autoplay, Replays và mọi nút mod khác gắn quanh nút Play.
- Thanh trên có Search, Random, RKS và **Settings**. Điện thoại chỉ đủ chỗ cho biểu tượng bánh răng, tablet có cả chữ.
- Random chọn trong những bài đang lọc **[mình chọn]**.
- Bài hoặc độ khó đang khóa hiện khóa, Play không bấm được, giống game gốc.

**Search.** Gõ tên bài hoặc nhạc sĩ. Kết quả chỉ hiện sau khi đóng bàn phím, vì Phigros++ không cho mod đọc chữ đang gõ. Tên bắt đầu bằng chữ đã gõ xếp trước.

**Quay lại** thì về menu, đúng nhóm vừa mở.

## 5. Kích thước

![Tablet 4:3, menu chính đang mở Mods](2026-12-31-minimal-menu/tablet-menu-mods.png)

![Tablet 4:3, danh sách bài đang mở Filter](2026-12-31-minimal-menu/tablet-songs.png)

- Cỡ nút tính theo kích thước thật của màn hình, không theo số điểm ảnh. Vùng chạm nhỏ nhất khoảng 7 mm trên điện thoại, khoảng 9 mm trên tablet.
- Chữ và chiều cao nút trên tablet không phóng to theo màn hình. Chỗ thừa dùng để hiện thêm bài, cho ảnh bìa lớn hơn và kéo nút **rộng ra cho hết khung**.
- Thước độ khó trên tablet co giãn theo số mức. Khi có nhiều mức, mỗi mức còn khoảng 56 đơn vị (màn hình cao 1080), thấp hơn các nút khác một chút.
- Máy báo sai kích thước thì chỉnh tay trong Settings: Auto, S, M, L.
- Nút quan trọng tránh tai thỏ và góc bo.
- Độ nghiêng dùng đúng độ nghiêng của game, khoảng 14,4 độ.

**Vừa khung tablet.** Mọi số đo tính từ chiều rộng và chiều cao thật của màn hình, không ghi cứng cho một máy:

- Danh sách bài, cột phải: mỗi hàng nút bắt đầu ngay sau mép nghiêng và kết thúc ở cùng một lề phải. Hàng càng xuống thấp càng rộng. Hàng Autoplay, Replays, Play chạm sát đáy, Play chạm sát mép phải.
- Bảng lọc: cùng hai lề đó. Clear all nằm ở lề trái, Close ở lề phải. Màn hình thấp thì biểu đồ lùn bớt để bảng không đè lên tên bài.
- Menu chính: lát đầu và lát cuối tràn ra hết mép màn hình. Hàng chapter cuối bị lẻ thì ô cuối kéo rộng ra cho kín hàng.
- Bảng Mods: cột ngoài cùng kéo tới mép phải màn hình.

Đã đo trên bản xem trước ở năm tỉ lệ: 4:3, 10:7, 3:2, 16:10 và 5:3. Chưa thử trên tablet thật.

![Tablet 16:10, menu chính và danh sách bài đang mở Filter](2026-12-31-minimal-menu/tablet-wide.png)

## 6. Cài đặt của mod

Một tab trong màn Settings **[mình chọn]**:

- Menu mới: bật hoặc tắt.
- Danh sách bài mới: bật hoặc tắt.
- Cỡ giao diện: Auto, S, M, L.
- Nền: Same as game, Lights, Grid, Special grid, None. Cùng một lựa chọn với nút Background, đổi chỗ này thì chỗ kia đổi theo.

Chữ trên màn hình là tiếng Anh, giống bản xem trước **[mình chọn]**.

Mod nhớ: nhóm và chapter mở lần trước, cách xếp, các sao đã thấy. Tất cả nằm trong thư mục riêng của mod, không động tới save của game.

## 7. Dữ liệu và giới hạn

Viết cho Phigros++ 1.14.0, với các bản Phigros mà nó hỗ trợ: Android 4.0.1.2, 4.1.0, 4.1.0.1, 4.2.0; iOS 4.0.3 tới 4.0.5 và 4.2.0.

**Nhóm chapter.** Game không cho biết chapter thuộc nhóm nào, nên mod có một bảng mã chapter kèm theo. Chapter lạ (game mới cập nhật, chapter tự thêm) vào nhóm Other. Nhóm này chỉ hiện khi có chapter. Mã thật phải đọc trên máy.

**Bài hát.** Mod không được đọc mã bài và độ khó trực tiếp từ danh sách của game. Cách làm: ghép theo tên bài và nhạc sĩ với `songs()`, rồi hỏi lại `phigrospp.selected()` sau khi chọn. Nếu không khớp, mod không cho Play và trả về danh sách gốc.

**Sao.** Phigros++ đã có Favourites, nhưng mod không được đọc danh sách đó. Làm thêm một loại sao riêng thì người chơi sẽ có hai loại sao, dễ nhầm. Vì vậy **[mình chọn]**: chỉ dùng ngôi sao của Phigros++. Mỗi khi một bài được chọn, mod xem ngôi sao của nó sáng hay tắt rồi nhớ lại cho bộ lọc Starred.

Hệ quả: sao gắn **trước** khi cài mod chỉ vào bộ lọc sau khi bài đó được chọn một lần. Trang Favourites đầy đủ vẫn mở được từ danh sách gốc. Muốn hết hẳn giới hạn này thì Phigros++ phải mở thêm một hàm cho mod đọc.

## 8. Cách dựng

| Cách | Được | Mất |
|---|---|---|
| **A. Phủ giao diện mới lên hai màn của game**, dùng lại nút thật của game và mod | Giữ được mọi nút mod gắn vào; Play đi đúng đường của game | Phụ thuộc cấu trúc màn hình, game cập nhật có thể phải sửa |
| B. Tự vẽ trang riêng, bắt đầu bài bằng `phigrospp.play` | Ít dính tới game, dễ kiểm soát | Mất nút của mod khác, phải làm lại Mirror, Practice, Replays |
| C. Chỉ xếp lại các nút có sẵn | Ít rủi ro nhất | Không làm được nhóm, thước, bộ lọc |

**Mình chọn A**, vì bạn muốn giữ các nút mod. Phần này bạn chưa chọn, duyệt bản này là duyệt luôn cách A.

**Khi có lỗi.** Giao diện mới dựng xong hết mới thay màn gốc. Lỗi giữa chừng thì gỡ phần của mình ra, để lại màn gốc và báo một dòng. Mod khác không bị ảnh hưởng.

## 9. Phải thử trên máy trước

Những điều dưới đây mình suy ra từ code của Phigros++, **chưa thử trên máy nào**. Làm bước này trước khi viết phần còn lại.

| Cần biết | Nếu không được |
|---|---|
| Chuyển nút thật của mod vào bảng Mods mà vẫn bấm được | Giữ hàng nút ở chỗ cũ, chỉ chừa chỗ cho nó |
| Mở chapter bằng `LoadSongSelector`, gồm cả chapter đang khóa | Đưa menu gốc tới đúng chapter để người chơi tự chạm |
| Điều khiển bài và độ khó đang chọn từ danh sách của mình | Dùng cách B cho riêng danh sách bài |
| Chuyển nút Settings của danh sách bài sang chỗ mới, và quay về đúng màn | Để nút ở chỗ cũ của nó |
| Đọc được ngôi sao đang sáng hay tắt | Bỏ Starred khỏi bản alpha |
| Danh sách All songs (hơn 300 bài) cuộn mượt | Chỉ vẽ các dòng đang thấy |
| Sao chép được nền Lights và Grid lên màn mới | Tự vẽ lại đốm sáng và lưới, theo hai ảnh bạn gửi |
| Special grid trông ra sao, và dùng được ở màn chapter không | Ẩn ô Special grid |
| Nền động không làm game giật | Dừng nền khi đang cuộn |
| Máy báo đúng kích thước thật | Dùng S, M, L chỉnh tay |

## 10. Bản alpha đạt khi

1. Vào được mọi chapter đang mở khóa, từ cả năm nhóm.
2. Trong 20 bài chọn ngẫu nhiên, đủ EZ, HD, IN, AT, Play vào đúng bài và đúng độ khó cả 20.
3. Mọi nút mod bấm được như trước, ở cả hai màn. Bảng Mods xếp đúng khi có 0, 1, 6, 10 và 20 nút (nút thử do mod tự tạo).
4. Settings mở được từ cả hai màn và quay về đúng chỗ.
5. Mỗi bộ lọc cho kết quả khớp với danh sách tính riêng từ `songs()` và `records()`.
6. Tắt mod thì game trở lại y như cũ.
7. Chơi liền 30 phút, nhật ký không có lỗi của mod.
8. Thử trên ít nhất một điện thoại. Tablet thử nếu có máy.
9. Từng ô trong bảng Background cho đúng nền ở cả hai màn, còn nguyên sau khi tắt mở game, và Same as game giống nền của màn gốc.

Phần tính toán (lọc, xếp, RKS, ghép tên bài, chia nhóm) viết tách khỏi giao diện để kiểm tra được trên máy tính. Toàn bộ code được soát lại một lượt trước khi đưa bản alpha.

## 11. Để người viết code tự quyết

Cách chia tệp, tên hàm, các chuyển động nhỏ (không quá 0,3 giây), màu nền lấy theo ảnh, và chi tiết chỗ trống khi ít bài.

## 12. Câu còn mở

Chưa có câu trả lời thì làm theo cột phải.

| Câu hỏi | Mặc định |
|---|---|
| Nút hai thanh kiếm là của mod nào? | Chỉ hiện biểu tượng |
| Thử trên máy gì, bản Phigros và Phigros++ nào? | Không có mặc định, cần biết trước khi thử |
| Tên mod | Phigros for Minimalists |
| Đăng cho mọi người dùng không? | Chỉ để riêng bạn thử |
