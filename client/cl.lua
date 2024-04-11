local QBCore = exports['qb-core']:GetCoreObject()

powers = {
    slot1 = nil,
    slot2 = nil,
    slot3 = nil,
    slot4 = nil
}

stats = {
    hp = 0,
    stamina = 0,
    energy = 0,
    ap = 0,
    ah = 0
}

-- Register command powers to open the powers menu
RegisterCommand('powers', function()
    TriggerEvent('qb-powers:client:openPowersUI')
end)

-- Add suggestions for the commands
TriggerEvent('chat:addSuggestion', '/powers', 'Abre el menu de poderes', {})
TriggerEvent('chat:addSuggestion', '/givepower', 'Da un poder a un jugador', {{name="id", help="ID del jugador"}, {name="poder", help="Nombre del poder"}})
TriggerEvent('chat:addSuggestion', '/removepower', 'Quita un poder a un jugador', {{name="id", help="ID del jugador"}, {name="poder", help="Nombre del poder"}})
TriggerEvent('chat:addSuggestion', '/addstatpoint', 'Añade un punto de estadistica a un jugador', {{name="id", help="ID del jugador"}})
TriggerEvent('chat:addSuggestion', '/addxp', 'Añade experiencia a un jugador', {{name="id", help="ID del jugador"}, {name="xp", help="Cantidad de experiencia"}})
TriggerEvent('chat:addSuggestion', '/addschoolxp', 'Añade progreso escolar a un jugador', {{name="id", help="ID del jugador"}, {name="xp", help="Cantidad de progreso escolar"}})


--================================================================================================
--====================================      NUI CALLBACKS      ===================================
--================================================================================================
RegisterNUICallback('logout', function(data, cb)
    displayUI(false)

    powers.slot1 = Config.poderes[data.slot1]
    powers.slot2 = Config.poderes[data.slot2]
    powers.slot3 = Config.poderes[data.slot3]
    powers.slot4 = Config.poderes[data.slot4]

    TriggerServerEvent('qb-powers:server:saveSlotPower', data.slot1, data.slot2, data.slot3, data.slot4, data.slot3)
    --displayHUD(true)
    cb('ok')
end)

RegisterNUICallback('upgradeStat', function(data, cb)
    displayUI(false)
    TriggerServerEvent('qb-powers:server:upgradeStat', data.stat)

    cb('ok')
end)

-- Register event qb-powers:client:upgradeStat
RegisterNetEvent('qb-powers:client:upgradeStat')
AddEventHandler('qb-powers:client:upgradeStat', function(stat)
    stats[stat] = stats[stat] + 1
end)