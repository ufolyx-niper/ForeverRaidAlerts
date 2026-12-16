local _, ns = ...
-- Candidate spell ids and their event, from DBM-Party-Vanilla Shared/Scholomance_Old and Shared/Stratholme
-- (the RegisterEventsInCombat lines). Trial only: whether the ids are readable on this client is not verified.
-- on = "START": cast bar + text. on = "SUCCEEDED": text only. kick = interruptible per DBM.
function ns.DungeonSpell(key, spell, on, kick)
    return { key = key, spell = spell, on = on, kick = kick, bar = on == "START", text = true, sound = true, sev = 2 }
end
