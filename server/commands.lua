local QBCore = exports['qb-core']:GetCoreObject()

QBCore.Commands.Add('givepower', 'Da un poder a un jugador', {}, false, function(source, args)
    local target = tonumber(args[1])
    local power = args[2]
    TriggerEvent('qb-powers:server:givePower', target, power, source)
end, 'admin')

QBCore.Commands.Add('removepower', 'Quita un poder a un jugador', {}, false, function(source, args)
    local target = tonumber(args[1])
    local power = args[2]
    TriggerEvent('qb-powers:server:removePower', target, power, source)
end, 'admin')

QBCore.Commands.Add('addstatpoint', 'Agrega un punto de stat', {}, false, function(source, args)
    local target = tonumber(args[1])
    TriggerEvent('qb-powers:server:giveStatPoint', target)
    TriggerClientEvent('QBCore:Notify', source, 'Has dado un punto de stat a ' .. GetPlayerName(target))
end, 'admin')

QBCore.Commands.Add('addxp', 'Dar XP (admin)', {}, false, function(source, args)
    local target = tonumber(args[1])
    local xp = tonumber(args[2])
    TriggerEvent('qb-powers:server:giveXp', xp, target)
    -- Notify the source that he gave the XP to target
    TriggerClientEvent('QBCore:Notify', source, 'Has dado ' .. xp .. ' de XP a ' .. GetPlayerName(target))
end, 'admin')

QBCore.Commands.Add('addschoolxp', 'Dar progreso escolar (admin)', {}, false, function(source, args)
    local target = tonumber(args[1])
    local xp = tonumber(args[2])
    TriggerEvent('qb-powers:server:giveSchoolXp', xp, target)
    TriggerClientEvent('QBCore:Notify', source, 'Has dado ' .. xp .. ' de progreso escolar a ' .. GetPlayerName(target))
end, 'admin')