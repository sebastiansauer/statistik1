-- Kennzeichnet Überschriften mit dem Attribut {.zentral} durch ein Badge
-- "zentral" hinter dem Titel (HTML, RevealJS, LaTeX/PDF).
--
-- Verwendung im Kapitel:   ## Bayes-Theorem {.zentral}
-- Die Bedeutung ("zentral" = sicher beherrschen) steht in 0100-orga.qmd.
-- Aussehen: HTML/Folien über CSS (.zentral-badge in specifics/styles.css bzw.
-- slides/statistik1.scss), PDF über \zentralbadge (specifics/style.tex).

local text = "zentral"
local tooltip = "Zentrales Thema dieses Kapitels"

function Header(el)
  if not el.classes:includes("zentral") then
    return nil
  end

  if FORMAT:match("latex") or FORMAT:match("pdf") then
    -- \texorpdfstring: im PDF-Lesezeichen entfällt das Badge
    el.content:insert(pandoc.Space())
    el.content:insert(pandoc.RawInline("latex",
      "\\texorpdfstring{\\zentralbadge}{}"))
  elseif FORMAT:match("html") or FORMAT:match("revealjs") then
    el.content:insert(pandoc.Space())
    el.content:insert(pandoc.Span(text, pandoc.Attr("", {"zentral-badge"},
      {{"title", tooltip}})))
  end
  return el
end
