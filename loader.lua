--[[
    RENZHUB LOADER
    Author: Vero
    Repo: renzhub
    Executor: Delta / Fluxus / Hydrogen
    Usage:
        loadstring(game:HttpGet("https://raw.githubusercontent.com/RENZHUB/renzhub/refs/heads/main/RENZHUB.lua", true))()
]]

local RENZHUB = {}
RENZHUB.__index = RENZHUB

-- ============================================================
-- CONFIG — SEMUA UDAH DIISI, NGGAK ADA SLOT KOSONG
-- ============================================================
local CONFIG = {
    Name    = "RENZHUB",
    Version = "1.0.0",
    User    = "RENZHUB",
    Repo    = "renzhub",
    Branch  = "main",
    Debug   = true,
}

CONFIG.BaseURL = string.format(
    "https://raw.githubusercontent.com/%s/%s/refs/heads/%s/",
    CONFIG.User, CONFIG.Repo, CONFIG.Branch
)

-- ============================================================
-- UTIL
-- ============================================================
local function log(...)
    if CONFIG.Debug then
        print("[RENZHUB]", ...)
    end
end

local function fetch(path)
    local url = CONFIG.BaseURL .. path
    local ok, res = pcall(game.HttpGet, game, url, true)
    if not ok or type(res) ~= "string" or res == "" then
        log("FETCH GAGAL:", url)
        return nil
    end
    return res
end

local function loadModule(path)
    local src = fetch(path)
    if not src then return nil end
    local fn, err = loadstring(src, "@RENZHUB/" .. path)
    if not fn then
        log("SYNTAX ERROR:", path, err)
        return nil
    end
    local ok, mod = pcall(fn)
    if not ok then
        log("RUNTIME ERROR:", path, mod)
        return nil
    end
    return mod
end

-- ============================================================
-- REGISTRY
-- ============================================================
RENZHUB.Modules = {}

function RENZHUB:Register(name, mod)
    self.Modules[name] = mod
    log("Module terdaftar:", name)
end

function RENZHUB:Get(name)
    return self.Modules[name]
end

-- ============================================================
-- ANTI-IDLE
-- ============================================================
local function installAntiIdle()
    local ok, VirtualUser = pcall(function()
        return game:GetService("VirtualUser")
    end)
    if not ok then return end
    local plr = game:GetService("Players").LocalPlayer
    if not plr then return end
    plr.Idled:Connect(function()
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
        log("Anti-idle triggered")
    end)
end

-- ============================================================
-- BOOTSTRAP
-- ============================================================
local function bootstrap()
    log(string.format("Booting %s v%s", CONFIG.Name, CONFIG.Version))

    if not game.HttpGet then
        log("Executor tidak support HttpGet. Stop.")
        return
    end

    installAntiIdle()

    local core = loadModule("core.lua")
    if core then
        RENZHUB:Register("core", core)
        pcall(function() core:Init(RENZHUB) end)
    else
        log("core.lua gagal dimuat")
    end

    local ui = loadModule("ui.lua")
    if ui then
        RENZHUB:Register("ui", ui)
        pcall(function() ui:Build(RENZHUB) end)
    else
        log("ui.lua gagal dimuat")
    end

    local extra = loadModule("extra.lua")
    if extra then
        RENZHUB:Register("extra", extra)
        pcall(function() extra:Init(RENZHUB) end)
    end

    log("RENZHUB siap.")
end

bootstrap()

return RENZHUB
