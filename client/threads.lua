local QBCore = exports['qb-core']:GetCoreObject()

--================================================================================================
--======================================== ACTIVOS ===============================================
--================================================================================================

energy = 0

local cooldownRemainingSlot1 = 0
local cooldownRemainingSlot3 = 0

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        if IsControlJustReleased(0, Config.keys.hud) then
            displayHUD()
        end

        -- If Config.keys.power1 is pressed, then activate the power in slot 1
        
        if IsControlJustPressed(0, Config.keys.power1) and cooldownRemainingSlot1 == 0 and getHudStatus() and GetEntityHealth(PlayerPedId()) >= 1 then
            if powers.slot1 ~= nil then
                if energy < powers.slot1.energy then
                    QBCore.Functions.Notify("Not enough energy to use this power.", "error")
                    Citizen.Wait(100)
                else
                    TriggerEvent('qb-powers:client:activatePower_'..powers.slot1.id)
                    useEnergy(powers.slot1.energy)
                    SendNUIMessage({
                        key = "powerUsed",
                        slot = 1,
                        cooldown = powers.slot1.cooldown
                    })
                    cooldownRemainingSlot1 = powers.slot1.cooldown
                end
            else
                QBCore.Functions.Notify("There is no power in slot 1.", "error")
                Citizen.Wait(100)
            end
        end

        if IsControlJustPressed(0, Config.keys.power3) and cooldownRemainingSlot3 == 0 and getHudStatus() and GetEntityHealth(PlayerPedId()) >= 1 then
            if powers.slot3 ~= nil and powers.slot3.type == "active" then
                if energy < powers.slot3.energy then
                    QBCore.Functions.Notify("Not enough energy to use this power.", "error")
                    Citizen.Wait(100)
                else
                    TriggerEvent('qb-powers:client:activatePower_'..powers.slot3.id)
                    useEnergy(powers.slot3.energy)
                    SendNUIMessage({
                        key = "powerUsed",
                        slot = 3,
                        cooldown = powers.slot3.cooldown
                    })
                    cooldownRemainingSlot3 = powers.slot3.cooldown
                end
            else
                QBCore.Functions.Notify("The power in slot 3 is not an active power or there is no power in slot 3.", "error")
                Citizen.Wait(100)
            end
        end
    end
end)

Citizen.CreateThread(function()
    while stats.energy == 0 do
        Citizen.Wait(100)
    end

    while true do
        Citizen.Wait(1000*Config.energyRegen.time)
        if energy < Config.stats.energy[stats.energy] then
            energy = energy + Config.energyRegen.amount
            SendNUIMessage({
                key = "updateMana",
                mana = {max = Config.stats.energy[stats.energy], current = energy}
            })
        end
    end
end)

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(1000)
        if cooldownRemainingSlot1 > 0 then
            cooldownRemainingSlot1 = cooldownRemainingSlot1 - 1
        end
        if cooldownRemainingSlot3 > 0 then
            cooldownRemainingSlot3 = cooldownRemainingSlot3 - 1
        end
    end
end)

--================================================================================================
--======================================== PASIVOS ===============================================
--================================================================================================
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(1000)
        if powers.slot3 ~= nil and powers.slot3.type == "passive" and getHudStatus() then
            TriggerEvent('qb-powers:client:activatePower_'..powers.slot3.id)
        end

        if powers.slot2 ~= nil and getHudStatus() then
            TriggerEvent('qb-powers:client:activatePower_'..powers.slot2.id)
        end

        if powers.slot4 ~= nil and getHudStatus() then
            TriggerEvent('qb-powers:client:activatePower_'..powers.slot4.id)
        end
    end
end)