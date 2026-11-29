local pack = require("config.pack")

local prettier_files = {
  ".prettierrc", ".prettierrc.json", ".prettierrc.yml", ".prettierrc.yaml", ".prettierrc.js",
  ".prettierrc.cjs", ".prettierrc.mjs", ".prettierrc.toml", "prettier.config.js",
  "prettier.config.cjs", "prettier.config.mjs",
}

local function has_upward(files, ctx)
  return vim.fs.find(files, { path = ctx.dirname, upward = true })[1] ~= nil
end

local loaded = false

local function conform()
  if not loaded then
    loaded = true
    pack.load("conform.nvim", function()
      require("conform").setup({
        default_format_opts = { lsp_format = "fallback", timeout_ms = 1500 },
        formatters_by_ft = {
          lua = { "stylua" },
          sh = { "shfmt" },
          python = { "ruff_fix", "ruff_format", "ruff_organize_imports" },
          javascript = { "biome", "prettier", stop_after_first = true },
          javascriptreact = { "biome", "prettier", stop_after_first = true },
          typescript = { "biome", "prettier", stop_after_first = true },
          typescriptreact = { "biome", "prettier", stop_after_first = true },
          json = { "biome", "prettier", stop_after_first = true },
          jsonc = { "biome", "prettier", stop_after_first = true },
          css = { "biome", "prettier", stop_after_first = true },
          less = { "prettier" },
          html = { "prettier" },
          yaml = { "prettier" },
          markdown = { "prettier" },
          handlebars = { "prettier" },
          cs = { lsp_format = "prefer" },
        },
        formatters = {
          biome = {
            condition = function(_, ctx)
              return has_upward({ "biome.json", "biome.jsonc" }, ctx)
            end,
          },
          prettier = {
            condition = function(_, ctx)
              return has_upward(prettier_files, ctx)
            end,
          },
          shfmt = {
            condition = function(_, ctx)
              return not vim.fs.basename(ctx.filename):match("^%.env")
            end,
          },
        },
      })
    end)
  end
  return require("conform")
end

vim.api.nvim_create_autocmd("BufWritePre", {
  group = vim.api.nvim_create_augroup("user_format", { clear = true }),
  callback = function(e)
    if vim.g.autoformat == false or vim.b[e.buf].autoformat == false then
      return
    end
    conform().format({ bufnr = e.buf })
  end,
})

vim.keymap.set({ "n", "x" }, "<leader>cf", function()
  conform().format()
end, { desc = "Format" })

vim.keymap.set("n", "<leader>uf", function()
  vim.g.autoformat = vim.g.autoformat == false
  vim.notify("autoformat " .. (vim.g.autoformat == false and "off" or "on"))
end, { desc = "Toggle autoformat" })
