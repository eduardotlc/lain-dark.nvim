-- Regenerate the CSS themes of extra/ from the Neovim palettes.
--
--     nvim -l extra/generate.lua            write the files
--     nvim -l extra/generate.lua --check    fail if a file is out of date

-- Resolved from this file, so it runs from any directory.
local root = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h:h")
vim.opt.runtimepath:prepend(root)

local lib = dofile(root .. "/extra/lib.lua")
local check = vim.tbl_contains(vim.v.argv, "--check")
local stale = 0

for _, file in ipairs(lib.FILES) do
  local path = lib.path(file.name)
  local wanted = lib.render(file.kind, file.variant)

  local current = nil
  if vim.fn.filereadable(path) == 1 then
    current = table.concat(vim.fn.readfile(path), "\n") .. "\n"
  end

  if current == wanted then
    print(("  ok      %s"):format(file.name))
  elseif check then
    stale = stale + 1
    io.stderr:write(("  stale   %s\n"):format(file.name))
  else
    vim.fn.writefile(vim.split(wanted:gsub("\n$", ""), "\n"), path)
    print(("  written %s"):format(file.name))
  end
end

if stale > 0 then
  io.stderr:write(("\n%d file(s) out of date, run: nvim -l extra/generate.lua\n"):format(stale))
  vim.cmd("cquit 1")
end
