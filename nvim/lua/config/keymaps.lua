local pack = require("config.pack")
local map = vim.keymap.set

local function S()
  return pack.snacks()
end

-- Centered floating picker. width/height are fractions of the editor; 0 means
-- full size, since snacks reads a literal 1 as one cell, not 100%.
-- min_width overrides the preset's 120-column floor, which would otherwise
-- clamp the 25% explorer to 120 columns.
local function centered(width, height)
  return {
    preset = "default",
    layout = { width = width, height = height, min_width = 20 },
  }
end

map("n", "<C-h>", "<C-w>h", { desc = "Window left" })
map("n", "<C-j>", "<C-w>j", { desc = "Window down" })
map("n", "<C-k>", "<C-w>k", { desc = "Window up" })
map("n", "<C-l>", "<C-w>l", { desc = "Window right" })
map("n", "<S-h>", "<cmd>bprevious<cr>", { desc = "Prev buffer" })
map("n", "<S-l>", "<cmd>bnext<cr>", { desc = "Next buffer" })
map("n", "<leader>bd", "<cmd>bdelete<cr>", { desc = "Delete buffer" })
map("n", "<leader>bb", "<cmd>e #<cr>", { desc = "Alternate buffer" })
map({ "n", "i", "x", "s" }, "<C-s>", "<cmd>w<cr><esc>", { desc = "Save" })
map("n", "<esc>", "<cmd>nohlsearch<cr><esc>", { desc = "Clear search" })
map("x", "<", "<gv")
map("x", ">", ">gv")
map("n", "j", "v:count == 0 ? 'gj' : 'j'", { expr = true })
map("n", "k", "v:count == 0 ? 'gk' : 'k'", { expr = true })
map("n", "<leader>qq", "<cmd>qa<cr>", { desc = "Quit all" })
map("n", "<leader>xx", function()
  vim.diagnostic.setqflist()
end, { desc = "Diagnostics to quickfix" })
map("n", "]q", "<cmd>cnext<cr>", { desc = "Next quickfix" })
map("n", "[q", "<cmd>cprev<cr>", { desc = "Prev quickfix" })

map("n", "<leader>yp", function()
  local path = vim.fn.expand("%:.")
  vim.fn.setreg("+", path)
  print("Copied path: " .. path)
end, { desc = "Copy file path" })

map("n", "<leader><leader>", function()
  S().picker.files({ hidden = true, ignored = true, layout = centered(0.75, 0.8) })
end, { desc = "Find all files" })
map("n", "<leader>e", function()
  S().picker.explorer({ hidden = true, ignored = true, layout = centered(0.25, 0.8) })
end, { desc = "Explorer" })
map("n", "<leader>E", function()
  S().picker.explorer({ hidden = true, ignored = true, cwd = vim.fs.root(0, ".git") or vim.uv.cwd() })
end, { desc = "Explorer (repo root)" })
map("n", "<leader>ff", function()
  S().picker.files({ hidden = true })
end, { desc = "Find files" })
map("n", "<leader>/", function()
  S().picker.grep({ hidden = true })
end, { desc = "Grep" })
map("n", "<leader>,", function()
  S().picker.buffers()
end, { desc = "Buffers" })
map("n", "<leader>fr", function()
  S().picker.recent()
end, { desc = "Recent files" })
map("n", "<leader>sd", function()
  S().picker.diagnostics()
end, { desc = "Diagnostics" })
map("n", "<leader>ss", function()
  S().picker.lsp_symbols()
end, { desc = "Symbols" })
map("n", "<leader>sk", function()
  S().picker.keymaps()
end, { desc = "Keymaps" })
map("n", "<leader>uC", function()
  S().picker.colorschemes()
end, { desc = "Colorschemes" })
map("n", "gr", function()
  S().picker.lsp_references()
end, { desc = "References" })
map("n", "<leader>fi", function()
  S()
  require("txpick").insert("files")
end, { desc = "Insert file path(s)" })
map("n", "<leader>fI", function()
  S()
  require("txpick").insert("grep")
end, { desc = "Insert path:line (grep)" })

map("n", "<leader>-", "<cmd>Yazi<cr>", { desc = "Yazi (current file)" })
map("n", "<leader>cw", "<cmd>Yazi cwd<cr>", { desc = "Yazi (cwd)" })
map("n", "<c-up>", "<cmd>Yazi toggle<cr>", { desc = "Yazi (resume)" })
map("n", "<leader>yt", "<cmd>Tuxedo<cr>", { desc = "Tuxedo" })
map("n", "<leader>mv", "<cmd>Markview toggle<cr>", { desc = "Markview toggle" })
map("n", "<leader>ms", "<cmd>Markview splitToggle<cr>", { desc = "Markview split" })

local function git_root(dir)
  return vim.fs.root(dir or vim.api.nvim_buf_get_name(0), ".git") or vim.uv.cwd()
end

map("n", "<leader>gg", function()
  S().lazygit({ cwd = git_root() })
end, { desc = "Lazygit (repo of file)" })

map("n", "<leader>gm", function()
  local apps = {
    { name = "TMRW-XP-POC (frontend)", dir = vim.fn.expand("~/coding/SXP/apps/TMRW-XP-POC") },
    { name = "TMRW-Graph (backend)", dir = vim.fn.expand("~/coding/SXP/apps/TMRW-Graph") },
    { name = "sxp-data-validator (TMRW-Admin)", dir = vim.fn.expand("~/coding/SXP/apps/sxp-data-validator") },
  }
  vim.ui.select(apps, {
    prompt = "lazygit repo",
    format_item = function(app)
      return app.name
    end,
  }, function(app)
    if app then
      S().lazygit({ cwd = app.dir })
    end
  end)
end, { desc = "Lazygit (pick SXP app)" })

local function e2e_root()
  local found = vim.fs.find({ "playwright.config.ts" }, { upward = true, path = vim.fn.expand("%:p:h") })[1]
  return found and vim.fs.dirname(found) or vim.uv.cwd()
end

local function term(cmd)
  return function()
    S().terminal.open(cmd, {
      cwd = e2e_root(),
      interactive = true,
      win = { style = "terminal", position = "float", width = 0.9, height = 0.9 },
    })
  end
end

map("n", "<leader>tt", term("bun run tui"), { desc = "E2E: TUI" })
map("n", "<leader>ta", term("bunx playwright test"), { desc = "E2E: run all" })
map("n", "<leader>tf", function()
  term("bunx playwright test " .. vim.fn.expand("%:p"))()
end, { desc = "E2E: current file" })
map("n", "<leader>tl", function()
  term("bunx playwright test " .. vim.fn.expand("%:p") .. ":" .. vim.fn.line("."))()
end, { desc = "E2E: test at cursor" })
map("n", "<leader>tr", term("bunx playwright show-report"), { desc = "E2E: HTML report" })

map("n", "<leader>nr", "<cmd>Dotnet run<cr>", { desc = "Dotnet: run" })
map("n", "<leader>nb", "<cmd>Dotnet build<cr>", { desc = "Dotnet: build" })
map("n", "<leader>nt", "<cmd>Dotnet testrunner<cr>", { desc = "Dotnet: test runner" })
map("n", "<leader>nd", "<cmd>Dotnet debug<cr>", { desc = "Dotnet: debug" })

map("n", "<leader>db", function()
  pack.dap().toggle_breakpoint()
end, { desc = "Breakpoint" })
map("n", "<leader>dc", function()
  pack.dap().continue()
end, { desc = "Continue" })
map("n", "<leader>di", function()
  pack.dap().step_into()
end, { desc = "Step into" })
map("n", "<leader>do", function()
  pack.dap().step_over()
end, { desc = "Step over" })
map("n", "<leader>dO", function()
  pack.dap().step_out()
end, { desc = "Step out" })
map("n", "<leader>dr", function()
  pack.dap().repl.toggle()
end, { desc = "REPL" })

vim.api.nvim_create_autocmd("FileType", {
  pattern = { "http", "rest" },
  callback = function(e)
    local o = { buffer = e.buf }
    map("n", "<leader>rs", function()
      require("kulala").run()
    end, vim.tbl_extend("force", o, { desc = "HTTP: send" }))
    map("n", "<leader>rp", function()
      require("kulala").jump_prev()
    end, vim.tbl_extend("force", o, { desc = "HTTP: prev" }))
    map("n", "<leader>rn", function()
      require("kulala").jump_next()
    end, vim.tbl_extend("force", o, { desc = "HTTP: next" }))
  end,
})
