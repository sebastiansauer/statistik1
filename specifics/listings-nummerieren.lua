-- Nummeriert jede angezeigte Code-Zelle als Listing, auch ohne lst-label.
-- In _quarto.yml dreimal eingebunden (jede Funktion greift nur in ihrem
-- Durchlauf, in den anderen findet sie nichts zu tun):
--   at: pre-ast     -> Code-Zellen ohne ID bekommen eine automatische lst-ID
--                      und eine Platzhalter-Beschriftung (Quarto braucht eine).
--   at: post-ast    -> Platzhalter wieder entfernen, damit nur "Listing 3.4"
--                      (ohne ":") erscheint.
--   at: post-render -> HTML: fertige Beschriftung "Listing 3.4: Titel" in
--                      drei Spans zerlegen (.lst-wort, .lst-nr, .lst-titel),
--                      die specifics/layout.css untereinander setzt.
local n = 0
local stem = "doc"
if quarto and quarto.doc and quarto.doc.input_file then
  stem = quarto.doc.input_file:match("([^/\\]+)%.%w+$") or stem
  stem = stem:gsub("[^%w%-]", "-")
end

local PLATZHALTER = "lst-ohne-titel"

-- "Listing", nbsp, "3.4" [, ":", Space, Titel ...] -> drei Spans
local function zerlege_beschriftung(inl)
  if #inl < 3 or inl[1].t ~= "Str" or inl[2].t ~= "Str" or inl[2].text ~= "\u{00A0}"
      or inl[3].t ~= "Str" then
    return nil
  end
  local neu = pandoc.Inlines({
    pandoc.Span({ inl[1] }, pandoc.Attr("", { "lst-wort" })),
    pandoc.Space(),
    pandoc.Span({ inl[3] }, pandoc.Attr("", { "lst-nr" })),
  })
  local i = 4
  if inl[i] and inl[i].t == "Str" and inl[i].text == ":" then i = i + 1 end
  if inl[i] and inl[i].t == "Space" then i = i + 1 end
  if inl[i] then
    local titel = pandoc.Inlines({})
    for j = i, #inl do titel:insert(inl[j]) end
    neu:insert(pandoc.Space())
    neu:insert(pandoc.Span(titel, pandoc.Attr("", { "lst-titel" })))
  end
  return neu
end

local function formatiere_listing(el)
  return el:walk({
    Div = function(d)
      local c = d.content
      for k = 1, #c - 1 do
        if c[k].t == "RawBlock" and c[k].text:match("^<figcaption")
            and c[k + 1].t == "Plain" then
          local neu = zerlege_beschriftung(c[k + 1].content)
          if neu then
            c[k + 1] = pandoc.Plain(neu)
            d.content = c
            return d
          end
        end
      end
    end
  })
end

function Div(el)
  -- post-render: gerendertes Listing (HTML)
  if el.classes:includes("listing") and quarto.doc.is_format("html") then
    return formatiere_listing(el)
  end
  -- pre-ast: Code-Zelle ohne lst-label
  if not el.classes:includes("cell") then return nil end
  local changed = false
  for i, b in ipairs(el.content) do
    if b.t == "CodeBlock" and b.classes:includes("cell-code")
        and b.identifier == "" and not b.classes:includes("nolst") then
      n = n + 1
      b.identifier = "lst-auto-" .. stem .. "-" .. n
      b.attributes["lst-cap"] = "[\u{00A0}]{." .. PLATZHALTER .. "}"
      el.content[i] = b
      changed = true
    end
  end
  if changed then return el end
end

-- post-ast: Platzhalter-Beschriftung leeren
function FloatRefTarget(float)
  if float.type ~= "Listing" or float.caption_long == nil then return nil end
  local inl = float.caption_long.content
  if #inl == 1 and inl[1].t == "Span" and inl[1].classes:includes(PLATZHALTER) then
    float.caption_long.content = pandoc.Inlines({})
    return float
  end
end
