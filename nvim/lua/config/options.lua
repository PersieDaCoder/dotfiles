local o = vim.o

o.number = true
o.relativenumber = true
o.signcolumn = "yes"
o.cursorline = true
o.termguicolors = true
o.wrap = false
o.scrolloff = 4
o.sidescrolloff = 8
o.laststatus = 3
o.showmode = false
o.winborder = "rounded"
o.pumheight = 12
o.splitright = true
o.splitbelow = true
o.splitkeep = "screen"
o.mouse = "a"
o.confirm = true
o.undofile = true
o.swapfile = false
o.updatetime = 200
o.timeoutlen = 300
o.ignorecase = true
o.smartcase = true
o.inccommand = "nosplit"
o.expandtab = true
o.shiftwidth = 2
o.tabstop = 2
o.shiftround = true
o.smartindent = true
o.breakindent = true
o.linebreak = true
o.virtualedit = "block"
o.jumpoptions = "view"
o.list = true
o.listchars = "tab:» ,trail:·,nbsp:␣"
o.fillchars = "eob: ,fold: "
o.foldmethod = "indent"
o.foldlevelstart = 99
o.foldtext = ""
o.grepprg = "rg --vimgrep --smart-case"
o.grepformat = "%f:%l:%c:%m"
o.completeopt = "menu,menuone,noselect,fuzzy"
o.clipboard = "unnamedplus"
o.shortmess = "ltToOCFSW"
o.statusline = "%<%f %m%r%h%w%=%{v:lua.StatusDiag()} %y %l:%c "

function _G.StatusDiag()
  local c = vim.diagnostic.count(0)
  local s = {}
  for sev, icon in pairs({ [1] = "E", [2] = "W", [3] = "I", [4] = "H" }) do
    if c[sev] then
      s[#s + 1] = icon .. c[sev]
    end
  end
  return table.concat(s, " ")
end

vim.diagnostic.config({
  severity_sort = true,
  update_in_insert = false,
  virtual_text = { spacing = 4, prefix = "●" },
  float = { border = "rounded", source = true },
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = "E",
      [vim.diagnostic.severity.WARN] = "W",
      [vim.diagnostic.severity.INFO] = "I",
      [vim.diagnostic.severity.HINT] = "H",
    },
  },
})

if vim.env.SSH_TTY or vim.env.SSH_CONNECTION then
  o.cursorline = false
  o.relativenumber = false
  o.updatetime = 400
  vim.diagnostic.config({ virtual_text = false })
end
