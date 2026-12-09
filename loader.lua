--[[
    RENZUHUB V10 (Integrasi Source Baru)
    Owner: senjresz-ops
]]

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local RunService = game:GetService("RunService")

local sourceUrl = "https://raw.githubusercontent.com/senjresz-ops/RENZHUB/main/source.lua"

print("[RENZUHUB] Memuat Source Baru...")

-- 1. DOWNLOAD SOURCE BARU
local success, sourceCode = pcall(function()
    return game:HttpGet(sourceUrl, true)
end)

if not success or not sourceCode then
    return print("[RENZUHUB] Gagal download source. Cek link GitHub lo.")
end

-- 2. SADAP TEKS (GANTI NAMA JADI RENZUHUB)
local modifiedCode = sourceCode
-- Ganti nama script (kalo ada nama script lain di dalamnya)
modifiedCode = string.gsub(modifiedCode, "[Kk]inon[%s]?[Hh]ub", "RENZUHUB")
modifiedCode = string.gsub(modifiedCode, "[Kk]inon", "RENZUHUB")

-- 3. JALANIN SCRIPT
local func, err = loadstring(modifiedCode)
if func then
    task.spawn(function()
        local ok, runErr = pcall(func)
        if not ok then
            print("[RENZUHUB] Error Script: ", runErr)
        else
            print("[RENZUHUB] Source Baru Berhasil Dijalankan!")
        end
    end)
else
    print("[RENZUHUB] Syntax Error: ", err)
    return
end

-- 4. INJEKSI WARNA HITAM PUTIH (Cuma buat UI RENZUHUB)
task.spawn(function()
    task.wait(3)
    local loops = 0
    
    while loops < 10 do
        loops = loops + 1
        local c = {}
        pcall(function() if gethui then table.insert(c, gethui()) end end)
        pcall(function() table.insert(c, CoreGui) end)
        pcall(function() table.insert(c, Players.LocalPlayer:WaitForChild("PlayerGui")) end)
        
        local edited = false
        for _, parent in ipairs(c) do
            for _, gui in ipairs(parent:GetDescendants()) do
                -- Hanya ngedit GUI yang ada tulisan RENZUHUB / Kinon / Hub
                if gui:IsA("ScreenGui") and (gui.Name:lower():find("kinon") or gui.Name:lower():find("renzu") or gui.Name:lower():find("hub")) then
                    for _, obj in ipairs(gui:GetDescendants()) do
                        if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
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
            print("[RENZUHUB] UI Hitam-Putih berhasil dipasang.")
            break
        end
        task.wait(1)
    end
end)
