-- LainDark test suite, run with `nvim -l tests/run.lua`.

-- Resolved from this file, so the suite runs from any directory.
local root = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h:h")
vim.opt.runtimepath:prepend(root)

-- Notifications are collected instead of printed, keeping the output down to the results.
local notifications = {}
vim.notify = function(message)
  notifications[#notifications + 1] = message
end

local util = require("laindark.util")
local lain = require("laindark")

local failures = 0
local checks = 0

---Report the result of a single assertion.
---
---@param name string
---@param ok boolean
---@param detail string?
local function check(name, ok, detail)
  checks = checks + 1
  if not ok then
    failures = failures + 1
    io.stderr:write(("not ok - %s%s\n"):format(name, detail and (": " .. detail) or ""))
  end
end

---Run a function and report whether it completed without error.
---
---@param name string
---@param fn fun()
local function check_ok(name, fn)
  local ok, err = pcall(fn)
  check(name, ok, ok and nil or tostring(err))
end

local VARIANTS = { "default", "soft", "cold" }
local THEMES = { "laindark", "laindark-soft", "laindark-cold" }

local PALETTES = {
  default = require("laindark.palette"),
  soft = require("laindark.palette-soft"),
  cold = require("laindark.palette-cold"),
}

-- Every palette must expose the same keys, otherwise a variant silently loses colors. ---------
do
  local reference = PALETTES.default

  for _, variant in ipairs(VARIANTS) do
    local palette = PALETTES[variant]

    for key in pairs(reference) do
      check(("palette.%s defines %s"):format(variant, key), palette[key] ~= nil)
    end

    for key in pairs(palette) do
      check(("palette.%s has no extra key %s"):format(variant, key), reference[key] ~= nil)
    end

    for key, value in pairs(palette) do
      local valid = type(value) == "string" and value:match("^#%x%x%x%x%x%x$") ~= nil
      check(("palette.%s.%s is a hex color"):format(variant, key), valid, tostring(value))
    end
  end
end

-- Color math sanity. -------------------------------------------------------------------------
do
  check("blend at alpha 1 keeps the foreground", util.blend("#ff0000", "#00ff00", 1) == "#ff0000")
  check("blend at alpha 0 keeps the background", util.blend("#ff0000", "#00ff00", 0) == "#00ff00")
  check("darken to 1 is black", util.darken("#abcdef", 1) == "#000000")
  check("lighten to 1 is white", util.lighten("#abcdef", 1) == "#ffffff")
  check("short hex expands", util.hex(util.rgb("#fff")) == "#ffffff")
  check("hex round trips", util.hex(util.rgb("#a1b2c3")) == "#a1b2c3")
  check("luminance of white is 1", math.abs(util.luminance("#ffffff") - 1) < 0.001)
  check("luminance of black is 0", util.luminance("#000000") == 0)
  check_ok("invalid hex raises", function()
    local ok = pcall(util.rgb, "#zzzzzz")
    assert(not ok, "expected an error for an invalid hex color")
  end)
end

-- Highlight groups must only reference palette keys that actually exist. ----------------------
---Wrap a palette so that reading an undefined key is a hard error.
---
---@param colors LainColors
---@param variant string
---@return LainColors
local function strict(colors, variant)
  return setmetatable({}, {
    __index = function(_, key)
      local value = rawget(colors, key)
      if value == nil then
        error(("unknown palette key '%s' used by the %s variant"):format(key, variant), 2)
      end
      return value
    end,
  })
end

local VALID_ATTRIBUTES = {
  fg = true,
  bg = true,
  sp = true,
  blend = true,
  bold = true,
  standout = true,
  underline = true,
  undercurl = true,
  underdouble = true,
  underdotted = true,
  underdashed = true,
  strikethrough = true,
  italic = true,
  reverse = true,
  nocombine = true,
  link = true,
  default = true,
  ctermfg = true,
  ctermbg = true,
  cterm = true,
  force = true,
}

for _, variant in ipairs(VARIANTS) do
  for _, transparent in ipairs({ false, true }) do
    local label = ("%s%s"):format(variant, transparent and " (transparent)" or "")

    local configs = {
      colors = PALETTES[variant],
      variant = variant,
      transparent_bg = transparent,
      dim_inactive = true,
      show_end_of_buffer = true,
      styles = { comments = { italic = true } },
    }

    local colors = util.extend(PALETTES[variant])

    local ok, groups = pcall(function()
      return require("laindark.groups").setup(configs, strict(colors, label))
    end)

    check(("groups build for %s"):format(label), ok, ok and nil or tostring(groups))

    if ok then
      for name, setting in pairs(groups) do
        for attribute, value in pairs(setting) do
          check(
            ("%s: %s has a valid attribute %s"):format(label, name, attribute),
            VALID_ATTRIBUTES[attribute] == true
          )

          if attribute == "fg" or attribute == "bg" or attribute == "sp" then
            local valid = value == "NONE" or tostring(value):match("^#%x%x%x%x%x%x$") ~= nil
            check(("%s: %s.%s is a color"):format(label, name, attribute), valid, tostring(value))
          end
        end

        if setting.link ~= nil then
          check(
            ("%s: %s links to a defined group"):format(label, name),
            groups[setting.link] ~= nil,
            setting.link
          )
        end
      end

      if transparent then
        check(("%s: Normal is transparent"):format(label), groups.Normal.bg == "NONE")
      else
        check(("%s: Normal is opaque"):format(label), groups.Normal.bg == PALETTES[variant].bg)
      end
    end
  end
end

-- The colorscheme entry points must apply cleanly. -------------------------------------------
for _, theme in ipairs(THEMES) do
  check_ok(("colorscheme %s loads"):format(theme), function()
    vim.cmd.colorscheme(theme)
    assert(vim.g.colors_name == theme, "colors_name was not set to " .. theme)

    local normal = vim.api.nvim_get_hl(0, { name = "Normal", link = false })
    assert(normal.fg ~= nil, "Normal has no foreground")
  end)
end

-- Bare variant names are accepted by load(). --------------------------------------------------
for _, variant in ipairs(VARIANTS) do
  check_ok(("load(%q) resolves the variant"):format(variant), function()
    lain.load(variant)
    assert(lain.variant() == variant, "resolved " .. lain.variant() .. " instead of " .. variant)
  end)
end

-- The :LainDark command drives the colorscheme. --------------------------------------------
vim.cmd("runtime plugin/laindark.lua")

check_ok("command switches variants", function()
  vim.cmd("LainDark cold")
  assert(vim.g.colors_name == "laindark-cold", vim.g.colors_name)
  assert(lain.variant() == "cold", lain.variant())

  vim.cmd("LainDark soft")
  assert(vim.g.colors_name == "laindark-soft", vim.g.colors_name)

  vim.cmd("LainDark default")
  assert(vim.g.colors_name == "laindark", vim.g.colors_name)
end)

check_ok("command toggles transparency", function()
  vim.cmd("LainDark transparent")
  assert(vim.api.nvim_get_hl(0, { name = "Normal" }).bg == nil, "expected a transparent Normal")

  vim.cmd("LainDark transparent")
  assert(vim.api.nvim_get_hl(0, { name = "Normal" }).bg ~= nil, "expected an opaque Normal")
end)

check_ok("command reloads and reports", function()
  vim.cmd("LainDark reload")
  vim.cmd("LainDark info")
  assert(
    notifications[#notifications]:find("variant:%s+default"),
    "info did not report the variant"
  )
end)

check_ok("command returns from a foreign colorscheme", function()
  vim.cmd.colorscheme("habamax")
  vim.cmd("LainDark reload")
  assert(vim.g.colors_name == "laindark", vim.g.colors_name)
end)

lain.reset()

check_ok("load('default') wins over the configured variant", function()
  lain.setup({ variant = "cold" })
  lain.load("default")
  assert(lain.variant() == "default", lain.variant())
  lain.reset()
end)

-- Configuration handling. ---------------------------------------------------------------------
check_ok("partial colors merge over the palette", function()
  lain.setup({ colors = { bg = "#010203" } })
  lain.load("laindark")

  local colors = lain.colors()
  assert(colors.bg == "#010203", "custom bg was not applied")
  assert(colors.fg == PALETTES.default.fg, "untouched keys must keep the palette value")
  assert(colors.orange ~= nil, "derived colors must still be present")

  local normal = vim.api.nvim_get_hl(0, { name = "Normal", link = false })
  assert(normal.bg == tonumber("010203", 16), "custom bg did not reach the Normal group")

  lain.reset()
end)

check_ok("italic_comment feeds the comment style", function()
  lain.setup({ italic_comment = true })
  lain.load("laindark")
  assert(vim.api.nvim_get_hl(0, { name = "Comment" }).italic == true, "Comment is not italic")

  lain.reset()
  lain.load("laindark")
  assert(vim.api.nvim_get_hl(0, { name = "Comment" }).italic ~= true, "Comment stayed italic")
end)

check_ok("styles override the defaults", function()
  lain.setup({ styles = { keywords = { italic = true, bold = true } } })
  lain.load("laindark")

  local keyword = vim.api.nvim_get_hl(0, { name = "@keyword" })
  assert(keyword.italic == true and keyword.bold == true, "@keyword did not take the style")
  assert(keyword.fg ~= nil, "@keyword lost its color")

  lain.reset()
end)

check_ok("overrides accept a table and a function", function()
  lain.setup({ overrides = { Normal = { fg = "#ff0000" } } })
  lain.load("laindark")
  assert(vim.api.nvim_get_hl(0, { name = "Normal" }).fg == tonumber("ff0000", 16), "table override")

  lain.reset()
  lain.setup({
    overrides = function(colors)
      return { Normal = { fg = colors.green } }
    end,
  })
  lain.load("laindark")
  local expected = tonumber(PALETTES.default.green:sub(2), 16)
  assert(vim.api.nvim_get_hl(0, { name = "Normal" }).fg == expected, "function override")

  lain.reset()
end)

check_ok("terminal colors can be disabled", function()
  lain.setup({ terminal_colors = false })
  vim.g.terminal_color_1 = nil
  lain.load("laindark")
  assert(vim.g.terminal_color_1 == nil, "terminal colors were exported anyway")

  lain.reset()
  lain.load("laindark")
  assert(vim.g.terminal_color_8 ~= PALETTES.default.bg, "bright black is invisible")
  assert(vim.g.terminal_color_1 == PALETTES.default.red2, "terminal colors were not exported")
end)

check_ok("show_end_of_buffer reveals the filler lines", function()
  lain.load("laindark")
  local hidden = vim.api.nvim_get_hl(0, { name = "EndOfBuffer" }).fg
  assert(hidden == tonumber(PALETTES.default.bg:sub(2), 16), "filler lines are visible")

  lain.setup({ show_end_of_buffer = true })
  lain.load("laindark")
  assert(vim.api.nvim_get_hl(0, { name = "EndOfBuffer" }).fg ~= hidden, "filler lines are hidden")
  lain.reset()
end)

-- Text must stay readable in every variant. ---------------------------------------------------
-- Lines, guides and hidden filler are meant to recede, so they are exempt.
local DECORATIVE = {
  "Border",
  "Separator",
  "Indent",
  "Guide",
  "Bullet$",
  "Whitespace",
  "^EndOfBuffer$",
  "^Ignore$",
  "^NonText$",
  "^VertSplit$",
  "^IblScope$",
  "Dash$",
  "ProgressTodo$",
  "NERDTreePart",
  "Blankline",
}

for _, variant in ipairs(VARIANTS) do
  local colors = util.extend(PALETTES[variant])
  local groups =
    require("laindark.groups").setup({ colors = PALETTES[variant], styles = {} }, colors)

  for name, setting in pairs(groups) do
    local decorative = vim.iter(DECORATIVE):any(function(pattern)
      return name:find(pattern) ~= nil
    end)

    if not decorative and setting.fg and setting.fg ~= "NONE" then
      local bg = (setting.bg and setting.bg ~= "NONE") and setting.bg or colors.bg
      local ratio = util.contrast(setting.fg, bg)
      check(("%s: %s is readable"):format(variant, name), ratio >= 3, ("%.2f:1"):format(ratio))
    end
  end
end

-- Lualine themes. -----------------------------------------------------------------------------
for _, theme in ipairs(THEMES) do
  check_ok(("lualine theme %s builds"):format(theme), function()
    local built = require("lualine.themes." .. theme)
    for _, mode in ipairs({ "normal", "insert", "visual", "replace", "command", "inactive" }) do
      for _, section in ipairs({ "a", "b", "c", "x", "y", "z" }) do
        local hl = assert(built[mode][section], mode .. "." .. section .. " is missing")
        local ratio = util.contrast(hl.fg, hl.bg)
        assert(ratio >= 3, ("%s.%s is %.2f:1"):format(mode, section, ratio))
      end
    end
  end)
end

check_ok("lualine follows transparency and lualine_bg_color", function()
  lain.setup({ transparent_bg = true })
  assert(require("laindark.lualine").theme().normal.c.bg == "NONE", "middle is opaque")

  lain.setup({ lualine_bg_color = "#123456" })
  local normal = require("laindark.lualine").theme().normal
  assert(normal.b.bg == "#123456" and normal.c.bg == "#123456", "custom background ignored")
  lain.reset()
end)

-- The CSS themes in extra/ are generated from the palettes. ------------------------------------
do
  local lib = dofile(root .. "/extra/lib.lua")

  for _, file in ipairs(lib.FILES) do
    local css = table.concat(vim.fn.readfile(lib.path(file.name)), "\n") .. "\n"

    check(
      ("extra/%s is up to date"):format(file.name),
      css == lib.render(file.kind, file.variant),
      "regenerate with: nvim -l extra/generate.lua"
    )

    for property in css:gmatch("var%(%-%-([%w-]+)%)") do
      check(
        ("extra/%s defines --%s"):format(file.name, property),
        css:find("\n  --" .. property .. ":", 1, true) ~= nil
      )
    end
  end
end

-- Terminal background sync, against a fake terminal. ------------------------------------------
---Run a function with a fake terminal attached, recording what is written to it.
---
---@param env table<string, string> terminal related environment variables
---@param fn fun(take: fun(): string) `take` returns and clears the recorded output
local function with_terminal(env, fn)
  local uv = vim.uv or vim.loop
  local guess_handle, new_tty, list_uis = uv.guess_handle, uv.new_tty, vim.api.nvim_list_uis
  local names = { "TERM", "TMUX", "KITTY_WINDOW_ID" }
  local saved, output = {}, {}

  for _, name in ipairs(names) do
    saved[name] = vim.env[name]
    vim.env[name] = env[name]
  end

  uv.guess_handle = function()
    return "tty"
  end
  uv.new_tty = function()
    return {
      write = function(_, data)
        output[#output + 1] = data
      end,
    }
  end
  vim.api.nvim_list_uis = function()
    return { {} }
  end
  package.loaded["laindark.bg"] = nil

  local ok, err = pcall(fn, function()
    local data = table.concat(output)
    output = {}
    return data
  end)

  pcall(function()
    require("laindark.bg").disable()
  end)
  package.loaded["laindark.bg"] = nil
  uv.guess_handle, uv.new_tty, vim.api.nvim_list_uis = guess_handle, new_tty, list_uis
  for _, name in ipairs(names) do
    vim.env[name] = saved[name]
  end
  lain.reset()

  assert(ok, err)
end

local SYNC_DEFAULT = "\27]10;#c0bdac\7\27]11;#0e0e0e\7"

check_ok("bg sync saves the kitty colors once and restores them", function()
  with_terminal({ TERM = "xterm-kitty" }, function(take)
    lain.setup({ sync_terminal_bg = true })
    vim.cmd.colorscheme("laindark")
    assert(take() == "\27]30001\7" .. SYNC_DEFAULT, "wrong initial sync")

    vim.cmd.colorscheme("laindark")
    assert(take() == "", "unchanged colors were sent again")

    vim.cmd.colorscheme("laindark-soft")
    local soft = take()
    assert(soft:find("#202020", 1, true) and not soft:find("30001", 1, true), "pushed twice")

    vim.api.nvim_exec_autocmds("VimSuspend", {})
    assert(take() == "\27]30101\7", "suspend did not restore the terminal")
    vim.api.nvim_exec_autocmds("VimResume", {})
    assert(take():find("#202020", 1, true), "resume did not sync again")
  end)
end)

check_ok("bg sync leaves the terminal alone when transparent", function()
  with_terminal({ TERM = "xterm-kitty" }, function(take)
    lain.setup({ transparent_bg = true })
    vim.cmd.colorscheme("laindark")
    assert(take() == "", "a transparent theme changed the terminal")

    lain.setup({ transparent_bg = false })
    vim.cmd.colorscheme("laindark")
    assert(take() == "", "sync stayed enabled after leaving transparency")
  end)
end)

check_ok("bg sync resets other terminals and wraps for tmux", function()
  with_terminal({ TERM = "xterm-256color" }, function(take)
    lain.setup({ sync_terminal_bg = true })
    vim.cmd.colorscheme("laindark")
    assert(take() == SYNC_DEFAULT, "wrong sync")

    lain.setup({ transparent_bg = true })
    vim.cmd.colorscheme("laindark")
    assert(take() == "\27]110\7\27]111\7", "wrong reset")
  end)

  with_terminal({ TERM = "tmux-256color", TMUX = "1" }, function(take)
    lain.setup({ sync_terminal_bg = true })
    vim.cmd.colorscheme("laindark")
    local expected = "\27Ptmux;" .. SYNC_DEFAULT:gsub("\27", "\27\27") .. "\27\\"
    local got = take()
    assert(got == expected, vim.inspect(got))
  end)
end)

if failures > 0 then
  io.stderr:write(("\n%d of %d checks failed\n"):format(failures, checks))
  vim.cmd("cquit 1")
end

io.stdout:write(("ok - %d checks passed\n"):format(checks))
