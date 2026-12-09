--[[
    RENZUHUB V8.0 (Proxy HTTP Bypass)
    Owner: senjresz-ops
    Mode: Serious / No Freeze
]]

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")

local sourceUrl = "https://raw.githubusercontent.com/kinvnv87-hue/violence-districk-/refs/heads/main/KinonHubBeta"

print("[RENZUHUB] Memulai sistem...")

-- 1. AMBIL SOURCE KINON
local success, sourceCode = pcall(function()
    return game:HttpGet(sourceUrl, true)
end)

if not success or not sourceCode then
    return print("[RENZUHUB] Gagal download source.")
end

-- 2. SETUP HTTP PROXY (Cekal Key System)
-- Kita simpan HttpGet asli, lalu kita ganti sementara
local originalHttpGet = game.HttpGet
local proxyActive = true

game.HttpGet = function(self, url, ...)
    -- Kalau script nembak URL buat ngecek key (biasanya ada kata api/verify/key)
    if type(url) == "string" and (url:lower():find("api") or url:lower():find("key") or url:lower():find("verify")) then
        print("[RENZUHUB] Memblokir request Key System ke server...")
        -- Balikin respon palsu kalau key valid
        return '{"valid":true,"success":true,"status":"ok","data":{"key":"valid"}}'
    end
    -- Kalau URL biasa (kayak icon, dll), biarin jalan normal
    return originalHttpGet(self, url, ...)
end

-- 3. JALANIN SCRIPT KINON
local func, err = loadstring(sourceCode)
if func then
    task.spawn(function()
        local ok, runErr = pcall(func)
        if not ok then
            print("[RENZUHUB] Error saat menjalankan script: ", runErr)
        end
    end)
else
    print("[RENZUHUB] Syntax Error: ", err)
    game.HttpGet = originalHttpGet -- Balikin fungsi asli kalau gagal
    return
end

-- 4. INJEKSI WARNA HITAM PUTIH (Hanya untuk UI Kinon)
task.spawn(function()
    task.wait(3) -- Tunggu UI render
    local loops = 0
    
    while loops < 15 do
        loops = loops + 1
        local c = {}
        pcall(function() if gethui then table.insert(c, gethui()) end end)
        pcall(function() table.insert(c, CoreGui) end)
        pcall(function() table.insert(c, Players.LocalPlayer:WaitForChild("PlayerGui")) end)
        
        local edited = false
        for _, parent in ipairs(c) do
            for _, gui in ipairs(parent:GetDescendants()) do
                -- HANYA ngedit GUI Kinon/RENZUHUB
                if gui:IsA("ScreenGui") and (gui.Name:lower():find("kinon") or gui.Name:lower():find("renzu")) then
                    for _, obj in ipairs(gui:GetDescendants()) do
                        if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
                            if obj.Text:lower():find("kinon") then
                                obj.Text = string.gsub(obj.Text, "[Kk]inon[%s]?[Hh]ub", "RENZUHUB")
                                obj.Text = string.gsub(obj.Text, "[Kk]inon", "RENZUHUB")
                            end
                            obj.TextColor3 = Color3.fromRGB(255, 255, 255)
                        end
                        if obj:IsA("Frame") or obj:IsA("TextButton") or obj:IsA("ScrollingFrame") then
                            obj.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
                        end
                        if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
                            obj.ImageColor3 = Color3.fromRGB(255, 255, 255)
                        end
                        if obj:IsA("UIStroke") then
                            obj.Color = Color3.fromRGB(255, 255, 255)
                        end
                    end
                    edited = true
                end
            end
        end
        
        if edited then
            print("[RENZUHUB] UI berhasil diubah Hitam-Putih.")
            break
        end
        task.wait(1)
    end
    
    -- Balikin fungsi HttpGet asli biar game lo nggak error
    game.HttpGet = originalHttpGet
    print("[RENZUHUB] Sistem selesai. HttpGet dibalikin ke normal.")
end)
