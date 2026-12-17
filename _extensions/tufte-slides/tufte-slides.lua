--- tufte-slides.lua
---
--- Divides every slide (level-2 heading) into a main column and a margin.
---   [text]{.note}                     numbered note in the margin
---   [text]{.note .unnumbered}         the same, without a number
---   ::: {.note}                       any block in the margin: figures, tables, text
---   ::: {.wideblock}                  text column and margin together
---   ::: {.notes}                      speaker notes; running text in the handout
---   ::: {.handout-only} {.slides-only}
---   [@key]                            the reference goes in the margin
--- The same structure is written for Typst and for reveal.js.

local str = pandoc.utils.stringify
local wants_refs = false
local typst = quarto.doc.is_format("typst")
local reveal = quarto.doc.is_format("revealjs")
local handout = false
local counter = 0
local references = {}   -- key -> formatted reference
local in_margin = true  -- citation-location: margin (default) | document

local function raw(s) return pandoc.RawBlock("typst", s) end
local function rawi(s) return pandoc.RawInline("typst", s) end

-- numbered or not, with the number repeated in front of the note
local function margin_note(inlines, unnumbered)
  if unnumbered then return nil, pandoc.Para(inlines) end
  counter = counter + 1
  local n = pandoc.Superscript(tostring(counter))
  local p = pandoc.Inlines({ n, pandoc.Space() }); p:extend(inlines)
  return n, pandoc.Para(p)
end

local function wrap(class, blocks)
  if reveal then return pandoc.Div(blocks, pandoc.Attr("", { class })) end
  local t = pandoc.Blocks({ raw("#ts-" .. class .. "[") })
  t:extend(blocks); t:insert(raw("]"))
  return pandoc.Div(t)
end

-- one row: main column on the left, its notes on the right
local function row(main, margin)
  if #main == 0 and #margin == 0 then return nil end
  if reveal then
    return pandoc.Div({
      pandoc.Div(main, pandoc.Attr("", { "ts-main" })),
      pandoc.Div(margin, pandoc.Attr("", { "ts-margin" })),
    }, pandoc.Attr("", { "ts-row" }))
  end
  local t = pandoc.Blocks({ raw("#ts-row[") })
  t:extend(main); t:insert(raw("][")); t:extend(margin); t:insert(raw("]"))
  return pandoc.Div(t)
end

local function layout(blocks, title)
  -- each reference appears once per slide
  local cited = {}
  local function cites(b, target)
    return b:walk({
      Cite = function(c)
        if in_margin then
          for _, k in ipairs(c.citations) do
            if references[k.id] and not cited[k.id] then
              cited[k.id] = true
              target:insert(pandoc.Para(references[k.id]))
            end
          end
        end
        return c.content
      end
    })
  end
  local out, main, margin = pandoc.Blocks({}), pandoc.Blocks({}), pandoc.Blocks({})
  if title then title.content = cites(pandoc.Blocks({ pandoc.Plain(title.content) }), margin)[1].content end
  local paused = 0      -- number of  . . .  so far (only in HTML)
  local function add(blocks)
    if paused > 0 then blocks = { pandoc.Div(blocks, pandoc.Attr("", { "fragment" }, { ["data-fragment-index"] = tostring(paused) })) } end
    main:extend(blocks)
  end
  local function flush()
    local r = row(main, margin)
    if r then out:insert(r) end
    main, margin = pandoc.Blocks({}), pandoc.Blocks({})
  end
  for _, b in ipairs(blocks) do
    local c = b.t == "Div" and b.classes or pandoc.List({})
    if b.t == "Para" and str(b) == ". . ." then
      if reveal then paused = paused + 1 end
    elseif c:includes("notes") then
      if handout then main:extend(b.content) elseif reveal then flush(); out:insert(b) end
    elseif c:includes("handout-only") then
      if handout then main:extend(b.content) end
    elseif c:includes("slides-only") then
      if not handout then add(b.content) end
    elseif c:includes("note") then
      local refs = pandoc.Blocks({})
      margin:extend(cites(pandoc.Blocks(b.content), refs)); margin:extend(refs)
    elseif c:includes("wideblock") then
      flush()
      local w = wrap("wide", cites(pandoc.Blocks(b.content), margin))
      if paused > 0 then w.classes:insert("fragment"); w.attributes["data-fragment-index"] = tostring(paused) end
      out:insert(w)
    else
      b = cites(pandoc.Blocks({ b }), margin):walk({
        Span = function(s)
          if not s.classes:includes("note") then return nil end
          local n, p = margin_note(s.content, s.classes:includes("unnumbered"))
          margin:insert(p)
          return n or {}
        end
      })
      add(b)
    end
  end
  flush()
  return out
end

-- Citations are resolved here, in the same way for both formats.
local function resolve(doc)
  if not doc.meta.bibliography then return doc end
  in_margin = not (doc.meta["citation-location"] and str(doc.meta["citation-location"]) == "document")
  doc.meta["link-citations"] = false
  doc = pandoc.utils.citeproc(doc)
  doc:walk({
    Div = function(d)
      local key = d.identifier:match("^ref%-(.+)$")
      if key and d.content[1] then references[key] = d.content[1].content end
    end
  })
  -- the full list is shown only where the document has a  ::: {#refs}
  if not wants_refs then
    for i = #doc.blocks, 1, -1 do
      local b = doc.blocks[i]
      if b.t == "Div" and b.identifier == "refs" then doc.blocks:remove(i) end
    end
  end
  doc.meta.bibliography = nil
  doc.meta["suppress-bibliography"] = true
  return doc
end

-- paper-color and note-size (pixels on a 1280 x 720 slide); Typst reads them in the template
local function options(meta)
  if not reveal then return end
  local css = ""
  if meta["paper-color"] then css = css .. "--ts-paper:" .. str(meta["paper-color"]) .. ";" end
  if meta["note-size"] then css = css .. "--ts-note:" .. str(meta["note-size"]) .. "px;" end
  if css ~= "" then quarto.doc.include_text("in-header", "<style>:root{" .. css .. "}</style>") end
end

function Pandoc(doc)
  if not typst and not reveal then return nil end
  doc:walk({ Div = function(d) if d.identifier == "refs" then wants_refs = true end end })
  options(doc.meta)
  doc = resolve(doc)
  handout = typst and doc.meta.handout ~= nil and str(doc.meta.handout) == "true"
  if reveal then
    quarto.doc.add_html_dependency({
      name = "et-book", version = "1.0", stylesheets = { "et-book.css" },
      resources = {
        { name = "roman.woff", path = "fonts/et-book-roman-old-style-figures.woff" },
        { name = "italic.woff", path = "fonts/et-book-display-italic-old-style-figures.woff" },
        { name = "bold.woff", path = "fonts/et-book-semi-bold-old-style-figures.woff" },
      }
    })
  end
  local out, body, head = pandoc.Blocks({}), pandoc.Blocks({}), nil
  local function close()
    if head then
      if typst then
        local slide = layout(body, head)
        out:insert(raw("#ts-slide[")); out:insert(pandoc.Plain(head.content))
        out:insert(raw("][")); out:extend(slide); out:insert(raw("]"))
      else
        local slide = layout(body, head)
        out:insert(head); out:extend(slide)
      end
    else
      out:extend(layout(body))
    end
    body, head = pandoc.Blocks({}), nil
  end
  for _, b in ipairs(doc.blocks) do
    if b.t == "Header" and b.level <= 2 then
      close()
      if b.level == 1 and typst then
        out:insert(raw("#ts-section[")); out:insert(pandoc.Plain(b.content)); out:insert(raw("]"))
      elseif b.level == 1 then out:insert(b)
      else head = b end
    else body:insert(b) end
  end
  close()
  doc.blocks = out
  return doc
end
