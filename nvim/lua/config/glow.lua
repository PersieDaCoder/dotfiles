-- Markdown preview via `glow` in a real terminal buffer (TTY => truecolor).

-- Set at open time: `:colorscheme` runs `hi clear`, which wipes groups set in init.
local function set_hl()
  vim.api.nvim_set_hl(0, "GlowNormal", { bg = "#241E23" })
  vim.api.nvim_set_hl(0, "GlowBorder", { bg = "#241E23", fg = "#F7A8C4" })
  vim.api.nvim_set_hl(0, "GlowTitle", { bg = "#241E23", fg = "#FFDB9C", bold = true })
end

local function preview()
  set_hl()
  local file = vim.api.nvim_buf_get_name(0)
  if file == "" or vim.bo.filetype ~= "markdown" then
    vim.notify("Not a markdown file", vim.log.levels.WARN)
    return
  end
  if vim.fn.executable("glow") == 0 then
    vim.notify("glow not found in PATH", vim.log.levels.ERROR)
    return
  end

  local w = math.floor(vim.o.columns * 0.9)
  local h = math.floor(vim.o.lines * 0.9)
  local buf = vim.api.nvim_create_buf(false, true)
  local win = vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = w,
    height = h,
    row = math.floor((vim.o.lines - h) / 2) - 1,
    col = math.floor((vim.o.columns - w) / 2),
    style = "minimal",
    border = "rounded",
    title = " " .. vim.fn.fnamemodify(file, ":t") .. " ",
    title_pos = "center",
  })
  vim.wo[win].winblend = 0
  vim.wo[win].winhighlight = "Normal:GlowNormal,FloatBorder:GlowBorder,FloatTitle:GlowTitle"

  local style = vim.fn.stdpath("config") .. "/glow-style.json"
  vim.fn.jobstart({ "glow", "-s", style, "-w", tostring(w - 4), "-p", file }, {
    term = true,
    env = { CLICOLOR_FORCE = "1", COLORTERM = "truecolor", TERM = "xterm-256color" },
    on_exit = function()
      if vim.api.nvim_win_is_valid(win) then
        vim.api.nvim_win_close(win, true)
      end
    end,
  })
  vim.cmd.startinsert()

  for _, k in ipairs({ "q", "<Esc>" }) do
    vim.keymap.set("t", k, function()
      if vim.api.nvim_win_is_valid(win) then
        vim.api.nvim_win_close(win, true)
      end
    end, { buffer = buf, nowait = true })
  end
end

vim.api.nvim_create_user_command("Glow", preview, {})

vim.api.nvim_create_autocmd("FileType", {
  pattern = "markdown",
  callback = function(e)
    vim.keymap.set("n", "<leader>mp", preview, { buffer = e.buf, desc = "Markdown Preview (Glow)" })
  end,
})
