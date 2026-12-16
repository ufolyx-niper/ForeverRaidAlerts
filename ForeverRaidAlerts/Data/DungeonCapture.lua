local _, ns = ...
local SCHOLO, STRAT = 289, 329
-- Remaining encounters of both dungeons: no candidates, record only (plus the unnamed cast bar trial).
local function rest(map, from, to)
    for id = from, to do
        if not ns.Declared(id) then ns.Boss({ id = id, map = map, dungeon = true, spells = {}, hidden = true }) end
    end
end
rest(SCHOLO, 451, 463); rest(SCHOLO, 2801, 2813)
rest(STRAT, 472, 484); rest(STRAT, 1885, 1885); rest(STRAT, 3760, 3760)
