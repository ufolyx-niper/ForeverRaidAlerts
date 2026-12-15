local _, ns = ...
-- Self debuff sounds. Raid entries: DBM-Raids-Forever rev 20261213020456 (line numbers re-checked on 2026-12-13 after the upstream update shifted them by one; spells and voice keys unchanged), AddAuraSoundOption calls whose unit is the player
-- (11th argument absent). trig is DBM's 8th argument (0 = added, 1 = applications increased, 2 = removed).
-- ns.Aura(map, spellID, trig, soundKey, source, trial, unit, voice)
-- voice: the voice pack clip DBM passes to AddAuraSoundOption for the same spell (6th argument of that call), as a key of
-- Data/VoiceKeys.lua. Self entries: the key is the one the reference implementation passes for the same spell. Exceptions by
-- decision of the 1.3.4 plan (the upstream lines are commented out): 1291147 "debuffyou", 1313330 "helpdispel".
-- Co-tank entries (plan 11.3 and 12): only 1270650 and 1269603 have "tauntboss" (the mechanism tables say every hit is a
-- swap); 1258572, 1315237 and 1288908 keep the built-in sound.
ns.Aura(3052, 1311628, 0, "aura", "BarrowDeeps/Chillhowl.lua:24", nil, nil, "watchfeet")
ns.Aura(3052, 1301177, 0, "danger", "BarrowDeeps/ElderTangleclaw.lua:35", nil, nil, "stunyou")
ns.Aura(3052, 1308207, 0, "danger", "BarrowDeeps/KhaliththeDreadspinner.lua:34", nil, nil, "fixateyou")
ns.Aura(3052, 1293537, 0, "danger", "BarrowDeeps/WellofSorrow.lua:29", nil, nil, "debuffyou")
ns.Aura(2981, 1258971, 0, "danger", "HyjalSummit/AncientofDecay.lua:22", nil, nil, "dispelnow")
ns.Aura(2981, 1250387, 0, "danger", "HyjalSummit/Bandalar.lua:23", nil, nil, "runout")
ns.Aura(2981, 1250381, 0, "danger", "HyjalSummit/Bandalar.lua:24", nil, nil, "debuffyou")
ns.Aura(2981, 1289130, 0, "aura", "HyjalSummit/CouncilofThorns.lua:16", nil, nil, "watchfeet")
ns.Aura(2981, 1298627, 0, "danger", "HyjalSummit/GharalistheAbyssal.lua:23", nil, nil, "scatter")
ns.Aura(2981, 1287735, 0, "danger", "HyjalSummit/GharalistheAbyssal.lua:24", nil, nil, "stunyou")
ns.Aura(2981, 1263129, 0, "danger", "HyjalSummit/GharalistheAbyssal.lua:25", nil, nil, "dotyou")
ns.Aura(2981, 1269555, 0, "danger", "HyjalSummit/KathristheHaunted.lua:21", nil, nil, "targetyou")
ns.Aura(2981, 1286298, 0, "danger", "HyjalSummit/KathristheHaunted.lua:21", nil, nil, "targetyou")
ns.Aura(2981, 1286299, 0, "danger", "HyjalSummit/KathristheHaunted.lua:21", nil, nil, "targetyou")
ns.Aura(2981, 1294620, 0, "danger", "HyjalSummit/KathristheHaunted.lua:22", nil, nil, "fearyou")
ns.Aura(2981, 1315237, 0, "danger", "HyjalSummit/NythustheDreambound.lua:13", nil, nil, "debuffyou")
ns.Aura(2981, 1271000, 0, "danger", "HyjalSummit/NythustheDreambound.lua:15", nil, nil, "stunyou")
ns.Aura(2981, 1271351, 0, "danger", "HyjalSummit/PriestessoftheEclipse.lua:13", nil, nil, "poolyou")
ns.Aura(2981, 1271414, 0, "aura", "HyjalSummit/PriestessoftheEclipse.lua:14", nil, nil, "watchfeet")
ns.Aura(2981, 1271352, 0, "danger", "HyjalSummit/PriestessoftheEclipse.lua:15", nil, nil, "poolyou")
ns.Aura(2981, 1270650, 0, "danger", "HyjalSummit/PriestessoftheEclipse.lua:16", nil, nil, "runout")
ns.Aura(2981, 1288561, 0, "danger", "HyjalSummit/RestorationofAlaro.lua:13", nil, nil, "debuffyou")
ns.Aura(2981, 1331079, 0, "danger", "HyjalSummit/RestorationofAlaro.lua:14", nil, nil, "dotyou")
ns.Aura(2981, 1272606, 0, "aura", "HyjalSummit/SylvestrisandStormwraith.lua:12", nil, nil, "watchfeet")
ns.Aura(2981, 1272962, 0, "danger", "HyjalSummit/SylvestrisandStormwraith.lua:13", nil, nil, "slowyou")
ns.Aura(2981, 1327369, 0, "danger", "HyjalSummit/TheWildKing.lua:12", nil, nil, "fixateyou")
ns.Aura(2981, 1269603, 0, "danger", "HyjalSummit/TheWildKing.lua:13", nil, nil, "debuffyou")
ns.Aura(2981, 1269585, 0, "danger", "HyjalSummit/TheWildKing.lua:15", nil, nil, "fearyou")
ns.Aura(2981, 1269877, 0, "danger", "HyjalSummit/TheWildKing.lua:16", nil, nil, "stunyou")
ns.Aura(2981, 1269532, 0, "aura", "HyjalSummit/TheWildKing.lua:17", nil, nil, "watchfeet")
ns.Aura(2981, 1290729, 0, "danger", "HyjalSummit/TimeLostBattalion.lua:16", nil, nil, "scatter")
ns.Aura(2981, 1290793, 0, "danger", "HyjalSummit/TimeLostBattalion.lua:17", nil, nil, "poolyou")
ns.Aura(2981, 1294208, 0, "danger", "HyjalSummit/TimeLostBattalion.lua:19", nil, nil, "slowyou")
ns.Aura(2981, 1291383, 0, "danger", "HyjalSummit/TimeLostBattalion.lua:20", nil, nil, "dotyou")
ns.Aura(2981, 1291147, 0, "danger", "HyjalSummit/TimeLostBattalion.lua:13 (commented out upstream)", nil, nil, "debuffyou")
ns.Aura(2981, 1313330, 0, "danger", "HyjalSummit/TimeLostBattalion.lua:14 (commented out upstream)", nil, nil, "helpdispel")
ns.Aura(2981, 1288908, 0, "danger", "HyjalSummit/TrackerStillwind.lua:12", nil, nil, "debuffyou")
-- 1.6.3: eight self debuffs that DBM does not carry. Source: 证据/点名后本人提醒-0.6.11.md and 证据/机制默认策略.csv (rows personal<id>). The ids come from the debuff pages of public
-- records; how the sound plays in game is not verified. "Own:" sources are checked by tools/voice_keys.py against the evidence file, not against DBM.
ns.Aura(2981, 1313148, 0, "danger", "Own:证据/点名后本人提醒-0.6.11.md", nil, nil, "watchfeet")
ns.Aura(2981, 1272973, 0, "danger", "Own:证据/点名后本人提醒-0.6.11.md", nil, nil, "helpdispel")
ns.Aura(2981, 1270651, 0, "danger", "Own:证据/点名后本人提醒-0.6.11.md", nil, nil, "runout")
ns.Aura(2981, 1288560, 0, "danger", "Own:证据/点名后本人提醒-0.6.11.md", nil, nil, "helpdispel")
ns.Aura(2981, 1300821, 0, "danger", "Own:证据/点名后本人提醒-0.6.11.md", nil, nil, "dotyou")
ns.Aura(2981, 1294444, 0, "danger", "Own:证据/点名后本人提醒-0.6.11.md", nil, nil, "stunyou")
ns.Aura(2981, 1289141, 0, "danger", "Own:证据/点名后本人提醒-0.6.11.md", nil, nil, "dotyou")
ns.Aura(2981, 1289941, 0, "danger", "Own:证据/点名后本人提醒-0.6.11.md", nil, nil, "debuffyou")
-- Five-man candidates (trial): debuffs DBM-Party-Vanilla watches with SPELL_AURA_APPLIED. Not verified on this client.
ns.Aura(289, 17820, 0, "danger", "DBM-Party-Vanilla/Shared/Scholomance_Old/LordAlexeiBarov.lua", true)
ns.Aura(329, 16867, 0, "danger", "DBM-Party-Vanilla/Shared/Stratholme/BaronessAnastari.lua", true)
ns.Aura(329, 18327, 0, "danger", "DBM-Party-Vanilla/Shared/Stratholme/BaronessAnastari.lua", true)
ns.Aura(329, 17244, 0, "danger", "DBM-Party-Vanilla/Shared/Stratholme/BaronessAnastari.lua", true)
ns.Aura(329, 16798, 0, "danger", "DBM-Party-Vanilla/Shared/Stratholme/HearthsingerForresten.lua", true)
ns.Aura(329, 17293, 0, "danger", "DBM-Party-Vanilla/Shared/Stratholme/InstructorGalford.lua", true)
ns.Aura(329, 16869, 0, "danger", "DBM-Party-Vanilla/Shared/Stratholme/MalekithePallid.lua", true)
ns.Aura(329, 6016, 0, "danger", "DBM-Party-Vanilla/Shared/Stratholme/Narubenkan.lua", true)
ns.Aura(329, 17405, 0, "danger", "DBM-Party-Vanilla/Shared/Stratholme/Balnazzar.lua", true)
-- 1084 Onyxia (map 249): Bellowing Roar, the fear on you. DBM-Raids-Vanilla rev 20261213020456, the call is enabled in the restricted branch.
ns.Aura(249, 22686, 0, "danger", "Vanilla:VanillaOnyxia/Onyxia.lua:23", nil, nil, "fearyou")
-- Tank swap sounds: the debuff lands on another tank of the group. Registered only while the player is a tank.
ns.Aura(2981, 1258572, 1, "taunt", "HyjalSummit/AncientofDecay.lua:23", nil, "cotank")
ns.Aura(2981, 1315237, 0, "taunt", "HyjalSummit/NythustheDreambound.lua:14", nil, "cotank")
ns.Aura(2981, 1270650, 0, "taunt", "HyjalSummit/PriestessoftheEclipse.lua:17", nil, "cotank", "tauntboss")
ns.Aura(2981, 1269603, 0, "taunt", "HyjalSummit/TheWildKing.lua:14", nil, "cotank", "tauntboss")
ns.Aura(2981, 1288908, 0, "taunt", "HyjalSummit/TrackerStillwind.lua:13", nil, "cotank")
-- 3484 Amethrax (map 3052): Jagged Wounds from Crystal Breaker. Trigger 0 only (gained): the stack increase of a third hit does not sound.
-- No voice: the table of 3484 does not say that every hit is a swap (17 hits in two local fights: 12 gained, 5 stack increases).
ns.Aura(3052, 1303673, 0, "taunt", "BarrowDeeps/Amethrax.lua:12", nil, "cotank")
