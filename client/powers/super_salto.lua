RegisterNetEvent('qb-powers:client:activatePower_super_salto', function()
    local frames = 1000
    local player = PlayerId()
    while frames > 0 do
        Citizen.Wait(1)
        SetSuperJumpThisFrame(player)
        frames = frames - 1
    end
end)