local pack = require("config.pack")
local map = vim.keymap.set

local function S()
  return pack.snacks()
end

local function root()
  return vim.fs.root(0, ".git") or vim.uv.cwd()
end

map({ "n", "x" }, "<Down>", "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true, desc = "Down" })
map({ "n", "x" }, "<Up>", "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true, desc = "Up" })
map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true, desc = "Down" })
map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true, desc = "Up" })

map("n", "<C-Down>", "<cmd>resize -2<cr>", { desc = "Decrease window height" })
map("n", "<C-Left>", "<cmd>vertical resize -2<cr>", { desc = "Decrease window width" })
map("n", "<C-Right>", "<cmd>vertical resize +2<cr>", { desc = "Increase window width" })

map("n", "<A-j>", "<cmd>execute 'move .+' . v:count1<cr>==", { desc = "Move down" })
map("n", "<A-k>", "<cmd>execute 'move .-' . (v:count1 + 1)<cr>==", { desc = "Move up" })
map("i", "<A-j>", "<esc><cmd>m .+1<cr>==gi", { desc = "Move down" })
map("i", "<A-k>", "<esc><cmd>m .-2<cr>==gi", { desc = "Move up" })
map("v", "<A-j>", ":<C-u>execute \"'<,'>move '>+\" . v:count1<cr>gv=gv", { desc = "Move down" })
map("v", "<A-k>", ":<C-u>execute \"'<,'>move '<-\" . (v:count1 + 1)<cr>gv=gv", { desc = "Move up" })

map("n", "[b", "<cmd>bprevious<cr>", { desc = "Prev buffer" })
map("n", "]b", "<cmd>bnext<cr>", { desc = "Next buffer" })
map("n", "<leader>`", "<cmd>e #<cr>", { desc = "Other buffer" })
map("n", "<leader>bd", function()
  S().bufdelete()
end, { desc = "Delete buffer" })
map("n", "<leader>bo", function()
  S().bufdelete.other()
end, { desc = "Delete other buffers" })
map("n", "<leader>bi", function()
  S().bufdelete.invisible()
end, { desc = "Delete invisible buffers" })
map("n", "<leader>bD", "<cmd>bd<cr>", { desc = "Delete buffer and window" })

map({ "i", "n", "s" }, "<esc>", function()
  vim.cmd.nohlsearch()
  if vim.snippet.active() then
    vim.snippet.stop()
  end
  return "<esc>"
end, { expr = true, desc = "Escape and clear hlsearch" })

map("n", "<leader>ur", "<Cmd>nohlsearch<Bar>diffupdate<Bar>normal! <C-L><CR>", { desc = "Redraw / clear hlsearch" })

map("n", "n", "'Nn'[v:searchforward].'zv'", { expr = true, desc = "Next search result" })
map({ "x", "o" }, "n", "'Nn'[v:searchforward]", { expr = true, desc = "Next search result" })
map("n", "N", "'nN'[v:searchforward].'zv'", { expr = true, desc = "Prev search result" })
map({ "x", "o" }, "N", "'nN'[v:searchforward]", { expr = true, desc = "Prev search result" })

map("i", ",", ",<c-g>u")
map("i", ".", ".<c-g>u")
map("i", ";", ";<c-g>u")

map("n", "<leader>K", "<cmd>norm! K<cr>", { desc = "Keywordprg" })
map("n", "gco", "o<esc>Vcx<esc><cmd>normal gcc<cr>fxa<bs>", { desc = "Add comment below" })
map("n", "gcO", "O<esc>Vcx<esc><cmd>normal gcc<cr>fxa<bs>", { desc = "Add comment above" })

map("n", "<leader>fn", "<cmd>enew<cr>", { desc = "New file" })
map("n", "<leader>xl", function()
  local ok, err = pcall(vim.fn.getloclist(0, { winid = 0 }).winid ~= 0 and vim.cmd.lclose or vim.cmd.lopen)
  if not ok and err then
    vim.notify(err, vim.log.levels.ERROR)
  end
end, { desc = "Location list" })
map("n", "<leader>xq", function()
  local ok, err = pcall(vim.fn.getqflist({ winid = 0 }).winid ~= 0 and vim.cmd.cclose or vim.cmd.copen)
  if not ok and err then
    vim.notify(err, vim.log.levels.ERROR)
  end
end, { desc = "Quickfix list" })

local function jump(next, severity)
  return function()
    vim.diagnostic.jump({
      count = (next and 1 or -1) * vim.v.count1,
      severity = severity and vim.diagnostic.severity[severity] or nil,
      float = true,
    })
  end
end
map("n", "]d", jump(true), { desc = "Next diagnostic" })
map("n", "[d", jump(false), { desc = "Prev diagnostic" })
map("n", "]e", jump(true, "ERROR"), { desc = "Next error" })
map("n", "[e", jump(false, "ERROR"), { desc = "Prev error" })
map("n", "]w", jump(true, "WARN"), { desc = "Next warning" })
map("n", "[w", jump(false, "WARN"), { desc = "Prev warning" })

local function opt_toggle(opt, name)
  map("n", name.lhs, function()
    vim.o[opt] = not vim.o[opt]
    vim.notify(name.desc .. ": " .. tostring(vim.o[opt]))
  end, { desc = "Toggle " .. name.desc })
end
opt_toggle("spell", { lhs = "<leader>us", desc = "spelling" })
opt_toggle("wrap", { lhs = "<leader>uw", desc = "wrap" })
opt_toggle("relativenumber", { lhs = "<leader>uL", desc = "relative number" })
map("n", "<leader>ul", function()
  vim.o.number = not vim.o.number
  vim.o.relativenumber = vim.o.number and vim.o.relativenumber
end, { desc = "Toggle line numbers" })
map("n", "<leader>ud", function()
  vim.diagnostic.enable(not vim.diagnostic.is_enabled())
end, { desc = "Toggle diagnostics" })
map("n", "<leader>uc", function()
  vim.o.conceallevel = vim.o.conceallevel > 0 and 0 or 2
end, { desc = "Toggle conceal" })
map("n", "<leader>ub", function()
  vim.o.background = vim.o.background == "dark" and "light" or "dark"
end, { desc = "Toggle background" })
map("n", "<leader>uh", function()
  vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = 0 }), { bufnr = 0 })
end, { desc = "Toggle inlay hints" })
map("n", "<leader>uT", function()
  if vim.b.ts_highlight then
    vim.treesitter.stop()
  else
    vim.treesitter.start()
  end
end, { desc = "Toggle treesitter" })
map("n", "<leader>uF", function()
  vim.b.autoformat = vim.b.autoformat == false
  vim.notify("buffer autoformat " .. (vim.b.autoformat == false and "off" or "on"))
end, { desc = "Toggle autoformat (buffer)" })
map("n", "<leader>uz", function()
  S().zen()
end, { desc = "Toggle zen" })
map({ "n" }, "<leader>wm", function()
  S().zen.zoom()
end, { desc = "Zoom window" })

map("n", "<leader>gG", function()
  S().lazygit()
end, { desc = "Lazygit (cwd)" })
map("n", "<leader>gL", function()
  S().picker.git_log()
end, { desc = "Git log (cwd)" })
map("n", "<leader>gl", function()
  S().picker.git_log({ cwd = root() })
end, { desc = "Git log" })
map("n", "<leader>gb", function()
  S().picker.git_log_line()
end, { desc = "Git blame line" })
map("n", "<leader>gf", function()
  S().picker.git_log_file()
end, { desc = "Git file history" })
map({ "n", "x" }, "<leader>gB", function()
  S().gitbrowse()
end, { desc = "Git browse (open)" })
map({ "n", "x" }, "<leader>gY", function()
  S().gitbrowse({
    open = function(url)
      vim.fn.setreg("+", url)
    end,
    notify = false,
  })
end, { desc = "Git browse (copy)" })

map("n", "<leader>ui", vim.show_pos, { desc = "Inspect pos" })
map("n", "<leader>uI", function()
  vim.treesitter.inspect_tree()
  vim.api.nvim_input("I")
end, { desc = "Inspect tree" })

map("n", "<leader>fT", function()
  S().terminal()
end, { desc = "Terminal (cwd)" })
map("n", "<leader>ft", function()
  S().terminal(nil, { cwd = root() })
end, { desc = "Terminal (root)" })
map({ "n", "t" }, "<c-/>", function()
  S().terminal.focus(nil, { cwd = root() })
end, { desc = "Terminal (root)" })
map({ "n", "t" }, "<c-_>", function()
  S().terminal.focus(nil, { cwd = root() })
end, { desc = "Terminal (root)" })

map("n", "<leader>|", "<C-W>v", { desc = "Split right", remap = true })
map("n", "<leader>wd", "<C-W>c", { desc = "Delete window", remap = true })
map("n", "<leader>ws", "<C-W>s", { desc = "Split below", remap = true })
map("n", "<leader>wv", "<C-W>v", { desc = "Split right", remap = true })
map("n", "<leader>w=", "<C-W>=", { desc = "Equalize windows", remap = true })

map("n", "<leader><tab>l", "<cmd>tablast<cr>", { desc = "Last tab" })
map("n", "<leader><tab>o", "<cmd>tabonly<cr>", { desc = "Close other tabs" })
map("n", "<leader><tab>f", "<cmd>tabfirst<cr>", { desc = "First tab" })
map("n", "<leader><tab><tab>", "<cmd>tabnew<cr>", { desc = "New tab" })
map("n", "<leader><tab>]", "<cmd>tabnext<cr>", { desc = "Next tab" })
map("n", "<leader><tab>d", "<cmd>tabclose<cr>", { desc = "Close tab" })
map("n", "<leader><tab>[", "<cmd>tabprevious<cr>", { desc = "Previous tab" })

vim.api.nvim_create_autocmd("FileType", {
  pattern = "lua",
  callback = function(e)
    map({ "n", "x" }, "<localleader>r", function()
      S().debug.run()
    end, { buffer = e.buf, desc = "Run Lua" })
  end,
})

local pickers = {
  { "<leader>:", "command_history", "Command history" },
  { "<leader>fb", "buffers", "Buffers" },
  { "<leader>fB", "buffers", "Buffers (all)", { hidden = true, nofile = true } },
  { "<leader>fc", "files", "Find config file", function() return { cwd = vim.fn.stdpath("config") } end },
  { "<leader>fg", "git_files", "Find files (git)" },
  { "<leader>fR", "recent", "Recent (cwd)", { filter = { cwd = true } } },
  { "<leader>fp", "projects", "Projects" },
  { "<leader>gd", "git_diff", "Git diff (hunks)" },
  { "<leader>gs", "git_status", "Git status" },
  { "<leader>gS", "git_stash", "Git stash" },
  { "<leader>gi", "gh_issue", "GitHub issues (open)" },
  { "<leader>gI", "gh_issue", "GitHub issues (all)", { state = "all" } },
  { "<leader>gp", "gh_pr", "GitHub PRs (open)" },
  { "<leader>gP", "gh_pr", "GitHub PRs (all)", { state = "all" } },
  { "<leader>sb", "lines", "Buffer lines" },
  { "<leader>sB", "grep_buffers", "Grep open buffers" },
  { "<leader>sg", "grep", "Grep (root)", function() return { cwd = root(), hidden = true } end },
  { "<leader>sw", "grep_word", "Word / selection (root)", function() return { cwd = root() } end, { "n", "x" } },
  { "<leader>sa", "autocmds", "Autocmds" },
  { "<leader>sc", "command_history", "Command history" },
  { "<leader>sC", "commands", "Commands" },
  { "<leader>sD", "diagnostics_buffer", "Buffer diagnostics" },
  { "<leader>sh", "help", "Help pages" },
  { "<leader>sH", "highlights", "Highlights" },
  { "<leader>si", "icons", "Icons" },
  { "<leader>sj", "jumps", "Jumps" },
  { "<leader>sl", "loclist", "Location list" },
  { "<leader>sM", "man", "Man pages" },
  { "<leader>sm", "marks", "Marks" },
  { "<leader>sR", "resume", "Resume" },
  { "<leader>sq", "qflist", "Quickfix list" },
  { "<leader>su", "undo", "Undotree" },
  { "<leader>sS", "lsp_workspace_symbols", "LSP workspace symbols" },
  { "<leader>cl", "lsp_config", "LSP info" },
}

for _, p in ipairs(pickers) do
  local lhs, name, desc, opts, modes = p[1], p[2], p[3], p[4], p[5]
  map(modes or "n", lhs, function()
    local o = type(opts) == "function" and opts() or opts or {}
    S().picker[name](o)
  end, { desc = desc })
end

map("n", "<leader>cR", function()
  S().rename.rename_file()
end, { desc = "Rename file" })
map({ "n", "x" }, "<leader>cc", vim.lsp.codelens.run, { desc = "Run codelens" })
map("n", "<leader>cm", "<cmd>Mason<cr>", { desc = "Mason" })
map("n", "<leader>cA", function()
  vim.lsp.buf.code_action({ context = { only = { "source" }, diagnostics = {} } })
end, { desc = "Source action" })
map("n", "<leader>co", function()
  vim.lsp.buf.code_action({ apply = true, context = { only = { "source.organizeImports" }, diagnostics = {} } })
end, { desc = "Organize imports" })
