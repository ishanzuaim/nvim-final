local opt = vim.opt
opt.guicursor = "i:block"
opt.signcolumn = "yes:1"
opt.termguicolors = true
opt.ignorecase = true
opt.swapfile = false
opt.autoindent = true
opt.expandtab = true
opt.tabstop = 4
opt.softtabstop = 4
opt.shiftwidth = 4
opt.shiftround = true
opt.list = true
opt.number = true
opt.relativenumber = true
opt.numberwidth = 2
opt.wrap = false
opt.cursorline = true
opt.scrolloff = 8
opt.inccommand = "nosplit"
opt.undodir = os.getenv('HOME') .. '/.vim/undodir'
opt.undofile = true
opt.completeopt = { "menuone", "popup", "noinsert" }
opt.winborder = "rounded"
opt.hlsearch = false
opt.tags = { ".tags", "tags" }

vim.cmd.filetype("plugin indent on")


-- ~/.config/nvim-new/lua/keymaps.lua
local map = vim.keymap.set
local s = { silent = true }

vim.g.mapleader = " "

map("n", "<space>", "<Nop>")
map("n", "<C-d>", "<C-d>zz")
map("n", "<C-u>", "<C-u>zz")
map("n", "<Leader>w", "<cmd>w!<CR>", s)
map("n", "<Leader>q", "<cmd>q<CR>", s)
map("n", "<Leader>Q", "<cmd>q!<CR>", s)
map({ "n", "x" }, "<leader>y", '"+y')
map({ "n", "x" }, "<leader>d", '"+d')
map("n", "<leader>chd", '<cmd>lua vim.fn.chdir(vim.fn.expand("%:p:h"))<CR>')
map({ "n", "v", "x" }, "<leader>v", "<Cmd>edit /Users/ishan.zuaim/.config/nvim-new/init.lua<CR>")

vim.keymap.set("n", "]m", function()
    local ok = pcall(vim.cmd, "bmodified")
    if not ok then
        vim.notify("No more unsaved files", vim.log.levels.INFO)
    end
end, { desc = "Next modified buffer" })

local opts = { noremap = true, silent = true }


local autocmd = vim.api.nvim_create_autocmd
local augroup = vim.api.nvim_create_augroup

local highlight_group = augroup('YankHighlight', { clear = true })
autocmd('TextYankPost', {
    pattern = '*',
    callback = function()
        vim.highlight.on_yank({ timeout = 170 })
    end,
    group = highlight_group,
})

vim.api.nvim_create_autocmd('FileType', {
    pattern = { 'bicep', 'markdown', 'rust', 'yaml' },
    callback = function() vim.treesitter.start() end,
})

vim.pack.add({
    { src = "https://github.com/lewis6991/gitsigns.nvim" },
    { src = "https://github.com/vague2k/vague.nvim" },
    { src = "https://github.com/stevearc/oil.nvim" },
    { src = "https://github.com/neovim/nvim-lspconfig" },
    { src = "https://github.com/mason-org/mason.nvim" },
    { src = "https://github.com/saghen/blink.cmp",               version = vim.version.range("^1") },
    { src = "https://github.com/ibhagwan/fzf-lua" },
    { src = "https://github.com/neo451/feed.nvim" },
    { src = "https://tpope.io/vim/sleuth.git" },
    { src = "https://github.com/nvim-treesitter/nvim-treesitter" },
    { src = "https://github.com/christoomey/vim-tmux-navigator" },
    { src = "https://github.com/stevearc/conform.nvim" },
    { src = 'https://github.com/vieitesss/miniharp.nvim' },
    { src = 'https://github.com/ThePrimeagen/vim-be-good' }
})
vim.cmd("colorscheme vague")
vim.cmd(":hi statusline guibg=NONE")


vim.lsp.enable({ "lua_ls", "vtsls", "bicep", "yamlls", "rust_analyzer", "bashls", "eslint", "kotlin_lsp" })
-- map("n", "<Leader>cf", vim.lsp.buf.format)
map("n", "<Leader>e", ":Oil<CR>")

-- require('gitsigns').setup({ signcolumn = false })
require('gitsigns').setup({})
require('oil').setup()
require('mason').setup()
require('blink.cmp').setup({
    fuzzy = { implementation = 'prefer_rust_with_warning' },
    signature = { enabled = true },
    keymap = {
        preset = "default",
        ["<Tab>"] = {},
        ["<S-Tab>"] = {},
        ["<C-b>"] = { "scroll_documentation_down", "fallback" },
        ["<C-f>"] = { "scroll_documentation_up", "fallback" },
        ["<C-l>"] = { "snippet_forward", "fallback" },
        ["<C-h>"] = { "snippet_backward", "fallback" },
        -- ["<C-e>"] = { "hide" },
    },

    appearance = {
        use_nvim_cmp_as_default = true,
        nerd_font_variant = "normal",
    },

    completion = {
        documentation = {
            auto_show = true,
            auto_show_delay_ms = 200,
        }
    },

    cmdline = {
        keymap = {
            preset = 'inherit',
            ['<CR>'] = { 'accept_and_enter', 'fallback' },
        },
    },

    sources = { default = { "lsp" } }
})

local actions = require('fzf-lua.actions')
require('fzf-lua').setup({
    winopts = { backdrop = 85 },
    keymap = {
        builtin = {
            ["<C-f>"] = "preview-page-down",
            ["<C-b>"] = "preview-page-up",
            ["<C-k>"] = "toggle-preview",
        },
        fzf = {
            ["ctrl-a"] = "toggle-all",
            ["ctrl-t"] = "first",
            ["ctrl-g"] = "last",
            ["ctrl-d"] = "half-page-down",
            ["ctrl-u"] = "half-page-up",
        }
    },
    actions = {
        files = {
            ["ctrl-q"] = actions.file_sel_to_qf,
            ["ctrl-j"] = actions.toggle_ignore,
            ["ctrl-h"] = actions.toggle_hidden,
            ["enter"]  = actions.file_edit_or_qf,
        }
    }
})

require("conform").setup({
    formatters_by_ft = {
        javascript      = { "eslint_d", "prettier_d" },
        javascriptreact = { "eslint_d", "prettier_d" },
        typescript      = { "prettierd" },
        typescriptreact = { "eslint_d", "prettier_d" },
        json            = { "prettier_d" },
        yaml            = { "prettier_d" },
        markdown        = { "prettier_d" },
        css             = { "prettier_d" },
        html            = { "prettier_d" },
    },

    format_on_save = function(bufnr)
        return
        -- if vim.b[bufnr].disable_autoformat or vim.g.disable_autoformat then
        --     return
        -- end
        -- return { timeout_ms = 500, lsp_fallback = true }
    end,
})

-- map("n", "<Leader>cf", function()
--     require("conform").format({ async = true })
-- end, { desc = "Format file" })

map("n", "<Leader>cf", function()
    -- format file
    require("conform").format({ async = true })

    -- organize imports via LSP
    vim.lsp.buf.code_action({
        context = { only = { "source.organizeImports" } },
        apply = true,
    })
end, { desc = "Format + organize imports" })

map("n", "<leader>ff", '<cmd>FzfLua files<CR>')
map("n", "<leader>sg", '<cmd>FzfLua live_grep<CR>')
map("n", "<leader>sb", '<cmd>FzfLua grep_curbuf<CR>')

-- Prevent from opening quick fix list with multiple options
vim.keymap.set("n", "gd", function()
    local clients = vim.lsp.get_clients({ bufnr = 0 })
    if #clients == 0 then return end

    local client = clients[1]
    local params = vim.lsp.util.make_position_params(0, client.offset_encoding)

    vim.lsp.buf_request(0, "textDocument/definition", params, function(_, result)
        if not result or vim.tbl_isempty(result) then
            return
        end

        local location = vim.islist(result) and result[1] or result
        vim.lsp.util.show_document(location, client.offset_encoding, {
            focus = true,
            reuse_win = true,
        })
    end)
end, { silent = true })

-- map("n", "gr", "<cmd>FzfLua lsp_references<CR>")

map("n", "gr", function()
    require("fzf-lua").lsp_references({
        includeDeclaration = false,
    })
end)
map("n", "<leader>sw", "<cmd>FzfLua grep_cword<CR>")

map("n", "<leader>cr", "<cmd>FzfLua lsp_rename<CR>")
map("n", "<leader>cr", vim.lsp.buf.rename)

map("n", "<C-w>a", vim.lsp.buf.code_action, { silent = true, desc = "Code actions" })

map('n', '<C-t>', "<cmd>term<cr>")

-- Gitsigns keymaps
map("n", "<leader>ghr", require("gitsigns").reset_hunk, { desc = "Git: revert hunk" })
map("n", "<leader>ghp", require("gitsigns").preview_hunk, { desc = "Git: preview hunk" })
map("n", "<leader>ghb", require("gitsigns").blame_line, { desc = "Git: blame line" })
map("n", "]h", require("gitsigns").next_hunk, { desc = "Next git hunk" })
map("n", "[h", require("gitsigns").prev_hunk, { desc = "Prev git hunk" })

map("n", "<leader>ghd", require("gitsigns").diffthis, { desc = "Git: diff this" })

map("n", "<leader>ght", require("gitsigns").toggle_current_line_blame,
    { desc = "Git: toggle line blame" })


map("n", "<C-h>", "<C-w>h")
map("n", "<C-j>", "<C-w>j")
map("n", "<C-k>", "<C-w>k")
map("n", "<C-l>", "<C-w>l")

map("n", "<leader>sp", function()
    local id = os.date("%Y%m%d-%H%M%S")
    local path = "/tmp/temp-scratch-" .. id .. ".md"
    vim.cmd("edit " .. path)
end, { desc = "Open scratch pad" })

vim.cmd [[
  autocmd BufNewFile,BufRead *.bicep set filetype=bicep
  autocmd BufNewFile,BufRead *.bicepparam set filetype=bicep-params
]]

vim.lsp.config('bicep', {
    cmd = { "bicep-lsp" },
    filetypes = { "bicep", "bicep-params" },
    root_markers = { ".git" },
})

vim.lsp.config('vtsls', {
    root_markers = { "package.json", "tsconfig.json", ".git" },
    settings = {
        vtsls = {
            autoUseWorkspaceTsdk = true,
            experimental = {
                completion = {
                    enableServerSideFuzzyMatch = true,
                },
            },
        },
        typescript = {
            preferences = {
                importModuleSpecifierEnding = "auto",
            },
            updateImportsOnFileMove = { enabled = "always" },
            suggest = {
                completeFunctionCalls = true,
            },
        },
        javascript = {
            preferences = {
                importModuleSpecifierEnding = "auto",
            },
        },
    },
})


require('miniharp').setup({
    autoload = true,         -- load marks for this cwd on startup (default: true)
    autosave = true,         -- save marks for this cwd on exit (default: true)
    show_on_autoload = true, -- show popup list after a successful autoload (default: false)
})

map('n', '<leader>m', require('miniharp').toggle_file, { desc = 'miniharp: toggle file mark' })
map('n', '<leader>l', require('miniharp').show_list, { desc = 'miniharp: list marks' })
map('n', '<leader>c', require('miniharp').clear, { desc = 'miniharp: clear marks' })
map('n', '<C-n>', require('miniharp').next, { desc = 'miniharp: next file mark' })
map('n', '<C-p>', require('miniharp').prev, { desc = 'miniharp: prev file mark' })
