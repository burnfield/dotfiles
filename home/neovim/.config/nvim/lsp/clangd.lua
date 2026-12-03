return {
    cmd = { vim.fn.executable("clangd-19") == 1 and "clangd-19" or "clangd" },
    filetypes = { "cpp", "c", },
    root_markers = {
        "compilecommands.json",
        "WORKSPACE",
        ".git",
    },
}
