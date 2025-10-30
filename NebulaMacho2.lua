-- ========================================
-- NEBULA SOFTWARE MENU - Native Hook Method
-- استخدام MachoHookNative للتواصل بين HTML و Lua
-- ========================================

local dui = nil
local playerModStates = {
    noclip = false,
    noclipSpeed = 10.0,
    godMode = false,
    godModeType = "Full"
}

_G.clientMenuShowing = false
_G.isTyping = false
_G.inputActive = false

-- وظيفة الإشعارات
local function notify(message, type)
    if dui then
        MachoSendDuiMessage(dui, json.encode({
            action = 'notify',
            message = message,
            type = type or 'info'
        }))
    end
end

-- 🎯 Native Hook للتواصل مع HTML
-- نستخدم native مخصص للرسائل من HTML
-- Hash: 0x1234567890ABCDEF (custom hash)
MachoHookNative(0x1234567890ABCDEF, function(messageJson)
    print('━━━━━━━━━━━━━━━━━━━━━━━━')
    print('🔔 Message from HTML:', tostring(messageJson))
    
    local ok, data = pcall(json.decode, messageJson)
    if not ok or type(data) ~= 'table' or not data.action then
        print('❌ Invalid message format')
        print('━━━━━━━━━━━━━━━━━━━━━━━━')
        return false, 0
    end
    
    local action = data.action
    
    print('✅ ═══════════════════════════')
    print('✅ WORK: ' .. tostring(action))
    print('✅ ═══════════════════════════')
    
    if action == 'noclip_toggle' then
        playerModStates.noclip = data.checked
        playerModStates.noclipSpeed = tonumber(data.value) or 10.0
        print('🚁 Noclip:', data.checked and 'ON' or 'OFF', '| Speed:', playerModStates.noclipSpeed)
        notify('Noclip: <span class="notification-key">' .. (data.checked and 'ON' or 'OFF') .. '</span>', 'success')
        
    elseif action == 'set_health' then
        local health = tonumber(data.value) or 200
        SetEntityHealth(PlayerPedId(), math.floor(health))
        print('❤️ Health:', health)
        notify('Health: <span class="notification-key">' .. math.floor(health) .. '</span>', 'success')
        
    elseif action == 'add_armor' then
        local armor = tonumber(data.value) or 0
        SetPedArmour(PlayerPedId(), math.floor(armor))
        print('🛡️ Armor:', armor)
        notify('Armor: <span class="notification-key">' .. math.floor(armor) .. '</span>', 'success')
        
    elseif action == 'god_mode' then
        playerModStates.godMode = data.checked
        playerModStates.godModeType = tostring(data.value) or 'Full'
        SetEntityInvincible(PlayerPedId(), data.checked)
        print('🛡️ God Mode:', data.checked and 'ON' or 'OFF', '| Type:', playerModStates.godModeType)
        notify('God Mode: <span class="notification-key">' .. (data.checked and 'ON' or 'OFF') .. '</span> - ' .. playerModStates.godModeType, 'success')
        
    elseif action == 'tp_to_waypoint' then
        print('📍 Teleporting to waypoint')
        local waypoint = GetFirstBlipInfoId(8)
        if DoesBlipExist(waypoint) then
            local coords = GetBlipCoords(waypoint)
            SetEntityCoords(PlayerPedId(), coords.x, coords.y, coords.z + 1.0, false, false, false, true)
            notify('Teleported to waypoint', 'success')
        else
            notify('No waypoint set', 'error')
        end
        
    elseif action == 'slide_mode' then
        print('🛷 Slide mode:', data.checked and 'ON' or 'OFF', '| Speed:', tonumber(data.value) or 10.0)
        notify('Slide mode: ' .. (data.checked and 'ON' or 'OFF'), 'success')
        
    elseif action == 'solo_session' then
        print('👤 Solo session:', data.checked and 'ON' or 'OFF')
        notify('Solo session: ' .. (data.checked and 'ON' or 'OFF'), 'success')
        
    elseif action == 'toggle_handcuff' then
        print('🔗 Handcuff toggled')
        notify('Handcuff toggled', 'success')
        
    elseif action == 'toggle_drag' then
        print('🚶 Drag toggled')
        notify('Drag toggled', 'success')
        
    else
        print('⚠️ Unknown action:', action)
    end
    
    print('━━━━━━━━━━━━━━━━━━━━━━━━')
    
    -- نرجع false عشان ما نستدعي الـ native الأصلي
    return false, 1
end)

print('✅ Native hook installed: 0x1234567890ABCDEF')

-- Main thread
CreateThread(function()
    dui = MachoCreateDui("https://fiv-ay-sm.vercel.app/")
    
    if not dui then
        print("❌ Failed to create DUI")
        return
    end
    
    print("✅ DUI created successfully")
    
    MachoSendDuiMessage(dui, json.encode({
        action = 'setTheme',
        theme = 'blue'
    }))
    
    MachoSendDuiMessage(dui, json.encode({
        action = 'setBannerImage',
        url = 'https://cdn.discordapp.com/attachments/1404009821908504616/1415079678263431339/PROFILE-BANNER.gif'
    }))
    
    MachoSendDuiMessage(dui, json.encode({
        action = 'setMenuVisible',
        visible = false
    }))
    
    MachoShowDui(dui)
    
    -- Control thread
    CreateThread(function()
        while true do
            if IsControlJustPressed(0, 29) and not _G.isTyping then -- B key
                print("🔑 B key pressed")
                _G.clientMenuShowing = not _G.clientMenuShowing
                if dui then
                    MachoSendDuiMessage(dui, json.encode({
                        action = 'setMenuVisible',
                        visible = _G.clientMenuShowing
                    }))
                end
            end
            
            if _G.clientMenuShowing then
                if IsControlJustPressed(0, 177) and not _G.inputActive then -- Backspace
                    print("🔙 Backspace")
                    MachoSendDuiMessage(dui, json.encode({action = 'navigateBack'}))
                end
                
                if not _G.inputActive then
                    if IsControlJustPressed(0, 44) then -- Q
                        print("⬅️ Q")
                        MachoSendDuiMessage(dui, json.encode({action = 'navigateTab', direction = 'left'}))
                    elseif IsControlJustPressed(0, 38) then -- E
                        print("➡️ E")
                        MachoSendDuiMessage(dui, json.encode({action = 'navigateTab', direction = 'right'}))
                    end
                end
                
                if not _G.inputActive and IsControlJustPressed(0, 18) then -- Enter
                    print("⚡ ENTER")
                    MachoSendDuiMessage(dui, json.encode({type = 'enter'}))
                end
                
                if not _G.inputActive then
                    if IsControlJustPressed(0, 172) then -- Up
                        MachoSendDuiMessage(dui, json.encode({type = 'moveUp'}))
                    elseif IsControlJustPressed(0, 173) then -- Down
                        MachoSendDuiMessage(dui, json.encode({type = 'moveDown'}))
                    elseif IsControlJustPressed(0, 174) then -- Left
                        MachoSendDuiMessage(dui, json.encode({type = 'moveLeft'}))
                    elseif IsControlJustPressed(0, 175) then -- Right
                        MachoSendDuiMessage(dui, json.encode({type = 'moveRight'}))
                    end
                end
            end
            Wait(0)
        end
    end)
    
    -- Noclip thread
    CreateThread(function()
        while true do
            if playerModStates.noclip then
                local ped = PlayerPedId()
                FreezeEntityPosition(ped, true)
                SetEntityCollision(ped, false, false)
                SetEntityVisible(ped, false, false)
                
                local speed = playerModStates.noclipSpeed
                if IsControlPressed(0, 21) then speed = speed * 3 end -- Shift
                
                -- Movement with WASD
                if IsControlPressed(0, 32) then -- W
                    local coords = GetOffsetFromEntityInWorldCoords(ped, 0.0, speed * 0.1, 0.0)
                    SetEntityCoordsNoOffset(ped, coords.x, coords.y, coords.z, false, false, false)
                end
                if IsControlPressed(0, 33) then -- S
                    local coords = GetOffsetFromEntityInWorldCoords(ped, 0.0, -speed * 0.1, 0.0)
                    SetEntityCoordsNoOffset(ped, coords.x, coords.y, coords.z, false, false, false)
                end
                if IsControlPressed(0, 34) then -- A
                    local coords = GetOffsetFromEntityInWorldCoords(ped, -speed * 0.1, 0.0, 0.0)
                    SetEntityCoordsNoOffset(ped, coords.x, coords.y, coords.z, false, false, false)
                end
                if IsControlPressed(0, 35) then -- D
                    local coords = GetOffsetFromEntityInWorldCoords(ped, speed * 0.1, 0.0, 0.0)
                    SetEntityCoordsNoOffset(ped, coords.x, coords.y, coords.z, false, false, false)
                end
                if IsControlPressed(0, 22) then -- Space
                    local coords = GetOffsetFromEntityInWorldCoords(ped, 0.0, 0.0, speed * 0.1)
                    SetEntityCoordsNoOffset(ped, coords.x, coords.y, coords.z, false, false, false)
                end
                if IsControlPressed(0, 36) then -- Ctrl
                    local coords = GetOffsetFromEntityInWorldCoords(ped, 0.0, 0.0, -speed * 0.1)
                    SetEntityCoordsNoOffset(ped, coords.x, coords.y, coords.z, false, false, false)
                end
            else
                local ped = PlayerPedId()
                FreezeEntityPosition(ped, false)
                SetEntityCollision(ped, true, true)
                SetEntityVisible(ped, true, false)
            end
            Wait(0)
        end
    end)
    
    -- Disable mouse in menu
    CreateThread(function()
        while true do
            if _G.clientMenuShowing then
                DisableControlAction(0, 1, true)
                DisableControlAction(0, 2, true)
                DisableControlAction(0, 24, true)
                DisableControlAction(0, 25, true)
            end
            Wait(0)
        end
    end)
    
    print("━━━━━━━━━━━━━━━━━━━━━━━━")
    print("✅ NEBULA MENU LOADED")
    print("✅ Using Native Hook Method")
    print("✅ Press B to open")
    print("━━━━━━━━━━━━━━━━━━━━━━━━")
end)