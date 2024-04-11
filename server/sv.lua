local QBCore = exports['qb-core']:GetCoreObject()

AddEventHandler('onResourceStart', function(resourceName)
    if (GetCurrentResourceName() ~= resourceName) then
        return
    end
    Citizen.Wait(1000)

    -- For Config.Poderes print its name
    for k, v in pairs(Config.poderes) do
        local poder = v

        QBCore.Functions.CreateUseableItem(poder.item, function(source, item)
            local Player = QBCore.Functions.GetPlayer(source)
            if Player.Functions.RemoveItem(poder.item, 1) then
                local Target = Player
                if powerExists(poder.id) then
                    if true then
                        if Target ~= nil then
                            MySQL.Async.execute("INSERT INTO player_powers (citizenid, powerid) VALUES (@citizenid, @power)", {
                                ['@citizenid'] = Target.PlayerData.citizenid,
                                ['@power'] = poder.id
                            }, function()
                                TriggerClientEvent('QBCore:Notify', source, "Ahora tienes " .. poder.nombre, "success")
                            end)
                        else
                            TriggerClientEvent('QBCore:Notify', source, "ERROR: 146", "error")
                        end
                    else
                        TriggerClientEvent('QBCore:Notify', source, "ERROR: 147", "error")
                    end
                else
                    TriggerClientEvent('QBCore:Notify', source, "Ese poder no existe", "error")
                end
            end
        end)
    end


    for k, v in pairs(Config.items) do
        local itemVal = v
        print("Creating item: "..itemVal.name)
        

        QBCore.Functions.CreateUseableItem(itemVal.name, function(source, item)
            local Player = QBCore.Functions.GetPlayer(source)
            print("Using item: "..item.name)

            local itemData = getItemFromConfig(item.name)

            if Player.Functions.RemoveItem(itemData.name, 1) then
                print("Item type: "..itemData.type.." - Amount: "..itemData.amount)


                local Target = Player
                if itemData.type == "xp" then
                    TriggerEvent('qb-powers:server:giveXp', itemData.amount, source)
                elseif itemData.type == "school" then
                    TriggerEvent('qb-powers:server:giveSchoolXp', itemData.amount, source)
                elseif itemData.type == "stat" then
                    TriggerEvent('qb-powers:server:giveStat', source)
                end
            end
        end)
    end

end)

function getItemFromConfig(itemName)
    for k, v in pairs(Config.items) do
        if v.name == itemName then
            return v
        end
    end
    return nil
end