-- Start screen (`nvim` with no file): the glyph of Marathon's loading animation, a worm that
-- turns into a moth (frames in lua/art/marathon.lua). The header is the moth as plain text; the
-- animation is drawn over it with extmarks, so the page itself is never rendered again.

local HOLD = 2500 -- ms a finished form stays
local STEP = 110 -- ms per step of a change: it spreads from the centre, one dot per step
local GLOW = 3 -- steps a new dot stays lime
local DOT = "\u{f14fb} " -- rounded square: kitty lets it use the space after it, and draws it from
-- the font in tauceti/fonts (symbol_map in kitty.conf); without that, the smaller Nerd Font one
local BLANK = "\u{2800}" -- empty Braille cell: snacks centers lines on their own, this keeps them one width

local ns = vim.api.nvim_create_namespace("marathon_glyph")

---@param frames string[][]
local function header(frames)
  local lines = {}
  for _, row in ipairs(frames[#frames]) do
    lines[#lines + 1] = (row:gsub(".", { ["#"] = DOT, ["."] = BLANK .. BLANK }))
  end
  return lines
end

---@param frames string[][]
---@param lines string[] the header as it is in the buffer
local function animate(frames, lines)
  local size = #lines
  local mid, last = (size + 1) / 2, 0
  local dist = {} -- step at which each dot changes
  for y = 1, size do
    dist[y] = {}
    for x = 1, size do
      dist[y][x] = math.floor(math.sqrt((x - mid) ^ 2 + (y - mid) ^ 2) + 0.5)
      last = math.max(last, dist[y][x])
    end
  end
  last = last + GLOW -- until the outermost dots have settled

  local timer ---@type uv.uv_timer_t?
  local buf, top, col -- where the header is
  local from, to, step = #frames, 1, last -- starts as a finished worm

  local function stop()
    if timer then
      timer:stop()
      timer:close()
      timer = nil
    end
    buf = nil
  end

  local function draw()
    for y = 1, size do
      local text = {}
      for x = 1, size do
        local age = step - dist[y][x] -- steps since this dot changed
        local before, after = frames[from][y]:sub(x, x) == "#", frames[to][y]:sub(x, x) == "#"
        local lit = before
        if age >= 0 then lit = after end
        local new = after and not before and age >= 0 and age < GLOW
        text[x] = { lit and DOT or "  ", new and "MarathonGlyphNew" or "SnacksDashboardHeader" }
      end
      vim.api.nvim_buf_set_extmark(buf, ns, top + y - 1, col, {
        id = y,
        virt_text = text,
        virt_text_pos = "overlay",
      })
    end
  end

  local function tick()
    if not timer then return end
    if not (buf and vim.api.nvim_buf_is_valid(buf)) then return stop() end
    if step >= last then
      from, to, step = to, to % #frames + 1, 0
    else
      step = step + 1
    end
    draw()
    timer:start(step >= last and HOLD or STEP, 0, vim.schedule_wrap(tick))
  end

  -- rendered for the first time, or again after a resize: find the header
  local function locate()
    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
      local b = vim.api.nvim_win_get_buf(win)
      if vim.bo[b].filetype == "snacks_dashboard" then
        for i, line in ipairs(vim.api.nvim_buf_get_lines(b, 0, -1, false)) do
          local at = line:find(lines[1], 1, true)
          if at then return b, i - 1, at - 1 end
        end
      end
    end
  end

  local group = vim.api.nvim_create_augroup("marathon_glyph", { clear = true })
  vim.api.nvim_create_autocmd("User", {
    group = group,
    pattern = "SnacksDashboardUpdatePost",
    callback = function()
      local b, t, c = locate()
      if not b then return stop() end
      if b ~= buf then from, to, step = #frames, 1, last end
      buf, top, col = b, t, c
      vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
      draw()
      if not timer then
        timer = assert(vim.uv.new_timer())
        timer:start(HOLD, 0, vim.schedule_wrap(tick))
      end
    end,
  })
  vim.api.nvim_create_autocmd("User", { group = group, pattern = "SnacksDashboardClosed", callback = stop })
end

return {
  {
    "folke/snacks.nvim",
    opts = function(_, opts)
      local ok, frames = pcall(require, "art.marathon")
      if not ok then return end
      local lines = header(frames)
      opts.dashboard = opts.dashboard or {}
      opts.dashboard.preset = opts.dashboard.preset or {}
      opts.dashboard.preset.header = table.concat(lines, "\n")
      animate(frames, lines)
    end,
  },
}
