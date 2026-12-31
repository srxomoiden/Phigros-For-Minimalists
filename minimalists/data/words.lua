-- what in a chapter's code or titles tells its group, for the codes that aren't in chapters.lua. the first that's found
-- counts, as patterns of lower case text
return {
  { "Side story", { "side%s*story", "^ss%d", "extra%s*story" } },
  { "Collab", { "collab", "rizline", "vivid", "stasis", "muse%s*dash", "kalpa", "lanota", "arcaea", "orzmic", "cytus",
    "dynamix", "rotaeno", "paradigm", "tone%s*sphere", "chunithm", "maimai", "groove%s*coaster", "wacca", "takumi",
    "notanote", "milthm", "get%s*over%s*it" } },
  { "Artist", { "hyun", "waveat", "artist", "composer", "cranky", "good%s*world" } },
  { "Main story", { "^chapter", "chapter%s*%d", "legacy", "^c%d", "main%s*story", "prologue" } },
}
