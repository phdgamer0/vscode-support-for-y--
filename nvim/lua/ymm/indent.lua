-- indentexpr for y--: a line ending in { [ ( opens a level, a line starting with } ] ) closes one,
-- and the lines under #public: / #private: / #protected: sit one level inside the header.
local M = {}

-- a line without strings and comments, so brackets inside them do not count
local function code(line)
  return (line:gsub('"[^"]*"', '""'):gsub("'[^']*'", "''"):gsub("~.*$", ""))
end

local function is_section(line)
  local name = code(line):match("^%s*#%s*(%a+)%s*:%s*$")
  return name == "public" or name == "private" or name == "protected"
end

function M.get(lnum)
  local prev = vim.fn.prevnonblank(lnum - 1)
  if prev == 0 then return 0 end
  local pline = vim.fn.getline(prev)
  local cur = vim.fn.getline(lnum)
  local sw = vim.fn.shiftwidth()
  local ind = vim.fn.indent(prev)
  local opens = code(pline):match("[{%[(]%s*$") ~= nil
  if opens or is_section(pline) then ind = ind + sw end
  if is_section(cur) then
    -- header of the next section: back to the level of the headers, unless the class body just opened
    if not opens and not is_section(pline) then ind = ind - sw end
    if is_section(pline) then ind = vim.fn.indent(prev) end
  elseif code(cur):match("^%s*[%]})]") then
    -- a closer after a section header ends the class body that holds the header
    ind = (is_section(pline) and vim.fn.indent(prev) or ind) - sw
  end
  return math.max(ind, 0)
end

return M
