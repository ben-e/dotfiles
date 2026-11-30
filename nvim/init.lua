-- Ben Ewing
-- 2026-03-16

-- Options ---------------------------------------------------------------------
-- Leader and local leader
vim.g.mapleader = "\\"
vim.g.maplocalleader = ","

-- Files
vim.o.undofile = true -- Persistent undo across sessions
vim.o.backup = false -- Don't create backup files
vim.o.writebackup = false -- Don't create backup before overwriting
vim.o.swapfile = false -- Don't create swap files

-- Clipboard
vim.schedule(function()
	vim.o.clipboard = "unnamedplus"
end)

-- Interaction
vim.o.updatetime = 250 -- Faster CursorHold events

-- Search with smart case
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.infercase = true
vim.o.inccommand = "split"

-- Indentation
vim.o.smartindent = true
vim.o.tabstop = 2
vim.o.shiftwidth = 2
vim.o.shiftround = true
vim.o.expandtab = true

-- Wrapping (breakindent/linebreak take effect when wrap is toggled on)
vim.o.wrap = false
vim.o.breakindent = true -- Indent wrapped lines to match start
vim.o.linebreak = true -- Wrap at word boundaries

-- UI
vim.o.virtualedit = "block" -- Allow cursor past end of line in visual block mode
vim.o.scrolloff = 8 -- Keep 8 lines visible above/below cursor
vim.o.number = true -- Show line numbers
vim.o.cursorline = true -- Highlight current line
vim.o.signcolumn = "yes" -- Always show sign column to avoid text shifting
vim.o.list = true -- Show whitespace characters
vim.o.listchars = "tab:» ,trail:·,nbsp:␣"

-- Splits
vim.o.splitbelow = true
vim.o.splitright = true
vim.o.splitkeep = "screen" -- Keep text on screen the same when splitting

-- Completion
vim.o.completeopt = "menuone,noselect,popup"

-- Plugins ---------------------------------------------------------------------
vim.pack.add({ "https://github.com/nvim-treesitter/nvim-treesitter" })
vim.pack.add({ "https://github.com/stevearc/conform.nvim" })
vim.pack.add({ "https://github.com/nvim-mini/mini.nvim" })
-- vim.pack.add({ "https://github.com/zenbones-theme/zenbones.nvim" })
vim.pack.add({ { src = "https://github.com/saghen/blink.lib" } })
vim.pack.add({ { src = "https://github.com/saghen/blink.cmp" } })

-- Colorscheme -----------------------------------------------------------------
vim.cmd.colorscheme("miniwinter")

vim.keymap.set("n", "<leader>b", function()
	if vim.o.background == "dark" then
		vim.o.background = "light"
	else
		vim.o.background = "dark"
	end
end)

-- Mini: Editing ---------------------------------------------------------------
require("mini.ai").setup()
require("mini.pairs").setup()
require("mini.surround").setup()
require("mini.comment").setup({
	mappings = {
		comment = "<leader>c",
		comment_line = "<leader>c",
		comment_visual = "<leader>c",
		textobject = "<leader>c",
	},
})

-- Treesitter ------------------------------------------------------------------
require("nvim-treesitter").setup({
	auto_install = true,
	highlight = {
		enable = true,
		additional_vim_regex_highlighting = false,
	},
	indent = { enable = true },
})

-- LSP + Completion -----------------------------------------------------------
require("blink.cmp").setup()

-- LSPs
vim.lsp.enable("clangd")
vim.lsp.enable("rust_analyzer")
vim.lsp.enable("ty")

-- Go to definition
vim.keymap.set("n", "gd", vim.lsp.buf.definition, { buffer = true })

-- Show diagnostics under cursor
vim.api.nvim_create_autocmd({ "CursorHold" }, {
	callback = function()
		vim.diagnostic.open_float(nil, {
			focus = false,
			scope = "cursor",
		})
	end,
})

-- File Explorer ---------------------------------------------------------------
require("mini.icons").setup()
local mini_files = require("mini.files")
vim.keymap.set("n", "<leader>e", function()
	if not mini_files.close() then
		mini_files.open()
	end
end)

-- Formatting ------------------------------------------------------------------
local conform = require("conform")
conform.setup({
	formatters_by_ft = {
		lua = { "stylua", lsp_format = "fallback" },
		python = { "ruff_format", lsp_format = "fallback" },
		rust = { "rustfmt", lsp_format = "fallback" },
	},
})

vim.keymap.set("n", "<leader>f", function()
	conform.format({ async = true, lsp_format = "fallback" })
end)

-- Keymaps: Navigation ---------------------------------------------------------
-- Keep these or drop them in favor of Rex primitives?

-- Buffer navigation
vim.keymap.set("n", "<s-l>", ":bnext<cr>")
vim.keymap.set("n", "<s-h>", ":bprevious<cr>")
vim.keymap.set("n", "<s-q>", require("mini.bufremove").delete)

-- Window navigation (wincmd works in terminal mode)
vim.keymap.set({ "n", "t" }, "<C-h>", "<cmd>wincmd h<cr>")
vim.keymap.set({ "n", "t" }, "<C-j>", "<cmd>wincmd j<cr>")
vim.keymap.set({ "n", "t" }, "<C-k>", "<cmd>wincmd k<cr>")
vim.keymap.set({ "n", "t" }, "<C-l>", "<cmd>wincmd l<cr>")
vim.keymap.set({ "n", "t" }, "<C-q>", "<cmd>wincmd q<cr>")

-- Window resizing
vim.keymap.set({ "n", "t" }, "<C-=>", "<cmd>wincmd +<cr>")
vim.keymap.set({ "n", "t" }, "<C-->", "<cmd>wincmd -<cr>")
vim.keymap.set({ "n", "t" }, "<C-.>", "<cmd>wincmd <<cr>")
vim.keymap.set({ "n", "t" }, "<C-,>", "<cmd>wincmd ><cr>")

-- Keymaps: Misc ---------------------------------------------------------------

-- Escape to erase search highlights
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>")

-- Adjust indentation without leaving visual mode
vim.keymap.set({ "n", "v" }, "<", "<gv")
vim.keymap.set({ "n", "v" }, ">", ">gv")

-- Autocommands: Misc ----------------------------------------------------------
vim.api.nvim_create_autocmd("TextYankPost", {
	callback = function()
		vim.hl.on_yank()
	end,
})

-- Resize splits if the neovim window is resized
vim.api.nvim_create_autocmd({ "VimResized" }, {
	callback = function()
		local current_tab = vim.fn.tabpagenr()
		vim.cmd("tabdo wincmd =")
		vim.cmd("tabnext " .. current_tab)
	end,
})

-- Wrap and check for spelling in text filetypes
vim.api.nvim_create_autocmd("FileType", {
	pattern = { "text", "gitcommit", "markdown" },
	callback = function()
		vim.opt_local.wrap = true
		vim.opt_local.spell = true
	end,
})
