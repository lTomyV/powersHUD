RegisterNetEvent('qb-powers:client:activatePower_vision_infraroja', function()
    --SetNightvision(true) -- Vision nocturna
	SetSeethrough(true) -- Vision termica
    Citizen.Wait(Config.poderes.vision_infraroja.cooldown*1000)
    --SetNightvision(false)
	SetSeethrough(false)
end)