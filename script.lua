-- ============================================================
-- ВЫГРУЗКА ВСЕХ ПРЕДМЕТОВ ИЗ ИГРЫ
-- Версия: 2.0 (расширенная)
-- ============================================================

local function DumpAllItems()
    print("=" .. string.rep("=", 70))
    print("🔍 НАЧАЛО СКАНИРОВАНИЯ ПРЕДМЕТОВ")
    print("=" .. string.rep("=", 70))
    
    local items = {}
    local totalScanned = 0
    
    -- Все возможные места хранения предметов
    local searchLocations = {
        {Name = "ReplicatedStorage", Container = game:GetService("ReplicatedStorage")},
        {Name = "ServerStorage", Container = game:GetService("ServerStorage")},
        {Name = "StarterPack", Container = game:GetService("StarterPack")},
        {Name = "StarterGui", Container = game:GetService("StarterGui")},
        {Name = "Lighting", Container = game:GetService("Lighting")},
        {Name = "Workspace", Container = workspace},
        {Name = "LocalPlayer", Container = game:GetService("Players").LocalPlayer},
        {Name = "Players", Container = game:GetService("Players")},
        {Name = "CoreGui", Container = game:GetService("CoreGui")},
    }
    
    -- Функция сканирования одного контейнера
    local function ScanContainer(container, path, locationName)
        if not container then return end
        
        for _, child in pairs(container:GetChildren()) do
            local currentPath = path .. "/" .. child.Name
            
            -- 1. Ищем Tool (предметы в инвентаре)
            if child:IsA("Tool") then
                table.insert(items, {
                    Name = child.Name,
                    ClassName = "Tool",
                    Path = currentPath,
                    Location = locationName,
                    HasHandle = child:FindFirstChild("Handle") ~= nil,
                    ParentName = child.Parent and child.Parent.Name or "nil"
                })
                totalScanned = totalScanned + 1
            end
            
            -- 2. Ищем BasePart с ключевыми словами
            if child:IsA("BasePart") then
                local name = child.Name:lower()
                local keywords = {
                    "fuel", "can", "wrench", "key", "med", "health", "kit",
                    "gun", "pistol", "revolver", "knife", "sword", "axe",
                    "tool", "weapon", "item", "radio", "transmitter", "battery",
                    "bandage", "screwdriver", "hammer", "pliers", "flashlight",
                    "gas", "oil", "repair", "fix", "melee", "ammo", "bullet",
                    "armor", "helmet", "vest", "shield", "bomb", "grenade",
                    "potion", "drink", "food", "bread", "water", "juice"
                }
                for _, kw in pairs(keywords) do
                    if name:find(kw) then
                        table.insert(items, {
                            Name = child.Name,
                            ClassName = "Part",
                            Path = currentPath,
                            Location = locationName,
                            Size = child.Size,
                            Color = child.Color
                        })
                        totalScanned = totalScanned + 1
                        break
                    end
                end
            end
            
            -- 3. Рекурсивный обход для папок и моделей
            if child:IsA("Model") or child:IsA("Folder") or child:IsA("Configuration") then
                ScanContainer(child, currentPath, locationName)
            end
        end
    end
    
    -- Запускаем сканирование всех мест
    for _, loc in pairs(searchLocations) do
        if loc.Container then
            print("📂 Сканируем: " .. loc.Name)
            ScanContainer(loc.Container, loc.Name, loc.Name)
        else
            print("⚠️ Пропущено: " .. loc.Name .. " (не найдено)")
        end
    end
    
    -- ========== ВЫВОД РЕЗУЛЬТАТОВ ==========
    print("\n" .. "=" .. string.rep("=", 70))
    print("📦 РЕЗУЛЬТАТЫ СКАНИРОВАНИЯ")
    print("=" .. string.rep("=", 70))
    
    -- Группировка по типам
    local tools = {}
    local parts = {}
    
    for _, item in pairs(items) do
        if item.ClassName == "Tool" then
            table.insert(tools, item)
        else
            table.insert(parts, item)
        end
    end
    
    -- Вывод Tool
    print("\n🔧 ПРЕДМЕТЫ (Tool):")
    if #tools == 0 then
        print("  ❌ Не найдено")
    else
        for i, item in pairs(tools) do
            print(string.format("  %2d. %s [%s] -> %s", i, item.Name, item.Location, item.Path))
        end
    end
    
    -- Вывод Part
    print("\n🧩 ЧАСТИ (Part):")
    if #parts == 0 then
        print("  ❌ Не найдено")
    else
        for i, item in pairs(parts) do
            print(string.format("  %2d. %s [%s] -> %s", i, item.Name, item.Location, item.Path))
        end
    end
    
    -- ИТОГО
    print("\n" .. "=" .. string.rep("=", 70))
    print("📊 ИТОГО НАЙДЕНО:")
    print("  🟢 Tool: " .. #tools .. " шт.")
    print("  🟡 Part:  " .. #parts .. " шт.")
    print("  🔵 Всего: " .. #items .. " шт.")
    print("=" .. string.rep("=", 70))
    
    -- ========== КОПИРОВАНИЕ В БУФЕР ==========
    -- Попытка скопировать список в буфер обмена
    local success, err = pcall(function()
        if game:GetService("ClipboardService") then
            local text = "СПИСОК ПРЕДМЕТОВ:\n\n"
            text = text .. "🔧 Tool:\n"
            for _, item in pairs(tools) do
                text = text .. "  - " .. item.Name .. " (" .. item.Location .. ")\n"
            end
            text = text .. "\n🧩 Part:\n"
            for _, item in pairs(parts) do
                text = text .. "  - " .. item.Name .. " (" .. item.Location .. ")\n"
            end
            game:GetService("ClipboardService"):Set(text)
            print("\n📋 Список скопирован в буфер обмена!")
        end
    end)
    
    if not success then
        print("\n⚠️ Не удалось скопировать в буфер. Скопируйте вручную.")
    end
    
    print("\n💡 Инструкция:")
    print("  1. Выделите весь вывод консоли (Ctrl+A)")
    print("  2. Скопируйте (Ctrl+C)")
    print("  3. Вставьте в ответ сюда")
    
    return items
end

-- ЗАПУСК
local allItems = DumpAllItems()

-- Дополнительно: поиск конкретных предметов
print("\n🔍 ПОИСК КОНКРЕТНЫХ ПРЕДМЕТОВ:")
print("  Ножи: " .. table.concat(
    (function()
        local result = {}
        for _, item in pairs(allItems) do
            if item.Name:lower():find("knife") or item.Name:lower():find("нож") then
                table.insert(result, item.Name)
            end
        end
        return result
    end)(), ", "
) or "не найдены")

print("  Оружие: " .. table.concat(
    (function()
        local result = {}
        for _, item in pairs(allItems) do
            if item.Name:lower():find("gun") or item.Name:lower():find("pistol") or item.Name:lower():find("weapon") then
                table.insert(result, item.Name)
            end
        end
        return result
    end)(), ", "
) or "не найдено")
