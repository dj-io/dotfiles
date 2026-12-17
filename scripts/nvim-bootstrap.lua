-- Headless bootstrap for the LazyVim config.
-- Installs every Mason tool / LSP server and treesitter parser the config
-- asks for, and BLOCKS until done (LazyVim normally does this lazily on
-- first launch, which gets killed when running headless).
--
-- Usage: nvim --headless -c "luafile scripts/nvim-bootstrap.lua"
-- Exits 0 on success, 1 on any failure (never hangs on a Lua error).

local TIMEOUT = 20 * 60 * 1000

local function log(msg)
  io.stdout:write(msg .. "\n")
  io.stdout:flush()
end

local function run()
  local failed = {}
  local Config = require("lazy.core.config")
  local Plugin = require("lazy.core.plugin")

  local function opts(name)
    local p = Config.spec.plugins[name]
    return p and Plugin.values(p, "opts", false) or {}
  end

  -- Loading these may make LazyVim start its own background installs;
  -- we handle that below by waiting on anything already in flight.
  require("lazy").load({ plugins = { "mason.nvim", "mason-lspconfig.nvim", "nvim-treesitter" } })

  -- 1. Collect Mason packages: explicit tools + enabled LSP servers ---------
  local wanted, seen = {}, {}
  local function add(name)
    if name and not seen[name] then
      seen[name] = true
      table.insert(wanted, name)
    end
  end

  for _, tool in ipairs(opts("mason.nvim").ensure_installed or {}) do
    add(tool)
  end

  local to_pkg = require("mason-lspconfig").get_mappings().lspconfig_to_package
  for server, cfg in pairs(opts("nvim-lspconfig").servers or {}) do
    if server ~= "*" and cfg ~= false then
      cfg = type(cfg) == "table" and cfg or {}
      if cfg.enabled ~= false and cfg.mason ~= false then
        add(to_pkg[server])
      end
    end
  end

  -- 2. Install missing Mason packages and wait for all of them --------------
  local registry = require("mason-registry")
  local refreshed = false
  registry.refresh(function()
    refreshed = true
  end)
  vim.wait(60000, function()
    return refreshed
  end, 200)

  local pkgs = {}
  for _, name in ipairs(wanted) do
    local ok, pkg = pcall(registry.get_package, name)
    if not ok then
      table.insert(failed, "mason: " .. name .. " (not in registry)")
    else
      table.insert(pkgs, pkg)
      if pkg:is_installed() then
        -- nothing to do
      elseif pkg:is_installing() then
        log("mason: waiting on " .. name)
      else
        log("mason: installing " .. name)
        pkg:install()
      end
    end
  end

  local done = vim.wait(TIMEOUT, function()
    for _, pkg in ipairs(pkgs) do
      if pkg:is_installing() then
        return false
      end
    end
    return true
  end, 500)
  if not done then
    table.insert(failed, "mason: timed out waiting for installs")
  end
  local installed = 0
  for _, pkg in ipairs(pkgs) do
    if pkg:is_installed() then
      installed = installed + 1
    else
      table.insert(failed, "mason: " .. pkg.name .. " failed to install (see :Mason / :MasonLog)")
    end
  end
  log(("mason: %d/%d packages installed"):format(installed, #wanted))

  -- 3. Treesitter parsers ----------------------------------------------------
  local parsers = opts("nvim-treesitter").ensure_installed or {}
  if #parsers > 0 then
    log("treesitter: ensuring " .. #parsers .. " parsers")
    require("nvim-treesitter").install(parsers):wait(TIMEOUT)
    local have = {}
    for _, p in ipairs(require("nvim-treesitter").get_installed()) do
      have[p] = true
    end
    for _, p in ipairs(parsers) do
      if not have[p] then
        table.insert(failed, "treesitter: " .. p)
      end
    end
  end

  return failed
end

local ok, result = xpcall(run, debug.traceback)
if not ok then
  log("ERROR: " .. tostring(result))
  vim.cmd("cq 1")
elseif #result > 0 then
  log("FAILED:\n  " .. table.concat(result, "\n  "))
  vim.cmd("cq 1")
else
  log("bootstrap: done")
  vim.cmd("qa!")
end
