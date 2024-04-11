local QBCore = exports['qb-core']:GetCoreObject()

function useEnergy(amount)
    energy = energy - amount
    SendNUIMessage({
        key = "updateMana",
        mana = {max = Config.stats.energy[stats.energy], current = energy}
    })
end

function calcularNivel(xp)
    local xpLevelOne = Config.xpLevelOne
    local nivel = 1
    local xpParaSiguienteNivel = xpLevelOne

    while xp >= xpParaSiguienteNivel do
        nivel = nivel + 1
        xpParaSiguienteNivel = xpParaSiguienteNivel * 2
    end

    return nivel - 1
end

function calcularLevelProgress(xp)
    local xpLevelOne = Config.xpLevelOne
    local nivel = 1
    local xpParaSiguienteNivel = xpLevelOne

    while xp >= xpParaSiguienteNivel do
        nivel = nivel + 1
        xpParaSiguienteNivel = xpParaSiguienteNivel * 2
    end

    local xpNivelAnterior = xpParaSiguienteNivel / 2
    local xpNivelActual = xpParaSiguienteNivel / 2
    local xpNecesarioParaNivelActual = xpParaSiguienteNivel - xpNivelAnterior
    local xpAcumuladaEnNivelActual = xp - xpNivelAnterior
    local porcentajeNivelActualCompletado = math.floor((xpAcumuladaEnNivelActual / xpNecesarioParaNivelActual) * 100)

    return porcentajeNivelActualCompletado
end

-- Based on my xp calculate how much xp is the next level
function calcularXpNeeded(xp)
    local xpLevelOne = Config.xpLevelOne
    -- Based on xp and xpLevelOne calculate whats the requiered XP to hit the next level
    
end

local displaingUI = false

function displayUI(bool)
    if bool then
        if not displaingUI then
            SetNuiFocus(true, true)
            SendNUIMessage({
                key = "ui",
                value = true
            })
            displaingUI = true
        end
    else
        if displaingUI then
            SetNuiFocus(false, false)
            SendNUIMessage({
                key = "ui",
                value = false
            })
            displaingUI = false
        end
    end
end


local hudOn = false

function getHudStatus()
    return hudOn
end

function displayHUD()
    if not hudOn then

        local readySlots = {}
        if powers.slot1 then
            readySlots.slot1 = powers.slot1.icono
        end
        if powers.slot2 then
            readySlots.slot2 = powers.slot2.icono
        end
        if powers.slot3 then
            readySlots.slot3 = powers.slot3.icono
        end
        if powers.slot4 then
            readySlots.slot4 = powers.slot4.icono
        end

        SendNUIMessage({
            key = "loadHUD",
            slots = readySlots,
            mana = {max = Config.stats.energy[stats.energy], current = energy}
        })

        -- Show a QBCore progress bar
        QBCore.Functions.Progressbar("powersHud", Config.openHUD.texto, Config.openHUD.duration*1000, false, true, {
            disableMovement = Config.openHUD.disableMovement,
            disableCarMovement = Config.openHUD.disableCarMovement,
            disableMouse = Config.openHUD.disableMouse,
            disableCombat = Config.openHUD.disableCombat,
        }, {
            animDict = Config.openHUD.anim.dict,
            anim = Config.openHUD.anim.anim,
            flags = Config.openHUD.anim.flags,
        }, {}, {}, function()
            SendNUIMessage({
                key = "hud",
                value = true
            })
            hudOn = true
        end)
    else
        SendNUIMessage({
            key = "hud",
            value = false
        })
        hudOn = false
    end
end

function compareActivePowersList(tabla1, tabla2)
    -- This recieves two lists of tables, it needs to compare the atribute .id of each table
    -- If the id is the same remove the element from tabla1 and keep it in tabla2
    for i = 1, #tabla1 do
        for j = 1, #tabla2 do
            if tabla1[i].id == tabla2[j].id then
                table.remove(tabla1, i)
                break
            end
        end
    end

    return tabla1
end