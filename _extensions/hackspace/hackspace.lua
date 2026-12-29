-- hackspace.lua: the kit's pieces, written once in Markdown, rendered natively
-- in each format. Typst gets calls into hackspace.typ; HTML and reveal.js keep
-- classes that hackspace.scss styles; PowerPoint gets plain text.
--
--   [Done]{.status .done}            done | active | open | waiting | blocked | overdue
--   [Red]{.tag .red}                 any label in red | blue | gold | green
--   [Wood shop]{.tape}               label-maker tape
--   []{.kind .wood}                  a tool-kind mark: wood | code | elec | craft
--   ::: {.panel title="Saturdays" kind="wood"} ... :::
--   ::: panels                       panels side by side (use this, not layout-ncol:
--   ::: {.panel ...} ... :::          PowerPoint has no renderer for Quarto's layouts)
--   :::
--   ::: stats                        a row of identical headline figures
--   ::: {.stat value="84" caption="Members" note="6 joined" kind="wood"}
--   :::
--   :::
--   ::: key-dates                    a row of dated cards, from a definition list
--   Sat Jan 10
--   : Laser induction.
--   :::
--
-- Unknown words fail the render: a typo should not quietly print the wrong color.

-- The words match `statuses` in hackspace.typ (tests/check.sh compares them).
local STATUSES = { done = "Done", active = "In progress", open = "Open", waiting = "Waiting", blocked = "Blocked", overdue = "Overdue" }
local COLORS = { red = true, blue = true, gold = true, green = true }
local KINDS = { wood = true, code = true, elec = true, craft = true }
local KIND_NAMES = { wood = "Wood and metal", code = "Code", elec = "Electronics", craft = "Craft and fibre" }

local function is_typst() return quarto.doc.is_format("typst") end
local function is_html() return quarto.doc.is_format("html") end -- includes revealjs

-- Quarto logs a Lua error() and carries on rendering, so a typo would still
-- produce a document. Log it and stop instead.
local function fail(msg)
  quarto.log.error("hackspace: " .. msg)
  os.exit(1)
end

local function pick(classes, vocab, what)
  local found
  for _, c in ipairs(classes) do
    if vocab[c] then
      if found then fail(what .. " has two values: " .. found .. " and " .. c) end
      found = c
    end
  end
  return found
end

-- Typst markup for inline content, and a Typst string literal for plain text.
local function typst_inlines(inlines)
  local s = pandoc.write(pandoc.Pandoc({ pandoc.Plain(inlines) }), "typst")
  return "[" .. s:gsub("%s+$", "") .. "]"
end
local function typst_str(text)
  return '"' .. text:gsub("\\", "\\\\"):gsub('"', '\\"') .. '"'
end
local function typst_text(text)
  return typst_inlines(pandoc.Inlines(text or ""))
end

local function check_kind(kind, where)
  if kind ~= nil and kind ~= "" and not KINDS[kind] then
    fail(where .. ": unknown kind '" .. kind .. "'; use wood, code, elec or craft")
  end
  if kind == "" then return nil end
  return kind
end

function Span(el)
  local cls = el.classes
  if cls:includes("status") then
    local kind = pick(cls, STATUSES, "status")
    if not kind then fail("[" .. pandoc.utils.stringify(el) .. "]{.status} needs one of done, active, open, waiting, blocked, overdue") end
    if is_typst() then
      local label = #el.content > 0 and (", label: " .. typst_inlines(el.content)) or ""
      return pandoc.RawInline("typst", "#status(" .. typst_str(kind) .. label .. ")")
    end
    -- Elsewhere the word is text, so PowerPoint and screen readers get it too.
    if #el.content == 0 then el.content = pandoc.Inlines(STATUSES[kind]) end
    if is_html() then return el end
    return el.content
  elseif cls:includes("tag") then
    local color = pick(cls, COLORS, "tag")
    if not color then fail("[" .. pandoc.utils.stringify(el) .. "]{.tag} needs one of red, blue, gold, green") end
    if is_typst() then
      return pandoc.RawInline("typst", "#tag(" .. typst_inlines(el.content) .. ", " .. typst_str(color) .. ")")
    end
    if is_html() then return nil end
    return el.content
  elseif cls:includes("tape") then
    if is_typst() then return pandoc.RawInline("typst", "#tape(" .. typst_inlines(el.content) .. ")") end
    if is_html() then return nil end
    return el.content
  elseif cls:includes("kind") then
    local kind = pick(cls, KINDS, "kind")
    if not kind then fail("[]{.kind} needs one of wood, code, elec, craft") end
    if is_typst() then return pandoc.RawInline("typst", "#kind-mark(" .. typst_str(kind) .. ")") end
    if is_html() then
      el.attributes["role"] = "img"
      el.attributes["aria-label"] = KIND_NAMES[kind]
      return el
    end
    return pandoc.Str("")
  end
  return nil
end

local function stat_parts(el)
  local a = el.attributes
  if not a.value or not a.caption then fail("a .stat needs value= and caption=") end
  return a.value, a.caption, a.note, check_kind(a.kind, ".stat")
end

local function stat_typst(el)
  local value, caption, note, kind = stat_parts(el)
  local s = "stat(" .. typst_str(value) .. ", " .. typst_text(caption)
  if note then s = s .. ", note: " .. typst_text(note) end
  if kind then s = s .. ", kind: " .. typst_str(kind) end
  return s .. ")"
end

local function stat_html(el)
  local value, caption, note, kind = stat_parts(el)
  local inner = {
    pandoc.Span(pandoc.Inlines(value), pandoc.Attr("", { "value" })),
    pandoc.Span(pandoc.Inlines(caption), pandoc.Attr("", { "caption" })),
  }
  if note then table.insert(inner, pandoc.Span(pandoc.Inlines(note), pandoc.Attr("", { "note" }))) end
  local classes = { "stat" }
  if kind then table.insert(classes, kind) end
  return pandoc.Div({ pandoc.Plain(inner) }, pandoc.Attr("", classes))
end

local function stat_plain(el)
  local value, caption, note = stat_parts(el)
  local text = value .. "  " .. caption .. (note and (" (" .. note .. ")") or "")
  return pandoc.Para(pandoc.Inlines(text))
end

local function dates_of(el)
  local items = {}
  for _, b in ipairs(el.content) do
    if b.t == "DefinitionList" then
      for _, item in ipairs(b.content) do
        table.insert(items, { item[1], item[2][1] or {} })
      end
    else
      fail("::: key-dates holds a definition list (a date line, then ': what happens')")
    end
  end
  if #items == 0 then fail("::: key-dates is empty") end
  return items
end

local Div -- defined below; ::: panels walks its children with it

local function panels(el)
  local kids = {}
  for _, b in ipairs(el.content) do
    if b.t == "Div" and b.classes:includes("panel") then
      table.insert(kids, b)
    else
      fail("::: panels holds only ::: {.panel} blocks")
    end
  end
  if #kids == 0 then fail("::: panels is empty") end
  local walker = { traverse = "topdown", Div = Div }
  if is_typst() then
    local out = { pandoc.RawBlock("typst", "#grid(columns: (1fr,) * " .. #kids .. ", column-gutter: 0.8em, align: top,") }
    for _, k in ipairs(kids) do
      table.insert(out, pandoc.RawBlock("typst", "["))
      for _, b in ipairs(pandoc.Blocks({ k }):walk(walker)) do table.insert(out, b) end
      table.insert(out, pandoc.RawBlock("typst", "],"))
    end
    table.insert(out, pandoc.RawBlock("typst", ")"))
    return out, false
  elseif is_html() then
    el.attributes["style"] = "--n:" .. #kids
    return el
  end
  return pandoc.Blocks(kids):walk(walker), false
end

function Div(el)
  local cls = el.classes
  if cls:includes("panels") then
    return panels(el)
  elseif cls:includes("panel") then
    local kind = check_kind(el.attributes.kind, ".panel")
    local title = el.attributes.title
    if is_typst() then
      local args = {}
      if title then table.insert(args, "title: " .. typst_text(title)) end
      if kind then table.insert(args, "kind: " .. typst_str(kind)) end
      local out = { pandoc.RawBlock("typst", "#panel(" .. table.concat(args, ", ") .. ")[") }
      for _, b in ipairs(el.content) do table.insert(out, b) end
      table.insert(out, pandoc.RawBlock("typst", "]"))
      return out
    elseif is_html() then
      local head = {}
      if kind then
        table.insert(head, pandoc.Span({}, pandoc.Attr("", { "kind", kind }, { role = "img", ["aria-label"] = KIND_NAMES[kind] })))
      end
      if title then table.insert(head, pandoc.Span(pandoc.Inlines(title), pandoc.Attr("", { "tape" }))) end
      if #head > 0 then table.insert(el.content, 1, pandoc.Div({ pandoc.Plain(head) }, pandoc.Attr("", { "panel-head" }))) end
      if kind then el.classes:insert(kind) end
      return el
    else
      if title then table.insert(el.content, 1, pandoc.Para({ pandoc.Strong(pandoc.Inlines(title)) })) end
      return el.content
    end
  elseif cls:includes("stats") then
    local stats = {}
    for _, b in ipairs(el.content) do
      if b.t == "Div" and b.classes:includes("stat") then
        table.insert(stats, b)
      else
        fail("::: stats holds only ::: {.stat value=... caption=...} blocks")
      end
    end
    if #stats == 0 then fail("::: stats is empty") end
    if is_typst() then
      local parts = {}
      for _, s in ipairs(stats) do table.insert(parts, stat_typst(s)) end
      return pandoc.RawBlock("typst", "#grid(columns: (1fr,) * " .. #stats .. ", column-gutter: 1.2em, " .. table.concat(parts, ", ") .. ")"), false
    elseif is_html() then
      local out = {}
      for _, s in ipairs(stats) do table.insert(out, stat_html(s)) end
      return pandoc.Div(out, pandoc.Attr("", { "stats" }, { style = "--n:" .. #stats })), false
    else
      local out = {}
      for _, s in ipairs(stats) do table.insert(out, stat_plain(s)) end
      return out, false
    end
  elseif cls:includes("stat") then
    -- A lone stat, outside ::: stats.
    if is_typst() then return pandoc.RawBlock("typst", "#" .. stat_typst(el)), false end
    if is_html() then return stat_html(el), false end
    return stat_plain(el), false
  elseif cls:includes("key-dates") then
    local items = dates_of(el)
    if is_typst() then
      local parts = {}
      for _, it in ipairs(items) do
        local what = pandoc.write(pandoc.Pandoc(it[2]), "typst"):gsub("%s+$", "")
        table.insert(parts, "(" .. typst_str(pandoc.utils.stringify(it[1])) .. ", [" .. what .. "])")
      end
      return pandoc.RawBlock("typst", "#key-dates(" .. table.concat(parts, ", ") .. ")")
    elseif is_html() then
      local cards = {}
      for _, it in ipairs(items) do
        local card = { pandoc.Div({ pandoc.Plain(it[1]) }, pandoc.Attr("", { "when" })) }
        for _, b in ipairs(it[2]) do table.insert(card, b) end
        table.insert(cards, pandoc.Div(card, pandoc.Attr("", { "date-card" })))
      end
      return pandoc.Div(cards, pandoc.Attr("", { "key-dates" }, { style = "--n:" .. #items }))
    end
    return nil
  end
  return nil
end

-- Spans first, so a status inside a panel or a table is already converted.
-- Divs top-down, so ::: stats sees its .stat children before they are turned
-- into anything else (pandoc's default order is children first).
return {
  { Span = Span },
  { traverse = "topdown", Div = Div },
}
