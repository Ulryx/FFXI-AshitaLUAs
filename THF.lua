-- CatsEyeXI THF / LuAshitacast v1.1
-- Ulryx's owned gear; level-aware from low levels to 75.
-- Main, Sub, Range and Ammo are manual (including future Thief's Knife).
local profile = {}
local sets = {
    Idle = {
        Head = 'Emperor Hairpin', Neck = 'Chivalrous Chain',
        Ear1 = 'Bloodbead Earring', Ear2 = 'Wing Earring',
        Body = 'Scorpion Harness', Hands = 'Battle Gloves',
        Ring1 = 'Rajas Ring', Ring2 = 'Chrysoberyl Ring',
        Back = "Traveler's Mantle", Waist = 'Swift Belt',
        Legs = 'Mrc.Cpt. Hose', Feet = 'Leaping Boots',
    },
    TP = {
        Head = "Patroclus's Helm", Neck = 'Chivalrous Chain',
        Ear1 = 'Fang Earring', Ear2 = 'Spike Earring',
        Body = 'Scorpion Harness', Hands = 'Dusk Gloves',
        Ring1 = 'Rajas Ring', Ring2 = "Sniper's Ring",
        Back = 'Amemet Mantle +1', Waist = 'Swift Belt',
        Legs = 'Mrc.Cpt. Hose', Feet = 'Dusk Ledelsens',
    },
    Ziel74 = { Neck = 'Ziel Charm' },
    Accuracy = {
        Hands = 'Battle Gloves', Ring1 = "Sniper's Ring", Ring2 = "Sniper's Ring",
    },
    Evasion = {
        Head = 'Emperor Hairpin', Ear1 = 'Bloodbead Earring', Ear2 = 'Wing Earring',
        Hands = 'Battle Gloves', Ring1 = 'Rajas Ring', Ring2 = 'Chrysoberyl Ring',
        Back = "Traveler's Mantle", Feet = 'Leaping Boots',
    },
    WS = { Head = 'Emperor Hairpin', Ring1 = 'Rajas Ring', Ring2 = 'Fluorite Ring',
        Waist = 'Swordbelt', Feet = 'Leaping Boots' },
    -- SA is DEX-based; TA is AGI-based. Keep these overlays until the buff is spent.
    SA = { Head = 'Emperor Hairpin', Ring1 = 'Rajas Ring',
        Ring2 = 'Fluorite Ring', Feet = 'Leaping Boots' },
    TA = { Head = 'Emperor Hairpin', Ear2 = 'Wing Earring',
        Body = 'Mrc.Cpt. Doublet', Feet = 'Leaping Boots' },
    SATA = { Head = 'Emperor Hairpin', Ear2 = 'Wing Earring',
        Ring1 = 'Rajas Ring', Ring2 = 'Fluorite Ring', Feet = 'Leaping Boots' },
    Utsusemi = { Waist = 'Swift Belt' },
    Ranged = { Head = 'Emperor Hairpin', Ear2 = 'Wing Earring',
        Ring2 = "Sniper's Ring", Feet = 'Leaping Boots' },
    Town = { Body = 'Kupo Suit', Hands = 'Battle Gloves', Feet = 'Leaping Boots' },
    -- Add owned TH armor here and its level to the levels table later.
    TH = {},
}
profile.Sets = sets

local levels = {
    ['Emperor Hairpin']=24, ["Patroclus's Helm"]=60, ['Chivalrous Chain']=60, ['Ziel Charm']=74, ['Scorpion Harness']=57,
    ['Focus Collar']=18, ['Justice Badge']=7, ['Bloodbead Earring']=32,
    ['Wing Earring']=35, ['Fang Earring']=55, ['Spike Earring']=55,
    ['Beetle Earring']=21, ['Brigandine']=45, ['Mrc.Cpt. Doublet']=30,
    ['Battle Gloves']=14, ['Dusk Gloves']=72, ['Dusk Ledelsens']=72,
    ['Rajas Ring']=30, ["Sniper's Ring"]=40, ['Fluorite Ring']=54,
    ['Chrysoberyl Ring']=54, ['Ametrine Ring']=36, ['Sardonyx Ring']=14,
    ['Opal Ring']=14, ["San d'Orian Ring"]=1,
    ["Traveler's Mantle"]=12, ['Amemet Mantle +1']=61,
    ['Swift Belt']=50, ['Swordbelt']=43, ["Warrior's Belt"]=15,
    ['Mrc.Cpt. Hose']=30, ['Leaping Boots']=7, ['Kupo Suit']=1,
}
-- Only request gear the actual job level can equip. Uncovered low-level slots stay manual.
local fallbacks = {
    Head = { 'Emperor Hairpin' },
    Neck = { 'Focus Collar', 'Justice Badge' },
    Ear1 = { 'Beetle Earring' },
    Ear2 = { 'Wing Earring' },
    Body = { 'Brigandine', 'Mrc.Cpt. Doublet' },
    Hands = { 'Battle Gloves' },
    Ring1 = { 'Rajas Ring', 'Sardonyx Ring', "San d'Orian Ring" },
    Ring2 = { 'Ametrine Ring', 'Opal Ring' },
    Back = { "Traveler's Mantle" },
    Waist = { 'Swordbelt', "Warrior's Belt" },
    Feet = { 'Leaping Boots' },
}

local mode, paused, townMode = 'th', false, 'auto'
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
-- Preserve travel/XP rings while disengaged, matching NIN/BST.
local utility = {
    ['Warp Ring']=true, ['Anniversary Ring']=true, ['Dem Ring']=true,
    ['Dcl.Grd. Ring']=true, ["Ducal Guard's Ring"]=true,
    ['Empress Band']=true, ['Emperor Band']=true, ['Chariot Band']=true,
    ['Echad Ring']=true, ['Trizek Ring']=true, ['Capacity Ring']=true,
}
local function say(s) print('[THF] ' .. s) end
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

-- In TH mode, preserve these if you equip them manually after obtaining them.
-- Current inventory has no confirmed TH+ armor. The innate trait works regardless.
local thArmor = {
    Hands = { ["Assassin's Armlets"]=true, ['Assn. Armlets +1']=true,
        ["Assassin's Armlets +1"]=true, ['Assn. Armlets']=true },
}
local function copyset(name)
    local out = {}
    for slot, item in pairs(sets[name]) do out[slot] = item end
    return out
end
local function overlay(out, name)
    for slot, item in pairs(sets[name]) do out[slot] = item end
end
local function eligible(item, n)
    return levels[item] and levels[item] <= n
end
local function equip(gear, p)
    local n = level(p)
    if n == 0 then return end
    local current = gData.GetEquipment() or {}
    local filtered = {}
    for slot, item in pairs(gear) do
        if slot ~= 'Main' and slot ~= 'Sub' and slot ~= 'Range' and slot ~= 'Ammo' then
            local held = current[slot]
            local protected = p.Status ~= 'Engaged' and
                (slot == 'Ring1' or slot == 'Ring2') and held and utility[held.Name]
            local keepTH = mode == 'th' and held and thArmor[slot] and thArmor[slot][held.Name]
            if not protected and not keepTH then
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
local function combat(p)
    local out = copyset('TP')
    if mode == 'acc' and level(p) >= 40 then overlay(out, 'Accuracy')
    elseif mode == 'eva' then overlay(out, 'Evasion') end
    if mode == 'acc' and level(p) >= 74 then overlay(out, 'Ziel74') end
    return out
end
local function applyBuffs(out, forceSA, forceTA)
    local sa = forceSA or (gData.GetBuffCount('Sneak Attack') or 0) > 0
    local ta = forceTA or (gData.GetBuffCount('Trick Attack') or 0) > 0
    if sa and ta then overlay(out, 'SATA')
    elseif sa then overlay(out, 'SA')
    elseif ta then overlay(out, 'TA') end
end
local function applyTH(out)
    if mode == 'th' then overlay(out, 'TH') end
end
local function base(p)
    return p.Status == 'Engaged' and combat(p) or copyset('Idle')
end
profile.OnLoad = function()
    gSettings.AllowSyncEquip = true
    gSettings.AllowAddSet = false
    say('Loaded v1.1 in TH mode. /lac fwd help for commands. Weapons and ammo are manual.')
end
profile.OnUnload = function() end
profile.HandleCommand = function(args)
    local cmd = string.lower(args[1] or 'help')
    if cmd == 'melee' or cmd == 'acc' or cmd == 'eva' or cmd == 'tank' or cmd == 'th' or cmd == 'farm' then
        if cmd == 'farm' then cmd = 'th' elseif cmd == 'tank' then cmd = 'eva' end
        mode = cmd; say('Mode: ' .. mode)
        if mode == 'th' then say('Innate TH plus manually equipped TH gear; TH+ armor is not yet in your sets.') end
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
        say('th (farm) | melee | acc | eva (tank) | town | field | auto | lock | unlock | sync on/off | status')
    end
end
profile.HandleDefault = function()
    if paused then return end
    local p = player()
    if not p then return end
    local env = gData.GetEnvironment()
    if p.Status == 'Idle' and (townMode == 'on' or (townMode == 'auto' and env and towns[env.Area])) then
        local out = copyset('Town')
        -- Do not replace a manually chosen low-level body with the costume.
        if level(p) < 30 then out.Body = nil end
        equip(out, p); return
    end
    local out = base(p)
    applyBuffs(out)
    applyTH(out)
    equip(out, p)
end
profile.HandleAbility = function()
    if paused then return end
    local p, a = player(), gData.GetAction()
    if not p or not a then return end
    if a.Name == 'Sneak Attack' or a.Name == 'Trick Attack' then
        local out = base(p)
        applyBuffs(out, a.Name == 'Sneak Attack', a.Name == 'Trick Attack')
        applyTH(out)
        equip(out, p)
    end
end
profile.HandleWeaponskill = function()
    if paused then return end
    local p = player()
    if not p then return end
    local out = combat(p)
    overlay(out, 'WS')
    local a = gData.GetAction()
    if level(p) >= 74 and a and a.Name ~= 'Aeolian Edge' and a.Name ~= 'Gust Slash' and a.Name ~= 'Cyclone' and a.Name ~= 'Energy Steal' and a.Name ~= 'Energy Drain' then
        overlay(out, 'Ziel74')
    elseif level(p) >= 74 then out.Neck = 'Chivalrous Chain' end
    if mode == 'acc' and level(p) >= 40 then overlay(out, 'Accuracy') end
    applyBuffs(out)
    applyTH(out)
    equip(out, p)
end
profile.HandlePrecast = function()
    if paused then return end
    local p, a = player(), gData.GetAction()
    if not p or not a or not a.Name then return end
    if a.Name:match('^Utsusemi:') then
        local out = base(p)
        overlay(out, 'Utsusemi')
        if level(p) >= 72 then
            out.Hands = 'Dusk Gloves'; out.Feet = 'Dusk Ledelsens'
        end
        applyTH(out)
        equip(out, p)
    end
end
profile.HandleMidcast = profile.HandlePrecast
profile.HandlePreshot = function()
    if paused then return end
    local p = player()
    if not p then return end
    local out = base(p)
    overlay(out, 'Ranged')
    applyTH(out)
    equip(out, p)
end
profile.HandleMidshot = profile.HandlePreshot
-- Never interrupt enchanted item use by swapping gear.
profile.HandleItem = function() end
return profile
