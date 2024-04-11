local QBCore = exports['qb-core']:GetCoreObject()

RegisterServerEvent('qb-powers:server:givePower')
AddEventHandler('qb-powers:server:givePower', function(target, power, fuente)
    local src = fuente
    local Player = QBCore.Functions.GetPlayer(src)
    local Target = QBCore.Functions.GetPlayer(tonumber(target))
    if powerExists(power) then
        if true then
            if Target ~= nil then
                MySQL.Async.execute("INSERT INTO player_powers (citizenid, powerid) VALUES (@citizenid, @power)", {
                    ['@citizenid'] = Target.PlayerData.citizenid,
                    ['@power'] = power
                }, function()
                    TriggerClientEvent('QBCore:Notify', src, "Le has dado el poder " .. Config.poderes[power].nombre .. " a " .. Target.PlayerData.charinfo.firstname .. " " .. Target.PlayerData.charinfo.lastname, "success")
                    TriggerClientEvent('QBCore:Notify', target, "Te han dado el poder " .. Config.poderes[power].nombre .. ", fue " .. Player.PlayerData.charinfo.firstname .. " " .. Player.PlayerData.charinfo.lastname, "success")
                end)
            else
                TriggerClientEvent('QBCore:Notify', src, "Ese jugador no esta conectado", "error")
            end
        else
            TriggerClientEvent('QBCore:Notify', src, "No tienes permisos para dar poderes", "error")
        end
    else
        TriggerClientEvent('QBCore:Notify', src, "Ese poder no existe", "error")
    end
end)

RegisterServerEvent('qb-powers:server:removePower')
AddEventHandler('qb-powers:server:removePower', function(target, power, fuente)
    local src = fuente  
    local Player = QBCore.Functions.GetPlayer(src)
    local Target = QBCore.Functions.GetPlayer(tonumber(target))

    if powerExists(power) then
        if true then
            if Target ~= nil then
                MySQL.Async.execute("DELETE FROM player_powers WHERE citizenid = @citizenid AND powerid = @power", {
                    ['@citizenid'] = Target.PlayerData.citizenid,
                    ['@power'] = power
                }, function()
                    TriggerClientEvent('QBCore:Notify', src, "Le has quitado el poder " .. Config.poderes[power].nombre, "success")
                    TriggerClientEvent('QBCore:Notify', target, "Te han quitado el poder " .. Config.poderes[power].nombre, "error")
                end)

                -- If the player ha the power active deactivate it
                MySQL.Async.execute('UPDATE players SET ' ..
                    'pw_slot1 = IF(pw_slot1 = @power, NULL, pw_slot1), ' ..
                    'pw_slot2 = IF(pw_slot2 = @power, NULL, pw_slot2), ' ..
                    'pw_slot3 = IF(pw_slot3 = @power, NULL, pw_slot3), ' ..
                    'pw_slot4 = IF(pw_slot4 = @power, NULL, pw_slot4) ' ..
                    'WHERE citizenid = @citizenid', {
                    ['@power'] = power,
                    ['@citizenid'] = Target.PlayerData.citizenid
                })

                TriggerClientEvent('qb-powers:client:updatePowers', target)
            else
                TriggerClientEvent('QBCore:Notify', src, "Ese jugador no esta conectado", "error")
            end
        else
            TriggerClientEvent('QBCore:Notify', src, "No tienes permisos para quitar poderes", "error")
        end
    else
        TriggerClientEvent('QBCore:Notify', src, "Ese poder no existe", "error")
    end
end)

--================================================================================================
--=======================================      STATS      ========================================
--================================================================================================
RegisterServerEvent('qb-powers:server:upgradeStat')
AddEventHandler('qb-powers:server:upgradeStat', function(stat)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)

    -- Chck if the stat is valid, stats are hp, stamina, energy, ap, ah.
    if stat == "hp" or stat == "stamina" or stat == "energy" or stat == "ap" or stat == "ah" then
        -- Check if the player has enough stat points to upgrade the stat, it can be checked on the players table column stats_points
        MySQL.query("SELECT * FROM players WHERE citizenid = @citizenid", {
            ['@citizenid'] = Player.PlayerData.citizenid
        }, function(result)
            if result[1] ~= nil then
                local stats_points = result[1].stats_points
                if stats_points > 0 then
                    -- If the player has enough stat points, upgrade the stat
                    MySQL.query("UPDATE players SET " .. "stat_"..stat.."" .. " = " .. "stat_"..stat.."" .. " + 1, stats_points = stats_points - 1 WHERE citizenid = @citizenid", {
                        ['@citizenid'] = Player.PlayerData.citizenid
                    }, function()
                        TriggerClientEvent('QBCore:Notify', src, "Has mejorado tu estadistica " .. stat, "success")
                        TriggerClientEvent('qb-powers:client:upgradeStat', src, stat)
                    end)
                else
                    -- If the player does not have enough stat points, notify the player
                    TriggerClientEvent('QBCore:Notify', src, "No tienes suficientes puntos de estadistica", "error")
                end
            end
        end)
    else
        TriggerClientEvent('QBCore:Notify', src, "Esa estadistica no existe", "error")
    end
end)

--================================================================================================
--=======================================      LEVELS      =======================================
--================================================================================================
RegisterServerEvent('qb-powers:server:giveXp')
AddEventHandler('qb-powers:server:giveXp', function(xp, id)
    local src = id
    local Player = QBCore.Functions.GetPlayer(src)
    local citizenid = Player.PlayerData.citizenid

    -- In the table players column pw_xp add whatever xp the player has earned
    MySQL.Async.execute("UPDATE players SET pw_xp = pw_xp + @xp WHERE citizenid = @citizenid", {
        ['@xp'] = xp,
        ['@citizenid'] = citizenid
    }, function()
        TriggerClientEvent('QBCore:Notify', src, "Has ganado " .. xp .. " de experiencia", "success")
    end)
end)

RegisterServerEvent('qb-powers:server:giveSchoolXp')
AddEventHandler('qb-powers:server:giveSchoolXp', function(xp, id)
    local src = id
    local Player = QBCore.Functions.GetPlayer(src)
    local citizenid = Player.PlayerData.citizenid

    -- In the table players column pw_xp add whatever xp the player has earned
    MySQL.Async.execute("UPDATE players SET pw_school_prog = pw_school_prog + @xp WHERE citizenid = @citizenid", {
        ['@xp'] = xp,
        ['@citizenid'] = citizenid
    }, -- If the player pw_school_prog is greater than or equal to 100, and the player job is estudiantes, then the player will be promoted to the next grade
    function()
        MySQL.Async.fetchAll("SELECT * FROM players WHERE citizenid = @citizenid", {
            ['@citizenid'] = citizenid
        }, function(result)
            if result[1] ~= nil then
                if result[1].pw_school_prog >= 100 then
                    if Player.PlayerData.job.name == "estudiante" then
                        if Player.PlayerData.job.grade.level == 3 then
                            MySQL.Async.execute("UPDATE players SET pw_school_prog = 100 WHERE citizenid = @citizenid", {
                                ['@citizenid'] = citizenid
                            }, function()
                                TriggerClientEvent('QBCore:Notify', src, "Has terminado la escuela!", "success")
                            end)
                        else
                            MySQL.Async.execute("UPDATE players SET pw_school_prog = 0 WHERE citizenid = @citizenid", {
                                ['@citizenid'] = citizenid
                            }, function()
                                TriggerClientEvent('QBCore:Notify', src, "Pasaste de año!", "success")
                                Player.Functions.SetJob("estudiante", Player.PlayerData.job.grade.level + 1)
                            end)
                        end
                    end
                end
            end
        end)
    end)
end)

RegisterServerEvent('qb-powers:server:giveStatPoint')
AddEventHandler('qb-powers:server:giveStatPoint', function(id)
    local src = id
    local Player = QBCore.Functions.GetPlayer(src)
    local citizenid = Player.PlayerData.citizenid

    -- In the table players column stats_points add 1
    MySQL.Async.execute("UPDATE players SET stats_points = stats_points + 1 WHERE citizenid = @citizenid", {
        ['@citizenid'] = citizenid
    }, function()
        TriggerClientEvent('QBCore:Notify', src, "Has ganado un punto de estadistica", "success")
    end)
end)

-- SAVE SLOTS POWERS
RegisterServerEvent('qb-powers:server:saveSlotPower')
AddEventHandler('qb-powers:server:saveSlotPower', function(slot1, slot2, slot3, slot4, slot3Fix)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    local citizenid = Player.PlayerData.citizenid

    MySQL.Async.execute("UPDATE players SET pw_slot1 = @slot1, pw_slot2 = @slot2, pw_slot3 = @slot3, pw_slot4 = @slot4 WHERE citizenid = @citizenid", {
        ['@slot1'] = slot1,
        ['@slot2'] = slot2,
        ['@slot3'] = slot3Fix,
        ['@slot4'] = slot4,
        ['@citizenid'] = citizenid
    }, function()
        TriggerClientEvent('QBCore:Notify', src, "Poderes guardados en sus ranuras", "success")
    end)
end)