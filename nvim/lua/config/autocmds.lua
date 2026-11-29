local aug = vim.api.nvim_create_augroup("user", { clear = true })
local au = function(ev, opts)
  opts.group = aug
  vim.api.nvim_create_autocmd(ev, opts)
end

au("TextYankPost", {
  callback = function()
    vim.hl.on_yank()
  end,
})

au("BufReadPost", {
  callback = function(e)
    local m = vim.api.nvim_buf_get_mark(e.buf, '"')
    if m[1] > 0 and m[1] <= vim.api.nvim_buf_line_count(e.buf) then
      pcall(vim.api.nvim_win_set_cursor, 0, m)
    end
  end,
})

au("VimResized", { command = "tabdo wincmd =" })
au({ "FocusGained", "TermClose", "TermLeave" }, { command = "checktime" })

au("FileType", {
  pattern = { "help", "qf", "man", "checkhealth", "lspinfo", "notify" },
  callback = function(e)
    vim.bo[e.buf].buflisted = false
    vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = e.buf, silent = true })
  end,
})

au("BufWritePre", {
  callback = function(e)
    if e.match:match("^%w%w+:[\\/][\\/]") then
      return
    end
    vim.fn.mkdir(vim.fn.fnamemodify(vim.uv.fs_realpath(e.match) or e.match, ":p:h"), "p")
  end,
})

local transparent = {
  "Normal", "NormalNC", "NormalFloat", "FloatBorder", "FloatTitle", "StatusLine", "StatusLineNC",
  "SignColumn", "EndOfBuffer", "LineNr", "CursorLineNr", "FoldColumn", "WinSeparator",
  "MsgArea", "Pmenu", "PmenuSbar", "PmenuThumb", "WinBar", "WinBarNC",
}

local function clear_bg()
  for _, g in ipairs(transparent) do
    vim.api.nvim_set_hl(0, g, vim.tbl_extend("force", vim.api.nvim_get_hl(0, { name = g, link = false }), {
      bg = "NONE",
      ctermbg = "NONE",
    }))
  end
end

au("ColorScheme", { callback = clear_bg })
clear_bg()

local big = 512 * 1024
au("BufReadPre", {
  callback = function(e)
    local st = vim.uv.fs_stat(vim.api.nvim_buf_get_name(e.buf))
    if st and st.size > big then
      vim.b[e.buf].large = true
      vim.bo[e.buf].swapfile = false
      vim.bo[e.buf].undofile = false
      vim.wo.foldmethod = "manual"
      vim.wo.spell = false
    end
  end,
})

au("FileType", {
  callback = function(e)
    if vim.b[e.buf].large then
      vim.schedule(function()
        pcall(vim.treesitter.stop, e.buf)
        for _, c in ipairs(vim.lsp.get_clients({ bufnr = e.buf })) do
          vim.lsp.buf_detach_client(e.buf, c.id)
        end
      end)
      return false
    end
  end,
})
