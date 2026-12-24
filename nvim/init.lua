vim.g.mapleader = " "

local o = vim.opt
o.number = true
o.relativenumber = true
o.cursorline = true
o.cursorlineopt = "number"      -- destaca só o número, sem faixa de fundo
o.signcolumn = "yes"
o.expandtab = true
o.shiftwidth = 4
o.tabstop = 4
o.smartindent = true
o.ignorecase = true
o.smartcase = true
o.mouse = "a"
o.clipboard = "unnamedplus"
o.termguicolors = true
o.scrolloff = 8
o.completeopt = { "menu", "menuone", "noselect" }

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable",
    "https://github.com/folke/lazy.nvim.git", lazypath })
end
o.rtp:prepend(lazypath)

require("lazy").setup({
  { "folke/tokyonight.nvim", priority = 1000, config = function()
      require("tokyonight").setup({
        style = "night",
        transparent = true,
        styles = { sidebars = "transparent", floats = "transparent" },
        on_highlights = function(hl)
          for _, g in ipairs({ "Normal", "NormalNC", "NormalFloat", "FloatBorder",
              "SignColumn", "Pmenu", "StatusLine", "StatusLineNC",
              "TabLine", "TabLineFill", "NvimTreeNormal", "NvimTreeNormalNC" }) do
            hl[g] = vim.tbl_extend("force", hl[g] or {}, { bg = "NONE" })
          end
          hl.LineNr = { fg = "#00f0ff" }
          hl.LineNrAbove = { fg = "#5a6a99" }
          hl.LineNrBelow = { fg = "#5a6a99" }
          hl.CursorLineNr = { fg = "#ff2a6d", bold = true }
          hl.WinSeparator = { fg = "#ff2a6d" }
        end,
      })
      vim.cmd.colorscheme("tokyonight")
  end },
  { "nvim-lualine/lualine.nvim", dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      local theme = require("lualine.themes.tokyonight")
      for _, mode in pairs(theme) do
        for _, part in pairs(mode) do
          if part ~= mode.a then part.bg = "NONE" end
        end
      end
      require("lualine").setup({ options = { theme = theme } })
  end },
  { "nvim-tree/nvim-tree.lua", opts = {} },
  { "nvim-telescope/telescope.nvim", dependencies = { "nvim-lua/plenary.nvim" } },
  { "windwp/nvim-autopairs", opts = {} },
  { "lewis6991/gitsigns.nvim", opts = {} },
  { "folke/which-key.nvim", opts = {} },
  { "neovim/nvim-lspconfig" },
})

local map = vim.keymap.set
map("n", "<leader>e", "<cmd>NvimTreeToggle<cr>", { desc = "Arquivos" })
map("n", "<leader>f", "<cmd>Telescope find_files<cr>", { desc = "Buscar arquivo" })
map("n", "<leader>g", "<cmd>Telescope live_grep<cr>", { desc = "Buscar texto" })

vim.lsp.enable({ "pyright", "jdtls", "nil_ls" })
vim.diagnostic.config({ virtual_text = true })
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if client:supports_method("textDocument/completion") then
      vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
    end
  end,
})
