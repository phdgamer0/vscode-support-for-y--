-- Runs the tree-sitter parser over .ymm files and reports ERROR/MISSING nodes, `other` (unclassified) tokens and
-- comment/string tokens whose start differs from an independent scan.
-- usage: nvim --headless -u NONE -l scripts/check_corpus.lua <parser.so> <dir|file>...
local so = table.remove(arg, 1)
vim.treesitter.language.add("ymm", { path = so })

local files = {}
for _, a in ipairs(arg) do
  if vim.fn.isdirectory(a) == 1 then
    vim.list_extend(files, vim.fn.glob(a .. "/**/*.ymm", false, true))
  else
    files[#files + 1] = a
  end
end

-- start offsets (0-based) of comments and strings, scanned without the parser
local function scan(t)
  local out, i, n = {}, 1, #t
  while i <= n do
    local c = t:sub(i, i)
    if c == "~" or (c == "#" and i == 1 and t:sub(1, 2) == "#!") then
      out[#out + 1] = i - 1
      i = (t:find("\n", i, true) or n + 1)
    elseif t:sub(i, i + 10) == "<<replace>>" then -- one macro token, strings included
      i = (t:find("\n", i, true) or n + 1)
    elseif c == "`" then
      out[#out + 1] = i - 1
      i = (t:find("`", i + 1, true) or n) + 1
    else
      local s = i
      if (c == "f" or c == "F" or c == "b") and t:sub(i + 1, i + 1):match("[\"']") and not t:sub(i - 1, i - 1):match("[%w_]") then
        i = i + 1
        c = t:sub(i, i)
      end
      if c == '"' or c == "'" then
        out[#out + 1] = s - 1
        local j = i + 1
        while j <= n do
          local d = t:sub(j, j)
          if d == "\\" then j = j + 2
          elseif d == c then break
          else j = j + 1 end
        end
        i = j + 1
      elseif c:match("[%w_]") then
        i = (t:find("[^%w_]", i) or n + 1)
      else
        i = i + 1
      end
    end
  end
  return out
end

local err, other, mism, errfiles, otherfiles = 0, 0, 0, {}, {}
for _, f in ipairs(files) do
  local text = table.concat(vim.fn.readfile(f, "b"), "\n")
  local root = vim.treesitter.get_string_parser(text, "ymm"):parse()[1]:root()
  local starts = {}
  local function walk(node)
    local ty = node:type()
    if node:missing() or ty == "ERROR" then err = err + 1; errfiles[#errfiles + 1] = f end
    if ty == "other" then
      other = other + 1
      if #otherfiles < 25 then otherfiles[#otherfiles + 1] = f .. ": " .. vim.treesitter.get_node_text(node, text) end
    end
    if ty == "comment" or ty == "string" then starts[#starts + 1] = select(3, node:start()) end
    for ch in node:iter_children() do walk(ch) end
  end
  walk(root)
  local ref = scan(text)
  local bad = #ref ~= #starts
  for k = 1, #ref do if ref[k] ~= starts[k] then bad = true break end end
  if bad then mism = mism + 1; if mism <= 25 then print("differs: " .. f) end end
end
for _, l in ipairs(otherfiles) do print("other: " .. l) end
for k = 1, math.min(#errfiles, 10) do print("error in " .. errfiles[k]) end
print(("%d files, %d ERROR/MISSING nodes, %d `other` tokens, %d files where comment/string starts differ from the plain scan"):format(#files, err, other, mism))
