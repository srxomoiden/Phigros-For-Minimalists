# Menu tối giản cho Phigros++: kế hoạch làm bản alpha

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Một mod Phigros++ thay màn chapter và màn chọn bài bằng hai màn mới đã duyệt, chơi được thật trên máy.

**Architecture:** Mod vẽ một canvas của riêng nó ngay trên canvas của game, che kín màn gốc. Chỗ nào cần nút thật (Play, Mirror, nút của mod khác) thì mod dời nút thật tới đúng dưới hình vẽ và chừa một lỗ để ngón tay chạm xuyên xuống. Phần tính toán (cỡ, nhóm, lọc, xếp, RKS, bố cục) là Lua thuần, không đụng tới game, nên chạy thử được trên máy tính.

**Tech Stack:** Lua 5.4 trong sandbox của Phigros++ 1.14.0; Node 26 với `wasmoon` 1.16.0 để chạy test Lua trên PC; `mod.mjs` và adb để đẩy mod vào máy.

**Spec:** [2026-12-31-minimal-menu-design.md](../specs/2026-12-31-minimal-menu-design.md). Hình trong đó là chuẩn về vị trí và kiểu dáng. Công thức của các hình nằm ở [preview/](../specs/2026-12-31-minimal-menu/preview/): `build6.mjs` (`fit`, `frame`, `grid`, bảng Mods, `paint`, `net`, `shine`, bảng Background), `build5.mjs` (`both`, `go`, `list`, `stops`), `build4.mjs` (`details`, `head`, `rows`).

## Global Constraints

- `mod.json` là `{ "needs": "1.14.0" }`, không xin quyền nào, không dùng mạng.
- Chạy được với Android 4.0.1.2, 4.1.0, 4.1.0.1, 4.2.0 và iOS 4.0.3 tới 4.0.5, 4.2.0. Trên iOS chỉ hook những hàm Phigros++ đã hook, nên mod này **không dùng `hook`**, chỉ dùng `on(...)` và đọc trạng thái mỗi khung hình.
- Chữ trên màn hình là tiếng Anh, đúng như hình đã duyệt.
- Mọi số đo giao diện viết bằng **đơn vị thiết kế** rồi đổi qua `metrics.px`. Canvas luôn cao 1080.
- Vùng chạm cao ít nhất 60 đơn vị (khoảng 7 mm trên điện thoại, 9 mm trên tablet). Riêng thước độ khó trên tablet: ít nhất 56 điểm canvas.
- Độ nghiêng đọc từ `CS.SettingItemsManager.InverseSlope` (khoảng 0,2568).
- Chuyển động không quá 0,3 giây và không chặn thao tác.
- Số dòng dẫn tới code gốc là của PhigrosPlusPlus 1.14.0, thư mục `phigrospp/lua/`.
- Mod chỉ ghi vào `phigrospp.root`. Không ghi vào save của game.
- Không đổi độ trong suốt hay bật/tắt phần nào của màn gốc: trang Replays và Favourites chép nguyên các phần đó, đổi thì trang chép ra cũng bị đổi. Ngoại lệ duy nhất là `selector.locked` ở Việc 9.
- Lỗi ở một màn thì gỡ phần của mod ở màn đó, để lại màn gốc, báo một dòng `toast`.
- Các bước **Commit** chỉ chạy khi chủ dự án đồng ý tạo git trong thư mục này (chỉ ở máy, không đẩy đi đâu). Không đồng ý thì bỏ qua.

## Review Focus

1. **Chơi xong quay lại danh sách bài** (hoặc vừa từ Settings về): bộ lọc, cách xếp, chỗ cuộn và bài vừa chơi phải còn nguyên, thành tích mới phải hiện. → test ở Việc 7 và Việc 10.
2. **Người chơi mới, chưa có hoặc có ít hơn 27 thành tích**: không lỗi, không ra số vô nghĩa, Raises RKS vẫn lọc đúng. → test ở Việc 4.
3. **Điện thoại 16:9, 21:9 và máy có tai thỏ**: không nút nào đè nhau, tràn ra ngoài hay nằm dưới tai thỏ. → test ở Việc 6.
4. **Mod khác nạp lại, thêm hay gỡ nút khi màn mới đang mở**: bảng Mods và hàng nút tự vẽ lại, không chạm vào nút đã chết. → test ở Việc 8 và Việc 10.
5. **Chạm dồn dập, hoặc nút Back của Android giữa chừng**: chạm hai chapter liền nhau chỉ mở một; Back đóng thứ đang mở trước rồi mới rời màn. → test ở Việc 8 và Việc 11.

## Quyết định thêm khi lập kế hoạch

Bản mô tả chưa nói, hoặc code gốc cho thấy có cách tốt hơn:

| Quyết định | Vì sao |
|---|---|
| Nhận ra bài bằng **mã bài**, không ghép theo tên | `ChapterSongItem.songsId` mod đọc được, và `phigrospp.selected()` trả đúng mã của vị trí `nowSong`. Hai bài trùng tên không còn bị nhầm |
| **Search tìm trong cả game**. Chọn bài ngoài chapter đang mở thì chuyển sang All songs và chọn sẵn bài đó | Bản xem trước đã làm vậy; màn chọn bài của game chỉ chứa bài của chapter đang mở |
| **Fan charts mở danh sách bài gốc** trong bản alpha | `records()` không có thành tích fan chart, nên mọi bài sẽ bị ghi nhầm là New |
| Danh sách **chỉ vẽ dòng đang thấy** ngay từ đầu | All songs có thể hơn 1000 dòng khi xếp By level |
| Điện thoại: ô chapter hẹp hơn 150 đơn vị thì lưới về **2 cột** | Máy 16:9 chia 3 cột thì ô chỉ còn khoảng 131 đơn vị |
| Tablet cỡ 8 inch: nút còn khoảng 7 đến 8 mm, không phải 9 mm | Bố cục tablet cần cao ít nhất 900 đơn vị |
| Nhãn độ khó `Legacy` không được liệt kê | Danh sách của game cũng bỏ nó; vẫn tới được qua Full menu |
| Nền động là **bản sao** vật nền của game, đặt trong canvas của mod | Nền phải nằm trên ảnh của lát mà dưới ô chapter; để lộ nền của màn gốc thì chỉ thấy ở khe giữa các lát. Cách này cũng không phải đụng tới bản gốc |
| Same as game đọc xem vật nền gốc nào đang bật, không đọc save | Mod không đọc được `SaveManagement` |

## Cấu trúc tệp

```
minimalists/              thư mục mod, đẩy nguyên vào máy
  mod.json  init.lua      init: cài đặt, chuyển màn, bắt lỗi
  logic/                  Lua thuần, không gọi phigrospp hay CS
    metrics.lua           cỡ máy → đơn vị thiết kế
    catalog.lua           nhóm chapter, tên nút mod
    charts.lua            bảng chart, hạng, RKS
    browse.lua            lọc, xếp, thước, tìm, chọn
    menu_layout.lua       chỗ của lát, ô, thanh dưới, bảng Mods
    song_layout.lua       chỗ của mọi thứ ở màn chọn bài, và các tấm chắn
    memory.lua            thứ mod nhớ
  data/chapters.lua       mã chapter → nhóm, thứ tự, tên
  data/mods.lua           biểu tượng → tên nút
  game/stage.lua          canvas của mod, vẽ, che, đặt nút thật
  game/chapters.lua       đọc và điều khiển ChapterSelector
  game/songs.lua          đọc và điều khiển SongSelector
  game/backdrop.lua       tìm, sao chép và đổi nền động của game
  ui/menu.lua  ui/mods.lua  ui/background.lua  ui/songs.lua  ui/list.lua  ui/filter.lua
  dev.lua                 trả lời các lệnh kiểm tra trong tools/checks
tests/                    package.json, run.mjs, kit.lua, fixtures.lua, fake.lua, test_*.lua
tools/                    mod.mjs, spike/, tabs/ (mod tạo nút thử), checks/*.lua
```

Trong mod gọi `require("logic.metrics")`. Hình chữ nhật ở mọi nơi là `{ x, y, w, h }`, tính bằng điểm canvas từ góc **trên trái** màn hình. Mảng nghiêng thì `x` là của cạnh trên, cạnh dưới lệch sang trái `h * slope`.

---

### Việc 1: Thử trên máy những điều chưa chắc

Cần điện thoại thật. Việc 2 tới 6 không phụ thuộc việc này, nên làm trước được nếu chưa có máy. Việc 7 trở đi thì phải chờ.

**Files:**
- Create: `tools/spike/mod.json`, `tools/spike/init.lua`, `tools/mod.mjs` (tải từ repo Phigros++)
- Create: `docs/superpowers/plans/2026-12-31-minimal-menu-spike.md` (kết quả)

**Interfaces:**
- Produces: tệp kết quả, mỗi phép thử một dòng `S<n> | được / không | số liệu | quyết định`. Việc 3 lấy bảng mã chapter từ S4. Việc 7 tới 11 làm theo cột quyết định.

- [ ] **Bước 1: Viết mod thử.** Mỗi phép thử in `SPIKE S<n> ok|no <số liệu>` ra nhật ký. Phép cần người chạm thì hiện hướng dẫn bằng `toast`. Mỗi phép bọc trong `pcall`, phép này hỏng thì phép sau vẫn chạy.

| | Phép thử | Không được thì |
|---|---|---|
| S1 | In tên, `renderMode`, `sortingOrder` của mọi `Canvas` ở hai màn; in `UE.Screen.width, height, dpi, safeArea` | `dpi` sai: dựa vào S, M, L |
| S2 | Liệt kê các tab `phigrospp-Settings` cạnh `Canvas/Settings` từ phải sang; so `sprite` của con `Image` với `phigrospp.ui.icon("users"/"search"/"pencil"/"trophy")` | Không nhận ra tên: chỉ hiện biểu tượng |
| S3 | Dựng canvas che kín (kiểu `mirror` trong `pages.lua`, `sortingOrder` hơn canvas gốc 1), chừa một lỗ, dời một tab thật tới dưới lỗ. Chạm lỗ thì mod đó mở; chạm và vuốt chỗ khác thì màn gốc đứng yên | Lỗ không xuyên: dùng `SetSiblingIndex` đưa tab lên trên. Vẫn không được: giữ hàng nút ở chỗ cũ |
| S4 | In mọi `_chapterInfos[i]`: `chapterCode`, tên, số bài (`GetChapterWithCode(code).songInfo.songs._size`), ảnh trên thẻ, và `il2cpp.describe(CS.ChapterInfo)` để tìm trường báo khóa | Không lấy được ảnh: `ui.cover` của bài đầu chapter |
| S5 | `selector:LoadSongSelector(code)` với một chapter mở, một chapter khóa, và Chapter 8 | Chapter khóa: hiện menu gốc ở đúng chapter đó |
| S6 | Trong một khung hình, gán lần lượt `selector.nowSong = i`, `nowLevel = 0..3`, đọc `phigrospp.selected()`, rồi trả lại giá trị cũ. Sau đó chọn 3 chart theo cách của `game.lua:146–152` (gán `nowSong`, `nowLevel`, ghi `songName`, `artist`, `illustratorText`, gọi `SetLevel(level)`), bấm Play thật, so với `playing()` | Thử cách của `RandomSong` với `targetSong`. Vẫn không được: Play gọi `phigrospp.play` (cách B của bản mô tả) |
| S7 | `selector.enabled = false` khi đang che. Vuốt thì danh sách gốc đứng yên; sau khi chọn bài khóa, xem `selector.locked.activeSelf` có đổi theo không | Không đổi theo: mod tự bật/tắt `selector.locked` |
| S8 | Đặt `topBar/Setting` thật dưới lỗ, mở, rồi quay lại: về màn nào, `nowChapterCode` còn không | Để nút ở chỗ cũ, chừa lỗ tại đó |
| S9 | Đọc `color` của `phigrospp-favourite-star` khi sao sáng và tắt | Bỏ Starred khỏi bản alpha |
| S10 | Danh sách 1200 dòng, chỉ vẽ dòng thấy, cuộn 10 giây: thời gian khung hình trung bình và lâu nhất | Lâu nhất trên 33 ms: không tải ảnh bìa lúc đang cuộn nhanh |
| S11 | Đang che, bấm Replays thật qua lỗ: `ui.paging()` thành `true`, ẩn canvas của mod thì trang hiện đủ và bấm được, đóng trang thì hiện lại | Ghi lại phần nào hỏng, không dời nút đó |
| S12 | Chạm chapter khóa và bài phải mua: hộp thoại của game nằm trên hay dưới canvas của mod | Nằm dưới: ẩn canvas của mod trước khi gọi |
| S13 | Ở cả hai màn, tìm `Particle System`, `TriGrid`, và `normalTriGrid`, `specialTriGrid` của `SongSelector`. In: có hay đã bị hủy, `activeSelf`, độ mờ (`color.a`), `layer`, canvas và camera chứa nó, tên shader, `sortingOrder` | Loại nào không có: tự vẽ (Việc 12, bước 4) |
| S14 | Sao chép từng vật bằng `UE.Object.Instantiate` khi nó đang tắt, bỏ `ConditionalObject` khỏi bản sao rồi mới bật. Đặt giữa hai canvas của mod (`sortingOrder` +1 và +3): `TriGrid` là con của canvas dưới, `Particle System` dùng `ParticleSystemRenderer.sortingOrder` +2. Chụp màn hình | Loại nào không hiện: tự vẽ (Việc 12, bước 4) |
| S15 | Như S14 với `specialTriGrid`, chụp màn hình; giữ bản sao bằng `DontDestroyOnLoad`, sang màn chapter xem còn hiện không | Ẩn ô Special grid |
| S16 | Cuộn danh sách của S10 trong 10 giây với từng nền: thời gian khung hình trung bình và lâu nhất, so với không có nền | Lâu nhất trên 33 ms mà không nền thì dưới: dừng nền khi đang cuộn |

- [ ] **Bước 2: Đẩy vào máy và chạy.** Android: `node tools/mod.mjs push tools/spike`, rồi `node tools/mod.mjs logs`. iOS: chép thư mục vào `phigros++/mods/` bằng ứng dụng Files, đọc `phigros++/log.txt`. Đạt khi có đủ 16 dòng `SPIKE`.
- [ ] **Bước 3: Ghi kết quả** vào tệp kết quả kèm phiên bản game, Phigros++, tên máy và quyết định cho từng dòng.
- [ ] **Bước 4: Hỏi chủ dự án nếu có dòng "không" làm đổi thứ đã duyệt** (S3, S6, S9, S13 hoặc S14). Gửi luôn ảnh chụp Special grid của S15, vì chưa tìm thấy ảnh nào của nó. Các dòng khác theo cột phải.
- [ ] **Bước 5: Gỡ mod thử khỏi máy. Commit** `chore: device spike and its results`

---

### Việc 2: Chỗ chạy test và cách tính cỡ

**Files:**
- Create: `tests/package.json` (`wasmoon` đúng `1.16.0`), `tests/run.mjs`, `tests/kit.lua`, `minimalists/mod.json`, `minimalists/logic/metrics.lua`
- Test: `tests/test_metrics.lua`

**Interfaces:**
- Produces: `T.test(name, fn)`, `T.eq(got, want)` (so sâu bảng), `T.near(got, want, eps)`, `T.ok(value, message)`.
- Produces: `metrics.of(screen, choice, slope) → m`, với `screen = { width, height, dpi, left, right }` (điểm ảnh; `left`, `right` là phần tai thỏ ăn vào), `choice` là `"Auto"|"S"|"M"|"L"`; `m = { W, H = 1080, u, tablet, slope, left, right }` (điểm canvas). `metrics.px(m, n) → integer` là `floor(n * m.u + 0.5)`.

- [ ] **Bước 1: Viết `run.mjs`.** Nạp mọi tệp `.lua` của `minimalists/` và `tests/` vào `wasmoon`, `package.path = "minimalists/?.lua;tests/?.lua"`. Biên dịch **mọi** tệp Lua để bắt lỗi cú pháp, rồi chạy `test_*.lua`, hoặc chỉ những tệp có tên chứa tham số đầu. Trong lúc chạy test, đọc hay gán biến toàn cục chưa có thì báo lỗi. In `<tệp>: <n> passed`; có test hỏng thì mã thoát 1.
- [ ] **Bước 2: Viết test**

```lua
local SLOPE = 0.2568
local function of(w, h, dpi, choice)
  return metrics.of({ width = w, height = h, dpi = dpi, left = 0, right = 0 }, choice or "Auto", SLOPE)
end
local function tap(m, h, dpi) return 60 * m.u / 1080 * h / dpi * 25.4 end -- mm của một nút cao 60 đơn vị

T.test("nút đủ to trên điện thoại", function()
  for _, s in ipairs({ { 2340, 1080, 476 }, { 1334, 750, 326 }, { 2400, 1080, 400 }, { 1920, 1080, 401 } }) do
    local m = of(table.unpack(s))
    T.eq(m.tablet, false)
    T.ok(tap(m, s[2], s[3]) >= 7)
  end
end)
T.test("nút không bé trên tablet", function()
  for _, s in ipairs({ { 2360, 1640, 264 }, { 2732, 2048, 264 }, { 2000, 1200, 224 } }) do
    local m = of(table.unpack(s))
    T.eq(m.tablet, true)
    T.ok(tap(m, s[2], s[3]) >= 8.9)
  end
  T.ok(tap(of(1280, 800, 189), 800, 189) >= 7) -- 8 inch
end)
T.test("dpi vô lý thì đoán theo tỉ lệ màn hình", function()
  for _, dpi in ipairs({ 0, 40, 3000 }) do
    T.near(of(2400, 1080, dpi).u, 2.0, 1e-9)              -- điện thoại: cao 540 đơn vị
    T.near(of(2048, 1536, dpi).u, 1080 / 1050, 1e-9)      -- tablet: cao 1050 đơn vị
  end
end)
T.test("S, M, L bỏ qua dpi", function()
  T.near(of(2400, 1080, 400, "M").u, 2.0, 1e-9)
  T.near(of(2400, 1080, 400, "L").u, 2.2, 1e-9)
  T.near(of(2400, 1080, 400, "S").u, 2.0 / 1.1, 1e-9)
end)
T.test("bề rộng và tai thỏ đổi ra điểm canvas", function()
  local m = metrics.of({ width = 2400, height = 1080, dpi = 400, left = 100, right = 0 }, "Auto", SLOPE)
  T.eq({ m.W, m.H, m.left, m.right }, { 2400, 1080, 100, 0 })
end)
```

- [ ] **Bước 3: Chạy** `node tests/run.mjs metrics`. Phải hỏng vì chưa có `logic/metrics.lua`.
- [ ] **Bước 4: Viết `metrics.of` và `metrics.px`.** Chiều cao thật `mm = 25.4 * height / dpi`. Số này tin được khi `dpi` trong 100–800 và `mm` trong 50–260. Tin được: `tablet = mm >= 100`; màn cao `mm / 0.15` đơn vị kẹp trong 900–1300 (tablet), hoặc `mm / 0.125` kẹp trong 490–620 (điện thoại). Không tin được, hoặc chọn S/M/L: `tablet = width / height < 1.7`, cao 1050 hoặc 540 đơn vị; S nhân 1,1 và L chia 1,1 số đơn vị đó. `u = 1080 / số đơn vị`.
- [ ] **Bước 5: Chạy lại.** Mong đợi `test_metrics: 5 passed`.
- [ ] **Bước 6: Commit** `feat: test runner and screen metrics`

---

### Việc 3: Nhóm chapter và tên nút mod

**Files:**
- Create: `minimalists/logic/catalog.lua`, `minimalists/data/chapters.lua`, `minimalists/data/mods.lua`, `tests/fixtures.lua`
- Test: `tests/test_catalog.lua`

**Interfaces:**
- Produces: `catalog.group(list, known) → groups`. `list = { { code, title, count, locked, art } }` theo thứ tự của game; `known[code] = { group = "Main story", order = 1, title = "Chapter 4" }` (`title` có thể thiếu). `groups = { { name, chapters = { ... } } }`, chỉ gồm nhóm có chapter, theo thứ tự Main story, Side story, Collab, Artist, Library, Other.
- Produces: `catalog.where(groups, code) → số nhóm, số chapter` hoặc `nil`; `catalog.classic(code) → boolean` (chapter phải dùng danh sách gốc); `catalog.name(names, icons, sprite) → string|nil`.
- Produces: `data/mods.lua` trả về `{ tabs = { users = "Rooms", search = "Fan charts", pencil = "Editor", trophy = "Ranking" }, sides = { bot = "Autoplay", clock = "Replays" } }`.

- [ ] **Bước 1: Viết test**

```lua
local KNOWN = { c4 = { group = "Main story", order = 2 }, legacy = { group = "Main story", order = 1 },
  riz = { group = "Collab", order = 1 }, AllSong = { group = "Library", order = 1, title = "All songs" } }
local LIST = { { code = "c4", title = "Chapter 4", count = 8 }, { code = "AllSong", title = "ALL", count = 300 },
  { code = "new9", title = "Mới", count = 5 }, { code = "legacy", title = "Legacy", count = 8 } }

T.test("chia nhóm, bỏ nhóm trống, chapter lạ vào Other", function()
  local g = catalog.group(LIST, KNOWN)
  T.eq({ g[1].name, g[2].name, g[3].name, #g }, { "Main story", "Library", "Other", 3 })
  T.eq({ g[1].chapters[1].code, g[1].chapters[2].code }, { "legacy", "c4" })
end)
T.test("Library có Starred ngay sau Singles, hoặc sau All songs khi không có Singles", function()
  local library = catalog.group(LIST, KNOWN)[2].chapters
  T.eq({ library[1].title, library[2].code, library[2].title }, { "All songs", "Starred", "Starred" })
end)
T.test("tìm lại chapter đã nhớ, không còn thì nil", function()
  local g = catalog.group(LIST, KNOWN)
  T.eq({ catalog.where(g, "c4") }, { 1, 2 })
  T.eq(catalog.where(g, "gone"), nil)
end)
T.test("fan chart dùng danh sách gốc", function()
  T.eq({ catalog.classic("FanCharts"), catalog.classic("c4") }, { true, false })
end)
T.test("mọi chapter đọc được trên máy đều có nhóm", function()
  for _, c in ipairs(fixtures.chapters) do T.ok(require("data.chapters")[c.code], c.code) end
end)
```

- [ ] **Bước 2: Chạy** `node tests/run.mjs catalog`. Phải hỏng vì chưa có module.
- [ ] **Bước 3: Viết `catalog.lua`.** Ô `Starred` do `group` tự thêm với `code = "Starred"`, chỉ khi có `AllSong`. `catalog.name` so `sprite` với từng `icons[name]` bằng `==`.
- [ ] **Bước 4: Điền dữ liệu từ S4** vào `fixtures.chapters` và `data/chapters.lua`: Main story gồm các chapter truyện chính; Side story các side story; Collab các chapter hợp tác với game khác; Artist các chapter của một nghệ sĩ hay nhóm nhạc; Library gồm `AllSong` "All songs", `Single` "Singles", `FanCharts` "Fan charts". Chưa có S4 thì chỉ điền ba mã Library, test cuối chạy với danh sách đó, và quay lại bước này sau Việc 1.
- [ ] **Bước 5: Chạy lại.** Mong đợi `test_catalog: 5 passed`.
- [ ] **Bước 6: Commit** `feat: chapter groups and mod names`

---

### Việc 4: Bảng chart, hạng và Raises RKS

**Files:**
- Create: `minimalists/logic/charts.lua`; Modify: `tests/fixtures.lua`
- Test: `tests/test_charts.lua`

**Interfaces:**
- Produces: `charts.build(songs, records, ids) → list, missing`. `songs` và `records` là kết quả của `songs()` và `records()`; `ids` là danh sách mã bài hoặc `nil` cho mọi bài; `missing` là mảng mã không có trong `songs`. Mỗi chart: `{ key = "<id>/<độ khó>", id, name, composer, difficulty, constant, level, record = {score, accuracy, fc} | nil, grade = "φ".."F" | nil, need, raises }`.
- Produces: `charts.worth(constant, accuracy) → number`.

- [ ] **Bước 1: Thêm dữ liệu mẫu** `fixtures.songs` và `fixtures.records`

```lua
songs = {
  { id = "A.0", name = "Alpha", composer = "X", charts = { EZ = { constant = 3.0 }, HD = { constant = 8.2 }, IN = { constant = 13.4 } } },
  { id = "B.0", name = "beta", composer = "Alp", charts = { EZ = { constant = 5.0 }, HD = { constant = 11.0 }, IN = { constant = 15.7 }, AT = { constant = 16.3 } } },
  { id = "C.0", name = "Same", composer = "Z", charts = { IN = { constant = 14.1 } } },
  { id = "D.0", name = "Same", composer = "Z", charts = { IN = { constant = 15.7 }, Legacy = { constant = 15.0 } } },
  { id = "E.0", name = "黒い", composer = "Y", charts = { IN = { constant = 12.9 } } },
},
records = {
  { id = "A.0", difficulty = "IN", score = 1000000, accuracy = 100, fc = true },
  { id = "B.0", difficulty = "IN", score = 925000, accuracy = 98.5, fc = false },
  { id = "B.0", difficulty = "HD", score = 955000, accuracy = 99.6, fc = true },
  { id = "C.0", difficulty = "IN", score = 690000, accuracy = 69.9, fc = false },
},
```

- [ ] **Bước 2: Viết test**

```lua
local function by(list) local t = {} for _, c in ipairs(list) do t[c.key] = c end return t end

T.test("mỗi độ khó một chart, không có Legacy", function()
  local list, missing = charts.build(fixtures.songs, fixtures.records)
  T.eq({ #list, #missing, by(list)["D.0/Legacy"] }, { 10, 0, nil })
end)
T.test("chỉ lấy bài của chapter, báo bài lạ", function()
  local list, missing = charts.build(fixtures.songs, {}, { "A.0", "fan-1" })
  T.eq({ #list, missing }, { 3, { "fan-1" } })
end)
T.test("hạng theo game: full combo ít nhất là V", function()
  local c = by((charts.build(fixtures.songs, fixtures.records)))
  T.eq({ c["A.0/IN"].grade, c["B.0/IN"].grade, c["B.0/HD"].grade, c["C.0/IN"].grade, c["D.0/IN"].grade }, { "φ", "S", "V", "F", nil })
end)
T.test("giá trị một lần chơi", function()
  T.near(charts.worth(16.0, 98.5), 14.9511, 1e-4)
  T.eq(charts.worth(15.7, 69.99), 0)
end)
T.test("ít hơn 27 thành tích", function()
  local c = by((charts.build(fixtures.songs, fixtures.records)))
  T.near(c["B.0/IN"].need, 98.9425, 1e-4)
  T.near(c["D.0/IN"].need, 70, 1e-9)       -- dưới 70% thì không được điểm nào
  T.eq({ c["A.0/IN"].raises, c["B.0/HD"].raises, c["C.0/IN"].raises }, { false, false, true })
end)
T.test("người chơi mới: mọi chart đều giúp tăng RKS", function()
  for _, c in ipairs((charts.build(fixtures.songs, {}))) do
    T.ok(c.raises and c.need >= 70 and c.need <= 100, c.key)
  end
end)
T.test("đủ 27: phải vượt bài thấp nhất trong 27", function()
  local songs, records = {}, {}
  for i = 1, 27 do
    songs[i] = { id = "s" .. i, name = "s", composer = "", charts = { IN = { constant = 15.0 } } }
    records[i] = { id = "s" .. i, difficulty = "IN", score = 1000000, accuracy = 100, fc = true }
  end
  songs[28] = { id = "x", name = "x", composer = "", charts = { IN = { constant = 16.0 }, HD = { constant = 15.2 } } }
  local c = by((charts.build(songs, records, { "x" })))   -- RKS vẫn tính trên mọi bài
  T.near(c["x/IN"].need, 99.0046, 1e-4)
  T.eq({ c["x/IN"].raises, c["x/HD"].raises }, { true, false })
end)
```

- [ ] **Bước 3: Chạy** `node tests/run.mjs charts`. Phải hỏng vì chưa có module.
- [ ] **Bước 4: Viết `charts.lua`.** `worth = constant * ((accuracy - 55) / 45)^2`, dưới 70 là 0. `need = max(70, 55 + 45 * sqrt((own + 0.3) / constant))`; `own` là giá trị của chính chart nếu nó trong 27 bài tốt nhất, không thì là giá trị thứ 27, chưa đủ 27 thì 0. `raises = need <= 100` và (chưa chơi hoặc `accuracy < need`). Chỉ lấy EZ, HD, IN, AT. Ngưỡng hạng: 1000000 φ, 960000 V, 920000 S, 880000 A, 820000 B, 700000 C.
- [ ] **Bước 5: Chạy lại.** Mong đợi `test_charts: 7 passed`.
- [ ] **Bước 6: Commit** `feat: chart table, grades and RKS targets`

---

### Việc 5: Lọc, xếp, thước, tìm

**Files:**
- Create: `minimalists/logic/browse.lua`
- Test: `tests/test_browse.lua`

**Interfaces:**
- Consumes: chart của Việc 4.
- Produces: `browse.empty() → filter = { lo, hi, difficulties = {}, unplayed, nofc, belowV, starred, raises }` (`lo`, `hi` là `nil` khi không giới hạn, điều kiện đang tắt cũng là `nil`). Các hàm dưới không sửa bảng được đưa vào.
- Produces: `browse.list(list, filter, sort, difficulty, stars) → rows`, `sort` là `"level"|"name"|"grade"`, `stars[id] = true`; `browse.search(list, text, difficulty) → rows`; `browse.stops(rows, sort) → { { label, first, count } }`; `browse.at(stops, index) → số mức`.
- Produces: `browse.bars(all, filter, top, stars) → { { label, lo, hi, count, on } }` (7 cột); `browse.press(filter, bar) → filter`; `browse.choose(rows, sort, kept, current) → index|nil` (`kept`, `current` là chart); `browse.chips(filter) → { { id, label } }`; `browse.without(filter, id) → filter`; `browse.fit(widths, room, more) → số nhãn vừa`.

- [ ] **Bước 1: Viết test**

```lua
local all = charts.build(fixtures.songs, fixtures.records)
local function keys(rows) local t = {} for i, c in ipairs(rows) do t[i] = c.key end return table.concat(t, " ") end
local function with(t) local f = browse.empty() for k, v in pairs(t) do f[k] = v end return f end

T.test("By level: khó nhất ở trên, mỗi chart một dòng", function()
  T.eq(keys(browse.list(all, browse.empty(), "level", "IN", {})),
    "B.0/AT B.0/IN D.0/IN C.0/IN A.0/IN E.0/IN B.0/HD A.0/HD B.0/EZ A.0/EZ")
end)
T.test("By name: mỗi bài một dòng, không có độ khó đang chọn thì lấy khó nhất", function()
  T.eq(keys(browse.list(all, browse.empty(), "name", "AT", {})), "E.0/IN A.0/IN B.0/AT C.0/IN D.0/IN")
  T.eq(keys(browse.list(all, with({ lo = 16, hi = 16 }), "name", "IN", {})), "B.0/AT")
end)
T.test("từng điều kiện", function()
  local function l(f) return keys(browse.list(all, with(f), "level", "IN", { ["B.0"] = true })) end
  T.eq(l({ lo = 15, hi = 16 }), "B.0/AT B.0/IN D.0/IN")
  T.eq(l({ difficulties = { AT = true, EZ = true } }), "B.0/AT B.0/EZ A.0/EZ")
  T.eq(l({ unplayed = true, difficulties = { IN = true } }), "D.0/IN E.0/IN")
  T.eq(l({ nofc = true, difficulties = { IN = true } }), "B.0/IN D.0/IN C.0/IN E.0/IN")
  T.eq(l({ belowV = true, difficulties = { HD = true } }), "A.0/HD")
  T.eq(l({ starred = true, nofc = true }), "B.0/AT B.0/IN B.0/EZ")
  T.eq(l({ raises = true, difficulties = { IN = true } }), "B.0/IN D.0/IN C.0/IN E.0/IN")
end)
T.test("thước chỉ có mức có bài", function()
  local rows = browse.list(all, with({ difficulties = { IN = true } }), "level", "IN", {})
  T.eq(browse.stops(rows, "level"), { { label = "15", first = 1, count = 2 }, { label = "14", first = 3, count = 1 },
    { label = "13", first = 4, count = 1 }, { label = "12", first = 5, count = 1 } })
  T.eq(browse.at(browse.stops(rows, "level"), 4), 3)
  local function labels(sort) local t = {} for i, s in ipairs(browse.stops(browse.list(all, browse.empty(), sort, "IN", {}), sort)) do t[i] = s.label end return table.concat(t, " ") end
  T.eq({ labels("name"), labels("grade") }, { "# A B S", "φ S A New" })   -- B, C, F gộp vào A
end)
T.test("biểu đồ đếm theo các điều kiện khác, cột cao nhất theo máy", function()
  local n = {} for i, b in ipairs(browse.bars(all, with({ lo = 15, hi = 15 }), 16, {})) do n[i] = b.label .. ":" .. b.count .. (b.on and "*" or "") end
  T.eq(table.concat(n, " "), "1-10:3 11:1 12:1 13:1 14:1 15:2* 16:1")
end)
T.test("chạm cột: lấy mức đó, nới khoảng, về một mức, bỏ", function()
  local f = browse.press(browse.empty(), { lo = 14, hi = 14 }); T.eq({ f.lo, f.hi }, { 14, 14 })
  f = browse.press(f, { lo = 16, hi = 16 }); T.eq({ f.lo, f.hi }, { 14, 16 })
  f = browse.press(f, { lo = 15, hi = 15 }); T.eq({ f.lo, f.hi }, { 15, 15 })
  f = browse.press(f, { lo = 15, hi = 15 }); T.eq({ f.lo, f.hi }, { nil, nil })
end)
T.test("tìm: đầu tên trước, cả nhạc sĩ, bỏ qua hoa thường", function()
  T.eq(keys(browse.search(all, " alp ", "IN")), "A.0/IN B.0/IN")
  T.eq(keys(browse.search(all, "黒", "IN")), "E.0/IN")
  T.eq(#browse.search(all, "%", "IN"), 0)
end)
T.test("giữ bài đang chọn khi lọc, và trở lại khi bỏ lọc", function()
  local function find(k) for _, c in ipairs(all) do if c.key == k then return c end end end
  local some = browse.list(all, with({ lo = 13, hi = 14 }), "level", "IN", {})     -- C.0/IN A.0/IN
  T.eq(browse.choose(some, "level", find("B.0/AT"), find("B.0/AT")), 1)             -- mức gần nhất
  local every = browse.list(all, browse.empty(), "level", "IN", {})
  T.eq(browse.choose(every, "level", find("B.0/AT"), find("C.0/IN")), 1)            -- lại đúng bài cũ
  T.eq(browse.choose({}, "level", find("B.0/AT"), find("B.0/AT")), nil)
end)
T.test("nhãn đang lọc và chỗ cho nó", function()
  local f = with({ lo = 14, hi = 16, difficulties = { IN = true }, nofc = true })
  local t = {} for i, c in ipairs(browse.chips(f)) do t[i] = c.label end
  T.eq(t, { "Level 14 to 16", "IN", "No FC" })
  T.eq(browse.without(f, "level").lo, nil)
  T.eq({ browse.fit({ 60, 70, 80 }, 210, 50), browse.fit({ 60, 70, 80 }, 150, 50), browse.fit({}, 150, 50) }, { 3, 1, 0 })
end)
```

- [ ] **Bước 2: Chạy** `node tests/run.mjs browse`. Phải hỏng vì chưa có module.
- [ ] **Bước 3: Viết `browse.lua`.** Xếp phụ luôn là tên (không phân biệt hoa thường) rồi `key`, để thứ tự không nhảy giữa hai lần vẽ. Mức của By grade theo thứ tự φ, FC (`record.fc` mà chưa φ), V, S, A (gồm B, C, F), New; trong một mức, điểm cao trước. Chữ đầu tên không phải A–Z thì vào mức `#`, đứng trước A. Tìm chuỗi dùng `find` kiểu nguyên văn. `choose` thử lần lượt: `kept`, `current`, cùng bài khác độ khó (By name, By grade), rồi dòng đầu của mức gần `kept` nhất.
- [ ] **Bước 4: Chạy lại.** Mong đợi `test_browse: 9 passed`.
- [ ] **Bước 5: Commit** `feat: filters, sorting, ruler and search`

---

### Việc 6: Bố cục hai màn

**Files:**
- Create: `minimalists/logic/menu_layout.lua`, `minimalists/logic/song_layout.lua`
- Test: `tests/test_layout.lua`

**Interfaces:**
- Consumes: `metrics.of`, `metrics.px`.
- Produces: `menu_layout.strips(m, count, open) → { { x, y, w, h, open } }`; `menu_layout.grid(m, strip, n) → { cols, tiles, height, view }` (`tiles` tính từ góc lưới, `view` là khung cuộn); `menu_layout.dock(m, mods) → { full, background, mods|nil, settings }`; `menu_layout.skies(m, n) → { x, y, w, h, cells }` (bảng Background, một hàng `n` ô); `menu_layout.panel(m, n) → { x, y, w, h, view, cells, across, scroll }` (`cells[i]` là chỗ của nút thứ `i` đếm từ Settings trở ra, tính từ góc bảng).
- Produces: `song_layout.of(m, { switches = { bề rộng chữ từng nút }, sides = số nút }) → rects` với các khóa `back, title, mode, ruler, filter, chips, list, row, name, star, score, levels[1..4], switches[1..n], sides[1..n], play, search, random, rks, settings, field, bars, picks[1..3], clear, close`; `row` là chiều cao một dòng kể cả khe.
- Produces: `song_layout.inner(m, rect) → rect` (hình đứng thẳng lớn nhất trong mảng nghiêng, để làm lỗ); `song_layout.blockers(W, H, holes) → rects`.

- [ ] **Bước 1: Viết test.** Máy để đo: điện thoại `2340×1080@476`, `1920×1080@401`, `2400×1080@400`, `2520×1080@400`, `2400×1080@400` có `left = 120, right = 120`; tablet `2732×2048@264`, `2360×1640@264`, `2266×1488@326`, `2560×1600@276`, `2000×1200@224`. `overlap(m, a, b)` so hai mảng nghiêng; `words(m, n)` trả `n` bề rộng chữ 80 đơn vị; `each(fn)` và `tablets(fn)` chạy `fn(m)` trên mọi máy hoặc chỉ các tablet; `pick(r, ...)` gom các hình của những khóa đó thành một mảng; `count(rects, x, y)` đếm hình chứa điểm đó.

```lua
T.test("menu: lát và ô nằm trong khung, đủ to", each(function(m)
  for _, count in ipairs({ 5, 6 }) do for open = 1, count do   -- 6 khi có nhóm Other
    local strips = menu.strips(m, count, open)
    for i, s in ipairs(strips) do
      T.ok(i == open or s.w >= px(m, 94))
      T.ok(i == 1 or s.x >= strips[i - 1].x + strips[i - 1].w)
    end
    for _, n in ipairs({ 1, 4, 7, 12, 30 }) do
      local g = menu.grid(m, strips[open], n)
      T.eq(#g.tiles, n)
      for _, t in ipairs(g.tiles) do T.ok(t.w >= px(m, 140) and t.h >= px(m, 60) and t.x + t.w <= g.view.w + 1) end
    end
  end end
end))
T.test("menu tablet: lưới lấp kín lát, ô cuối kéo kín hàng", tablets(function(m)
  local g = menu.grid(m, menu.strips(m, 5, 1)[1], 7)
  local last = g.tiles[7]
  T.near(last.x + last.w, g.view.w, 2)
  T.near(last.y + last.h, g.view.h, 4)
end))
T.test("lưới điện thoại: 3 cột, máy 16:9 thì 2", function()
  T.eq({ gridOf(2400, 1080, 400).cols, gridOf(1920, 1080, 401).cols }, { 3, 2 })
end)
T.test("bảng Mods nở lên, rồi sang trái, rồi cuộn", function()
  local phone, tablet = size(2400, 1080, 400), size(2732, 2048, 264)
  local function shape(m, n) local p = menu.panel(m, n) return { p.across, #p.cells, p.scroll } end
  T.eq({ shape(phone, 2), shape(phone, 9), shape(phone, 10), shape(phone, 40) }, { { 2, 2, false }, { 3, 9, false }, { 4, 10, false }, { 14, 40, true } })
  T.eq({ shape(tablet, 12), shape(tablet, 13) }, { { 3, 12, false }, { 4, 13, false } })
  for n = 2, 40 do -- thêm một nút thì nút cũ đứng yên so với góc dưới phải
    local a, b = menu.panel(phone, n - 1), menu.panel(phone, n)
    T.eq(a.cells[1].w, b.cells[1].w)
    if not b.scroll then T.near(a.x + a.cells[n - 1].x, b.x + b.cells[n - 1].x, 1) end
  end
end)
T.test("bảng Background: một hàng, nằm gọn trên thanh dưới", each(function(m)
  for n = 2, 5 do
    local p, dock = menu.skies(m, n), menu.dock(m, true)
    T.eq(#p.cells, n)
    T.near(p.y + p.h, m.H - px(m, 80), 1)
    T.ok(p.x + p.cells[1].x >= m.left and p.x + p.cells[n].x + p.cells[n].w <= m.W - m.right)
    T.ok(not overlap(m, dock.full, dock.background) and not overlap(m, dock.background, dock.mods))
  end
end))
T.test("màn chọn bài: không đè nhau, không tràn, tránh tai thỏ", each(function(m)
  for _, extra in ipairs({ { switches = words(m, 1), sides = 0 }, { switches = words(m, 3), sides = 2 }, { switches = words(m, 6), sides = 4 } }) do
    local r = song_layout.of(m, extra)
    local taps = pick(r, "back", "mode", "filter", "star", "levels", "switches", "sides", "play", "search", "random", "settings")
    for i, a in ipairs(taps) do
      T.ok(a.h >= px(m, 60) - 1)
      T.ok(a.x - a.h * m.slope >= m.left - 1 and a.x + a.w <= m.W - (a == r.play and 0 or m.right) + 1 and a.y >= 0 and a.y + a.h <= m.H + 1)
      T.ok(not overlap(m, a, r.list))
      for j = i + 1, #taps do T.ok(not overlap(m, a, taps[j])) end
    end
    T.ok(r.list.w >= px(m, 320))
  end
end))
T.test("bảng lọc tablet không đè tên bài, điện thoại nằm gọn", each(function(m)
  local r = song_layout.of(m, { switches = words(m, 3), sides = 2 })
  T.ok(r.clear.y + r.clear.h <= (m.tablet and r.name.y or m.H) + 1)
  T.ok(r.bars.h >= px(m, 100))
end))
T.test("tấm chắn phủ hết trừ lỗ", each(function(m)
  local holes = { { x = 100, y = 900, w = 200, h = 100 }, { x = 400, y = 900, w = 90, h = 60 }, { x = m.W - 300, y = 700, w = 300, h = 380 } }
  local walls = song_layout.blockers(m.W, m.H, holes)
  for x = 5, m.W - 5, 20 do for y = 5, m.H - 5, 20 do
    T.eq(count(walls, x, y) > 0, count(holes, x, y) == 0)
  end end
end))
```

- [ ] **Bước 2: Chạy** `node tests/run.mjs layout`. Phải hỏng vì chưa có module.
- [ ] **Bước 3: Viết `menu_layout.lua`** theo `build6.mjs` (`frame`, `grid`, phần `v.mods`): lề trên 20 (tablet 0), thanh dưới 80, khe 8, lát hẹp 94, phần đầu lát 66, ô thấp nhất 99 (tablet 132), khe lưới 8. Bảng Mods: ô 144×100, khe 6, lề trong 14, cách mép 16, chừa bên trái 100; 3 hàng trên điện thoại, 4 hàng trên tablet. Điện thoại: 3 cột, ô hẹp hơn 150 thì 2 cột. Bảng Background: cùng cỡ ô, khe và lề trong; ô đầu cách mép trái 28; đáy bảng là mép trên thanh dưới. Trên điện thoại, mọi thứ dịch vào theo `m.left` và `m.right`.
- [ ] **Bước 4: Viết `song_layout.lua`.** Điện thoại theo `details`, `head` của `build4.mjs` và `both` của `build5.mjs`; đường chia ở `716/1200` bề rộng. Tablet theo `fit` của `build6.mjs`; đường chia ở `0.5556` bề rộng. Hai chỗ phải co giãn theo số nút mod:
  - Hàng Mirror. Điện thoại: mỗi nút rộng bằng chữ cộng 28, hết chỗ thì xuống hàng thứ hai. Tablet: các nút rộng bằng nhau, hẹp hơn 110 đơn vị thì chia hai hàng. Có hàng thứ hai thì các hàng phía trên dời lên.
  - Nút cạnh Play. Điện thoại rộng 92 mỗi nút, Play rộng 214. Thiếu chỗ thì nút hẹp dần tới 60 (dưới 72 thì bỏ chữ, chỉ còn biểu tượng), rồi Play hẹp dần tới 150.
- [ ] **Bước 5: Chạy lại.** Mong đợi `test_layout: 8 passed`.
- [ ] **Bước 6: So với hình đã duyệt.** Viết `tests/draw.mjs` vẽ các hình chữ nhật này ra SVG cho 1200×540 và 1728×1296 rồi đặt cạnh `songs.png`, `menu.png`, `tablet-songs.png`, `tablet-menu-mods.png`. Sai quá 6 đơn vị thì sửa.
- [ ] **Bước 7: Commit** `feat: layouts of both screens`

---

### Việc 7: Khung mod: cài đặt, trí nhớ, canvas, bắt lỗi

**Files:**
- Create: `minimalists/init.lua`, `minimalists/game/stage.lua`, `minimalists/logic/memory.lua`, `minimalists/dev.lua`, `tests/fake.lua`
- Test: `tests/test_memory.lua`, `tests/test_stage.lua`

**Interfaces:**
- Consumes: `metrics`, `song_layout.inner`, `song_layout.blockers`.
- Produces: `memory.read(text) → mem`, `memory.write(mem) → text`, `mem = { chapter, sort, stars = {}, difficulty }`; `memory.enter(session, code)` (vào chapter khác thì xóa `session.view`); `session = { classic, broken = {}, preset, view = { code, filter, key, first, query } }`.
- Produces: `stage.open(name, like) → s` với `like` là `Transform` canvas gốc; `s.m`; `s.back` (canvas dưới, không nhận chạm: ảnh nền, ảnh của lát) và `s.root` (canvas trên: mọi thứ còn lại); `s:shape(parent, rect, colour)`, `s:words(parent, x, y, size, text, colour, align, room)`, `s:cover(parent, rect, id, level, sharp)`, `s:icon(parent, x, y, size, sprite, colour)`, `s:tap(shape, fn)`; `s:lay(real, rect)` đặt nút thật dưới `rect`; `s:holes()` dựng lại tấm chắn theo các nút đã `lay`, nằm dưới mọi hình khác của mod; `s:show(on)`; `s:close()` trả mọi nút thật về chỗ, xóa canvas.
- Produces: `guard(where, fn, ...)`: lỗi thì in dấu vết, đóng `stage` đang mở, `session.broken[where] = true`, `toast("Minimal menu hit a problem, showing the original screen")`.
- Produces: `dev.lua` nghe `on("minimalists", function(what, value))` với `what` là `dump`, `pick`, `open`, `filter`; in JSON ra nhật ký.

- [ ] **Bước 1: Viết `tests/fake.lua`:** bản giả của `CS`, `il2cpp`, `phigrospp`, `on`, `setting`, `toast`… đủ để chạy `game/` và `ui/` trên PC. Mọi vật thể có `transform`, `rect`, con và cha thật; ghi lại từng hình, chữ, nút đã tạo; `fake.touch(x, y)` chạm vào vật trên cùng tại điểm đó đúng luật của Unity (canvas cao hơn trước, trong một canvas thì vẽ sau trước, bỏ qua `raycastTarget = false`); `fake.step(seconds)` chạy `on("update")`; `fake.scene(name)` đổi màn; `fake.reload()` phát `unload` rồi hủy vật do mod tạo.
- [ ] **Bước 2: Viết test**

```lua
T.test("tệp nhớ hỏng hay thiếu thì về mặc định", function()
  for _, text in ipairs({ "", "{", "[]", '{"sort":"size","stars":5}' }) do
    T.eq(memory.read(text), { sort = "level", stars = {}, difficulty = "IN" })
  end
end)
T.test("ghi rồi đọc lại như cũ", function()
  local mem = { chapter = "c4", sort = "name", stars = { ["B.0"] = true }, difficulty = "AT" }
  T.eq(memory.read(memory.write(mem)), mem)
end)
T.test("chơi xong quay lại cùng chapter thì giữ bộ lọc, chapter khác thì bỏ", function()
  local session = { view = { code = "c4", filter = with({ nofc = true }), key = "A.0/IN", first = 6 } }
  memory.enter(session, "c4"); T.eq({ session.view.key, session.view.first }, { "A.0/IN", 6 })
  memory.enter(session, "c5"); T.eq({ session.view.code, session.view.key, session.view.filter.nofc }, { "c5", nil, nil })
end)
T.test("lỗ xuyên xuống nút thật, chỗ khác thì không", function()
  local real, other = fake.button(500, 400, 100, 60), fake.button(50, 50, 100, 60)
  local s = stage.open("t", fake.canvas); s:lay(real, { x = 900, y = 300, w = 220, h = 120 }); s:holes()
  fake.touch(1000, 360); T.eq(real.taps, 1)
  fake.touch(100, 80); T.eq(other.taps, 0)
end)
T.test("đóng hay nạp lại thì nút thật về đúng chỗ, còn sống", function()
  for _, leave in ipairs({ function(s) s:close() end, fake.reload }) do
    local real = fake.button(500, 400, 100, 60)
    local before = fake.place(real)
    local s = stage.open("t", fake.canvas); s:lay(real, { x = 900, y = 300, w = 220, h = 120 })
    leave(s)
    T.eq({ fake.place(real), real.alive }, { before, true })
  end
end)
T.test("nút thật chết giữa chừng thì bỏ qua", function()
  local real = fake.button(500, 400, 100, 60)
  local s = stage.open("t", fake.canvas); s:lay(real, { x = 900, y = 300, w = 220, h = 120 })
  fake.destroy(real); s:holes(); s:close()
end)
T.test("lỗi khi dựng thì màn gốc còn nguyên và báo một lần", function()
  local real = fake.button(500, 400, 100, 60)
  local before = fake.place(real)
  for _ = 1, 3 do guard("menu", function() local s = stage.open("t", fake.canvas); s:lay(real, { x = 0, y = 0, w = 200, h = 100 }); error("x") end) end
  T.eq({ fake.place(real), fake.canvases("minimalists"), #fake.toasts }, { before, 0, 1 })
end)
```

- [ ] **Bước 3: Chạy** `node tests/run.mjs memory` và `node tests/run.mjs stage`. Phải hỏng vì chưa có module.
- [ ] **Bước 4: Viết `memory.lua`, `stage.lua`, `init.lua`, `dev.lua`.**
  - `stage.open` tạo canvas tên `minimalists-<name>` như `mirror` trong `pages.lua`: chép `renderMode`, `worldCamera`, `planeDistance`, `sortingLayerID`; `sortingOrder` hơn canvas gốc 1 cho `s.back` và 3 cho `s.root`, chừa 2 cho nền động của Việc 12. `CanvasScaler` theo 1920×1080, `matchWidthOrHeight = 1`, và có `GraphicRaycaster`.
  - `lay` nhớ `anchoredPosition`, `sizeDelta`, `localScale` rồi đặt nút bằng `position` theo tọa độ thế giới, trùng với `song_layout.inner(rect)`. Phigros++ có thể xếp lại nút, nên mỗi khung hình đặt lại nếu lệch.
  - Hình vẽ trên lỗ để `raycastTarget = false`. `on("unload")` gọi `close`.
  - `init.lua`: tab "Minimal menu" với `setting("New menu", true)`, `setting("New song list", true)`, `setting("Size", "Auto", { "Auto", "S", "M", "L" })`. `on("scene")` và `on("load")` mở đúng màn khi được bật, không `broken`, không `classic`. Đổi một cài đặt thì màn dựng lại.
- [ ] **Bước 5: Chạy lại cả bộ** `node tests/run.mjs`. Mong đợi mọi tệp `passed`.
- [ ] **Bước 6: Commit** `feat: mod shell, memory and stage`

---

### Việc 8: Menu chính

**Files:**
- Create: `minimalists/game/chapters.lua`, `minimalists/ui/menu.lua`, `minimalists/ui/mods.lua`, `tools/tabs/init.lua`, `tools/tabs/mod.json`, `tools/checks/menu.lua`
- Modify: `minimalists/init.lua`; Test: `tests/test_menu.lua`

**Interfaces:**
- Consumes: `catalog`, `menu_layout`, `stage`, `memory`, `session`.
- Produces: `chapters.read() → list` (đầu vào của `catalog.group`); `chapters.open(code)`; `chapters.settings()` (gọi `selector:Setting()`); `chapters.tabs() → { { real, sprite, name } }` từ Settings trở ra; `chapters.canvas() → Transform`.
- Produces: `menu.open(app)`, `mods.open(app, s)`; `app = { session, mem, save(), guard }`.
- `session.preset = { filter, query, key }` là thứ màn chọn bài nhận khi mở.

- [ ] **Bước 1: Viết test** (chạy trên `fake`, với 5 nhóm và 6 tab mod). Các hàm phụ như `tapText`, `has`, `covered`, `panelOpen` viết trong tệp test, tìm vật theo chữ hoặc tên rồi chạm bằng `fake.touch`. Việc 10 và Việc 11 cũng vậy.

```lua
T.test("ba chạm: nhóm, chapter; đang mở sẵn thì một", function()
  tapText("Collab"); fake.step(0.4); tapText("Rizline"); T.eq(fake.loaded, { "riz" })
end)
T.test("mở lại ở đúng nhóm và chapter lần trước", function()
  local app = open({ mem = { chapter = "riz" } })
  T.eq({ openName(app), outlined(app) }, { "Collab", "Rizline" })
end)
T.test("chạm hai chapter liền nhau chỉ mở một", function()
  tapText("Legacy"); tapText("Chapter 4"); fake.step(1); T.eq(fake.loaded, { "legacy" })
end)
T.test("chạm nhóm khác khi đang chuyển động thì theo chạm sau", function()
  tapText("Collab"); fake.step(0.1); tapText("Artist"); fake.step(0.4); T.eq(openName(), "Artist")
end)
T.test("Starred mở All songs với bộ lọc sao", function()
  tapText("Library"); fake.step(0.4); tapText("Starred")
  T.eq({ fake.loaded, session.preset.filter.starred }, { { "AllSong" }, true })
end)
T.test("Full menu: màn gốc hiện lại, danh sách bài cũng gốc, có đường về", function()
  tapText("Full menu"); T.eq({ covered(), session.classic }, { false, true })
  tapText("New menu"); T.eq({ covered(), session.classic }, { true, false })
end)
T.test("bảng Mods: chạm ô chạy nút thật rồi đóng, chạm ngoài cũng đóng", function()
  tapText("Mods"); tapText("Rooms"); fake.step(0.1); T.eq({ tab("Rooms").taps, panelOpen() }, { 1, false })
  tapText("Mods"); fake.touch(40, 40); fake.step(0.1); T.eq(panelOpen(), false)
  tapText("Mods"); tapText("Mods"); fake.step(0.1); T.eq(panelOpen(), false)
end)
T.test("số nút 0, 1, 6, 10, 20: đủ ô, 0 thì không có nút Mods", function()
  for _, n in ipairs({ 0, 1, 6, 10, 20 }) do setTabs(n); T.eq({ has("Mods"), cells() }, { n > 0, n }) end
end)
T.test("mod nạp lại khi bảng đang mở: vẽ lại, không chạm nút chết", function()
  setTabs(6); tapText("Mods"); setTabs(5); fake.step(1); T.eq(cells(), 5); setTabs(0); fake.step(1); T.eq(panelOpen(), false)
end)
T.test("Back của Android đóng bảng Mods trước", function()
  tapText("Mods"); fake.key(27); fake.step(0.1); T.eq({ panelOpen(), covered() }, { false, true })
end)
```

- [ ] **Bước 2: Chạy** `node tests/run.mjs menu`. Phải hỏng vì chưa có module.
- [ ] **Bước 3: Viết `game/chapters.lua`** theo quyết định S2, S4, S5, S12. `tabs()` đọc lại mỗi giây khi menu mở; mod khác tạo nút trong `on("scene")` nên lần đọc đầu là khung hình sau đó.
- [ ] **Bước 4: Viết `ui/menu.lua`** theo `menu.png` và `tablet-menu-mods.png`. Ảnh nền là ảnh mờ của nhóm đang mở. Ảnh nền và ảnh của các lát nằm trong `s.back`, còn lại trong `s.root`. Chuyển nhóm dùng `ui.slide(start, 0.3)` và tính lại `menu_layout.strips` với bề rộng nội suy. Mở chapter: ghi `mem.chapter`, gọi `chapters.open`, bỏ qua mọi chạm sau đó. Chapter khóa: biểu tượng `lock`, chạm thì theo S5.
- [ ] **Bước 5: Viết `ui/mods.lua`** theo `menu-mods.png`. Ô có tên: biểu tượng 27, chữ 15. Ô không tên: chỉ biểu tượng, 40. Đóng bảng khi ngón tay (đọc bằng `touches()`) nhấc lên trong một ô, để nút thật nhận cú chạm trước.
- [ ] **Bước 6: Chạy lại cả bộ.** Mong đợi mọi tệp `passed`.
- [ ] **Bước 7: Kiểm trên máy.** `tools/tabs` tạo 0, 1, 6, 10 hoặc 20 nút thử (chọn trong Settings). Đẩy cả hai mod. Chạm từng nhóm và từng chapter; chạm từng nút mod ở mỗi số lượng; mở Settings rồi quay lại; mở Rooms, Fan charts, Editor, Ranking. Chụp màn hình đặt cạnh hình đã duyệt. Đạt khi không có dòng lỗi nào của mod trong nhật ký và mọi chapter đang mở khóa đều vào được.
- [ ] **Bước 8: Commit** `feat: strips menu and mods panel`

---

### Việc 9: Cầu nối với màn chọn bài gốc

**Files:**
- Create: `minimalists/game/songs.lua`, `tools/checks/play20.lua`
- Test: `tests/test_songs_bridge.lua`

**Interfaces:**
- Consumes: `charts.build`, `stage:lay`.
- Produces: `songs.ready() → boolean`; `songs.ids() → { mã bài của chapter đang mở }`; `songs.pick(key) → boolean`; `songs.current() → key|nil`; `songs.locked(key) → boolean`; `songs.star() → boolean|nil`; `songs.sleep(on)`; `songs.back()`; `songs.real() → { play, gear, star, switches = { { real, label, lit } }, sides = { { real, sprite, name } } }`; `songs.canvas() → Transform`.

- [ ] **Bước 1: Viết test**

```lua
T.test("chọn đúng chart dù hai bài trùng tên", function()
  T.eq({ songs.pick("D.0/IN"), songs.current() }, { true, "D.0/IN" })
end)
T.test("game xếp lại danh sách sau SetLevel thì vẫn đúng bài", function()
  fake.selector.resort = true
  for _, key in ipairs({ "B.0/AT", "A.0/EZ", "C.0/IN" }) do T.eq({ songs.pick(key), songs.current() }, { true, key }) end
end)
T.test("không tìm thấy thì giữ nguyên bài cũ và trả false", function()
  songs.pick("A.0/IN"); T.eq({ songs.pick("gone/IN"), songs.pick("A.0/AT"), songs.current() }, { false, false, "A.0/IN" })
end)
T.test("chữ của màn bắt đầu theo bài được chọn", function()
  songs.pick("B.0/IN"); T.eq({ fake.selector.songName.text, fake.selector.artist.text }, { "beta", "Alp" })
end)
T.test("nút thật: Mirror trước, rồi nút mod theo thứ tự", function()
  local r = songs.real(); local t = {} for i, s in ipairs(r.switches) do t[i] = s.label end
  T.eq({ t, r.sides[1].name, r.sides[2].name }, { { "Mirror", "Practice", "Modifiers" }, "Replays", "Autoplay" })
end)
```

- [ ] **Bước 2: Chạy** `node tests/run.mjs songs_bridge`. Phải hỏng vì chưa có module.
- [ ] **Bước 3: Viết `game/songs.lua`** theo quyết định S6 tới S9. `pick` luôn dò lại vị trí (gán `nowSong`, hỏi `phigrospp.selected()`), không nhớ vị trí cũ, vì `SetLevel` có thể xếp lại danh sách. Dò xong mà không khớp thì trả `nowSong`, `nowLevel` về như trước. `switches` lần theo chuỗi con của `mirrorTextSize`; `sides` là các con `phigrospp-` cạnh `startButton`, xếp từ Play sang trái; sáng hay tắt đọc từ màu `LeanPolygon`. `locked` là `not phigrospp.unlocked(id, difficulty)`; S7 báo không đổi theo thì `pick` tự đặt `selector.locked`.
- [ ] **Bước 4: Chạy lại cả bộ.** Mong đợi mọi tệp `passed`.
- [ ] **Bước 5: Viết `tools/checks/play20.lua`.** Chạy bằng `node tools/mod.mjs eval - < tools/checks/play20.lua` với quyền của Phigros++. Lấy ngẫu nhiên 20 chart đang mở khóa, mỗi độ khó EZ, HD, IN, AT năm chart. Với mỗi chart: `phigrospp.emit("minimalists", "pick", key)`, gọi `NormalStart`, chờ sự kiện `song`, so `playing().id` và `.difficulty`, `phigrospp.leave()`, chờ về `SongSelector`. In `PLAY <key> ok|SAI <nhận được>` và một dòng tổng.
- [ ] **Bước 6: Chạy trên máy**, trong All songs. Đạt khi tổng là `20/20`. iOS không có `eval` thì làm tay với danh sách 20 bài in ra từ `dev.lua`.
- [ ] **Bước 7: Commit** `feat: bridge to the game's song list`

---

### Việc 10: Màn chọn bài: danh sách, thước, bài đang chọn

**Files:**
- Create: `minimalists/ui/songs.lua`, `minimalists/ui/list.lua`
- Modify: `minimalists/init.lua`, `minimalists/dev.lua`; Test: `tests/test_songs.lua`

**Interfaces:**
- Consumes: `browse`, `charts`, `song_layout`, `songs`, `stage`, `memory`.
- Produces: `list.open(s, rects, { row = fn(slot, chart, on), tap = fn(index), scrolled = fn(first) }) → l`; `l:set(rows)`, `l:to(index, at)` (cuộn tới dòng, để nó ở vị trí `at` từ trên), `l:first() → index`.
- Produces: `ui_songs.open(app) → screen`; `screen.view = { filter, sort, difficulty, key, query, first }`; `screen.apply(change)` là đường **duy nhất** đổi `view`: tính lại dòng, thước, bài đang chọn rồi vẽ.

- [ ] **Bước 1: Viết test** (dữ liệu mẫu, thêm một bộ 300 bài × 4 độ khó)

```lua
T.test("1200 chart mà chỉ có vài dòng thật", function() T.ok(slots() <= 20 and shownRows()[1].key == rows()[1].key) end)
T.test("cuộn thì thước chạy theo, chạm thước thì danh sách nhảy", function()
  scrollTo(browse.stops(rows(), "level")[3].first); T.eq(stopNow(), 3)
  tapStop(1); T.eq({ firstRow(), stopNow() }, { 1, 1 })
end)
T.test("mức cuối cùng cũng lên được đầu danh sách", function() tapStop("last"); T.eq(stopNow(), "last") end)
T.test("chạm dòng thì chọn đúng chart trong game", function() tapRow("B.0/IN"); T.eq(songs.current(), "B.0/IN") end)
T.test("game từ chối bài thì trả về danh sách gốc", function()
  fake.selector.refuse = true; tapRow("B.0/IN"); T.eq({ covered(), #fake.toasts }, { false, 1 })
end)
T.test("bài khóa: Play không có lỗ, có biểu tượng khóa", function()
  fake.lock("B.0/IN"); tapRow("B.0/IN"); fake.touch(center("play")); T.eq({ fake.play.taps, has("lock") }, { 0, true })
end)
T.test("nút mod: chữ và sáng/tắt theo nút thật", function()
  tapText("Practice"); fake.step(0.1); T.eq({ real("Practice").taps, lit("Practice") }, { 1, true })
end)
T.test("mod khác thêm nút khi đang mở", function() fake.addSwitch("Offset"); fake.step(1); T.ok(has("Offset") and has("Practice")) end)
T.test("mở trang Replays thì nhường màn, đóng thì lấy lại", function()
  fake.paging = true; fake.step(0.1); T.eq({ covered(), fake.selector.enabled }, { false, false })
  fake.paging = false; fake.step(0.1); T.eq(covered(), true)
end)
T.test("chơi xong quay lại: lọc, xếp, chỗ cuộn, bài và thành tích mới", function()
  apply({ filter = with({ unplayed = true, difficulties = { IN = true } }) }); tapRow("D.0/IN")
  fake.scene("Level"); fake.record("D.0", "IN", 1000000, 100, true); fake.scene("SongSelector"); fake.step(0.5)
  T.eq({ view().filter.unplayed, best(), rowsHave("D.0/IN") }, { true, "1000000", false })
end)
T.test("sao đọc từ ngôi sao thật và được nhớ", function() fake.star(true); tapRow("B.0/IN"); fake.step(0.1); T.eq(mem.stars["B.0"], true) end)
T.test("Settings và Back", function()
  fake.touch(center("settings")); T.eq(fake.gear.taps, 1); tapText("Library"); T.eq(fake.backs, 1)
end)
```

- [ ] **Bước 2: Chạy** `node tests/run.mjs test_songs.lua`. Phải hỏng vì chưa có module.
- [ ] **Bước 3: Viết `ui/list.lua`.** Dùng `ui.list(parent, name, pos, size, width)`; số dòng thật bằng số dòng thấy được cộng 2, dòng trôi khỏi khung được dùng lại. Ảnh bìa: đổi `Code` của `AddressableImageLoader` bằng `CS.IdBuilder.BuildLowResImageId(id, level)`. Đệm cuối danh sách vừa đủ để mức cuối lên được đầu khung.
- [ ] **Bước 4: Viết `ui/songs.lua`** theo `songs.png` và `tablet-songs.png`.
  - Chỉ che màn gốc khi `songs.ready()`. `charts.build` báo `missing`, hoặc `catalog.classic(code)`, thì không mở.
  - `songs.sleep(true)` mỗi khung hình khi đang che, vì Phigros++ bật lại `selector` sau hộp thoại. `ui.paging()` thì ẩn canvas.
  - Nền là ảnh bìa mờ của bài đang chọn (`CS.IdBuilder.BuildBlurImageId`), sáng 40%, nằm trong `s.back`; trên nó, trong `s.root`, là một lớp `rgba(6,8,13,0.36)`.
  - Màu độ khó: EZ `#0a7d1d`, HD `#0067a3`, IN `#c51414`, AT `#4a4a4a`. Hạng φ `#f5f25b`, full combo `#8db8ff`, còn lại trắng.
  - Tên dài thì dùng cỡ chữ 0,84 (hơn 19 ký tự) hoặc 0,68 (hơn 28 ký tự), rồi mới cắt bằng "...".
  - Nút Back ghi tên nhóm của chapter. Random chọn trong `rows` hiện tại. RKS là `("%.3f"):format(rks())`.
  - Chơi xong quay lại: bài vừa chơi vẫn là bài đang chọn ở cột phải, dù thành tích mới làm nó không còn hợp bộ lọc. `browse.choose` chỉ chạy khi người chơi đổi `view`.
  - Filter và Search có chỗ trên màn nhưng Việc 11 mới nối.
- [ ] **Bước 5: Chạy lại cả bộ.** Mong đợi mọi tệp `passed`.
- [ ] **Bước 6: Kiểm trên máy.** Vào All songs và ba chapter khác: cuộn hết danh sách, chạm thước, đổi ba cách xếp, chọn bài và độ khó, bật Mirror, Practice, Modifiers, mở Replays rồi đóng, chơi một bài rồi quay lại, mở Settings rồi quay lại. Chạy lại `play20`. Đạt khi `20/20`, không có dòng lỗi nào của mod, và khung hình lâu nhất khi cuộn không quá 33 ms.
- [ ] **Bước 7: Commit** `feat: song list with the ruler`

---

### Việc 11: Bộ lọc, nhãn và Search

**Files:**
- Create: `minimalists/ui/filter.lua`, `tools/checks/filters.lua`
- Modify: `minimalists/ui/songs.lua`; Test: `tests/test_filter.lua`

**Interfaces:**
- Consumes: `browse.*`, `screen.apply`.
- Produces: `filter.open(app, screen)`, `filter.chips(app, screen)`, `filter.search(app, screen)`.

- [ ] **Bước 1: Viết test.** Mỗi test mở lại màn All songs với dữ liệu mẫu, bộ lọc trống; `inIN` là bộ lọc `with({ nofc = true, difficulties = { IN = true } })`.

```lua
T.test("bấm từng điều kiện thì danh sách đổi ngay", function()
  tapText("Filter"); tapText("No FC"); tapText("IN"); T.eq(shownKeys(), "B.0/IN D.0/IN C.0/IN E.0/IN")
end)
T.test("nút đóng: điện thoại đếm bài, tablet là Close", function()
  T.eq({ closeLabel(phone, inIN), closeLabel(tablet, inIN) }, { "Show 4", "Close" })
end)
T.test("nhãn có dấu × gỡ đúng một điều kiện, thiếu chỗ thì +N", function()
  apply({ filter = inIN }); tapChip("No FC"); T.eq({ view().filter.nofc, view().filter.difficulties.IN }, { false, true })
  apply({ filter = everything() }); T.ok(chipText():find("%+%d"))
end)
T.test("lọc hết thì có lời và nút xóa, xóa thì về đúng bài cũ", function()
  tapRow("B.0/AT"); apply({ filter = with({ lo = 1, hi = 10, difficulties = { AT = true } }) })
  T.ok(has("Nothing matches these filters.")); fake.touch(center("play")); T.eq(fake.play.taps, 0)
  tapText("Clear all"); T.eq(view().key, "B.0/AT")
end)
T.test("Raises RKS ghi cần bao nhiêu", function()
  apply({ filter = with({ raises = true }) }); T.eq(subtitle("B.0/IN"), "Needs 98.95%, now 98.50%"); T.eq(subtitle("D.0/IN"), "Needs 70.00%")
end)
T.test("tìm: hiện khi đóng bàn phím, × để thôi, trống thì không tìm", function()
  search("alp"); T.eq({ shownKeys(), header() }, { "A.0/IN B.0/IN", "2 songs for “alp”" }); tapText("2 songs for “alp”"); T.eq(view().query, nil)
  search("  "); T.eq(view().query, nil)
  search("zzz"); T.ok(has("No song or artist has that in its name."))
end)
T.test("bài ngoài chapter: sang All songs với bài đó", function()
  inChapter({ "A.0" }); search("beta"); tapRow("B.0/IN")
  T.eq({ fake.loaded, session.preset.key, session.preset.query }, { { "AllSong" }, "B.0/IN", "beta" })
end)
T.test("Back của Android: bảng lọc, rồi tìm, rồi mới rời màn", function()
  search("alp"); tapText("Filter"); fake.key(27); T.eq({ panelOpen(), view().query, fake.backs }, { false, "alp", 0 })
  fake.key(27); T.eq({ view().query, fake.backs }, { nil, 0 }); fake.key(27); T.eq(fake.backs, 1)
end)
```

- [ ] **Bước 2: Chạy** `node tests/run.mjs test_filter.lua`. Phải hỏng vì chưa có module.
- [ ] **Bước 3: Viết `ui/filter.lua`** theo `tablet-songs.png`, và phần điện thoại theo khối `panel` của `both` trong `build5.mjs`. Bảng trên điện thoại che cột phải, kể cả Play. Trên tablet Play vẫn bấm được. Các nhãn: Not played, No FC, Below V, Starred, Raises RKS. Số "Needs" làm tròn **lên** hai chữ số, để đạt đúng số đó là đủ.
- [ ] **Bước 4: Viết Search** bằng `ui.field` với `hint = "Song or artist"`, `done` cắt khoảng trắng hai đầu. Tìm trong `charts.build(songs(), records())` của cả game. Chọn bài ngoài chapter thì đặt `session.preset`, đặt `CS.GameInformation.nextScene` và `nowChapterCode` như `game.lua:118–126` rồi nạp lại `SongSelector`.
- [ ] **Bước 5: Chạy lại cả bộ.** Mong đợi mọi tệp `passed`.
- [ ] **Bước 6: Kiểm trên máy bằng cách tính khác.** `tools/checks/filters.lua` chạy qua `eval`, tính lại từng bộ lọc trực tiếp từ `songs()` và `records()` bằng vòng lặp riêng, không dùng code của mod, rồi so số chart và 5 chart đầu với `phigrospp.emit("minimalists", "filter", …)`. Đạt khi 12 bộ lọc (5 điều kiện, 4 độ khó, 2 khoảng cấp độ, 1 bộ kết hợp) đều `ok`.
- [ ] **Bước 7: Commit** `feat: filters and search`

---

### Việc 12: Nền động và bảng Background

**Files:**
- Create: `minimalists/game/backdrop.lua`, `minimalists/ui/background.lua`
- Modify: `minimalists/init.lua`, `minimalists/ui/menu.lua`, `minimalists/ui/songs.lua`, `tests/fake.lua` (ba vật nền, `ConditionalObject`); Test: `tests/test_background.lua`

**Interfaces:**
- Consumes: `stage` (`s.back`, `s.root`), `menu_layout.skies`, `menu_layout.dock`.
- Produces: `backdrop.KINDS = { "Same as game", "Lights", "Grid", "Special grid", "None" }`; `backdrop.available() → { tên }` (luôn có Same as game và None); `backdrop.shown() → "Lights"|"Grid"|"Special grid"|nil` (nền gốc đang bật); `backdrop.show(s, choice) → tên thật sự hiện | nil`; `backdrop.close()`.
- Produces: `background.open(app, s)`; `app.sky` là hàm trả về từ `setting("Background", "Same as game", { …KINDS, tab = "Minimal menu" })`. Gọi `app.sky()` để đọc, `app.sky(choice)` để đổi, nên bảng và Settings luôn khớp nhau.

- [ ] **Bước 1: Viết test**

```lua
T.test("Same as game theo nền gốc đang bật", function()
  for _, k in ipairs({ "Lights", "Grid", "Special grid" }) do
    fake.scene("SongSelector", { sky = k }); T.eq(backdrop.show(stage.open("t", fake.canvas), "Same as game"), k)
  end
end)
T.test("chọn trong bảng: đổi ngay, bảng còn mở, Settings và màn kia cùng theo", function()
  tapText("Background"); tapText("Grid"); fake.step(0.1)
  T.eq({ sky(), skiesOpen(), app.sky() }, { "Grid", true, "Grid" })
  tapText("Legacy"); fake.scene("SongSelector"); fake.step(0.5); T.eq(sky(), "Grid")
end)
T.test("đổi trong Settings thì ô có viền đổi theo", function()
  app.sky("None"); tapText("Background"); T.eq({ outlinedSky(), sky() }, { "None", nil })
end)
T.test("nền gốc không bị đụng tới, bản sao mất khi đóng hoặc nạp lại", function()
  local before = fake.skies()
  for _, leave in ipairs({ function(s) s:close() end, fake.reload }) do
    local s = stage.open("t", fake.canvas); backdrop.show(s, "Grid"); leave(s)
    T.eq({ fake.skies(), fake.copies() }, { before, 0 })
  end
end)
T.test("bản sao không tự tắt vì điều kiện của game", function()
  fake.scene("ChapterSelector", { sky = "Lights" }); tapText("Background"); tapText("Grid"); fake.step(1); T.eq(sky(), "Grid")
end)
T.test("Special grid ở menu: chưa vào danh sách bài thì hiện Grid, vào rồi thì có", function()
  app.sky("Special grid"); fake.scene("ChapterSelector"); T.eq(sky(), "Grid")
  fake.scene("SongSelector"); T.eq(sky(), "Special grid"); fake.scene("ChapterSelector"); T.eq(sky(), "Special grid")
end)
T.test("máy thiếu một loại thì ẩn ô, lựa chọn cũ về Same as game", function()
  fake.without("specialTriGrid"); app.sky("Special grid"); tapText("Background"); T.eq({ #skyCells(), outlinedSky() }, { 4, "Same as game" })
end)
T.test("Background và Mods không mở cùng lúc; Back đóng bảng trước", function()
  tapText("Background"); tapText("Mods"); T.eq({ skiesOpen(), panelOpen() }, { false, true })
  tapText("Background"); fake.key(27); fake.step(0.1); T.eq({ skiesOpen(), panelOpen(), covered() }, { false, false, true })
end)
T.test("nền hỏng thì chỉ mất nền, màn vẫn chạy", function()
  fake.breakSky = true; app.sky("Grid"); fake.step(0.1); T.eq({ covered(), sky() }, { true, nil })
end)
```

- [ ] **Bước 2: Chạy** `node tests/run.mjs background`. Phải hỏng vì chưa có module.
- [ ] **Bước 3: Viết `game/backdrop.lua`** theo quyết định S13 tới S16. Vật gốc: `Particle System` (Lights) và `TriGrid` (Grid) của màn đang mở, `selector.specialTriGrid` (Special grid). `shown` trả Special grid khi hình đó đang bật và `color.a` trên 0,5, không thì vật nào trong hai vật kia đang bật. Đổi nền chỉ thay bản sao, không dựng lại màn. Bản sao giữ nguyên material và chuyển động, bỏ `ConditionalObject`, phủ kín màn, không nhận chạm, nằm trên ảnh của lát và dưới `s.root`. Bản sao Special grid giữ lại giữa hai màn bằng `DontDestroyOnLoad`; mọi bản sao bị hủy khi `on("unload")`. Lỗi ở đây chỉ in ra nhật ký và bỏ nền, không gọi `guard`. Đang ở màn chơi thì không có bản sao nào chạy.
- [ ] **Bước 4: Chỉ khi S13 hoặc S14 báo loại nào không sao chép được**, tự vẽ loại đó theo `paint` và `net` của `build6.mjs`: Lights là 10 `Image` dùng một hình tròn từ `phigrospp.raster`, dời chỗ trong `on("update")`; Grid là hai tấm lưới vẽ sẵn, tấm sáng đổi dần độ mờ trong 7 giây. Special grid thì ẩn ô.
- [ ] **Bước 5: Viết `ui/background.lua`** theo `background.png` và `tablet-background.png`. Ô có hình nhỏ của nền và tên, ô đang chọn viền trắng 3 đơn vị. Hình nhỏ vẽ sẵn bằng `phigrospp.raster`, không chạy động. Nút Background có gạch chân khi bảng mở. Thanh dưới có lớp nền `rgba(6,8,13,0.5)` để chữ không lẫn với lưới.
- [ ] **Bước 6: Chạy lại cả bộ.** Mong đợi mọi tệp `passed`.
- [ ] **Bước 7: Kiểm trên máy.** Chọn lần lượt năm ô ở menu, mỗi ô vào một chapter rồi quay lại; đổi nền trong Settings; tắt mở game; đặt Same as game cạnh ảnh chụp màn gốc. Cuộn All songs với từng nền: khung hình lâu nhất không quá 33 ms. Chữ trên thanh dưới, thước và danh sách vẫn đọc rõ với cả ba nền.
- [ ] **Bước 8: Commit** `feat: moving backdrops and their picker`

---

### Việc 13: Soát lại và nghiệm thu bản alpha

**Files:**
- Create: `minimalists/README.md` (cài, tắt, giới hạn đã biết), `docs/superpowers/plans/2026-12-31-minimal-menu-alpha-check.md`
- Modify: tệp nào việc soát tìm ra lỗi

- [ ] **Bước 1: Soát toàn bộ code một lượt** bằng `superpowers:requesting-code-review`, đối chiếu bản mô tả, Global Constraints và Review Focus. Mỗi lỗi sửa kèm một test hỏng trước.
- [ ] **Bước 2: Chạy đủ mục 10 của bản mô tả trên máy** và ghi từng dòng vào tệp nghiệm thu:

| | Phép kiểm | Đạt khi |
|---|---|---|
| 1 | Vào từng chapter đang mở khóa từ cả năm nhóm | vào hết |
| 2 | `play20` | `20/20` |
| 3 | Nút mod ở cả hai màn; bảng Mods với 0, 1, 6, 10, 20 nút | nút nào cũng chạy |
| 4 | Settings từ cả hai màn | quay về đúng chỗ |
| 5 | `filters` | 12 `ok` |
| 6 | Tắt mod trong Phigros++, chụp hai màn, so với ảnh chụp trước khi cài | giống hệt |
| 7 | Chơi liền 30 phút, đọc nhật ký | không có dòng lỗi của mod |
| 8 | Tên máy, bản game, bản Phigros++ | ít nhất một điện thoại |
| 9 | Năm ô Background ở cả hai màn, rồi tắt mở game | đúng nền, còn nguyên; Same as game giống màn gốc |

- [ ] **Bước 3: Thử hỏng có chủ ý.** Trong `dev.lua`, lệnh `break` ném lỗi khi dựng từng màn. Đạt khi màn gốc hiện lại, có một dòng báo, và chơi tiếp được.
- [ ] **Bước 4: Viết README** với các giới hạn: sao cũ phải chọn bài một lần mới vào Starred; Fan charts dùng danh sách gốc; Raises RKS chưa tính 3 bài 100%; Chapter 8 dùng màn riêng của game; Special grid chỉ có ở menu sau khi đã vào danh sách bài một lần.
- [ ] **Bước 5: Commit** `docs: alpha check and readme`

## Cần từ chủ dự án

| Thứ | Cần ở | Ghi chú |
|---|---|---|
| Cho tải `wasmoon` 1.16.0 và gói phụ `@types/emscripten` 1.39.10 từ npm | Việc 2 | khoảng 0,5 MB, chỉ nằm trong `tests/`, không vào mod |
| Cho tải `mod.mjs` từ repo Phigros++ | Việc 1 | 7 KB |
| Máy để thử: tên máy, bản Phigros, bản Phigros++ | Việc 1 | Android thì cần bật gỡ lỗi USB |
| Cho tải Android platform-tools của Google (adb) | Việc 1, chỉ khi máy là Android | khoảng 8 MB |
| Cho tạo git trong thư mục dự án | các bước Commit | chỉ ở máy, không đẩy đi đâu |
