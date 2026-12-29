-- import nvim-treesitter plugin safely
local status, treesitter = pcall(require, "nvim-treesitter")
if not status then
    return
end

-- install these language parsers (no-op if already installed)
treesitter.install({
    "json",
    "yaml",
    "markdown",
    "bash",
    "lua",
    "vim",
    "dockerfile",
    "gitignore",
    "go",
    "python",
    "toml",
})

-- enable syntax highlighting and indentation for a buffer
local function start(buf, lang)
    if not vim.api.nvim_buf_is_valid(buf) or not pcall(vim.treesitter.start, buf, lang) then
        return
    end
    if vim.treesitter.query.get(lang, "indents") then
        vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
end

local available = treesitter.get_available()

vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("chad_treesitter", { clear = true }),
    callback = function(ev)
        local lang = vim.treesitter.language.get_lang(ev.match)
        if not vim.tbl_contains(available, lang) then
            return
        end
        if vim.tbl_contains(treesitter.get_installed(), lang) then
            start(ev.buf, lang)
            return
        end
        -- auto install the parser, then enable it
        treesitter.install(lang):await(vim.schedule_wrap(function()
            start(ev.buf, lang)
        end))
    end,
})

-- autotagging (nvim-ts-autotag plugin)
local autotag_status, autotag = pcall(require, "nvim-ts-autotag")
if autotag_status then
    autotag.setup()
end
