--[[
    ============================================
    Weapon Shop System v1.0 | Server Side
    ============================================
    
    Description:
    -------------
    Advanced weapon shopping system for MTA:SA servers.
    
    Author: Ariaw
    Version: 1.0.0
    Last Updated: 2025-12-2
    
    GitHub: https://github.com/iariaw/mtasa-weaponshop
    License: MIT License
    
    Copyright (c) 2023-2025 Ariaw. All rights reserved.
]]

local weaponList = {
    [31] = {ammo = 90,  price = 48000},
    [30] = {ammo = 90,  price = 42500},
    [29] = {ammo = 90,  price = 30000},
    [34] = {ammo = 45,  price = 49000},
    [33] = {ammo = 65,  price = 35000},
    [32] = {ammo = 90,  price = 28000},
    [28] = {ammo = 90,  price = 28000},
    [24] = {ammo = 90,  price = 25000},
    [23] = {ammo = 90,  price = 18000},
    [22] = {ammo = 90,  price = 10000},
    [26] = {ammo = 40,  price = 8000},
    [25] = {ammo = 50,  price = 10000},
    [27] = {ammo = 90,  price = 30000}
}

addEvent("onPlayerBuyWeapons", true)
addEventHandler("onPlayerBuyWeapons", root, function(cart)
    local total = 0
    for _, item in ipairs(cart) do
        local data = weaponList[item.id]
        if data then
            total = total + (item.amount * data.price)
        end
    end

    if getPlayerMoney(source) >= total then
        takePlayerMoney(source, total)
        for _, item in ipairs(cart) do
            local data = weaponList[item.id]
            if data then
                giveWeapon(source, item.id, item.amount * data.ammo, true)
            end
        end
        outputChatBox("✔️ Purchase complete!", source, 0, 255, 0)
        triggerClientEvent(source, "onPurchaseSuccess", source)
        outputDebugString(getPlayerName(source).." bought weapons for $"..total)
    else
        outputChatBox("❌ Not enough money.", source, 255, 0, 0)
    end
end)
