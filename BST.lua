-- CatsEyeXI BST 75 / LuAshitacast v1.9
-- Weapons and ammo are manual by design: protect trial axe, TP, jugs and food.
local profile = {}
local sets = {
    -- Pet fighting while master is idle: CHR supports CatsEye jug pets.
    PetMelee = {
        Head = "Noble's Ribbon", Neck = 'Bird Whistle', Hands = 'Beast Gloves',
        Ring1 = 'Moon Ring', Ring2 = 'Moon Ring', Waist = 'Corsette',
        Legs = "Herder's Subligar",
    },
    Idle = {
        Head = 'Beast Helm', Neck = 'Ryl.Grd. Collar',
        Ear1 = 'Fang Earring', Ear2 = 'Tortoise Earring',
        Body = 'Beast Jackcoat', Hands = 'Ryl.Kgt. Mufflers',
        Ring1 = 'Chrysoberyl Ring', Ring2 = 'Sun Ring',
        Back = "Traveler's Mantle", Waist = 'Swordbelt',
        Legs = 'Beast Trousers', Feet = 'Beast Gaiters',
    },
    TP = {
        Head = "Patroclus's Helm", Neck = 'Chivalrous Chain',
        Ear1 = 'Fang Earring', Ear2 = 'Spike Earring',
        Body = 'Haubergeon +1', Hands = 'Dusk Gloves',
        Ring1 = 'Rajas Ring', Ring2 = "Sniper's Ring",
        Back = 'Amemet Mantle +1', Waist = 'Swift Belt',
        Legs = "Herder's Subligar", Feet = 'Dusk Ledelsens',
    },
    Ziel74 = { Neck = 'Ziel Charm' },
    Accuracy = {
        Hands = 'Ryl.Kgt. Mufflers', Feet = 'Leaping Boots',
        Ring1 = "Sniper's Ring", Ring2 = "Sniper's Ring",
        Waist = 'Swift Belt',
    },
    Charm = {
        Head = 'Beast Helm', Neck = 'Bird Whistle', Body = 'Beast Jackcoat',
        Hands = 'Beast Gloves', Ring1 = 'Moon Ring', Ring2 = 'Moon Ring',
        Waist = 'Corsette', Legs = 'Monster Trousers', Feet = 'Beast Gaiters',
    },
    Ready = {
        Head = "Noble's Ribbon", Neck = 'Bird Whistle',
        Body = 'Beast Jackcoat', Hands = 'Beast Gloves',
        Ring1 = 'Moon Ring', Ring2 = 'Moon Ring', Waist = 'Corsette',
        Legs = 'Beast Trousers', Feet = 'Beast Gaiters',
    },
    -- Dedicated summon set; keep weapons and the equipped jug manual.
    CallBeast = {
        Head = "Noble's Ribbon", Neck = 'Bird Whistle',
        Body = 'Beast Jackcoat', Hands = 'Beast Gloves',
        Ring1 = 'Moon Ring', Ring2 = 'Moon Ring', Waist = 'Corsette',
        Legs = 'Beast Trousers', Feet = 'Beast Gaiters',
    },
    Reward = { Neck = 'Justice Badge', Body = 'Beast Jackcoat', Feet = 'Beast Gaiters' },
    Mistral = { Ring1 = 'Rajas Ring', Ring2 = 'Sun Ring', Waist = 'Swordbelt' },
    Decimation = { Ring1 = 'Rajas Ring', Ring2 = 'Sun Ring', Waist = 'Swordbelt' },
    Tank = { Head = 'Beast Helm', Body = 'Beast Jackcoat',
        Neck = 'Beast Whistle', Ring1 = 'Chrysoberyl Ring',
        Ear2 = 'Tortoise Earring', Feet = 'Beast Gaiters' },
    TankMaster = { Ring2 = 'Sun Ring' }, -- preserve the engaged tank ring; pet-only tank keeps CHR
    WS = { Ring1 = 'Rajas Ring', Ring2 = 'Sun Ring', Waist = 'Swordbelt' },
    Rampage = { Ring1 = 'Rajas Ring', Ring2 = 'Fluorite Ring', Feet = 'Leaping Boots', Waist = 'Swordbelt' },
    Calamity = { Ring1 = 'Rajas Ring', Ring2 = 'Chrysoberyl Ring', Waist = 'Swordbelt' },
    -- Kupo Suit occupies the leg slot; never request pants in town.
    Town = { Body = 'Kupo Suit', Hands = 'Ryl.Kgt. Mufflers', Feet = 'Beast Gaiters' },
}
profile.Sets = sets

local mode = 'melee'
local paused = false
local townMode = 'auto'
local towns = {
    ['Southern San d\'Oria']=true, ['Northern San d\'Oria']=true,
    ['Port San d\'Oria']=true, ['Chateau d\'Oraguille']=true,
    ['Bastok Mines']=true, ['Bastok Markets']=true, ['Port Bastok']=true,
    ['Metalworks']=true, ['Windurst Waters']=true, ['Windurst Walls']=true,
    ['Port Windurst']=true, ['Windurst Woods']=true, ['Heavens Tower']=true,
    ['Ru\'Lude Gardens']=true, ['Upper Jeuno']=true, ['Lower Jeuno']=true,
    ['Port Jeuno']=true, ['Selbina']=true, ['Mhaura']=true,
    ['Rabao']=true, ['Norg']=true, ['Kazham']=true, ['Tavnazian Safehold']=true,
    ['Aht Urhgan Whitegate']=true, ['Al Zahbi']=true, ['Nashmau']=true,
    ['Western Adoulin']=true, ['Eastern Adoulin']=true,
}
local function say(s) print('[BST] ' .. s) end
-- Respect manually equipped travel/XP rings until removed or engaged.
local utility = { ['Warp Ring']=true, ['Anniversary Ring']=true, ['Dem Ring']=true }
local function equip(name)
    local gear = sets[name]
    if gear.Ring1 or gear.Ring2 then
        local p = gData.GetPlayer()
        if p and p.Status ~= 'Engaged' then
            local current = gData.GetEquipment() or {}
            local keep1 = current.Ring1 and utility[current.Ring1.Name]
            local keep2 = current.Ring2 and utility[current.Ring2.Name]
            if keep1 or keep2 then
                local filtered = {}
                for slot, item in pairs(gear) do
                    if not ((slot == 'Ring1' and keep1) or (slot == 'Ring2' and keep2)) then
                        filtered[slot] = item
                    end
                end
                gear = filtered
            end
        end
    end
    gFunc.EquipSet(gear)
end
local function equipZiel()
    local p = gData.GetPlayer()
    if not p then return end
    local n = tonumber(p.MainJobLevel) or 0
    local sync = tonumber(p.MainJobSync) or 0
    if not gSettings.AllowSyncEquip and sync > 0 then n = math.min(n, sync) end
    if n >= 74 then equip('Ziel74') end
end
-- Keep pet bonuses when the master is standing back, including tank mode.
local function base()
    local p = gData.GetPlayer()
    if not p or p.Status == 'Dead' or p.Status == 'Zoning' then return false end
    local pet = gData.GetPet()
    if p.Status == 'Engaged' then
        equip('TP')
        if mode == 'acc' then equip('Accuracy'); equipZiel() end
        if mode == 'tank' then equip('Tank'); equip('TankMaster') end
    else
        equip('Idle')
        if pet and pet.Status == 'Engaged' then equip('PetMelee') end
        if mode == 'tank' and pet then equip('Tank') end
    end
    return true
end
local function petAction()
    local a = gData.GetPetAction()
    if a and (a.ActionType == 'MobSkill' or a.Type == 'Ready') then
        equip('Ready')
        return true
    end
    return false
end
profile.OnLoad = function()
    gSettings.AllowSyncEquip = true -- ACE gear scaling; use /lac fwd sync off for strict caps
    gSettings.AllowAddSet = false
    say('Loaded v1.9. /lac fwd help for commands. Weapons and ammo are manual.')
end
profile.OnUnload = function() end
profile.HandleCommand = function(args)
    local cmd = string.lower(args[1] or 'help')
    if cmd == 'melee' or cmd == 'acc' or cmd == 'tank' then
        mode = cmd; say('Mode: ' .. mode)
    elseif cmd == 'town' then townMode = 'on'; say('Town override ON (idle only)')
    elseif cmd == 'auto' then townMode = 'auto'; paused = false; say('Automatic swaps enabled')
    elseif cmd == 'field' then townMode = 'off'; say('Town swaps disabled')
    elseif cmd == 'lock' then paused = true; say('All profile swaps paused')
    elseif cmd == 'unlock' then paused = false; say('Profile swaps resumed')
    elseif cmd == 'sync' then
        local v = string.lower(args[2] or '')
        if v == 'on' or v == 'off' then gSettings.AllowSyncEquip = v == 'on' end
        say('AllowSyncEquip: ' .. tostring(gSettings.AllowSyncEquip))
    elseif cmd == 'status' then
        say('Mode: ' .. mode .. ' / town: ' .. townMode .. ' / paused: ' .. tostring(paused))
    else say('melee | acc | tank | town | field | auto | lock | unlock | sync on/off | status') end
end
-- Town handling is done before the normal set, avoiding a conflicting leg request.
profile.HandleDefault = function()
    if paused then return end
    local p = gData.GetPlayer()
    if not p or p.Status == 'Dead' or p.Status == 'Zoning' then return end
    local pet = gData.GetPet()
    local env = gData.GetEnvironment()
    local a = gData.GetPetAction()
    if not a and p.Status == 'Idle' and (not pet or pet.Status ~= 'Engaged') and
       (townMode == 'on' or (townMode == 'auto' and env and towns[env.Area])) then
        equip('Town'); return
    end
    if base() then petAction() end
end
profile.HandleAbility = function()
    if paused then return end
    local a = gData.GetAction()
    if not a then return end
    if a.Name == 'Charm' or a.Name == 'Tame' then equip('Charm')
    elseif a.Name == 'Call Beast' or a.Name == 'Bestial Loyalty' then equip('CallBeast')
    elseif a.Name == 'Reward' then equip('Reward')
    elseif a.Type == 'Ready' or a.Name == 'Sic' or a.Name == 'Ready' then equip('Ready')
    end
end
profile.HandleWeaponskill = function()
    if paused then return end
    local a = gData.GetAction()
    equip('TP')
    if a and a.Name == 'Rampage' then equip('Rampage')
    elseif a and a.Name == 'Calamity' then equip('Calamity')
    elseif a and a.Name == 'Mistral Axe' then equip('Mistral')
    elseif a and a.Name == 'Decimation' then equip('Decimation')
    elseif a and a.Name == 'Smash Axe' then equip('Accuracy')
    else equip('WS') end
    if a and a.Name ~= 'Cloudsplitter' and a.Name ~= 'Primal Rend' then equipZiel() end
end
-- Leave the current gear alone during item use.
profile.HandleItem = function() end
profile.HandlePrecast = function() end
profile.HandleMidcast = function() if not paused then petAction() end end
profile.HandlePreshot = function() end
profile.HandleMidshot = function() end
return profile
