local _, ns = ...
ns.Openings(3052, 3483, {
    {1293569, "Merciless Flood", 25.118, 25.402, "aesoon", 2},
    {1293400, "Summon Tears", 30.423, 30.683, "mobsoon", 2},
})
table.insert(ns.raids[3052].bosses[3483].actions, {
    key="Enrage", timerOnly=true, en="Enrage in 10 seconds", zh="预计 10 秒后狂暴", duration=240, at=230,
    gaps={r837=true},
})
