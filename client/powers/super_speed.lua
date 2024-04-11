local duracion = 10 -- Segundos (tener en cuenta el cooldown que se puso en la config)
-- SI LA DURACION LLEGA A SER MAYOR AL COOLDOWN, SE VA A USAR EL COOLDOWN COMO DURACION DEL EFECTO

local speedMultiplier = 5.0 -- DEBE SER VALOR DECIMAL | HASTA 10.0
local effect = 3 -- Van del 1 al 3.

-- ======================== DE ACA PARA ABAJO NO TOCAR ========================

local effects = {
    "DrugsTrevorClownsFight",
    "DrugsMichaelAliensFight",
    "RaceTurbo"
}
local powerCooldown = Config.poderes["super_speed"].cooldown
local powerActive = false

RegisterNetEvent('qb-powers:client:activatePower_super_speed', function()
    local player = PlayerId()
    local ped = GetPlayerPed(-1)

    AnimpostfxPlay(effects[effect] --[[ string ]], 0 --[[ integer ]], true --[[ boolean ]])
    SetRunSprintMultiplierForPlayer(player, 1.49)
    powerActive = true
    
    if duracion > powerCooldown then
        duracion = powerCooldown
    end

    Citizen.Wait(duracion * 1000)

    SetRunSprintMultiplierForPlayer(player, 1.0)
    powerActive = false
    AnimpostfxStop(effects[effect] --[[ string ]])
end)

Citizen.CreateThread(function()
    local ped = GetPlayerPed(-1)
    while true do
        Citizen.Wait(0)
        if powerActive then
            SetPedMoveRateOverride(ped, speedMultiplier)
        end 
    end
end)