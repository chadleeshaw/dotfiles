-- vim.filetype.add takes priority over the built-in "salt" filetype
local function detect_sls(_, bufnr)
    local first_line = vim.api.nvim_buf_get_lines(bufnr, 0, 1, false)[1] or ""
    return vim.startswith(first_line, "#!py") and "python" or "sls"
end

vim.filetype.add({
    extension = { sls = detect_sls },
    filename = { Saltfile = detect_sls },
})
