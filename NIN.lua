-- CatsEyeXI NIN / LuAshitacast v1.4
-- Ulryx's owned gear, intended for NIN 58-75; lower-level fallbacks for strict sync.
-- Main, Sub, Range, Ammo are deliberately NEVER swapped.
local profile = {}
local sets = {
    Idle = {
        Head = 'Emperor Hairpin', Neck = 'Ryl.Grd. Collar',
        Ear1 = 'Bloodbead Earring', Ear2 = 'Wing Earring',
        Body = 'Ninja Chainmail', Hands = 'Rasetsu Tekko',
        Ring1 = 'Chrysoberyl Ring', Ring2 = 'Fluorite Ring',
        Back = "Traveler's Mantle", Waist = 'Swift Belt',
        Legs = 'Ninja Hakama', Feet = 'Leaping Boots',
    },
    TP = {
        Head = 'Emperor Hairpin', Neck = 'Ryl.Grd. Collar',
        Ear1 = 'Fang Earring', Ear2 = 'Spike Earring',
        Body = 'Ninja Chainmail', Hands = 'Ochimusha Kote',
        Ring1 = 'Rajas Ring', Ring2 = "Sniper's Ring",
        Back = "Traveler's Mantle", Waist = 'Swift Belt',
        Legs = 'Jujitsu Sitabaki', Feet = 'Leaping Boots',
    },
    Accuracy = { Ring1 = "Sniper's Ring", Ring2 = "Sniper's Ring" },
    Tank = {
        Head = 'Emperor Hairpin', Ear1 = 'Bloodbead Earring',
        Ear2 = 'Wing Earring', Body = 'Scorpion Harness',
        Hands = 'Rasetsu Tekko', Ring1 = 'Chrysoberyl Ring',
        Ring2 = 'Fluorite Ring', Back = "Traveler's Mantle",
        Legs = 'Ninja Hakama', Feet = 'Leaping Boots',
    },
    WS = {
        Hands = 'Ochimusha Kote', Ring1 = 'Rajas Ring', Ring2 = 'Sun Ring',
        Waist = 'Swordbelt', Feet = 'Leaping Boots',
        Legs = 'Jujitsu Sitabaki',
    },
    Jin = { Ring1 = 'Rajas Ring', Ring2 = 'Sun Ring' },
    WSAccuracy = { Ring1 = 'Fluorite Ring', Ring2 = 'Ametrine Ring', Waist = 'Swift Belt' },
    Utsusemi = { Hands = 'Rasetsu Tekko', Waist = 'Swift Belt', Back = "Traveler's Mantle", Feet = 'Leaping Boots' },
    Ninjutsu = { Head = 'Ninja Hatsuburi', Ring1 = 'Zircon Ring', Waist = 'Swift Belt' },
    Nuke = { Ring2 = 'Chrysoberyl Ring' }, -- defensive second ring; only one INT ring owned
    Ranged = { Head = 'Emperor Hairpin', Ring2 = 'Carapace Ring', Legs = 'Ninja Hakama', Feet = 'Leaping Boots' },
    Movement = { Feet = 'Ninja Kyahan' },
    Town = { Body = 'Kupo Suit', Hands = 'Rasetsu Tekko', Feet = 'Leaping Boots' },
    Ziel74 = { Neck = 'Ziel Charm' },
    Neck60 = { Neck = 'Chivalrous Chain' },
    Attack61 = { Back = 'Amemet Mantle +1' },
    Haub59 = { Body = 'Haubergeon +1' },
    Haste72 = { Hands = 'Dusk Gloves', Feet = 'Dusk Ledelsens' },
    Throw60 = { Hands = 'Ninja Tekko' },
}
profile.Sets = sets

-- Standard item levels. Never ask for gear above actual NIN level.
-- Sync on allows ACE scaling of gear the character can normally wear.
local levels = {
    ['Emperor Hairpin']=24, ['Ryl.Grd. Collar']=55, ['Bloodbead Earring']=32,
    ['Wing Earring']=35, ['Ninja Chainmail']=58, ['Rasetsu Tekko']=72, ['Chain Mittens']=24,
    ['Chrysoberyl Ring']=54, ['Fluorite Ring']=54, ["Traveler's Mantle"]=12,
    ['Swift Belt']=50, ['Ninja Hakama']=52, ['Leaping Boots']=7,
    ['Fang Earring']=55, ['Spike Earring']=55, ['Ochimusha Kote']=34,
    ["Sniper's Ring"]=40, ['Rajas Ring']=30, ['Sun Ring']=54, ['Jujitsu Sitabaki']=37, ['Ametrine Ring']=36,
    ['Swordbelt']=43, ['Ninja Hatsuburi']=56, ['Zircon Ring']=54,
    ['Ninja Kyahan']=54, ['Carapace Ring']=45, ['Kupo Suit']=1, ['Chivalrous Chain']=60, ['Ziel Charm']=74, ['Scorpion Harness']=57,
    ['Amemet Mantle +1']=61, ['Haubergeon +1']=59,
    ['Dusk Gloves']=72, ['Dusk Ledelsens']=72, ['Ninja Tekko']=60,
    ['Brigandine']=45, ['Soil Sitabaki']=29, ['Sardonyx Ring']=14,
    ['Opal Ring']=14, ['Justice Badge']=7, ['Beetle Earring']=21,
    ['Warrior\'s Belt']=15, ['Mrc.Cpt. Doublet']=30,
    ['Mrc.Cpt. Hose']=30, ['Mrc.Cpt. Gaiters']=30, ['Mrc.Cpt. Headgear']=30,
}
-- Lower-level alternatives, ordered best first. No automatic weapons, food or tools.
local fallbacks = {
    Head = { 'Emperor Hairpin', 'Mrc.Cpt. Headgear' },
    Neck = { 'Ryl.Grd. Collar', 'Justice Badge' },
    Ear1 = { 'Bloodbead Earring' },
    Ear2 = { 'Wing Earring', 'Beetle Earring' },
    Body = { 'Ninja Chainmail', 'Brigandine', 'Mrc.Cpt. Doublet' },
    Hands = { 'Ninja Tekko', 'Ochimusha Kote', 'Chain Mittens' },
    Ring1 = { 'Ametrine Ring', 'Sardonyx Ring' },
    Ring2 = { 'Ametrine Ring', 'Opal Ring' },
    Back = { "Traveler's Mantle" },
    Waist = { 'Swordbelt', "Warrior's Belt" },
    Legs = { 'Jujitsu Sitabaki', 'Soil Sitabaki', 'Mrc.Cpt. Hose' },
    Feet = { 'Leaping Boots' },
}
local mode, paused, townMode = 'melee', false, 'auto'
local towns = {
    ["Southern San d'Oria"]=true, ["Northern San d'Oria"]=true,
    ["Port San d'Oria"]=true, ["Chateau d'Oraguille"]=true,
    ['Bastok Mines']=true, ['Bastok Markets']=true, ['Port Bastok']=true,
    ['Metalworks']=true, ['Windurst Waters']=true, ['Windurst Walls']=true,
    ['Port Windurst']=true, ['Windurst Woods']=true, ['Heavens Tower']=true,
    ["Ru'Lude Gardens"]=true, ['Upper Jeuno']=true, ['Lower Jeuno']=true,
    ['Port Jeuno']=true, ['Selbina']=true, ['Mhaura']=true,
    ['Rabao']=true, ['Norg']=true, ['Kazham']=true, ['Tavnazian Safehold']=true,
    ['Aht Urhgan Whitegate']=true, ['Al Zahbi']=true, ['Nashmau']=true,
    ['Western Adoulin']=true, ['Eastern Adoulin']=true,
}
-- Same idle-only utility-ring rule as BST; added the newly acquired Ducal ring.
local utility = {
    ['Warp Ring']=true, ['Anniversary Ring']=true, ['Dem Ring']=true,
    ['Dcl.Grd. Ring']=true, ["Ducal Guard's Ring"]=true,
    ['Empress Band']=true, ['Emperor Band']=true, ['Chariot Band']=true,
    ['Echad Ring']=true, ['Trizek Ring']=true, ['Capacity Ring']=true,
}
local function say(s) print('[NIN] ' .. s) end
local function player()
    local p = gData.GetPlayer()
    if not p or p.Status == 'Dead' or p.Status == 'Zoning' then return nil end
    return p
end
local function level(p)
    local n = tonumber(p.MainJobLevel)
    if not n then return 0 end
    if not gSettings.AllowSyncEquip then
        local sync = tonumber(p.MainJobSync)
        if sync and sync > 0 then n = math.min(n, sync) end
    end
    return n
end
local function night()
    local env = gData.GetEnvironment()
    return env and type(env.Time) == 'number' and (env.Time >= 18 or env.Time < 6)
end
local function copyset(name)
    local out = {}
    for slot, item in pairs(sets[name]) do out[slot] = item end
    return out
end
local function overlay(out, name)
    for slot, item in pairs(sets[name]) do out[slot] = item end
end
local function eligible(item, n) return levels[item] and levels[item] <= n end
local function equip(gear, p)
    local n = level(p)
    if n == 0 then return end
    local current = gData.GetEquipment() or {}
    local filtered = {}
    for slot, item in pairs(gear) do
        -- Never manage these slots, even if a future set accidentally includes them.
        if slot ~= 'Main' and slot ~= 'Sub' and slot ~= 'Range' and slot ~= 'Ammo' then
            local held = current[slot]
            local protected = p.Status ~= 'Engaged' and
                (slot == 'Ring1' or slot == 'Ring2') and held and utility[held.Name]
            if not protected then
                if eligible(item, n) then filtered[slot] = item
                else
                    for _, alt in ipairs(fallbacks[slot] or {}) do
                        if eligible(alt, n) then filtered[slot] = alt; break end
                    end
                end
            end
        end
    end
    if next(filtered) then gFunc.EquipSet(filtered) end
end
local function combat(p, selected)
    local n = level(p)
    local out = copyset('TP')
    if n >= 60 then overlay(out, 'Neck60') end
    if n >= 61 then overlay(out, 'Attack61') end
    if n >= 72 then overlay(out, 'Haste72') end
    if selected == 'acc' then
        overlay(out, 'Accuracy')
        if n >= 74 then overlay(out, 'Ziel74') end
        if n >= 59 then overlay(out, 'Haub59') end
    elseif selected == 'tank' then
        overlay(out, 'Tank')
    end
    return out
end
local function idle(p)
    local out = copyset('Idle')
    if level(p) >= 60 then overlay(out, 'Neck60') end
    if night() then overlay(out, 'Movement') end
    return out
end
local elemental = { Katon=true, Hyoton=true, Huton=true, Doton=true, Raiton=true, Suiton=true }
local function ninjutsu(a)
    return a and (a.Skill == 'Ninjutsu' or a.Type == 'Ninjutsu')
end
local function spellGear(p, a)
    local out = p.Status == 'Engaged' and combat(p, mode) or idle(p)
    if a.Name:match('^Utsusemi:') then
        overlay(out, 'Tank')
        overlay(out, 'Utsusemi')
        if level(p) >= 60 then overlay(out, 'Neck60') end
        -- Gear haste improves recast, not initial cast time. No owned FC gear assumed.
        if level(p) >= 72 then overlay(out, 'Haste72') end
    else
        overlay(out, 'Ninjutsu')
        if elemental[a.Name:match('^([^:]+):') or ''] then overlay(out, 'Nuke') end
        if level(p) >= 72 then overlay(out, 'Haste72') end
    end
    return out
end

profile.OnLoad = function()
    gSettings.AllowSyncEquip = true
    gSettings.AllowAddSet = false
    say('Loaded v1.4. /lac fwd help for commands. Weapons and ammo are manual.')
end
profile.OnUnload = function() end
profile.HandleCommand = function(args)
    local cmd = string.lower(args[1] or 'help')
    if cmd == 'melee' or cmd == 'acc' or cmd == 'tank' or cmd == 'eva' then
        mode = cmd == 'eva' and 'tank' or cmd; say('Mode: ' .. mode)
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
    else
        say('melee | acc | tank (eva) | town | field | auto | lock | unlock | sync on/off | status')
    end
end
profile.HandleDefault = function()
    if paused then return end
    local p = player()
    if not p then return end
    if p.Status == 'Engaged' then equip(combat(p, mode), p); return end
    local env = gData.GetEnvironment()
    if p.Status == 'Idle' and (townMode == 'on' or (townMode == 'auto' and env and towns[env.Area])) then
        local out = copyset('Town')
        if night() then overlay(out, 'Movement') end
        equip(out, p); return
    end
    equip(idle(p), p)
end
profile.HandlePrecast = function()
    if paused then return end
    local p, a = player(), gData.GetAction()
    if p and ninjutsu(a) and a.Name then equip(spellGear(p, a), p) end
end
profile.HandleMidcast = profile.HandlePrecast
profile.HandleWeaponskill = function()
    if paused then return end
    local p, a = player(), gData.GetAction()
    if not p then return end
    local out = combat(p, 'melee')
    overlay(out, 'WS')
    if level(p) >= 59 then overlay(out, 'Haub59') end
    if a and (a.Name == 'Blade: Jin' or a.Name == 'Blade: Ku') then overlay(out, 'Jin') end
    if mode == 'acc' or (a and (a.Name == 'Blade: Retsu' or a.Name == 'Blade: Teki')) then overlay(out, 'WSAccuracy') end
    -- Elemental-only katana WS do not benefit from physical WS accuracy.
    if level(p) >= 74 and a and a.Name ~= 'Blade: Ei' and a.Name ~= 'Blade: Yu' then
        overlay(out, 'Ziel74')
    end
    equip(out, p)
end
profile.HandlePreshot = function()
    if paused then return end
    local p = player()
    if not p then return end
    local out = combat(p, mode)
    overlay(out, 'Ranged')
    if level(p) >= 60 then overlay(out, 'Throw60') end
    equip(out, p)
end
profile.HandleMidshot = profile.HandlePreshot
profile.HandleAbility = function() end
-- Never swap during enchanted item use, just as BST.
profile.HandleItem = function() end
return profile
