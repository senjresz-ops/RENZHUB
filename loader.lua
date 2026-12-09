--[[
    RENZUHUB WRAPPER (Anti-Kinon Edition)
    Owner: senjresz-ops
]]

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local RunService = game:GetService("RunService")

local sourceUrl = "https://raw.githubusercontent.com/kinvnv87-hue/violence-districk-/refs/heads/main/KinonHubBeta"

-- 1. Download Source KinonHub
local success, sourceCode = pcall(function()
    return game:HttpGet(sourceUrl, true)
end)

if success and sourceCode then
    print("[RENZUHUB] Source downloaded. Membersihkan jejak Kinon...")
    
    -- 2. SAPU BERSIH SEMUA KATA "KINON"
    -- Ganti semua variasi: KinonHub, kinonhub, Kinon Hub, Kinon, kinon
    local modifiedCode = string.gsub(sourceCode, "[Kk]inon[%s]?[Hh]ub", "RENZUHUB")
    modifiedCode = string.gsub(modifiedCode, "[Kk]inon", "RENZUHUB")
    
    -- 3. Jalanin Script yang udah dimodifikasi
    local func, err = loadstring(modifiedCode)
    if func then
        func()
        print("[RENZUHUB] Berhasil dijalankan tanpa jejak Kinon!")
    else
        print("[RENZUHUB] Syntax Error: ", err)
        return
    end
else
    print("[RENZUHUB] Gagal download source.")
    return
end

-- 4. INJEKSI WARNA (Ngubah UI jadi Hitam Putih)
task.spawn(function()
    task.wait(2) -- Tunggu UI muncul
    
    local function getGuiParent()
        local candidates = {}
        pcall(function() if gethui then table.insert(candidates, gethui()) end end)
        pcall(function() table.insert(candidates, CoreGui) end)
        pcall(function() table.insert(candidates, Players.LocalPlayer:WaitForChild("PlayerGui")) end)
        return candidates
    end
    
    local parents = getGuiParent()
    
    for _, parent in ipairs(parents) do
        for _, gui in ipairs(parent:GetDescendants()) do
            if gui:IsA("ScreenGui") then
                -- Hapus semua nama yang berbau Kinon di Instance UI
                if gui.Name:lower():find("kinon") or gui.Name:lower():find("hub") then
                    gui.Name = "RENZUHUB_UI"
                end
                
                -- Paksa Warna Teks Jadi Putih
                if gui:IsA("TextLabel") or gui:IsA("TextButton") or gui:IsA("TextBox") then
                    gui.TextColor3 = Color3.fromRGB(255, 255, 255) 
                    -- Sapu bersih teks yang lolos
                    if gui.Text:lower():find("kinon") then
                        gui.Text = string.gsub(gui.Text, "[Kk]inon[%s]?[Hh]ub", "RENZUHUB")
                        gui.Text = string.gsub(gui.Text, "[Kk]inon", "RENZUHUB")
                    end
                end
                
                -- Paksa Background Jadi Hitam Soft
                if gui:IsA("Frame") or gui:IsA("TextButton") or gui:IsA("ScrollingFrame") then
                    if gui.BackgroundColor3 ~= Color3.fromRGB(0, 0, 0) then
                        gui.BackgroundColor3 = Color3.fromRGB(15, 15, 15) 
                    end
                end
                
                -- Paksa Outline/Stroke Jadi Putih
                if gui:IsA("UIStroke") then
                    gui.Color = Color3.fromRGB(255, 255, 255)
                end
                
                -- Paksa Icon Jadi Putih
                if gui:IsA("ImageLabel") or gui:IsA("ImageButton") then
                    gui.ImageColor3 = Color3.fromRGB(255, 255, 255) 
                end
            end
        end
    end
    print("[RENZUHUB] Warna dan Nama berhasil diubah.")
end)
