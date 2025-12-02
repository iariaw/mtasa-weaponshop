--[[
    ============================================
    Weapon Shop System v1.0 | Client Side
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

local WeaponShop = {
    screen = { guiGetScreenSize() },
    panel = { w = 650, h = 450 },
    state = { shop = false, checkout = false },
    weapons = {
        {id = 31, name = "M4", ammo = 90, price = 48000},
        {id = 30, name = "AK-47", ammo = 90, price = 42500},
        {id = 29, name = "MP5", ammo = 90, price = 30000},
        {id = 34, name = "Sniper", ammo = 45, price = 49000},
        {id = 33, name = "Rifle", ammo = 65, price = 35000},
        {id = 32, name = "Tec-9", ammo = 90, price = 28000},
        {id = 28, name = "Uzi", ammo = 90, price = 28000},
        {id = 24, name = "Deagle", ammo = 90, price = 25000},
        {id = 23, name = "Silenced", ammo = 90, price = 18000},
        {id = 22, name = "Colt", ammo = 90, price = 10000},
        {id = 26, name = "Sawed-Off", ammo = 40, price = 8000},
        {id = 25, name = "Shotgun", ammo = 50, price = 10000},
        {id = 27, name = "Spaz", ammo = 90, price = 30000}
    },
    cart = {},
    markers = {},
    peds = {},
    notification = { text = nil, endTick = 0 }
}

WeaponShop.panel.x = (WeaponShop.screen[1] - WeaponShop.panel.w)/2
WeaponShop.panel.y = (WeaponShop.screen[2] - WeaponShop.panel.h)/2

-- Create markers
WeaponShop.markers.shop = createMarker(-2400.94921875,-605.63671875,131.5, "cylinder", 1.2, 0, 255, 0, 100)
WeaponShop.markers.checkout = createMarker(-2397.51953125,-603.3984375,131.5, "cylinder", 1.2, 255, 255, 0, 100)

-- Create peds
WeaponShop.peds.shop = createPed(179, -2400.3134765625,-606.787109375,132.6484375, 35)
WeaponShop.peds.checkout = createPed(124, -2396.857421875,-604.482421875,132.6484375, 35)

setElementFrozen(WeaponShop.peds.shop, true)
setElementFrozen(WeaponShop.peds.checkout, true)

addEventHandler("onClientPedDamage", WeaponShop.peds.shop, cancelEvent)
addEventHandler("onClientPedDamage", WeaponShop.peds.checkout, cancelEvent)

-- Notification
function WeaponShop:notify(msg)
    self.notification.text = msg
    self.notification.endTick = getTickCount() + 3000
end

-- Cart logic
function WeaponShop:findInCart(id)
    for i, item in ipairs(self.cart) do
        if item.id == id then return i end
    end
    return nil
end

function WeaponShop:addToCart(id)
    for _, weapon in ipairs(self.weapons) do
        if weapon.id == id then
            local idx = self:findInCart(id)
            if idx then
                self.cart[idx].amount = self.cart[idx].amount + 1
            else
                table.insert(self.cart, {
                    id = weapon.id, name = weapon.name,
                    ammo = weapon.ammo, price = weapon.price,
                    amount = 1
                })
            end
            self:notify(weapon.name .. " added to cart ✔️")
            break
        end
    end
end

function WeaponShop:changeAmount(id, delta)
    local idx = self:findInCart(id)
    if idx then
        self.cart[idx].amount = self.cart[idx].amount + delta
        if self.cart[idx].amount <= 0 then
            table.remove(self.cart, idx)
        end
    end
end

function WeaponShop:draw3DText(ped, text)
    local px, py, pz = getElementPosition(localPlayer)
    local x, y, z = getElementPosition(ped)
    if getDistanceBetweenPoints3D(px, py, pz, x, y, z) < 20 then
        local sx, sy = getScreenFromWorldPosition(x, y, z + 0.2)
        if sx and sy then
            dxDrawText(text, sx, sy, sx, sy, tocolor(255,255,255), 1.1, "default-bold", "center", "center")
        end
    end
end

-- 3D text
addEventHandler("onClientRender", root, function()
    WeaponShop:draw3DText(WeaponShop.peds.shop, "Weapon Dealer")
    WeaponShop:draw3DText(WeaponShop.peds.checkout, "Checkout")
end)

-- Marker enter/leave
addEventHandler("onClientMarkerHit", WeaponShop.markers.shop, function(p)
    if p ~= localPlayer then return end
    WeaponShop.state.shop = true
    WeaponShop.state.checkout = false
    showCursor(true)
end)

addEventHandler("onClientMarkerHit", WeaponShop.markers.checkout, function(p)
    if p ~= localPlayer then return end
    WeaponShop.state.checkout = true
    WeaponShop.state.shop = false
    showCursor(true)
end)

addEventHandler("onClientMarkerLeave", root, function(p)
    if p ~= localPlayer then return end
    if source == WeaponShop.markers.shop or source == WeaponShop.markers.checkout then
        WeaponShop.state.shop = false
        WeaponShop.state.checkout = false
        showCursor(false)
    end
end)

-- Purchase confirmation
addEvent("onPurchaseSuccess", true)
addEventHandler("onPurchaseSuccess", root, function()
    WeaponShop.cart = {}
    WeaponShop.state.checkout = false
    showCursor(false)
    WeaponShop:notify("Purchase successful ✔️")
    playSoundFrontEnd(40)
end)

-- Render GUI
addEventHandler("onClientRender", root, function()
    local x, y, w, h = WeaponShop.panel.x, WeaponShop.panel.y, WeaponShop.panel.w, WeaponShop.panel.h
    if not WeaponShop.state.shop and not WeaponShop.state.checkout then return end

    dxDrawRectangle(x, y, w, h, tocolor(0,0,0,190))
    dxDrawText(WeaponShop.state.shop and "Weapon Shop" or "Checkout", x+20, y+10, 0, 0, tocolor(255,255,255), 1.4, "default-bold")
    dxDrawRectangle(x+w-70, y+10, 60, 25, tocolor(255, 50, 50, 180))
    dxDrawText("Close", x+w-65, y+13, 0, 0, tocolor(255,255,255), 1, "default-bold")

    if WeaponShop.state.shop then
        for i, weapon in ipairs(WeaponShop.weapons) do
            local wy = y + 50 + (i-1)*25
            dxDrawText(weapon.name.." - $"..weapon.price, x + 20, wy, 0, 0, tocolor(255,255,255), 1)
            dxDrawRectangle(x + 250, wy, 50, 20, tocolor(0, 150, 0, 200))
            dxDrawText("Add", x + 258, wy, 0, 0, tocolor(255,255,255), 1)
        end
        dxDrawText("Cart", x + 350, y + 30, 0, 0, tocolor(255,255,255), 1.2)
        for i, item in ipairs(WeaponShop.cart) do
            local cy = y + 60 + (i-1)*25
            dxDrawText(item.name.." x"..item.amount, x + 350, cy)
            dxDrawRectangle(x + 500, cy, 20, 20, tocolor(200,0,0,180)) dxDrawText("-", x+506, cy)
            dxDrawRectangle(x + 530, cy, 20, 20, tocolor(0,200,0,180)) dxDrawText("+", x+536, cy)
            dxDrawRectangle(x + 560, cy, 20, 20, tocolor(100,100,100,180)) dxDrawText("x", x+566, cy)
        end
    elseif WeaponShop.state.checkout then
        local total = 0
        for i, item in ipairs(WeaponShop.cart) do
            local cy = y + 60 + (i-1)*25
            local sub = item.amount * item.price
            dxDrawText(item.name.." x"..item.amount.." = $"..sub, x + 20, cy)
            dxDrawRectangle(x + 350, cy, 20, 20, tocolor(200,0,0,180)) dxDrawText("-", x+356, cy)
            dxDrawRectangle(x + 380, cy, 20, 20, tocolor(0,200,0,180)) dxDrawText("+", x+386, cy)
            dxDrawRectangle(x + 410, cy, 20, 20, tocolor(100,100,100,180)) dxDrawText("x", x+416, cy)
            total = total + sub
        end
        dxDrawText("Total: $"..total, x + 20, y + h - 70, 0, 0, tocolor(255,255,0), 1.2)
        dxDrawRectangle(x + 200, y + h - 40, 250, 30, tocolor(0,200,255,180))
        dxDrawText("Confirm Purchase", x + 220, y + h - 35, 0, 0, tocolor(0,0,0), 1.1)
        if #WeaponShop.cart == 0 then
            dxDrawText("Cart is empty ❗", x + 20, y + h - 100, 0, 0, tocolor(255, 50, 50), 1.1)
        end
    end

    -- Notification
    if WeaponShop.notification.text and getTickCount() < WeaponShop.notification.endTick then
        dxDrawRectangle(WeaponShop.screen[1]/2 - 150, WeaponShop.screen[2] - 100, 300, 30, tocolor(0,0,0,180))
        dxDrawText(WeaponShop.notification.text, WeaponShop.screen[1]/2 - 140, WeaponShop.screen[2] - 95)
    end

end)

-- Mouse Clicks
addEventHandler("onClientClick", root, function(btn, state)
    if btn ~= "left" or state ~= "down" then return end
    if not WeaponShop.state.shop and not WeaponShop.state.checkout then return end

    local x, y = WeaponShop.panel.x, WeaponShop.panel.y
    local w = WeaponShop.panel.w

    if isMouseInPosition(x + w - 70, y + 10, 60, 25) then
        WeaponShop.state.shop, WeaponShop.state.checkout = false, false
        showCursor(false)
        return
    end

    if WeaponShop.state.shop then
        for i, weapon in ipairs(WeaponShop.weapons) do
            local wy = y + 50 + (i - 1)*25
            if isMouseInPosition(x + 250, wy, 50, 20) then
                WeaponShop:addToCart(weapon.id)
                return
            end
        end
        for i, item in ipairs(WeaponShop.cart) do
            local cy = y + 60 + (i-1)*25
            if isMouseInPosition(x + 500, cy, 20, 20) then WeaponShop:changeAmount(item.id, -1) end
            if isMouseInPosition(x + 530, cy, 20, 20) then WeaponShop:changeAmount(item.id, 1) end
            if isMouseInPosition(x + 560, cy, 20, 20) then table.remove(WeaponShop.cart, i) break end
        end
    elseif WeaponShop.state.checkout then
        for i, item in ipairs(WeaponShop.cart) do
            local cy = y + 60 + (i-1)*25
            if isMouseInPosition(x + 350, cy, 20, 20) then WeaponShop:changeAmount(item.id, -1) end
            if isMouseInPosition(x + 380, cy, 20, 20) then WeaponShop:changeAmount(item.id, 1) end
            if isMouseInPosition(x + 410, cy, 20, 20) then table.remove(WeaponShop.cart, i) break end
        end
        if isMouseInPosition(x + 200, y + WeaponShop.panel.h - 40, 250, 30) then
            if #WeaponShop.cart == 0 then
                WeaponShop:notify("Cart is empty ❗")
            else
                triggerServerEvent("onPlayerBuyWeapons", localPlayer, WeaponShop.cart)
            end
        end
    end
end)

function isMouseInPosition(x, y, w, h)
    if not isCursorShowing() then return false end
    local cx, cy = getCursorPosition()
    cx, cy = cx * WeaponShop.screen[1], cy * WeaponShop.screen[2]
    return cx >= x and cx <= x + w and cy >= y and cy <= y + h
end