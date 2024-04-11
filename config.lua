QBCore = exports['qb-core']:GetCoreObject()

Config = {}

Config.schoolYearName = true -- si está en true muestra el nombre del rango del trabajo. si está en false muestra el numero del rango del trabajo

Config.keys = {
    power1 = 20, --Z => Poder en ranura 1 Activo
    power3 = 29, --B => Poder en ranura 3 Activo/Pasivo
    hud = 101 -- F7 => Mostrar/Ocultar HUD
    -- https://docs.fivem.net/docs/game-references/controls/
}

Config.openHUD = {
    texto = "ABRIENDO HUD",
    duration = 4, -- EN SEGUNDOS
    anim = {
        dict = "anim@heists@ornate_bank@hack",
        anim = "hack_loop",
        flags = 49
    },
    disableMovement = false,
    disableCarMovement = false,
    disableMouse = false,
    disableCombat = false
}

Config.energyRegen = {
    time = 1, -- Tiempo en segundos para regenerar
    amount = 1 -- Cantidad de energia a regenerar
    -- (recomendable que siempre suba de a 1 el amount, y modificar la cantidad de segundos a 0.5 por ej si queres que sea mas rapido)
}

Config.clases = {
    default = "Default",
    ataque = "Ataque",
    defensivo = "Defensivo",
    utilidad = "Utilidad",
    ofensivo = "Ofensivo",
    defensivo = "Defensivo"
}

Config.xpLevelOne = 100 -- Si para nivel 1 es 100, luego para level 2 será 200, para level 3 será 400, para level 4 será 800, etc.

Config.stats = {
    hp = {200, 220, 250, 290, 350},
    stamina = {100, 120, 150, 190, 250}, -- 
    energy = {100, 120, 150, 190, 250}, -- Energía (mana) para utilizar
    ap = {10, 15, 20, 25, 30}, -- % de daño adicional al base
    ah = {3, 6, 9, 12, 15}, -- % del cooldown de habilidad reducido
}

-- ASEGURARSE DE CREAR LOS ITEMS QUE SE ESPECIFICAN ACÁ EN EL CORE DE QB => /resources/[qb]/qb-core/shared/items.lua
Config.items = {
    { name = "change_me", type = "xp", amount = 50}, -- Puntos de xp (nivel) que va a agregar
    { name = "change_me", type = "xp", amount = 100}, -- Puntos de xp (nivel) que va a agregar
    { name = "change_me", type = "school", amount = 50}, -- % del progreso escolar que va a subir

    { name = "change_me", type = "stat"} -- Este item al usarse va a dar un stat point, siempre se da de a uno. Se puede cambiar el nombre a lo que quieras
}


Config.poderes = {
    -- El nombre de abajo no se debe repetir, y si se cambia los jugadores que ya lo tienen lo van a perder
    ["vision_infraroja"] = {  -- IDENTIFICADOR UNICO CON EL QUE SE VA A REFERENCIAR EL PODER EN LA BASE DE DATOS
        id = "vision_infraroja", -- IDENTIFICADOR UNICO CON EL QUE SE VA A REFERENCIAR EL PODER EN EL CODIGO, NO SE DEBE REPETIR (preferentemente que sea el mismo que el de arriba)
        nombre = "Vision Infra Roja", -- NOMBRE DEL PODER
        descripcion = "Proporciona vision infraroja", -- DESCRIPCION DEL PODER, no se usa todavía

        type = "active", -- TIPO DE PODER, SIEMPRE DEBE SER UNO DE ESTOS 3: !!! (active, passive, visual) !!!
        clase = "", -- Esto aun no se va a usar pero se deja para el futuro
        
        cooldown = 5, -- Si es un activo, el tiempo de espera entre uso y uso
        energy = 15, -- Si es un activo, el costo de energia para usarlo

        icono = "infraredvision.png",
        item = "power_vision_infraroja" -- Nombre del item que al usar se obtiene el poder
    },
    ["super_salto"] = {
        id = "super_salto",
        nombre = "Super Salto",
        descripcion = "Permite saltar mas alto",
        
        type = "passive",
        clase = "",
        
        cooldown = 0, -- Los pasivos no les afectan estos parametros pero es recomendable dejarlos en 0
        energy = 0, -- Los pasivos no les afectan estos parametros pero es recomendable dejarlos en 0

        icono = "superjump.png",
        item = "goldbar"
    },
    ["volar"] = {
        id = "volar",
        nombre = "Volar",
        descripcion = "Deja Volar",
        
        type = "passive",
        clase = "",
        
        cooldown = 0, -- Los pasivos no les afectan estos parametros pero es recomendable dejarlos en 0
        energy = 0, -- Los pasivos no les afectan estos parametros pero es recomendable dejarlos en 0

        icono = "volar.png",
        item = "power_volar"
    },
    ["super_speed"] = {
        id = "super_speed",
        nombre = "Super Velocidad",
        descripcion = "Aumenta la velocidad",

        type = "active",
        clase = "",

        cooldown = 15,
        energy = 20,

        icono = "superspeed.png",
        item = "power_super_speed"
    }
}