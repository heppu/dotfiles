return {
  "mfussenegger/nvim-lint",
  opts = function(_, opts)
    local golangcilint = require("lint").linters.golangcilint
    golangcilint.cmd = vim.fn.expand("~/go/bin/golangci-lint")

    vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost" }, {
      pattern = "*.go",
      callback = function(ev)
        golangcilint.cwd = vim.fs.root(ev.buf, { "go.work", "go.mod" })
      end,
    })

    return opts
  end,
}
