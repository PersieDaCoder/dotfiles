vim.lsp.log.set_level(vim.log.levels.OFF)

vim.api.nvim_create_user_command("LspDebug", function()
  vim.lsp.log.set_level(vim.log.levels.DEBUG)
  vim.notify("LSP log: " .. vim.lsp.log.get_filename())
end, {})

local pid = tostring(vim.fn.getpid())

vim.lsp.config("*", {
  capabilities = vim.lsp.protocol.make_client_capabilities(),
  root_markers = { ".git" },
})

vim.lsp.config("lua_ls", {
  cmd = { "lua-language-server" },
  filetypes = { "lua" },
  root_markers = { ".luarc.json", ".luarc.jsonc", "stylua.toml", ".git" },
  settings = {
    Lua = {
      runtime = { version = "LuaJIT" },
      workspace = { checkThirdParty = false, library = { vim.env.VIMRUNTIME } },
      telemetry = { enable = false },
    },
  },
})

vim.lsp.config("vtsls", {
  cmd = { "vtsls", "--stdio" },
  filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
  root_markers = { "tsconfig.json", "jsconfig.json", "package.json", ".git" },
  settings = {
    typescript = {
      inlayHints = { enabled = false },
      tsserver = { maxTsServerMemory = 2048 },
      disableAutomaticTypeAcquisition = true,
    },
    javascript = { inlayHints = { enabled = false } },
  },
})

vim.lsp.config("biome", {
  cmd = { "biome", "lsp-proxy" },
  filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact", "json", "jsonc", "css" },
  root_markers = { "biome.json", "biome.jsonc" },
  workspace_required = true,
})

vim.lsp.config("basedpyright", {
  cmd = { "basedpyright-langserver", "--stdio" },
  filetypes = { "python" },
  root_markers = { "pyproject.toml", "setup.py", "setup.cfg", "requirements.txt", "pyrightconfig.json", ".git" },
  settings = {
    basedpyright = {
      disableOrganizeImports = true,
      analysis = {
        typeCheckingMode = "standard",
        autoImportCompletions = true,
        diagnosticMode = "openFilesOnly",
      },
    },
  },
})

vim.lsp.config("ruff", {
  cmd = { "ruff", "server" },
  filetypes = { "python" },
  root_markers = { "pyproject.toml", "ruff.toml", ".ruff.toml", ".git" },
})

vim.lsp.config("omnisharp", {
  cmd = {
    "OmniSharp", "-z", "--hostPID", pid, "DotNet:enablePackageRestore=false",
    "MsBuild:LoadProjectsOnDemand=true",
    "RoslynExtensionsOptions:EnableAnalyzersSupport=false",
    "RoslynExtensionsOptions:AnalyzeOpenDocumentsOnly=true",
    "RoslynExtensionsOptions:EnableImportCompletion=false",
    "RoslynExtensionsOptions:EnableDecompilationSupport=false",
    "--encoding", "utf-8", "--languageserver",
  },
  filetypes = { "cs" },
  root_markers = { "*.sln", "*.slnx", "*.csproj", "omnisharp.json", ".git" },
  settings = {
    FormattingOptions = { EnableEditorConfigSupport = true, OrganizeImports = false },
    MsBuild = { LoadProjectsOnDemand = true },
    RoslynExtensionsOptions = {
      EnableImportCompletion = false,
      EnableAnalyzersSupport = false,
      AnalyzeOpenDocumentsOnly = true,
      EnableDecompilationSupport = false,
    },
    Sdk = { IncludePrereleases = true },
  },
})

vim.lsp.enable({ "lua_ls", "vtsls", "biome", "basedpyright", "ruff", "omnisharp" })

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("user_lsp", { clear = true }),
  callback = function(e)
    local client = vim.lsp.get_client_by_id(e.data.client_id)
    if not client then
      return
    end
    if client:supports_method("textDocument/completion") then
      vim.lsp.completion.enable(true, client.id, e.buf, { autotrigger = true })
    end
    if client.name == "ruff" then
      client.server_capabilities.hoverProvider = false
    end
    local map = function(lhs, rhs, desc)
      vim.keymap.set("n", lhs, rhs, { buffer = e.buf, desc = desc })
    end
    map("gd", vim.lsp.buf.definition, "Definition")
    map("gD", vim.lsp.buf.declaration, "Declaration")
    map("gy", vim.lsp.buf.type_definition, "Type definition")
    map("<leader>cr", vim.lsp.buf.rename, "Rename")
    map("<leader>ca", vim.lsp.buf.code_action, "Code action")
    map("<leader>cd", vim.diagnostic.open_float, "Line diagnostics")
    map("<leader>cl", "<cmd>checkhealth vim.lsp<cr>", "LSP health")
  end,
})

vim.keymap.set("i", "<Tab>", function()
  if vim.snippet.active({ direction = 1 }) then
    return "<cmd>lua vim.snippet.jump(1)<cr>"
  end
  return vim.fn.pumvisible() == 1 and "<C-n>" or "<Tab>"
end, { expr = true })

vim.keymap.set("i", "<S-Tab>", function()
  if vim.snippet.active({ direction = -1 }) then
    return "<cmd>lua vim.snippet.jump(-1)<cr>"
  end
  return vim.fn.pumvisible() == 1 and "<C-p>" or "<S-Tab>"
end, { expr = true })

vim.keymap.set("i", "<CR>", function()
  return vim.fn.pumvisible() == 1 and vim.fn.complete_info({ "selected" }).selected >= 0 and "<C-y>" or "<CR>"
end, { expr = true })
