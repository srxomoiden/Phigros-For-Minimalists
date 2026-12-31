-- what the game and Phigros++ would give, small enough to work out by hand
return {
  -- every chapter read on a device (probe S4 of the plan). until there's one, the codes known from Phigros++ itself
  chapters = { { code = "AllSong" }, { code = "Single" }, { code = "FanCharts" } },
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
}
