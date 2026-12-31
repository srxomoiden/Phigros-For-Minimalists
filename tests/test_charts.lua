local charts = require("logic.charts")
local fixtures = require("fixtures")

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

