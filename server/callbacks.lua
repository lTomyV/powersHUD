local QBCore = exports['qb-core']:GetCoreObject()

-- Create a callback that returns the player powers
QBCore.Functions.CreateCallback('qb-powers:server:getPowers', function(source, cb)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    local powers = {}
    
    MySQL.query('SELECT * FROM player_powers WHERE citizenid = ?', { Player.PlayerData.citizenid },
        function(result)
            if result[1] then
                -- Create a for loop to add all powers to the powers table
                for k, v in pairs(result) do
                    if powerExists(v.powerid) then
                        table.insert(powers, Config.poderes[v.powerid])
                    else
                        -- Notify that the power doesnt exists
                        TriggerClientEvent('QBCore:Notify', src, "Tenes el poder " .. v.powerid .. ", pero no existe en la config", "error")
                    end
                end

                cb(powers)
            else
                cb({})
            end
        end
    )
end)

-- Create a callback that returns the player active powers from the table players, columns pw_slot1 pw_slot2 pw_slot3 pw_slot4
QBCore.Functions.CreateCallback('qb-powers:server:getActivePowers', function(source, cb)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    local activePowers = { slot1 = nil, slot2 = nil, slot3 = nil, slot4 = nil}

    while Player == nil do
        Wait(100)
        Player = QBCore.Functions.GetPlayer(src)
    end
    
    MySQL.query('SELECT * FROM players WHERE citizenid = ?', { Player.PlayerData.citizenid },
        function(result)
            if result[1] then
                if result[1].pw_slot1 ~= nil then
                    activePowers.slot1 = Config.poderes[result[1].pw_slot1]
                end
                if result[1].pw_slot2 ~= nil then
                    activePowers.slot2 = Config.poderes[result[1].pw_slot2]
                end
                if result[1].pw_slot3 ~= nil then
                    activePowers.slot3 = Config.poderes[result[1].pw_slot3]
                end
                if result[1].pw_slot4 ~= nil then
                    activePowers.slot4 = Config.poderes[result[1].pw_slot4]
                end

                cb(activePowers)
            else
                cb({})
            end
        end
    )
end)

-- Create a callback that returns the player stats, can be gotten from the table players, columns pw_hp pw_stamina pw_energy pw_ap pw_ah
QBCore.Functions.CreateCallback('qb-powers:server:getStats', function(source, cb)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    local stats = {
        hp = 1,
        stamina = 1,
        energy = 1,
        ap = 1,
        ah = 1
    }

    while Player == nil do
        Wait(100)
        Player = QBCore.Functions.GetPlayer(src)
    end

    MySQL.query('SELECT * FROM players WHERE citizenid = ?', { Player.PlayerData.citizenid },
        function(result)
            if result[1] then
                stats.hp = result[1].stat_hp
                stats.stamina = result[1].stat_stamina
                stats.energy = result[1].stat_energy
                stats.ap = result[1].stat_ap
                stats.ah = result[1].stat_ah

                cb(stats)
            else
                TriggerClientEvent('QBCore:Notify', src, "No se encontro tu citizenid", "error")
                cb({})
            end
        end
    )
end)

-- Create a callback that returns the player job, job grade, level, xp and school xp
QBCore.Functions.CreateCallback('qb-powers:server:getPlayerInfo', function(source, cb)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    local data = {
        job = Player.PlayerData.job.name,
        job_grade = Player.PlayerData.job.grade,
        xp = nil,
        schoolXp = nil
    }

    -- To get the xp and school xp, it can be gotten from the table players, columns pw_xp pw_school_prog
    MySQL.query('SELECT * FROM players WHERE citizenid = ?', { Player.PlayerData.citizenid },
        function(result)
            if result[1] then
                data.xp = result[1].pw_xp
                data.schoolXp = result[1].pw_school_prog

                cb(data)
            else
                TriggerClientEvent('QBCore:Notify', src, "No se encontro tu citizenid", "error")
                data.xp = 0
                data.schoolXp = 0

                cb(data)
            end
        end
    )

    while data.xp == nil do
        Wait(100)
    end

    cb(data)
end)