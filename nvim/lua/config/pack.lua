local M = {}

local function gh(repo, extra)
  return vim.tbl_extend("force", { src = "https://github.com/" .. repo }, extra or {})
end

local specs = {
  gh("catppuccin/nvim", { name = "catppuccin" }),
  gh("nvim-treesitter/nvim-treesitter", { version = "main" }),
  gh("folke/snacks.nvim"),
  gh("nvim-lua/plenary.nvim"),
  gh("mikavilpas/yazi.nvim"),
  gh("stevearc/conform.nvim"),
  gh("mason-org/mason.nvim"),
  gh("GustavEikaas/easy-dotnet.nvim"),
  gh("mfussenegger/nvim-dap"),
  gh("mistweaverco/kulala.nvim"),
  gh("OXY2DEV/markview.nvim"),
  gh("IogaMaster/tuxedo.nvim"),
}

vim.api.nvim_create_autocmd("PackChanged", {
  callback = function(ev)
    local d = ev.data
    if d.spec.name == "nvim-treesitter" and d.kind ~= "delete" then
      vim.schedule(function()
        vim.cmd.packadd("nvim-treesitter")
        pcall(function()
          require("nvim-treesitter").update()
        end)
      end)
    end
  end,
})

vim.pack.add(specs, { load = function() end, confirm = false })

local done = {}

function M.load(name, setup)
  if done[name] then
    return
  end
  done[name] = true
  vim.cmd.packadd(name)
  if setup then
    setup()
  end
end

function M.snacks()
  M.load("snacks.nvim", function()
    require("snacks").setup({
      animate = { enabled = false },
      notifier = { enabled = false },
      picker = { enabled = true },
      explorer = { enabled = true, replace_netrw = false },
      lazygit = { enabled = true },
      terminal = { enabled = true },
      input = { enabled = true },
    })
    vim.api.nvim_set_hl(0, "SnacksPickerPathHidden", { link = "SnacksPickerFile" })
    vim.api.nvim_set_hl(0, "SnacksPickerPathIgnored", { link = "SnacksPickerFile" })
    vim.api.nvim_set_hl(0, "SnacksPickerDirectory", { link = "Directory" })
  end)
  return require("snacks")
end

function M.on(ev, pattern, fn)
  vim.api.nvim_create_autocmd(ev, { pattern = pattern, once = true, callback = fn })
end

M.load("catppuccin", function()
  require("catppuccin").setup({ flavour = "mocha", transparent_background = true })
end)
vim.cmd.colorscheme("catppuccin")

M.load("nvim-treesitter", function()
  require("nvim-treesitter").setup()
end)

local parsers = {
  "bash", "c_sharp", "css", "diff", "html", "http", "javascript", "json",
  "lua", "luadoc", "markdown", "markdown_inline", "python", "query", "regex",
  "tsx", "typescript", "vim", "vimdoc", "xml", "yaml", "toml", "sql",
}

vim.api.nvim_create_user_command("TSSync", function()
  require("nvim-treesitter").install(parsers, { force = true })
end, {})

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("ts_start", { clear = true }),
  callback = function(ev)
    local lang = vim.treesitter.language.get_lang(ev.match)
    if lang and pcall(vim.treesitter.start, ev.buf, lang) then
      vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})

vim.api.nvim_create_user_command("Mason", function()
  M.load("mason.nvim", function()
    require("mason").setup()
  end)
  vim.cmd("Mason")
end, {})

vim.api.nvim_create_user_command("Yazi", function(o)
  M.load("yazi.nvim", function()
    M.snacks()
    require("yazi").setup({
      open_for_directories = false,
      keymaps = { show_help = "<f1>" },
      floating_window_scaling_factor = 0.9,
      yazi_floating_window_border = "rounded",
      yazi_floating_window_winblend = 0,
    })
  end)
  vim.cmd("Yazi " .. o.args)
end, { nargs = "*" })

local function easy_dotnet()
  M.load("plenary.nvim")
  M.load("easy-dotnet.nvim", function()
    require("easy-dotnet").setup({
      lsp = { enabled = false },
      test_runner = { enable_buffer_test_execution = true },
    })
  end)
end

vim.api.nvim_create_user_command("Dotnet", function(o)
  M.load("nvim-dap")
  easy_dotnet()
  vim.cmd("Dotnet " .. o.args)
end, { nargs = "*" })

M.on("FileType", { "http", "rest" }, function()
  M.load("kulala.nvim", function()
    require("kulala").setup({})
  end)
end)

M.on("FileType", "markdown", function()
  M.load("markview.nvim", function()
    require("markview").setup({
      preview = { modes = { "n", "c", "no" }, hybrid_modes = { "n" } },
    })
  end)
end)

vim.api.nvim_create_user_command("Tuxedo", function()
  M.load("tuxedo.nvim", function()
    require("tuxedo").setup({ create_todo_file = true, width_ratio = 0.95, height_ratio = 0.80 })
  end)
  vim.cmd("Tuxedo")
end, {})

function M.dap()
  M.load("nvim-dap")
  return require("dap")
end

function M.easy_dotnet()
  easy_dotnet()
end

return M
