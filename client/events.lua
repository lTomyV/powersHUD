local QBCore = exports['qb-core']:GetCoreObject()

RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()

    while QBCore.Functions.GetPlayerData() == nil do
        Citizen.Wait(100)
    end

    local cbDone = 0
    QBCore.Functions.TriggerCallback('qb-powers:server:getActivePowers', function(activePowers)
        powers.slot1 = activePowers.slot1
        powers.slot2 = activePowers.slot2
        powers.slot3 = activePowers.slot3
        powers.slot4 = activePowers.slot4
        cbDone = cbDone + 1
    end)

    QBCore.Functions.TriggerCallback('qb-powers:server:getStats', function(statsCB)
        stats.hp = statsCB.hp
        stats.stamina = statsCB.stamina
        stats.energy = statsCB.energy
        stats.ap = statsCB.ap
        stats.ah = statsCB.ah
        cbDone = cbDone + 1
    end)

    while cbDone < 2 do
        Citizen.Wait(100)
    end

    energy = Config.stats.energy[stats.energy]
end)

-- On resource start do the same as on player loaded
AddEventHandler('onClientResourceStart', function(resourceName)
    if (GetCurrentResourceName() ~= resourceName) then
        return
    end
    
    while QBCore.Functions.GetPlayerData() == nil do
        Citizen.Wait(100)
    end

    local cbDone = 0
    QBCore.Functions.TriggerCallback('qb-powers:server:getActivePowers', function(activePowers)
        powers.slot1 = activePowers.slot1
        powers.slot2 = activePowers.slot2
        powers.slot3 = activePowers.slot3
        powers.slot4 = activePowers.slot4
        cbDone = cbDone + 1
    end)

    QBCore.Functions.TriggerCallback('qb-powers:server:getStats', function(statsCB)
        stats.hp = statsCB.hp
        stats.stamina = statsCB.stamina
        stats.energy = statsCB.energy
        stats.ap = statsCB.ap
        stats.ah = statsCB.ah
        cbDone = cbDone + 1
    end)

    while cbDone < 2 do
        Citizen.Wait(100)
    end
    energy = Config.stats.energy[stats.energy]
end)

RegisterNetEvent('qb-powers:client:updatePowers')
AddEventHandler('qb-powers:client:updatePowers', function(activePowers)
    QBCore.Functions.TriggerCallback('qb-powers:server:getActivePowers', function(activePowers)
        powers.slot1 = activePowers.slot1
        powers.slot2 = activePowers.slot2
        powers.slot3 = activePowers.slot3
        powers.slot4 = activePowers.slot4
    end)
end)

RegisterNetEvent('qb-powers:client:openPowersUI')
AddEventHandler('qb-powers:client:openPowersUI', function()
    QBCore.Functions.Notify('Preparando interfaz de poderes', 'success')

    local playerPowers = nil
    QBCore.Functions.TriggerCallback('qb-powers:server:getPowers', function(powers)
        playerPowers = powers
    end)

    local playerActivePowers = nil
    QBCore.Functions.TriggerCallback('qb-powers:server:getActivePowers', function(activePowers)
        playerActivePowers = activePowers
    end)

    while playerPowers == nil and playerActivePowers == nil do
        Wait(100)
    end

    if playerPowers == {} then
        QBCore.Functions.Notify('No tenes poderes', 'error')
        playerPowers = nil
        return
    end
    
    if playerActivePowers ~= nil then
        playerPowers = compareActivePowersList(playerPowers, playerActivePowers)
    end

    local playerStats = {hp = 0, stamina = 0, energy = 0, ap = 0, ah = 0}
    QBCore.Functions.TriggerCallback('qb-powers:server:getStats', function(statsCB)
        playerStats = statsCB
    end)

    while playerStats.hp == 0 do
        Wait(100)
    end

    stats.hp = playerStats.hp
    stats.stamina = playerStats.stamina
    stats.energy = playerStats.energy
    stats.ap = playerStats.ap
    stats.ah = playerStats.ah

    local playerJob, playerJobGrade, playerLevel, playerXp, playerSchoolXp = nil, nil, nil, nil, nil

    QBCore.Functions.TriggerCallback('qb-powers:server:getPlayerInfo', function(data)
        playerJob = data.job
        playerJobGrade = data.job_grade
        playerXp = data.xp
        playerSchoolXp = data.schoolXp
    end)

    while playerJob == nil do
        Wait(100)
    end

    playerLevel = calcularNivel(playerXp)
    playerXp = calcularLevelProgress(playerXp)

    if Config.schoolYearName then
        playerJobGrade = playerJobGrade.name
    else
        playerJobGrade = playerJobGrade.level
    end

    SendNUIMessage({
        key = "loadUI",
        selectedPowers = playerActivePowers,
        powers = playerPowers,
        stats = playerStats,
        job = playerJob,
        jobGrade = playerJobGrade,
        schoolProgress = playerSchoolXp,
        level = playerLevel,
        levelProgress = playerXp
    })
    displayUI(true)
end)