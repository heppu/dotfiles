return {
  "mfussenegger/nvim-lint",
  opts = function(_, opts)
    local golangcilint = require("lint").linters.golangcilint
    local fallback = vim.fn.expand("~/go/bin/golangci-lint")

    -- golangci-lint refuses to run when the Go version it was built with is older
    -- than the one the module targets. Repos that pin it via a go.mod tool directive
    -- build it with their own toolchain, so prefer `go tool -n` over the global binary.
    local cache = {}
    local pending = {}

    local function go_root(buf)
      return vim.fs.root(buf, { "go.work", "go.mod" })
    end

    local function cache_key(root)
      local stat = root and vim.uv.fs_stat(root .. "/go.mod")
      return stat and root .. ":" .. tostring(stat.mtime.sec) or nil
    end

    local function spawn(root, on_exit)
      return vim.system({ "go", "tool", "-n", "golangci-lint" }, { cwd = root, text = true }, on_exit)
    end

    local function resolve(res)
      return res.code == 0 and vim.trim(res.stdout) or fallback
    end

    -- Populate the cache in the background so linting doesn't have to wait for it.
    local function warm(root)
      local key = cache_key(root)
      if not key or cache[key] or pending[key] then
        return
      end
      pending[key] = true
      spawn(root, function(res)
        cache[key] = resolve(res)
        pending[key] = nil
      end)
    end

    golangcilint.cmd = function()
      local root = go_root(0)
      local key = cache_key(root)
      if not key then
        return fallback
      end
      if not cache[key] then
        cache[key] = resolve(spawn(root):wait(60000))
      end
      return cache[key]
    end

    vim.api.nvim_create_autocmd({ "BufEnter", "BufReadPost", "BufWritePost" }, {
      pattern = "*.go",
      callback = function(ev)
        local root = go_root(ev.buf)
        golangcilint.cwd = root
        warm(root)
      end,
    })

    return opts
  end,
}
