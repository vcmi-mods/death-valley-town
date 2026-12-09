local Base = require("battleEvent/battleEvent")
local Script = setmetatable({}, {__index = Base})
Script.__index = Script

-- Plague is its own spell, not core:poison. Preserve its own source for dispel
-- and refresh. Only the existing Plague health bonus is replaced.
local SPELL = "death-valley-town:plagueAb1"

function Script:onRoundStart(server, battle, unit, other)
    if not unit:isAlive() then return end
    local health = unit:getBonuses({type = "STACK_HEALTH"}):filter(function(b)
        return b:getSource() == ENUM.BonusSource.spellEffect and b:getSourceID() == SPELL
    end)
    if health:size() == 0 then return end
    local bonus = health:getBonus(1)
    local turns = bonus:getTurnsRemain()
    if turns <= 0 or bonus:getVal() <= -30 then return end
    local nextValue = bonus:getVal() <= -15 and -30 or -15
    server:removeUnitBonuses(battle, unit, health)
    server:addUnitBonus(battle, unit, {
        type = "STACK_HEALTH", valueType = "PERCENT_TO_ALL", val = nextValue,
        duration = "N_TURNS", turns = turns, sourceType = "SPELL_EFFECT", sourceID = SPELL, sourceSecondaryID = 1
    }, false)
end

return Script
