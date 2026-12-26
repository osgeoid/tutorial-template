--[[
Turn every "ledger X" in a chapter (X = a row ID of ledger.md such as L1 or L12), and every ID of a list
after it ("ledger L1, L2, L5"), into a link to that
row on the sources page, sources.html#x, in the same language folder. Runs at render time, so the chapter
notebooks keep plain text and their translation fingerprints do not change.

tools/prepare.py writes the sources page from ledger.md, with an anchor on every row.
]]

local function is_ledger_word(el)
  return el and el.t == "Str" and el.text:match("ledger$") ~= nil
end

function Inlines(inlines)
  local out = pandoc.List()
  local i = 1
  while i <= #inlines do
    local a, b, c = inlines[i], inlines[i + 1], inlines[i + 2]
    if is_ledger_word(a) and b and (b.t == "Space" or b.t == "SoftBreak") and c and c.t == "Str" then
      local id, rest = c.text:match("^(%u%d+)(.*)$")
      if id then
        out:insert(a)
        out:insert(b)
        out:insert(pandoc.Link(id, "sources.html#" .. id:lower(), "", {class = "ledger-ref"}))
        i = i + 3
        -- a list after one "ledger" (ledger L1, L2, L5) links every row, not only the first
        while rest == "," and inlines[i] and inlines[i].t == "Space" and inlines[i + 1]
            and inlines[i + 1].t == "Str" and inlines[i + 1].text:match("^%u%d+") do
          local nid, nrest = inlines[i + 1].text:match("^(%u%d+)(.*)$")
          out:insert(pandoc.Str(","))
          out:insert(inlines[i])
          out:insert(pandoc.Link(nid, "sources.html#" .. nid:lower(), "", {class = "ledger-ref"}))
          rest = nrest
          i = i + 2
        end
        if rest ~= "" then out:insert(pandoc.Str(rest)) end
        goto continue
      end
    end
    out:insert(a)
    i = i + 1
    ::continue::
  end
  return out
end
