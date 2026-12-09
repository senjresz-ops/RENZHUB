
--[[
    RENZUHUB V6.4 (Kinon Key Deleter + Black/White)
    Owner: senjresz-ops
]]

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")

local sourceUrl = "https://raw.githubusercontent.com/kinvnv87-hue/violence-districk-/refs/heads/main/KinonHubBeta"

-- 1. DOWNLOAD SOURCE KINON
local success, sourceCode = pcall(function()
    return game:HttpGet(sourceUrl, true)
end)

if not success or not sourceCode then
    print("[RENZUHUB] Gagal download source.")
    return
end

-- 2. HAPUS KODE KEY SYSTEM DARI DALAM SCRIPT
-- Kita hapus fungsi-fungsi yang ngecek key atau nampilin GUI Key
local modifiedCode = sourceCode

-- Hapus GUI Key System (biasanya ada kata 'Access Key', 'Paste your key', 'Get Free Key')
modifiedCode = string.gsub(modifiedCode, 'local%s+[%w_]+%s*=%s*Instance%.new%("ScreenGui"%).-Access Key.-end', '-- Key GUI removed')
modifiedCode = string.gsub(modifiedCode, 'Access Key', '')
modifiedCode = string.gsub(modifiedCode, 'Paste your key', '')
modifiedCode = string.gsub(modifiedCode, 'Get Free Key', '')
modifiedCode = string.gsub(modifiedCode, 'Unlock', '')

-- Hapus pengecekan key (misal: if key ~= "xxx" then return end)
modifiedCode = string.gsub(modifiedCode, 'if%s+[%w_]+%s*~=%s*".-" then%s+return', '')
modifiedCode = string.gsub(modifiedCode, 'if%s+[%w_]+%s*==%s*".-" then', 'if true then')

-- Ganti Nama Kinon jadi RENZUHUB
modifiedCode = string.gsub(modifiedCode, "[Kk]inon[%s]?[Hh]ub", "RENZUHUB")
modifiedCode = string.gsub(modifiedCode, "[Kk]inon", "RENZUHUB")

-- 3. JALANIN SCRIPT
task.spawn(function()
    local func, err = loadstring(modifiedCode)
    if func then
        print("[RENZUHUB] Menjalankan RENZUHUB (Key System Dihapus)...")
        pcall(func)
    else
        print("[RENZUHUB] Syntax Error: ", err)
    end
end)

-- 4. UBAH WARNA JADI HITAM PUTIH (Jaga-jaga kalau ada sisa UI)
task.spawn(function()
    task.wait(2) 
    local loops = 0
    while loops < 10 do
        loops = loops + 1
        local function getGuiParent()
            local c = {}
            pcall(function() if gethui then table.insert(c, gethui()) end end)
            pcall(function() table.insert(c, CoreGui) end)
            pcall(function() table.insert(c, Players.LocalPlayer:WaitForChild("PlayerGui")) end)
            return c
        end
        
        for _, parent in ipairs(getGuiParent()) do
            for _, gui in ipairs(parent:GetDescendants()) do
                if gui:IsA("ScreenGui") then
                    for _, obj in ipairs(gui:GetDescendants()) do
                        if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
                            obj.TextColor3 = Color3.fromRGB(255, 255, 255)
                        end
                        if obj:IsA("Frame") or obj:IsA("TextButton") or obj:IsA("ScrollingFrame") then
                            obj.BackgroundColor3 = Color3.fromRGB(15, 15, 15) 
                        end
                        if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
                            obj.ImageColor3 = Color3.fromRGB(255, 255, 255) 
                        end
                        if obj:IsA("UIStroke") then
                            obj.Color = Color3.fromRGB(255, 255, 255)
                        end
                    end
                end
            end
        end
        task.wait(0.5)
    end
end)
