-- conform formats a temp copy named `.conform.<random>.<name>`, so yamlfmt's own
-- path excludes stop matching. Re-state them against the real buffer path.
local excluded = {
  "%.sops%.ya?ml$",
  "/Pulumi%.[^/]+%.ya?ml$",
  "/swagger%.ya?ml$",
}

return {
  -- Formatter: use yamlfmt for yaml
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        yaml = { "yamlfmt" },
      },
      formatters = {
        yamlfmt = {
          -- The bundled recipe pipes stdin, which skips the exclude list entirely.
          args = { "$FILENAME" },
          stdin = false,
          -- Excludes resolve against cwd, so run from the root that owns the config.
          cwd = function(_, ctx)
            return vim.fs.root(ctx.dirname, { ".yamlfmt.yml", ".yamlfmt.yaml", ".yamlfmt", ".git" })
          end,
          condition = function(_, ctx)
            local path = vim.api.nvim_buf_get_name(ctx.buf)
            for _, pattern in ipairs(excluded) do
              if path:match(pattern) then
                return false
              end
            end
            return true
          end,
        },
      },
    },
  },
}
