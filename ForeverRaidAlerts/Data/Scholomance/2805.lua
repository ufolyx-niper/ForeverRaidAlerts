local _, ns = ...
-- The pull title omits the herald's title. Keep the capture-only registration.
local boss = ns.bosses[2805]
if boss then boss.roster = { { zh = "传令官基尔图诺斯", en = "Kirtonos the Herald" } } end
