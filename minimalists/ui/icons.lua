-- the icons Phigros++ hasn't got, drawn like its own ones (Lucide's)
local function svg(d) return ('<path d="%s"/>'):format(d) end

return {
  back = "chevron-left", search = "search", x = "x", lock = "lock", star = "star",
  gear = svg("M12.22 2h-.44a2 2 0 0 0-2 2v.18a2 2 0 0 1-1 1.73l-.43.25a2 2 0 0 1-2 0l-.15-.08a2 2 0 0 0-2.73.73l-.22.38a2 2 0 0 0 .73 2.73l.15.1a2 2 0 0 1 1 1.72v.51a2 2 0 0 1-1 1.74l-.15.09a2 2 0 0 0-.73 2.73l.22.38a2 2 0 0 0 2.73.73l.15-.08a2 2 0 0 1 2 0l.43.25a2 2 0 0 1 1 1.73V20a2 2 0 0 0 2 2h.44a2 2 0 0 0 2-2v-.18a2 2 0 0 1 1-1.73l.43-.25a2 2 0 0 1 2 0l.15.08a2 2 0 0 0 2.73-.73l.22-.39a2 2 0 0 0-.73-2.73l-.15-.08a2 2 0 0 1-1-1.74v-.5a2 2 0 0 1 1-1.74l.15-.09a2 2 0 0 0 .73-2.73l-.22-.38a2 2 0 0 0-2.73-.73l-.15.08a2 2 0 0 1-2 0l-.43-.25a2 2 0 0 1-1-1.73V4a2 2 0 0 0-2-2z M12 9a3 3 0 1 0 0 6a3 3 0 0 0 0-6"),
  grid = svg("M4 4h6v6H4z M14 4h6v6h-6z M4 14h6v6H4z M14 14h6v6h-6z"),
  random = svg("M3 7h3.5c5 0 6 10 11 10H21 M3 17h3.5c1.6 0 2.8-1 3.8-2.4 M13.4 9.4C14.4 8 15.6 7 17.5 7H21 M18 4l3 3-3 3 M18 14l3 3-3 3"),
  filter = svg("M4 6h16 M7 12h10 M10 18h4"),
  sort = svg("M7 4v16 M3.5 16.5L7 20l3.5-3.5 M17 20V4 M13.5 7.5L17 4l3.5 3.5"),
}
