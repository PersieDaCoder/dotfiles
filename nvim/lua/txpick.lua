-- Snacks picker launched from a tmux popup (see ~/.local/bin/tx-pick).
-- Confirmed paths are typed into the pane behind the popup, then nvim quits.
-- Paths are relative to nvim's cwd (= that pane's cwd, e.g. monorepo root).
local M = {}

local function send(text)
  local pane = vim.env.TX_PICK_PANE
  if pane and pane ~= "" then
    vim.fn.system({ "tmux", "send-keys", "-t", pane, "-l", text })
  else
    vim.fn.setreg("+", vim.trim(text))
  end
end

---@param source? "files"|"grep"
function M.run(source)
  local Snacks = require("config.pack").snacks()
  source = source or "files"
  local done = false

  Snacks.picker.pick(source, {
    hidden = true,
    ignored = false, -- skip node_modules/bin/obj; use tx-env for .env files
    confirm = function(picker)
      local out = {}
      for _, item in ipairs(picker:selected({ fallback = true })) do
        local path = vim.fn.fnamemodify(Snacks.picker.util.path(item), ":.")
        if source == "grep" and item.pos then
          path = path .. ":" .. item.pos[1]
        end
        out[#out + 1] = path
      end
      done = true
      picker:close()
      if #out > 0 then
        send(table.concat(out, " ") .. " ")
      end
    end,
    on_close = function()
      vim.schedule(function()
        vim.cmd("qa!")
      end)
    end,
  })
  return done
end

-- Insert picked path(s) at cursor in the current buffer.
-- For Claude Code's Ctrl+G (prompt opens in $EDITOR): pick, :wq, prompt keeps the paths.
---@param source? "files"|"grep"
function M.insert(source)
  local Snacks = require("config.pack").snacks()
  source = source or "files"
  Snacks.picker.pick(source, {
    hidden = true,
    ignored = false,
    confirm = function(picker)
      local out = {}
      for _, item in ipairs(picker:selected({ fallback = true })) do
        local path = vim.fn.fnamemodify(Snacks.picker.util.path(item), ":.")
        if source == "grep" and item.pos then
          path = path .. ":" .. item.pos[1]
        end
        out[#out + 1] = path
      end
      picker:close()
      vim.schedule(function()
        vim.api.nvim_put({ table.concat(out, " ") .. " " }, "c", true, true)
      end)
    end,
  })
end

return M
