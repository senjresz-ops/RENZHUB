--[[
    RENZUHUB V7.0 (Kinon Auto-Key + Select Color)
    Owner: senjresz-ops
]]

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local VirtualInputManager = game:GetService("VirtualInputManager")

local sourceUrl = "https://raw.githubusercontent.com/kinvnv87-hue/violence-districk-/refs/heads/main/KinonHubBeta"

-- 1. DOWNLOAD & JALANIN SOURCE (JANGAN DIHAPUS KODENYA)
local success, sourceCode = pcall(function()
    return game:HttpGet(sourceUrl, true)
end)

if success and sourceCode then
    local func, err = loadstring(sourceCode)
    if func then
        -- Jalanin KinonHub asli
        pcall(func)
        print("[RENZUHUB] KinonHub dijalankan. Menunggu GUI Key...")
    else
        print("[RENZUHUB] Syntax Error: ", err)
        return
    end
else
    print("[RENZUHUB] Gagal download source.")
    return
end

-- 2. AUTO-CLICK KEY SYSTEM (Nunggu UI muncul, lalu tembak tombolnya)
task.spawn(function()
    task.wait(2) -- Tunggu UI Key muncul
    
    local function getGuiParent()
        local c = {}
        pcall(function() if gethui then table.insert(c, gethui()) end end)
        pcall(function() table.insert(c, CoreGui) end)
        pcall(function() table.insert(c, Players.LocalPlayer:WaitForChild("PlayerGui")) end)
        return c
    end

    local maxLoops = 20
    local currentLoop = 0
    
    while currentLoop < maxLoops do
        currentLoop = currentLoop + 1
        
        for _, parent in ipairs(getGuiParent()) do
            for _, gui in ipairs(parent:GetDescendants()) do
                -- Cari Tombol "Unlock" atau "Get Free Key"
                if gui:IsA("TextButton") then
                    local btnText = gui.Text:lower()
                    
                    -- Kalau nemu tombol Unlock, kita klik paksa pakai VirtualInputManager
                    if btnText:find("unlock") or btnText:find("get free") then
                        print("[RENZUHUB] Menemukan tombol " .. gui.Text .. ". Mencoba klik...")
                        
                        -- Simulasi klik mouse/touch
                        local p, sz = gui.AbsolutePosition, gui.AbsoluteSize
                        local cx, cy = p.X + sz.X / 2, p.Y + sz.Y / 2
                        pcall(function()
                            VirtualInputManager:SendMouseButtonEvent(cx, cy, 0, true, game, 1)
                            task.wait(0.1)
                            VirtualInputManager:SendMouseButtonEvent(cx, cy, 0, false, game, 1)
                        end)
                        
                        -- Kalau tombolnya butuh firesignal (khusus executor)
                        if firesignal then
                            pcall(function() firesignal(gui.MouseButton1Click) end)
                        end
                        
                        return -- Keluar dari looping kalau udah diklik
                    end
                end
            end
        end
        task.wait(1)
    end
end)

-- 3. GANTI WARNA (HANYA UI KINON, BUKAN SELURUH GAME)
task.spawn(function()
    task.wait(4) -- Tunggu UI utama Kinon kebuka setelah key di-bypass
    
    local function getGuiParent()
        local c = {}
        pcall(function() if gethui then table.insert(c, gethui()) end end)
        pcall(function() table.insert(c, CoreGui) end)
        pcall(function() table.insert(c, Players.LocalPlayer:WaitForChild("PlayerGui")) end)
        return c
    end

    for _, parent in ipairs(getGuiParent()) do
        for _, gui in ipairs(parent:GetDescendants()) do
            -- HANYA EDIT GUI YANG PUNYA NAMA/ISI KINON
            if gui:IsA("ScreenGui") and (gui.Name:lower():find("kinon") or gui.Name:lower():find("hub")) then
                
                gui.Name = "RENZUHUB_UI" -- Ganti nama GUI-nya
                
                for _, obj in ipairs(gui:GetDescendants()) do
                    -- Ganti Teks
                    if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
                        if obj.Text:lower():find("kinon") then
                            obj.Text = string.gsub(obj.Text, "[Kk]inon[%s]?[Hh]ub", "RENZUHUB")
                            obj.Text = string.gsub(obj.Text, "[Kk]inon", "RENZUHUB")
                        end
                        obj.TextColor3 = Color3.fromRGB(255, 255, 255) -- Paksa Putih
                    end
                    -- Ganti Background
                    if obj:IsA("Frame") or obj:IsA("TextButton") or obj:IsA("ScrollingFrame") then
                        obj.BackgroundColor3 = Color3.fromRGB(15, 15, 15) -- Hitam soft
                    end
                    -- Ganti Icon & Outline
                    if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then obj.ImageColor3 = Color3.fromRGB(255, 255, 255) end
                    if obj:IsA("UIStroke") then obj.Color = Color3.fromRGB(255, 255, 255) end
                end
                print("[RENZUHUB] UI berhasil diubah jadi Hitam-Putih.")
            end
        end
    end
end)
