local QBCore = exports['qb-core']:GetCoreObject()

function powerExists(power)
    if Config.poderes[power] then
        return true
    else
        return false
    end
end