-- Smoke test: loads Custodian with the stubbed API, then walks through its main features and checks the
-- results. Run: node tools/harness.js StandingOrders_Custodian "" tools/smoke.lua   (green = no ERROR/FAIL lines)
-- Item names below are the game's; nothing here is a character or player name.

STUB_ITEMDB = {
  [6948] = { name = "Hearthstone", quality = 1, sellPrice = 0, classID = 15, subclassID = 0 },
  [4865] = { name = "Ruined Pelt", quality = 0, sellPrice = 5, classID = 15, subclassID = 0 },
  [25] = { name = "Worn Shortsword", quality = 1, sellPrice = 7, classID = 2, subclassID = 7, equipLoc = "INVTYPE_WEAPON" },
  [2589] = { name = "Linen Cloth", quality = 1, sellPrice = 13, classID = 7, subclassID = 5, isCrafting = true },
  [2770] = { name = "Copper Ore", quality = 1, sellPrice = 5, classID = 7, subclassID = 7, isCrafting = true },
  [10940] = { name = "Strange Dust", quality = 1, sellPrice = 50, classID = 7, subclassID = 12, isCrafting = true },
  [2320] = { name = "Coarse Thread", quality = 1, sellPrice = 2, classID = 7, subclassID = 5, isCrafting = true },
  [4540] = { name = "Tough Hunk of Bread", quality = 1, sellPrice = 1, classID = 0, subclassID = 0 },
  [17030] = { name = "Ankh", quality = 1, sellPrice = 10, classID = 5, subclassID = 0 },
  [15210] = { name = "Raider Shortsword", quality = 2, sellPrice = 900, classID = 2, subclassID = 7, bindType = 2, equipLoc = "INVTYPE_WEAPON" },
  [9999] = { name = "Gifted Blade", quality = 2, sellPrice = 900, classID = 2, subclassID = 7, bindType = 2, equipLoc = "INVTYPE_WEAPON" },
  [4306] = { name = "Silk Cloth", quality = 1, sellPrice = 38, classID = 7, subclassID = 5, isCrafting = true },
  [6256] = { name = "Fishing Pole", quality = 1, sellPrice = 23, classID = 2, subclassID = 20, equipLoc = "INVTYPE_2HWEAPON" },
  [2901] = { name = "Mining Pick", quality = 1, sellPrice = 16, classID = 2, subclassID = 0, equipLoc = "INVTYPE_WEAPON" },
}
STUB_PROFESSIONS = { { "Tailoring", 197 } }

-- A bag frame whose enumerator yields an empty slot between two buttons (seen on Forever).
local function button(bag, slot)
  return {
    GetBagID = function() return bag end,
    GetID = function() return slot end,
    HookScript = function(self, script, fn) self["__h_" .. script] = fn end,
    CreateTexture = function() return STUB("Texture") end,
    GetWidth = function() return 37 end,
  }
end
local bagButtons = { button(0, 1), nil, button(0, 3) }
ContainerFrame1 = STUB("ContainerFrame1")
rawset(ContainerFrame1, "EnumerateValidItems", function()
  local i = 0
  return function() i = i + 1; if i <= 3 then return i, bagButtons[i] end end
end)

-- A stand-in ArkInventory with its public item-frame API (bags live, bank offline).
ArkInventory = {
  Const = { Location = { Bag = 1, Bank = 3 } },
  Global = { Location = { [1] = { isOffline = false }, [3] = { isOffline = true } } },
  API = {
    ItemFrameLoaded = function() end,
    ItemFrameUpdated = function() end,
    ItemFrameItemTableGet = function(f) return f.__item end,
    ItemFrameLoadedIterate = function() return function() end end,
  },
}

-- Stand-ins for ElvUI's bags module, AdiBags (with its ABEvent-1.0 messages) and BetterBags (its Events
-- module), with just the hooks the adapters use.
local ElvB = { UpdateSlot = function() end }
ElvUI = { { private = { bags = { enable = true } }, GetModule = function(_, name) return name == "Bags" and ElvB end } }
ADI_MSG, BB_MSG = {}, {}
local Adi = {}
local BBEvents = { RegisterMessage = function(_, msg, fn) BB_MSG[msg] = fn end }
local BB = { GetModule = function(_, name) return name == "Events" and BBEvents end }
local ABEvent = { Embed = function(_, obj) obj.RegisterMessage = function(_, msg, fn) ADI_MSG[msg] = fn end end }
local AceAddon = { GetAddon = function(_, name) return (name == "AdiBags" and Adi) or (name == "BetterBags" and BB) or nil end }
-- Baganator's skin API: listeners get every item button as Baganator makes it ({ regionType, region }).
BAGANATOR_LISTENERS, BAGANATOR_FRAMES = {}, {}
Baganator = { API = { Skins = {
  RegisterListener = function(fn) BAGANATOR_LISTENERS[#BAGANATOR_LISTENERS + 1] = fn end,
  GetAllFrames = function() return BAGANATOR_FRAMES end,
} } }
Bagnon = { Item = { Update = function() end } }
LibStub = function(name) return (name == "AceAddon-3.0" and AceAddon) or (name == "ABEvent-1.0" and ABEvent) or nil end
-- An older build's per-character Mail auto-mark on a reagent (seen in game on Light Feathers).
StandingOrdersCustodianCharDB = { items = { [17030] = 1.5 }, autoMarked = { [17030] = 1.5 } }
-- 1.0.0 auto-marked white fishing poles Junk for all characters.
StandingOrdersCustodianDB = { items = { [6256] = 1 }, autoMarked = { [6256] = 1 }, autoSeen = { [6256] = true } }
FIRE("ADDON_LOADED", "StandingOrders_Custodian")
FIRE("PLAYER_LOGIN")
local KS = StandingOrdersCustodian
local L = KS.LEVELS
CHECK("1.0.0's Junk auto-mark on a fishing pole comes off at login", KS.GetLevel(6256) == L.NORMAL and next(StandingOrdersCustodianDB.autoMarked) == nil, KS.GetLevel(6256))
CHECK("a per-character auto-mark on a reagent comes off at login", KS.GetLevel(17030) == L.NORMAL and next(StandingOrdersCustodianCharDB.autoMarked) == nil, KS.GetLevel(17030))
CHECK("Custodian global and levels", KS and L and L.MAIL == 1.5 and L.ONME == 5)
CHECK("the old global still works for Vendor, Mail and the config addon", StandingOrdersQuartermaster == KS)
CHECK("/soc is the command and /soq is gone", SlashCmdList.SOC ~= nil and SLASH_SOC1 == "/soc" and SlashCmdList.SOQ == nil)
CHECK("/custodian is the backup command", SLASH_SOC2 == "/custodian")
CHECK("slash command: /soc only (the old /faves is gone)", SLASH_SOC1 == "/soc" and SLASH_SOQ2 == nil)
do -- the bare command and help (wow-mod-dev ui.md 6)
  local opened, open = false, KS.OpenSettings
  KS.OpenSettings = function() opened = true end
  CHAT = {}
  CALL("/soc", SlashCmdList.SOC, "")
  CHECK("/soc alone opens the settings, no command list", opened and not CHAT_HAS("Commands ("))
  KS.OpenSettings = open
  CHAT = {}
  CALL("/soc help", SlashCmdList.SOC, "help")
  CHECK("/soc help lists the commands", CHAT_HAS("Commands ("))
  CHAT = {}
  CALL("/soc ?", SlashCmdList.SOC, "?")
  CHECK("/soc ? does too", CHAT_HAS("Commands ("))
  CHAT = {}
  CALL("/soc frobnicate", SlashCmdList.SOC, "frobnicate")
  CHECK("an unknown word prints one line pointing to help", #CHAT == 1 and CHAT_HAS("Unknown command") and CHAT_HAS("/soc help"), CHAT[1])
end
CHECK("auto-mark settings default on", KS.GetAuto("grayJunk") and KS.GetAuto("matsMail") and KS.GetAuto("keepReceived"))

-- Auto-marks on what's in the bags at login
KS.SetLevel(6948, L.ONME, nil, { quiet = true })
STUB_BAGS[0] = { 6948, 4865, 25, 2589, 2770, 10940, 2320, 4540, 17030, 15210, 6256, 2901 }
RUN_TIMERS()
CALL("bag refresh with an empty slot", function() FIRE("BAG_UPDATE_DELAYED"); RUN_TIMERS() end)
CHECK("bag buttons after the empty slot still get hooked", rawget(bagButtons[3], "__h_PreClick") ~= nil)
CHECK("gray becomes Junk", KS.GetLevel(4865) == L.JUNK, KS.GetLevel(4865))
CHECK("white weapon becomes Junk", KS.GetLevel(25) == L.JUNK, KS.GetLevel(25))
CHECK("a fishing pole (a white weapon, but a profession tool) is left alone", KS.GetLevel(6256) == L.NORMAL, KS.GetLevel(6256))
CHECK("a mining pick (a profession tool by ID) is left alone", KS.GetLevel(2901) == L.NORMAL, KS.GetLevel(2901))
CHECK("profession tools: by ID and by the Fishing Pole subclass", KS.IsProfessionTool(2901) and KS.IsProfessionTool(6256) and not KS.IsProfessionTool(25))
CHECK("Hearthstone keeps its own mark", KS.GetLevel(6948) == L.ONME, KS.GetLevel(6948))
CHECK("BoE green becomes Mail (all characters)", KS.GetLevel(15210) == L.MAIL and KS.GetItemScope(15210) == "account")
CHECK("enchanting material left alone", KS.GetLevel(10940) == L.NORMAL, KS.GetLevel(10940))
CHECK("vendor thread left alone", KS.GetLevel(2320) == L.NORMAL, KS.GetLevel(2320))
CHECK("food left alone", KS.GetLevel(4540) == L.NORMAL, KS.GetLevel(4540))
CHECK("Ankh left alone", KS.GetLevel(17030) == L.NORMAL, KS.GetLevel(17030))
CHECK("cloth waits for the Tailoring recipes", KS.GetLevel(2589) == L.NORMAL, KS.GetLevel(2589))
CHECK("ore (no profession of ours) becomes Mail here", KS.GetLevel(2770) == L.MAIL and KS.GetItemScope(2770) == "char")

-- Opening the Tailoring window: cloth is used, so it stays; silk isn't in a known recipe yet
STUB_RECIPES = { name = "Tailoring", recipes = { { reagents = { 2589, 2320 } } } }
FIRE("TRADE_SKILL_SHOW")
RUN_TIMERS()
STUB_BAGS[1] = { 4306 }
FIRE("BAG_UPDATE_DELAYED")
RUN_TIMERS()
CHECK("cloth used by a known recipe stays unmarked", KS.GetLevel(2589) == L.NORMAL, KS.GetLevel(2589))
CHECK("silk (no known recipe) becomes Mail here", KS.GetLevel(4306) == L.MAIL, KS.GetLevel(4306))
STUB_RECIPES = { name = "Tailoring", recipes = { { reagents = { 2589 } }, { reagents = { 4306 } } } }
FIRE("TRADE_SKILL_UPDATE")
RUN_TIMERS()
CHECK("learning a silk recipe takes silk's Mail mark off", KS.GetLevel(4306) == L.NORMAL, KS.GetLevel(4306))

-- An item mailed by a player is kept on this character
STUB_INBOX[1] = { sender = "Aldren", canReply = true, items = { 9999 } }
CALL("take mail", TakeInboxItem, 1, 1)
STUB_BAGS[1][2] = 9999
FIRE("BAG_UPDATE_DELAYED")
RUN_TIMERS()
CHECK("BoE mailed by a player isn't auto-marked", KS.GetLevel(9999) == L.NORMAL, KS.GetLevel(9999))

-- Personal items: a manual mark on food goes to this character only
KS.SetLevel(4540, L.LOCK, nil, { quiet = true })
CHECK("mark on food is per character", KS.GetItemScope(4540) == "char", KS.GetItemScope(4540))

-- Bank guard: an Always on me item put in the bank comes back
FIRE("BANKFRAME_OPENED")
STUB_BAGS[6] = { 6948 }
STUB_BAGS[0][1] = nil
FIRE("PLAYERBANKSLOTS_CHANGED")
RUN_TIMERS()
local inBags = false
for bag = 0, 4 do for _, id in pairs(STUB_BAGS[bag] or {}) do if id == 6948 then inBags = true end end end
CHECK("Always on me item moved back out of the bank", inBags and not STUB_BAGS[6][1])
FIRE("BANKFRAME_CLOSED")

-- Custodian's own messages (auto-marks, items moved back...): the log only, unless chat is turned on
local function logHas(text)
  for _, line in ipairs(StandingOrdersCustodianDB.log or {}) do if line:find(text, 1, true) then return true end end
  return false
end
CHECK("chat logging is off by default in a release build, and nothing is saved", KS.ChatLevel() == "off" and KS.GetChat() == false and StandingOrdersCustodianDB.chatLog == nil and StandingOrdersCustodianDB.chat == nil)
CHECK("auto-mark and moved-back messages stay out of chat by default", not CHAT_HAS("Marked as") and not CHAT_HAS("back to your bags"))
CHECK("...and are kept in the log", logHas("Marked as") and logHas("back to your bags"))
CALL("/soc chat on", SlashCmdList.SOC, "chat on")
CHECK("/soc chat on turns them on", KS.GetChat() == true)
STUB_ITEMDB[4877] = { name = "Test Gray Bone", quality = 0, sellPrice = 3, classID = 15, subclassID = 0 }
STUB_BAGS[3] = { 4877 }
FIRE("BAG_UPDATE_DELAYED")
RUN_TIMERS()
CHECK("with chat on, an auto-mark shows in chat", CHAT_HAS("Marked as") and KS.GetLevel(4877) == L.JUNK)
CALL("/soc chat off", SlashCmdList.SOC, "chat off")
STUB_BAGS[3] = nil
CHECK("/soc chat off turns them off", KS.GetChat() == false)
-- Chat logging levels (wow-mod-dev 1.13.0, ui.md 5): off, basic, verbose; off by default on every build.
local getMeta = C_AddOns.GetAddOnMetadata
StandingOrdersCustodianDB.chatLog = nil
C_AddOns.GetAddOnMetadata = function(_, key) return key == "Version" and "candidate/v1.1.0-9-g5cf6270" or nil end
CHECK("a dev build (git describe) defaults to off too", KS.IsDevBuild() and KS.ChatLevel() == "off" and StandingOrdersCustodianDB.chatLog == nil)
local up = {}
KS.MigrateChat(up, false)
CHECK("upgrade: a dev install with no saved choice gets basic saved, once", up.chatLog == "basic" and up.chatOffDefault == true)
up.chatLog = nil
KS.MigrateChat(up, false)
CHECK("...and not again (the flag stops it)", up.chatLog == nil)
local fresh = {}
KS.MigrateChat(fresh, true)
CHECK("a fresh dev install starts at off", fresh.chatLog == nil and fresh.chatOffDefault == true)
local keep = { chatLog = "verbose" }
KS.MigrateChat(keep, false)
CHECK("a saved verbose stays after the update", keep.chatLog == "verbose")
CHECK("a dev build's settings offer Verbose", #KS.ChatLevels() == 3)
C_AddOns.GetAddOnMetadata = function(_, key) return key == "Version" and "@project-version@" or nil end
CHECK("an unfilled packager token counts as a dev build", KS.IsDevBuild())
CHECK("a bare hash (no tag yet) counts as a dev build", KS.IsDevVersion("5cf6270") and KS.IsDevVersion("5CF6270"))
CHECK("an install exactly at a candidate tag counts as a dev build", KS.IsDevVersion("candidate/v1.2.0"))
CHECK("a dirty tree and dev count as dev builds", KS.IsDevVersion("v1.1.0-dirty") and KS.IsDevVersion("dev"))
CHECK("a release tag doesn't", not KS.IsDevVersion("v1.1.0") and not KS.IsDevVersion("1.1.0"))
C_AddOns.GetAddOnMetadata = function(_, key) if key == "X-Dev-Build" then return "v1.1.0-12-g1d9d2a0" end return key == "Version" and "v1.1.0" or nil end
CHECK("an ## X-Dev-Build line stamped by the install script makes it a dev build", KS.IsDevBuild())
C_AddOns.GetAddOnMetadata = getMeta
CHECK("a release build offers Off and Basic only", not KS.IsDevBuild() and #KS.ChatLevels() == 2)
CHAT = {}
CALL("/soc log basic", SlashCmdList.SOC, "log basic")
CHECK("/soc log basic saves the choice and says so", StandingOrdersCustodianDB.chatLog == "basic" and CHAT_HAS("Chat logging: Basic"), CHAT[1])
CHAT = {}
KS.Notify("routine line")
CHECK("at basic, routine lines show in chat", CHAT_HAS("routine line"))
CALL("/soc log off", SlashCmdList.SOC, "log off")
CHAT = {}
KS.Notify("quiet line")
CHECK("at off, routine lines stay in the log only", not CHAT_HAS("quiet line") and logHas("quiet line"))
CALL("/soc debug", SlashCmdList.SOC, "debug")
CHECK("/soc debug switches verbose on", KS.ChatLevel() == "verbose" and KS.ChatAllows("basic"))
CALL("/soc debug", SlashCmdList.SOC, "debug")
CHECK("...and off again, back to the level you had (off)", KS.ChatLevel() == "off")
CALL("/soc log basic", SlashCmdList.SOC, "log basic")
CALL("/soc debug", SlashCmdList.SOC, "debug")
CALL("/soc debug", SlashCmdList.SOC, "debug")
CHECK("...from basic, /soc debug twice goes back to basic", StandingOrdersCustodianDB.chatLog == "basic")
CALL("/soc log off", SlashCmdList.SOC, "log off")
StandingOrdersCustodianDB.chatLog = nil
CHAT = {}
CALL("/soc log", SlashCmdList.SOC, "log")
CHECK("/soc log alone names the level, then the log", CHAT_HAS("Chat logging: Off"), CHAT[1])
CHAT = {}
CALL("/soc log loud", SlashCmdList.SOC, "log loud")
CHECK("an unknown level isn't saved", StandingOrdersCustodianDB.chatLog == nil)
local mig = { chat = true }
KS.MigrateChat(mig)
CHECK("1.1.0's chat on carries over as basic", mig.chatLog == "basic" and mig.chat == nil)
mig = { chat = false, debug = true }
KS.MigrateChat(mig)
CHECK("an old debug switch carries over as verbose; chat off isn't saved", mig.chatLog == "verbose" and mig.chat == nil and mig.debug == nil)
mig = { chat = false }
KS.MigrateChat(mig)
CHECK("1.1.0's default (chat off) isn't saved as a choice", mig.chatLog == nil)

-- Soulbound gear this character can't use (off by default): Junk on this character only; enchanters keep green+
CHECK("unusable soulbound gear: the rule is off by default", KS.GetAuto("unusableJunk") == false)
STUB_CLASS, STUB_LEVEL = "WARRIOR", 20
STUB_ITEMDB[7100] = { name = "Test Plate Helm", quality = 2, sellPrice = 300, classID = 4, subclassID = 4, equipLoc = "INVTYPE_HEAD", minLevel = 40 }
STUB_ITEMDB[7101] = { name = "Test Cloth Robe", quality = 2, sellPrice = 300, classID = 4, subclassID = 1, equipLoc = "INVTYPE_CHEST" }
STUB_ITEMDB[7102] = { name = "Test Wand", quality = 2, sellPrice = 300, classID = 2, subclassID = 19, equipLoc = "INVTYPE_RANGEDRIGHT" }
STUB_ITEMDB[7104] = { name = "Test Mail Belt", quality = 2, sellPrice = 300, classID = 4, subclassID = 3, equipLoc = "INVTYPE_WAIST", minLevel = 22 }
STUB_ITEMDB[7105] = { name = "Test Shield", quality = 2, sellPrice = 300, classID = 4, subclassID = 6, equipLoc = "INVTYPE_SHIELD" }
for _, id in ipairs({ 7100, 7101, 7102, 7104, 7105 }) do STUB_BOUND[id] = true end
STUB_BAGS[3] = { 7100, 7101, 7102, 7104 }
FIRE("BAG_UPDATE_DELAYED")
RUN_TIMERS()
CHECK("rule off: soulbound gear stays unmarked", KS.GetLevel(7100) == L.NORMAL and KS.GetLevel(7102) == L.NORMAL)
CALL("turn the unusable-gear rule on", KS.SetAuto, "unusableJunk", true)
RUN_TIMERS()
CHECK("a Warrior at 20: plate from 40 becomes Junk, this character only", KS.GetLevel(7100) == L.JUNK and KS.GetItemScope(7100) == "char", KS.GetLevel(7100))
CHECK("a Warrior: a wand (can't train wands) becomes Junk, this character only", KS.GetLevel(7102) == L.JUNK and KS.GetItemScope(7102) == "char", KS.GetLevel(7102))
CHECK("cloth (everyone can wear it) stays", KS.GetLevel(7101) == L.NORMAL, KS.GetLevel(7101))
CHECK("mail usable within 5 levels stays", KS.GetLevel(7104) == L.NORMAL, KS.GetLevel(7104))
STUB_ITEMDB[7106] = { name = "Test Plate Boots", quality = 2, sellPrice = 300, classID = 4, subclassID = 4, equipLoc = "INVTYPE_FEET", minLevel = 40, bindType = 2 }
STUB_BOUND[7106], STUB_BAGS[3][6] = true, 7106
FIRE("BAG_UPDATE_DELAYED")
RUN_TIMERS()
CHECK("a BoE item that's soulbound isn't made Junk (its copy is yours)", KS.GetLevel(7106) == L.NORMAL, KS.GetLevel(7106))
STUB_CLASS = "MAGE"
STUB_PROFESSIONS = { { "Tailoring", 197 }, { "Enchanting", 333 } }
STUB_BAGS[3][5] = 7105
FIRE("BAG_UPDATE_DELAYED")
RUN_TIMERS()
CHECK("an enchanter's unusable green (a Mage's shield) stays, to disenchant", KS.GetLevel(7105) == L.NORMAL, KS.GetLevel(7105))
STUB_PROFESSIONS = { { "Tailoring", 197 } }
CHECK("Shaman at 37: Mail (from 40) is soon", KS.UnusableReason(4, 3, 40, "SHAMAN", 37) == nil)
CHECK("Shaman at 20: Mail (from 40) is later", KS.UnusableReason(4, 3, 1, "SHAMAN", 20) == "later")
CHECK("Mage: shields never", KS.UnusableReason(4, 6, 1, "MAGE", 60) == "never")
CHECK("Rogue: cloth is fine", KS.UnusableReason(4, 1, 1, "ROGUE", 10) == nil)
CHECK("Priest: daggers are fine", KS.UnusableReason(2, 15, 1, "PRIEST", 10) == nil)
CHECK("Paladin: wands never", KS.UnusableReason(2, 19, 1, "PALADIN", 10) == "never")
CHECK("Warrior: polearms can be trained", KS.UnusableReason(2, 6, 1, "WARRIOR", 10) == nil)
CHECK("Druid: an idol is fine, a totem never", KS.UnusableReason(4, 8, 1, "DRUID", 30) == nil and KS.UnusableReason(4, 9, 1, "DRUID", 30) == "never")
CHECK("rings and trinkets (Miscellaneous): everyone", KS.UnusableReason(4, 0, 1, "MAGE", 1) == nil)
CHECK("an unknown class is never guessed", KS.UnusableReason(4, 4, 1, "DEATHKNIGHT", 60) == nil)
CHECK("any class: a level 50 item at level 30 is later", KS.UnusableReason(4, 1, 50, "PRIEST", 30) == "later")
STUB_CLASS, STUB_LEVEL = "WARRIOR", 60
STUB_BAGS[3] = nil
KS.SetAuto("unusableJunk", false)

-- Slash commands
for _, cmd in ipairs({ "help", "list", "status", "settings", "scope char", "scope account", "log 5", "debug", "debug", "intro" }) do
  CALL("/soc " .. cmd, SlashCmdList.SOC, cmd)
end
CALL("/soc lock <item>", SlashCmdList.SOC, "lock " .. STUB_LINK(25))
CHECK("/soc lock sets Locked", KS.GetLevel(25) == L.LOCK, KS.GetLevel(25))
CALL("/soc mail <id> char", SlashCmdList.SOC, "mail 25 char")
CHECK("/soc mail ... char marks this character", KS.GetLevel(25) == L.MAIL and KS.GetItemScope(25) == "char")

-- Self-test and Mechanic (with a stand-in MechanicLib)
local registered
LibStub = function(name) if name == "MechanicLib-1.0" then return {
  Register = function(_, addon, caps) registered = { addon = addon, caps = caps } end,
  Log = function() end, Categories = { CORE = "[Core]" },
} end end
FIRE("PLAYER_LOGIN") -- registers again now that MechanicLib is here (hooks are idempotent enough for a stub)
RUN_TIMERS()
CHECK("registered with Mechanic", registered and registered.addon == "StandingOrders_Custodian" and registered.caps.tests ~= nil)
if registered then
  CHECK("self-test ran when Mechanic registered", StandingOrdersCustodianDB.selfTest ~= nil)
  local passed, total = registered.caps.tests.runAll()
  CHECK("Mechanic runAll returns passed, total", type(passed) == "number" and total and passed == total, tostring(passed) .. "/" .. tostring(total))
  CHECK("Mechanic getResult runs the test", registered.caps.tests.getResult("levels").passed == true)
  CHECK("Mechanic debug setting", registered.caps.settings and registered.caps.settings.debug.get() ~= nil)
  local all = registered.caps.tests.getAll()
  CHECK("Mechanic sees the tests", #all >= 5, #all)
  for _, t in ipairs(all) do
    local r = registered.caps.tests.getResult(t.id)
    CHECK("self-test " .. t.id .. " passes (" .. tostring(r and r.message) .. ")", r and r.passed)
  end
end
CALL("/soc selftest", SlashCmdList.SOC, "selftest")
CHECK("self-test saved", StandingOrdersCustodianDB.selfTest and StandingOrdersCustodianDB.selfTest.passed == true)

-- ArkInventory: Alt+Click on a live bag button marks the item in that slot; offline views and buttons
-- whose item doesn't match the slot are left alone.
local function arkButton(loc, bag, slot, itemID)
  local b = button(bag, slot)
  b.GetBagID = nil
  b.ARK_Data = { loc_id = loc, bag_id = 1, blizzard_id = bag, slot_id = slot }
  b.__item = { h = STUB_LINK(itemID) }
  b.IsVisible = function() return true end
  return b
end
-- One Alt+Left-click up from Normal: Confirm while it's on, Locked while it's held back from the release.
local STEP_UP = KS.CONFIRM_ENABLED and L.CONFIRM or L.LOCK
STUB_BAGS[0][3] = 25
KS.SetLevel(25, L.NORMAL, nil, { quiet = true, scope = "account" })
local ark = arkButton(1, 0, 3, 25)
CALL("Ark ItemFrameUpdated", ArkInventory.API.ItemFrameUpdated, ark, 1, 1, 3)
CHECK("Ark bag button hooked", ark.__h_PreClick ~= nil)
STUB_ALT = true
CALL("Alt+Left-click in Ark bags", ark.__h_PreClick, ark, "LeftButton")
CHECK("Alt+Click in Ark raised the level", KS.GetLevel(25) == STEP_UP, KS.GetLevel(25))
local offline = arkButton(3, 0, 3, 25)
CALL("Ark offline bank button", ArkInventory.API.ItemFrameUpdated, offline, 3, 1, 3)
CALL("Alt+Left-click an offline view", offline.__h_PreClick, offline, "LeftButton")
CHECK("offline view leaves the item alone", KS.GetLevel(25) == STEP_UP, KS.GetLevel(25))
local stale = arkButton(1, 0, 3, 4865)
CALL("Ark button showing another item", ArkInventory.API.ItemFrameUpdated, stale, 1, 1, 3)
CALL("Alt+Left-click a mismatched button", stale.__h_PreClick, stale, "LeftButton")
CHECK("mismatched button leaves both items alone", KS.GetLevel(25) == STEP_UP and KS.GetLevel(4865) == L.JUNK)
STUB_ALT = false

if KS.CONFIRM_ENABLED then
  -- Confirm (temp hold): the action is stopped, a window offers to allow it once; the pass lasts until
  -- the trade closes, and a disenchant pass is used up by one try.
  KS.SetLevel(2770, L.CONFIRM, nil, { quiet = true, scope = "account" })
  STUB_POPUP = nil
  STUB_TRADE_PLAYER[1] = 2770
  FIRE("TRADE_PLAYER_ITEM_CHANGED", 1)
  CHECK("held item taken back out of the trade", STUB_TRADE_PLAYER[1] == nil)
  CHECK("the hold window asks", STUB_POPUP and STUB_POPUP.which == "SOC_CONFIRM" and STUB_POPUP.a2 == "traded")
  CALL("Allow once", StaticPopupDialogs.SOC_CONFIRM and StaticPopupDialogs.SOC_CONFIRM.OnAccept, nil, STUB_POPUP and STUB_POPUP.data)
  STUB_TRADE_PLAYER[1] = 2770
  FIRE("TRADE_PLAYER_ITEM_CHANGED", 1)
  FIRE("TRADE_PLAYER_ITEM_CHANGED", 1)
  CHECK("allowed item stays in the trade", STUB_TRADE_PLAYER[1] == 2770)
  FIRE("TRADE_CLOSED")
  FIRE("TRADE_PLAYER_ITEM_CHANGED", 1)
  CHECK("the pass ends when the trade closes", STUB_TRADE_PLAYER[1] == nil)
  STUB_POPUP = nil
  CHECK("disenchant stopped without a pass", KS.Guard(2770, nil, "disenchant") == true)
  CALL("Allow once (disenchant)", StaticPopupDialogs.SOC_CONFIRM.OnAccept, nil, STUB_POPUP.data)
  CHECK("blocker steps aside for the pass", KS.HasPass(2770))
  CHECK("one disenchant allowed", KS.Guard(2770, nil, "disenchant") == false)
  CHECK("the pass is used up", KS.Guard(2770, nil, "disenchant") == true)
else
  -- Confirm is held back from the first release: a saved Confirm protects as Locked, nothing offers it.
  KS.SetLevel(2770, L.NORMAL, nil, { quiet = true, scope = "account" })
  StandingOrdersCustodianDB.items[2770] = L.CONFIRM
  CHECK("a saved Confirm mark counts as Locked", KS.GetLevel(2770) == L.LOCK, KS.GetLevel(2770))
  STUB_POPUP = nil
  CHECK("...and is stopped with no hold window", KS.Guard(2770, nil, "sell") == true and STUB_POPUP == nil)
  CHAT = {}
  CALL("/soc confirm <item>", SlashCmdList.SOC, "confirm 2770")
  CHECK("/soc confirm says it's coming later", CHAT_HAS("later version"), CHAT[1])
  KS.SetLevel(2770, L.CONFIRM, nil, { quiet = true, scope = "account" })
  CHECK("another addon asking for Confirm gets Locked", StandingOrdersCustodianDB.items[2770] == L.LOCK, StandingOrdersCustodianDB.items[2770])
  KS.SetLevel(2770, L.NORMAL, nil, { quiet = true, scope = "account" })
end
STUB_POPUP = nil
CHAT = {}
CHECK("Locked and above still just stop, no window", KS.Guard(6948, nil, "sell") == true and STUB_POPUP == nil)
CHECK("the guard error says how to sell it", CHAT_HAS("Lower it to Normal to sell it") and not CHAT_HAS("Unfavorite"), CHAT[1])
CHECK("the guard error shows on screen; its chat copy is off by default", CHAT_HAS("ERRFRAME ") and #CHAT == 1, #CHAT)

-- Equipment sets: items in a set are protected at the set's level (default Locked); marks underneath
-- stay as they are, and taking an item out of the set takes the protection away.
KS.SetLevel(9999, L.NORMAL, nil, { quiet = true, scope = "char" })
STUB_SETS[1] = { name = "Tank Gear", items = { [16] = 9999, [17] = 15210, [18] = 4306 }, ignored = { [18] = true } }
FIRE("EQUIPMENT_SETS_CHANGED")
CHECK("item in a set is Locked by default", KS.GetLevel(9999) == L.LOCK, KS.GetLevel(9999))
CHECK("a Mail mark under a set is outranked", KS.GetLevel(15210) == L.LOCK, KS.GetLevel(15210))
CHECK("ignored slot isn't protected", KS.GetLevel(4306) ~= L.LOCK, KS.GetLevel(4306))
CHECK("the set is named as the reason", KS.GetSetProtection(9999) == "Tank Gear")
CALL("/soc set Tank Gear onme", SlashCmdList.SOC, "set Tank Gear onme")
CHECK("per-set choice applies", KS.GetLevel(9999) == L.ONME, KS.GetLevel(9999))
if not KS.CONFIRM_ENABLED then
  CALL("/soc set Tank Gear confirm", SlashCmdList.SOC, "set Tank Gear confirm")
  CHECK("a set can't be put on Confirm while it's held back", KS.GetSetChoice(1) == L.ONME, KS.GetSetChoice(1))
end
CALL("/soc set Tank Gear off", SlashCmdList.SOC, "set Tank Gear off")
CHECK("set turned off: back to the item's own mark", KS.GetLevel(9999) == L.NORMAL and KS.GetLevel(15210) == L.MAIL)
CALL("/soc set Tank Gear default", SlashCmdList.SOC, "set Tank Gear default")
CALL("/soc sets onme", SlashCmdList.SOC, "sets onme")
CHECK("default for sets applies", KS.GetLevel(9999) == L.ONME, KS.GetLevel(9999))
CHAT = {}
KS.SetLevel(9999, L.JUNK)
local function LOG_HAS(text) for _, l in ipairs(StandingOrdersCustodianDB.log or {}) do if l:find(text, 1, true) then return true end end return false end
CHECK("lowering a set item explains it stays protected (in the log; chat is off)", LOG_HAS([[equipment set "Tank Gear"]]) and not CHAT_HAS([[equipment set "Tank Gear"]]) and KS.GetLevel(9999) == L.ONME)
CHAT = {}
CALL("/soc junk 9999 (a typed command)", SlashCmdList.SOC, "junk 9999")
CHECK("a typed command still answers in chat", CHAT_HAS("is now") and CHAT_HAS([[equipment set "Tank Gear"]]), CHAT[1])
STUB_SETS[1].items[16] = nil
FIRE("EQUIPMENT_SETS_CHANGED")
CHECK("taken out of the set: back to its own mark", KS.GetLevel(9999) == L.JUNK, KS.GetLevel(9999))
CALL("/soc sets", SlashCmdList.SOC, "sets")
CALL("/soc sets default lock", SlashCmdList.SOC, "sets default lock")
CHECK("default back to Locked", KS.GetSetDefault() == L.LOCK)
CALL("/soc set Nope lock", SlashCmdList.SOC, "set Nope lock")
-- The settings panel's equipment set rows: the default first, then each set; each picks its level from a dropdown.
local panel = SOCustodianSettings
CHECK("icon path is the addon's Icon.tga", KS.ICON == "Interface\\AddOns\\StandingOrders_Custodian\\Icon", KS.ICON)
CHECK("settings panel shows the icon", panel and panel.icon ~= nil)
if KS.CONFIRM_ENABLED then CHECK("hold window text shows the icon", StaticPopupDialogs.SOC_CONFIRM and StaticPopupDialogs.SOC_CONFIRM.text:find(KS.ICON, 1, true) ~= nil) end -- the hold window is only made for Confirm
CALL("intro", KS.ShowIntro, KS)
CHECK("intro shows the icon", SOCustodianIntro and SOCustodianIntro.icon ~= nil)
local introText = KS.IntroText()
local function before(a, b) local i, j = introText:find(a, 1, true), introText:find(b, 1, true); return i and j and i < j end
CHECK("intro: marks are for all characters comes first in Your marks", before("Your marks", "Marks are for all your characters") and before("Marks are for all your characters", "happy to lose"))
CHECK("intro: auto-marks are bullets under their own heading", before("Marked for you", "• Grays") and before("• Grays", "Protected against"))
CHECK("intro: still allowed says applying enchants", introText:find("Applying enchants, oils and scrolls", 1, true) ~= nil)
CHECK("intro: not yet supported bag addons", introText:find("Not yet supported bag addons", 1, true) ~= nil and not introText:find("doesn't know", 1, true))
CHECK("intro: lists every supported bag addon", before("Blizzard bags", "ArkInventory") and introText:find("ElvUI bags", 1, true) ~= nil)
CHECK("intro: one bag line per supported bag", SOCustodianIntro.bags and #SOCustodianIntro.bags == 8)
CHECK("intro: Bagnonium, with its old name Combuctor", introText:find("Bagnonium", 1, true) ~= nil and introText:find("(was Combuctor)", 1, true) ~= nil)
CHECK("intro: no \"(in use)\" words; a legend explains the colors", not introText:find("(in use)", 1, true) and introText:find("Green with a check: in use now", 1, true) ~= nil)
local introFrame = SOCustodianIntro
CHECK("the intro opens in its short view by default", introFrame.detailed == false and introFrame.toggle:GetText() == "Show details" and introFrame.shortPool[2]:IsShown() and introFrame.shortPool[2]:GetText():find("Alt+Left-click", 1, true) ~= nil, introFrame.toggle:GetText())
CHECK("the short view says where to see every mark", KS.IntroText("short"):find("/soc list", 1, true) ~= nil)
CALL("Show details", introFrame.toggle:GetScript("OnClick"), introFrame.toggle)
CHECK("Show details switches to the detailed view", introFrame.detailed == true and introFrame.toggle:GetText() == "Show less" and introFrame.fullPool[1]:IsShown() and not introFrame.shortPool[2]:IsShown() and introFrame.bags[1]:IsShown())
CHECK("the view choice is remembered", StandingOrdersCustodianDB.introDetails == true)
CALL("Show less", introFrame.toggle:GetScript("OnClick"), introFrame.toggle)
CHECK("Show less goes back to the short view", introFrame.detailed == false and not introFrame.fullPool[1]:IsShown() and not introFrame.bags[1]:IsShown())
KS.SetAltClick("menu")
CHECK("in menu mode the short view says Alt+Click opens a menu", KS.IntroText("short"):find("pick its mark from a menu", 1, true) ~= nil)
KS.SetAltClick("cycle")
CALL("settings panel OnShow", panel and rawget(panel, "__s_OnShow"), panel)
CHECK("settings: advanced options are hidden at first", not KS.GetShowAdvanced() and not panel.advanced:IsShown())
local advText = panel.advNote:GetText()
CHECK("settings: the simple page names the advanced options this 1.0.0 install has on", advText:find("advanced options are on", 1, true) ~= nil and advText:find("Protection dial", 1, true) ~= nil and advText:find("white gear becomes Junk", 1, true) ~= nil, advText)
CHECK("1.0.0's auto-mark choices are kept", KS.GetAuto("whiteJunk") and KS.GetAuto("boeMail") and not KS.GetAuto("unusableJunk"))
panel.advCheck:SetChecked(true)
CALL("tick Show advanced options", panel.advCheck:GetScript("OnClick"), panel.advCheck)
CHECK("settings: the advanced options show", KS.GetShowAdvanced() and panel.advanced:IsShown())
local rows = panel and panel.setRows or {}
CHECK("panel lists the default and each set", #rows == 2 and rows[2].label:GetText() == "Tank Gear", #rows)
if rows[2] then
  CHECK("set rows are dropdowns", rows[1].dropdown and rows[2].dropdown)
  local setMenu, defMenu = MENU_RADIOS(rows[2].button), MENU_RADIOS(rows[1].button)
  local n = KS.CONFIRM_ENABLED and 1 or 0 -- Confirm's extra entry
  CHECK("a set's menu: default, (Confirm,) Locked, Always on me, not protected", #setMenu == 4 + n and setMenu[1].text:find("default", 1, true) == 1, #setMenu)
  CHECK("the default's menu has no \"default\" choice", #defMenu == 3 + n, #defMenu)
  if not KS.CONFIRM_ENABLED then
    local any = false
    for _, r in ipairs(setMenu) do if r.text:find("Confirm", 1, true) then any = true end end
    CHECK("no menu offers Confirm while it's held back", not any)
  end
  CHECK("the set's current choice is checked", setMenu[1] and setMenu[1].selected() and not setMenu[2].selected())
  local second = KS.CONFIRM_ENABLED and L.CONFIRM or L.LOCK
  CALL("pick the second choice for the set", setMenu[2] and setMenu[2].pick)
  CHECK("picking it sets it", KS.GetSetChoice(1) == second and setMenu[2].selected(), KS.GetSetChoice(1))
  CALL("pick default for the set", setMenu[1] and setMenu[1].pick)
  CHECK("back to default", KS.GetSetChoice(1) == "default", KS.GetSetChoice(1))
  CALL("pick Always on me for the default", defMenu[2 + n] and defMenu[2 + n].pick)
  CHECK("default moved from Locked to Always on me", KS.GetSetDefault() == L.ONME, KS.GetSetDefault())
  KS.SetSetChoice(nil, L.LOCK)
end

-- Mark icons: 40% of the button's width, bottom left, 75% opaque by default; /soc icon and the panel change them.
local function style() return table.concat({ tostring(KS.GetIconStyle()), select(2, KS.GetIconStyle()), tostring(select(3, KS.GetIconStyle())) }, " ") end
CHECK("icon style defaults", style() == "40 BOTTOMLEFT 75", style())
local px, point, ix, iy, a = KS.IconLayout(40)
CHECK("icon layout on a 40px button", px == 16 and point == "BOTTOMLEFT" and ix == 1 and iy == 1 and a == 0.75, px)
CALL("/soc icon size 50", SlashCmdList.SOC, "icon size 50")
CALL("/soc icon position center", SlashCmdList.SOC, "icon position center")
CALL("/soc icon opacity 60", SlashCmdList.SOC, "icon opacity 60")
CHECK("/soc icon sets size, position and opacity", style() == "50 CENTER 60", style())
CALL("/soc icon size 3", SlashCmdList.SOC, "icon size 3")
CHECK("size can't go below 10%", style() == "10 CENTER 60", style())
CHAT = {}
CALL("/soc icon position middle", SlashCmdList.SOC, "icon position middle")
CHECK("an unknown position is refused and kept", style() == "10 CENTER 60" and CHAT_HAS("/soc icon"), style())
local st = panel and panel.iconStyle
CHECK("settings panel has the mark icon controls", st ~= nil and panel.iconSample ~= nil)
local ib = panel and panel.introButton
CHECK("intro button is wide enough for its label", ib and ib:GetWidth() >= ib:GetTextWidth() + 24, ib and ib:GetWidth())
CHECK("settings content scrolls inside the page", panel and panel.scroll ~= nil and panel.content ~= nil and type(panel.FitPanel) == "function")
CALL("settings panel fits its content", function() panel.FitPanel() end)
if st then
  CALL("panel: Size +", rawget(st.sizePlus, "__s_OnClick"), st.sizePlus)
  local posMenu = MENU_RADIOS(st.pos)
  CHECK("Position is a dropdown of the five positions", st.pos.isDropdown and #posMenu == 5 and posMenu[1].text == "Bottom left", #posMenu)
  CHECK("Position's menu checks the current one (Center)", posMenu[5] and posMenu[5].selected() and not posMenu[1].selected())
  CALL("panel: pick Bottom left", posMenu[1] and posMenu[1].pick)
  CALL("panel: Opacity -", rawget(st.alphaMinus, "__s_OnClick"), st.alphaMinus)
  CHECK("panel: Size +5, Center -> Bottom left, Opacity -5", style() == "15 BOTTOMLEFT 55", style())
end
CALL("/soc icon reset", SlashCmdList.SOC, "icon reset")
CHECK("/soc icon reset goes back to the defaults", style() == "40 BOTTOMLEFT 75", style())

-- Mark icon styles (Icons.lua): game icons (the default: the game's art, item icons cropped, a dark edge) or addon icons.
CHECK("icon style: game icons by default", KS.GetIconStyleName() == "game")
local styleMenu = st and MENU_RADIOS(st.style) or {}
CHECK("settings: the Style dropdown offers two styles", #styleMenu == 2 and styleMenu[1].text == "Game icons" and styleMenu[2].text == "Addon icons", #styleMenu)
local tex = STUB("Texture")
KS.MarkTexture(tex, L.MAIL)
CHECK("game icons: an item icon (the letter) is cropped", tex:GetTexture() == KS.ICONS[L.MAIL] and rawget(tex, "__coord")[1] == 0.08)
KS.MarkTexture(tex, L.JUNK)
CHECK("game icons: the coin isn't an item icon, so it isn't cropped", rawget(tex, "__coord")[1] == 0)
CHECK("game icons: the intro's icons are cropped too", KS.IconTag(L.MAIL):find(":5:59:5:59", 1, true) ~= nil, KS.IconTag(L.MAIL))
CALL("/soc icon style addon", SlashCmdList.SOC, "icon style addon")
KS.MarkTexture(tex, L.LOCK)
CHECK("addon icons: Locked is Media\\Locked", tex:GetTexture() == "Interface\\AddOns\\StandingOrders_Custodian\\Media\\Locked", tex:GetTexture())
CHECK("addon icons: the bags follow", bagButtons[1].favesIcon:GetTexture() == "Interface\\AddOns\\StandingOrders_Custodian\\Media\\OnMe", bagButtons[1].favesIcon:GetTexture())
CHAT = {}
CALL("/soc icon style shiny", SlashCmdList.SOC, "icon style shiny")
CHECK("an unknown style is refused and kept", KS.GetIconStyleName() == "addon" and CHAT_HAS("/soc icon style"), KS.GetIconStyleName())
CALL("/soc icon style trimmed", SlashCmdList.SOC, "icon style trimmed")
CHECK("the test builds' \"trimmed\" means game icons", KS.GetIconStyleName() == "game")
StandingOrdersCustodianDB.icon.style = "badges"
CHECK("a saved \"badges\" reads as addon icons", KS.GetIconStyleName() == "addon")
CALL("/soc icon compare", SlashCmdList.SOC, "icon compare")
local cmp = SOCustodianIconCompare
CHECK("the compare window shows five marks in two styles", cmp and cmp:IsShown() and #cmp.cells == 10, cmp and #cmp.cells)
CHECK("its cells show items from the bags", cmp.cells[1].item:GetTexture() ~= nil)
CALL("Use game icons", cmp.use[1]:GetScript("OnClick"), cmp.use[1])
CHECK("Use puts the style on", KS.GetIconStyleName() == "game" and StandingOrdersCustodianDB.icon.style == "game")
CALL("/soc icon style addon", SlashCmdList.SOC, "icon style addon")
CALL("/soc icon reset", SlashCmdList.SOC, "icon reset")
CHECK("/soc icon reset: the game's art again", KS.GetIconStyleName() == "game")

-- ElvUI bags, AdiBags and BetterBags: Alt+Click on a live bag button marks the item in that slot; a
-- closed bank's buttons (and a BetterBags button showing another item) are left alone.
for id = 7001, 7003 do STUB_ITEMDB[id] = { name = "Test Ring " .. id, quality = 1, sellPrice = 0, classID = 4, subclassID = 0 } end
STUB_BAGS[2] = { 7001, 7002, 7003 }
STUB_BAGS[-1] = { 7001 }
local function plain(fields)
  local b = button(0, 0)
  b.GetBagID, b.GetID = nil, nil
  for k, v in pairs(fields) do b[k] = v end
  return b
end
local function altClick(label, btn, id, want)
  STUB_ALT = true
  CALL("Alt+Left-click: " .. label, btn.__h_PreClick, btn, "LeftButton")
  STUB_ALT = false
  CHECK(label .. ": level is " .. tostring(want), KS.GetLevel(id) == want, KS.GetLevel(id))
end
local elv = plain({ BagID = 2, SlotID = 1 })
CALL("ElvUI UpdateSlot", ElvB.UpdateSlot, ElvB, { Bags = { [2] = { [1] = elv } } }, 2, 1)
altClick("ElvUI bags", elv, 7001, STEP_UP)
local elvBank = plain({ BagID = -1, SlotID = 1 })
CALL("ElvUI bank UpdateSlot", ElvB.UpdateSlot, ElvB, { isBank = true, Bags = { [-1] = { [1] = elvBank } } }, -1, 1)
altClick("ElvUI closed bank", elvBank, 7001, STEP_UP)
-- Vendor and mailbox highlights (Highlights.lua): red can't go, blue is marked for it; a tint only.
local function tintOf(level, place) local c = KS.HighlightColor(level, place); return c == nil and "none" or (c[3] > 0.5 and "blue" or "red") end
CHECK("at a vendor: Locked, Always on me and Disenchant red, Junk blue, Mail and Normal none", tintOf(L.LOCK, "vendor") == "red" and tintOf(L.ONME, "vendor") == "red" and tintOf(L.DISENCHANT, "vendor") == "red" and tintOf(L.JUNK, "vendor") == "blue" and tintOf(L.MAIL, "vendor") == "none" and tintOf(L.NORMAL, "vendor") == "none")
CHECK("at the mailbox: Locked and Always on me red, Mail blue, Disenchant and Junk none", tintOf(L.LOCK, "mail") == "red" and tintOf(L.ONME, "mail") == "red" and tintOf(L.MAIL, "mail") == "blue" and tintOf(L.DISENCHANT, "mail") == "none" and tintOf(L.JUNK, "mail") == "none")
local was7001 = KS.GetLevel(7001)
KS.SetLevel(7001, L.LOCK, nil, { quiet = true, scope = "account" })
CHECK("no tint away from a vendor or the mailbox", not KS.HighlightShown(elv))
FIRE("MERCHANT_SHOW")
CHECK("at a vendor, a Locked item is tinted", KS.HighlightPlace() == "vendor" and KS.HighlightShown(elv) ~= nil)
local tintTex = KS.HighlightShown(elv)
CHECK("...with a solid border around it", tintTex and #tintTex.edges == 4 and tintTex.edges[1]:IsShown())
KS.SetLevel(7001, L.NORMAL, nil, { quiet = true, scope = "account" })
CHECK("a Normal item isn't (the tint follows a mark change)", not KS.HighlightShown(elv))
CHECK("...and its border goes with it", tintTex and #tintTex.edges == 4 and not tintTex.edges[1]:IsShown())
KS.SetLevel(7001, L.JUNK, nil, { quiet = true, scope = "account" })
CHECK("a Junk item is tinted", KS.HighlightShown(elv) ~= nil)
CALL("/soc highlight off", SlashCmdList.SOC, "highlight off")
CHECK("/soc highlight off: no tints, and off is saved", not KS.HighlightShown(elv) and StandingOrdersCustodianDB.highlight == false)
CALL("/soc highlight on", SlashCmdList.SOC, "highlight on")
CHECK("/soc highlight on: tints again, nothing saved", KS.HighlightShown(elv) ~= nil and StandingOrdersCustodianDB.highlight == nil)
FIRE("MERCHANT_CLOSED")
CHECK("closing the vendor clears the tints", KS.HighlightPlace() == nil and not KS.HighlightShown(elv))
local hooks = {}
MerchantFrame = { shown = true, IsVisible = function(s) return s.shown end, HookScript = function(_, k, fn) hooks[k] = fn end }
KS.SetLevel(7001, L.LOCK, nil, { quiet = true, scope = "account" })
FIRE("MERCHANT_SHOW")
CHECK("with the vendor window up, the tint shows", KS.HighlightShown(elv) ~= nil)
MerchantFrame.shown = false
if hooks.OnHide then hooks.OnHide() end
CHECK("the vendor window gone without MERCHANT_CLOSED: no tint", KS.HighlightPlace() == nil and not KS.HighlightShown(elv))
FIRE("BAG_UPDATE_DELAYED")
CHECK("...and none after a bag update either", not KS.HighlightShown(elv))
FIRE("MERCHANT_CLOSED")
MerchantFrame = nil
KS.SetLevel(7001, L.JUNK, nil, { quiet = true, scope = "account" })
FIRE("MAIL_SHOW")
CHECK("at the mailbox a Junk item isn't tinted", KS.HighlightPlace() == "mail" and not KS.HighlightShown(elv))
KS.SetLevel(7001, L.MAIL, nil, { quiet = true, scope = "account" })
CHECK("...a Mail item is", KS.HighlightShown(elv) ~= nil)
FIRE("MAIL_CLOSED")
-- Items that move while the window is open: the tints follow in the same event, in a bag addon and in the default bags.
KS.SetLevel(7001, L.LOCK, nil, { quiet = true, scope = "account" })
for _, window in ipairs({ "MERCHANT", "MAIL" }) do
  local carried = STUB_BAGS[0][1]
  FIRE(window .. "_SHOW")
  STUB_BAGS[2][1], STUB_BAGS[0][1] = nil, nil
  FIRE("BAG_UPDATE_DELAYED")
  local off = not KS.HighlightShown(elv) and not KS.HighlightShown(bagButtons[1])
  STUB_BAGS[2][1], STUB_BAGS[0][1] = 7001, 7001
  FIRE("BAG_UPDATE_DELAYED")
  CHECK("Locked items moved (" .. window .. "): no tint where they were, a tint where they are", off and KS.HighlightShown(elv) and KS.HighlightShown(bagButtons[1]))
  STUB_BAGS[0][1] = carried
  FIRE(window .. "_CLOSED")
end
KS.SetLevel(7001, was7001, nil, { quiet = true, scope = "account" })
-- Forever closes the mailbox without MAIL_CLOSED, with the game's event for any window that closes and its kind.
do
  local HIDE, WINDOW = "PLAYER_INTERACTION_MANAGER_FRAME_HIDE", Enum.PlayerInteractionType
  FIRE("MAIL_SHOW")
  FIRE(HIDE, WINDOW.Merchant)
  CHECK("another window closing leaves the mailbox's tints", KS.TintPlace() == "mail")
  FIRE(HIDE, WINDOW.MailInfo)
  CHECK("the mailbox closing without MAIL_CLOSED ends them", KS.TintPlace() == nil)
  FIRE("MAIL_SHOW")
  FIRE("MERCHANT_SHOW")
  FIRE(HIDE, WINDOW.MailInfo)
  CHECK("...and leaves a vendor's, opened meanwhile", KS.TintPlace() == "vendor")
  FIRE("MERCHANT_CLOSED")
  -- A one-time pass for mailing (Confirm) lasts until the mailbox closes.
  KS.AskToAllow(2770, STUB_LINK(2770), "mail")
  StaticPopupDialogs.SOC_CONFIRM.OnAccept(nil, STUB_POPUP.data)
  local used = KS.UsePass(2770, "mail")
  FIRE(HIDE, WINDOW.Merchant)
  local kept = KS.HasPass(2770)
  FIRE(HIDE, WINDOW.MailInfo)
  CHECK("...a pass for mailing ends with the mailbox too", used and kept and not KS.HasPass(2770))
  STUB_POPUP = nil
end
-- At the mailbox with Posty's (or Postal's) Express on and hooked into the default bags' click, Alt+Left-click on a
-- default bag button is Express's (it attaches the item): no mark change. A bag addon's buttons (ElvUI here) stay
-- Custodian's: Express never sees those clicks (in game: ArkInventory, where Express attached nothing).
local express = { enabled = true, hooked = true, IsEnabled = function(self) return self.enabled end,
  IsHooked = function(self, name) return self.hooked and name == "ContainerFrameItemButton_OnModifiedClick" end }
PostyForever = { GetModule = function(_, name) return name == "Express" and express or nil end }
SendMailFrame = { IsVisible = function() return true end }
local blizz = bagButtons[1]
CHECK("mailbox: Posty's Express owns Alt+Left-click on the default bags", KS.MailAddonOwnsAltClick(blizz) == true)
CHECK("mailbox: not on a bag addon's buttons", KS.MailAddonOwnsAltClick(elv) == false)
local before = KS.GetLevel(7001)
altClick("ElvUI bags at the mailbox: Custodian still changes the mark", elv, 7001, KS.ClickStep(before, true))
KS.SetLevel(7001, before, nil, { quiet = true, scope = "account" })
express.hooked = false
CHECK("mailbox: Express not hooked into the bags' click (another client): Custodian keeps it", KS.MailAddonOwnsAltClick(blizz) == false)
express.hooked = true
express.enabled = false
CHECK("mailbox: Express off, Custodian keeps Alt+Click", KS.MailAddonOwnsAltClick(blizz) == false)
express.enabled = true
PostyForever, Postal = nil, PostyForever
CHECK("Postal (the global Postal) counts too", KS.MailAddonOwnsAltClick(blizz) == true)
SendMailFrame = { IsVisible = function() return false end }
CHECK("away from the Send Mail page, Custodian keeps Alt+Click", KS.MailAddonOwnsAltClick(blizz) == false)
Postal, SendMailFrame = nil, nil
CHECK("without Postal or Posty, Custodian keeps Alt+Click", KS.MailAddonOwnsAltClick(blizz) == false)
-- On Forever, AdiBags' secure overlay takes right-clicks; the item button's PreClick never sees them.
local adiOverlay = { HookScript = function(self, script, fn) self["__h_" .. script] = fn end }
local adi = plain({ bag = 2, slot = 2, IsBank = function() return false end, ForeverSecureUse = adiOverlay })
CALL("AdiBags_UpdateButton", ADI_MSG.AdiBags_UpdateButton, "AdiBags_UpdateButton", adi)
altClick("AdiBags", adi, 7002, STEP_UP)
CALL("AdiBags overlay: plain right-click", adiOverlay.__h_PreClick, adiOverlay, "RightButton")
CHECK("a plain right-click on the overlay leaves the level", KS.GetLevel(7002) == STEP_UP, KS.GetLevel(7002))
STUB_ALT = true
CALL("AdiBags overlay: Alt+Right-click", adiOverlay.__h_PreClick, adiOverlay, "RightButton")
STUB_ALT = false
CHECK("Alt+Right-click on AdiBags' overlay lowers the level", KS.GetLevel(7002) == L.NORMAL, KS.GetLevel(7002))
STUB_ALT = true
CALL("Alt+Left-click: AdiBags (back up)", adi.__h_PreClick, adi, "LeftButton")
STUB_ALT = false
local adiBank = plain({ bag = -1, slot = 1, IsBank = function() return true end })
CALL("AdiBags_UpdateButton (bank)", ADI_MSG.AdiBags_UpdateButton, "AdiBags_UpdateButton", adiBank)
altClick("AdiBags closed bank", adiBank, 7001, STEP_UP)
local function bbItem(bag, slot, id) return { button = plain({}), currentData = { bagid = bag, slotid = slot, itemInfo = { itemLink = STUB_LINK(id) } } } end
local bb = bbItem(2, 3, 7003)
CALL("BetterBags item/Updated", BB_MSG["item/Updated"], {}, bb, {})
altClick("BetterBags", bb.button, 7003, STEP_UP)
local bbStale = bbItem(2, 3, 7001)
CALL("BetterBags item/Updated (stale)", BB_MSG["item/Updated"], {}, bbStale, {})
altClick("BetterBags showing another item", bbStale.button, 7003, STEP_UP)
local function parentWithID(id) return { GetID = function() return id end } end
local bag8r = plain({ BGR = { itemLocation = {}, itemID = 7001 }, GetParent = function() return parentWithID(2) end, GetID = function() return 1 end })
bag8r.SetItemDetails = BaganatorClassicLiveContainerItemButtonMixin.SetItemDetails -- Mixin() copies it onto the button
CHECK("Baganator's mixin is frozen (hooking it fails)", not pcall(hooksecurefunc, BaganatorClassicLiveContainerItemButtonMixin, "SetItemDetails", function() end))
CHECK("Custodian listens to Baganator's skin API", #BAGANATOR_LISTENERS == 1, #BAGANATOR_LISTENERS)
for _, fn in ipairs(BAGANATOR_LISTENERS) do CALL("Baganator hands over a button", fn, { regionType = "ItemButton", region = bag8r }) end
CALL("Baganator SetItemDetails", bag8r.SetItemDetails, bag8r, {})
altClick("Baganator", bag8r, 7001, KS.CONFIRM_ENABLED and L.LOCK or L.ONME) -- a second step up
local bagnon = plain({ GetBag = function() return 2 end, GetID = function() return 2 end, IsCached = function() return false end })
CALL("Bagnon Item:Update", Bagnon.Item.Update, bagnon)
altClick("Bagnon", bagnon, 7002, KS.CONFIRM_ENABLED and L.LOCK or L.ONME)
local cached = plain({ GetBag = function() return 2 end, GetID = function() return 3 end, IsCached = function() return true end })
CALL("Bagnon Item:Update (cached)", Bagnon.Item.Update, cached)
altClick("Bagnon cached view", cached, 7003, STEP_UP)

-- The Alt+Click sequence (Clicks.lua). This saved data is from 1.0.0 (no sequence yet), so it kept 1.0.0's clicks,
-- the Protection dial (the steps up above), and is offered the Quick loop once, after the intro.
CHECK("an install from 1.0.0 keeps the Protection dial", KS.ClickPreset() == "dial", KS.ClickPreset())
CHECK("test builds' wrap-around switch is gone", StandingOrdersCustodianDB.wrap == nil)
CHECK("the Quick loop offer waits for the intro to close", StandingOrdersCustodianDB.clickOffer == true and rawget(SOCustodianIntro, "__h_OnHide") ~= nil)
altClick("dial: Alt+Left-click on Always on me stops there", elv, 7001, L.ONME)
STUB_POPUP = nil
CALL("the intro closes", function() SOCustodianIntro:Hide(); rawget(SOCustodianIntro, "__h_OnHide")() end)
RUN_TIMERS()
CHECK("then the Quick loop is offered", STUB_POPUP and STUB_POPUP.which == "SOC_CLICK_OFFER" and StandingOrdersCustodianDB.clickOffer == nil)
CHECK("the offer explains the Quick loop", StaticPopupDialogs.SOC_CLICK_OFFER.text:find("Junk, then Locked, then Mail, then no mark again", 1, true) ~= nil)
STUB_POPUP = nil
CALL("offer again", KS.OfferQuickLoop)
CHECK("it's offered only once", STUB_POPUP == nil)
CALL("Switch", StaticPopupDialogs.SOC_CLICK_OFFER.OnAccept)
CHECK("Switch: the Quick loop", KS.ClickPreset() == "loop", KS.ClickPreset())
-- Quick loop: Junk, Locked, Mail, no mark; Always on me steps on like Locked; Alt+Right-click takes the mark off.
altClick("loop: Always on me goes on to Mail", elv, 7001, L.MAIL)
altClick("loop: Mail goes on to no mark", elv, 7001, L.NORMAL)
altClick("loop: no mark becomes Junk", elv, 7001, L.JUNK)
altClick("loop: Junk becomes Locked", elv, 7001, L.LOCK)
altClick("loop: Locked becomes Mail", elv, 7001, L.MAIL)
STUB_ALT = true
CALL("loop: Alt+Right-click", elv.__h_PreClick, elv, "RightButton")
STUB_ALT = false
CHECK("loop: Alt+Right-click takes the mark off", KS.GetLevel(7001) == L.NORMAL, KS.GetLevel(7001))
CHECK("loop: its words", KS.ClickText():find("then no mark again", 1, true) ~= nil and KS.ClickText():find("takes its mark off", 1, true) ~= nil, KS.ClickText())
-- Warnings: only when one click can take Locked or Always on me straight to Junk while Vendor sells Junk by itself.
StandingOrdersVendorDB = { autopilot = "junk" }
CHECK("the Quick loop has no risky step, so no warning", #KS.RiskySteps() == 0 and KS.WrapWarning() == nil)
CALL("/soc click dial", SlashCmdList.SOC, "click dial")
CHECK("the Protection dial has no risky step either", KS.ClickPreset() == "dial" and KS.WrapWarning() == nil)
CALL("/soc click ends loop", SlashCmdList.SOC, "click ends loop")
local warning = KS.WrapWarning()
CHECK("a dial whose ends loop is Custom, and warns", KS.ClickPreset() == "custom" and warning and warning:find("Standing Orders: Vendor", 1, true) ~= nil and warning:find("Always on me", 1, true) ~= nil, warning)
KS.SetLevel(7001, L.ONME, nil, { quiet = true, scope = "account" })
CHAT = {}
altClick("looping dial: Always on me wraps to Junk", elv, 7001, L.JUNK)
CHECK("that click says Vendor will sell it", CHAT_HAS("from Always on me to Junk"), CHAT[1])
CHAT = {}
CALL("login warning", KS.CheckWrapWarning)
CALL("login warning again", KS.CheckWrapWarning)
CHECK("the login warning shows once per combination", #CHAT == 1 and CHAT_HAS("Careful"), #CHAT)
StandingOrdersVendorDB = { autopilot = "off" }
CHECK("no warning while Vendor doesn't sell by itself", KS.WrapWarning() == nil)
StandingOrdersVendorDB = { autopilot = "junk" }
CALL("/soc click ends stop", SlashCmdList.SOC, "click ends stop")
CHECK("ends that stop: the Protection dial again", KS.ClickPreset() == "dial")
-- Your own order: Normal goes first when it's missing; an unknown mark is refused.
CALL("/soc click order lock junk", SlashCmdList.SOC, "click order lock junk")
local cfg = KS.GetClick()
CHECK("a custom order keeps Normal in it", KS.ClickPreset() == "custom" and #cfg.order == 3 and cfg.order[1] == L.NORMAL and cfg.order[2] == L.LOCK, #cfg.order)
CALL("/soc click right clear", SlashCmdList.SOC, "click right clear")
CHECK("custom: Alt+Right-click takes the mark off", KS.ClickStep(L.LOCK, false) == L.NORMAL)
CHAT = {}
CALL("/soc click order lock nonsense", SlashCmdList.SOC, "click order lock nonsense")
CHECK("an unknown mark is refused and the order kept", #KS.GetClick().order == 3 and CHAT_HAS("/soc click order"), #KS.GetClick().order)
StandingOrdersVendorDB = nil
CALL("/soc click loop", SlashCmdList.SOC, "click loop")
CHECK("/soc click loop: the Quick loop", KS.ClickPreset() == "loop")
local seqMenu = MENU_RADIOS(panel.clickChoice)
CHECK("settings: the sequence dropdown offers Quick loop and Protection dial", #seqMenu == 2 and seqMenu[1].text == "Quick loop" and seqMenu[1].selected(), #seqMenu)
CALL("settings: pick Protection dial", seqMenu[2] and seqMenu[2].pick)
CHECK("settings: Protection dial picked, and the note says so", KS.ClickPreset() == "dial" and panel.clickNote:GetText():find("protect it more", 1, true) ~= nil, panel.clickNote:GetText())
CALL("settings: pick Quick loop", seqMenu[1] and seqMenu[1].pick)
-- The sequence editor (advanced options): the marks in order, then those left out; Up and Down move, the box puts in.
local ed = panel.clickEditor
CHECK("editor: the Quick loop's marks in order, Disenchant and Always on me left out", ed.rows[1].level == L.NORMAL and ed.rows[2].level == L.JUNK and ed.rows[3].level == L.LOCK and ed.rows[4].level == L.MAIL and ed.rows[5].level == L.DISENCHANT and ed.rows[6].level == L.ONME and not ed.rows[6].check:GetChecked())
CALL("editor: Down on Junk", ed.rows[2].down:GetScript("OnClick"), ed.rows[2].down)
CHECK("editor: Junk moved after Locked, so it's Custom", KS.GetClick().order[2] == L.LOCK and KS.GetClick().order[3] == L.JUNK and KS.ClickPreset() == "custom")
ed.rows[6].check:SetChecked(true)
CALL("editor: put Always on me in", ed.rows[6].check:GetScript("OnClick"), ed.rows[6].check)
CHECK("editor: Always on me joins at the end", KS.GetClick().order[5] == L.ONME, KS.GetClick().order[5])
panel.clickBack:SetChecked(true)
CALL("settings: tick Alt+Right-click goes back", panel.clickBack:GetScript("OnClick"), panel.clickBack)
CHECK("settings: Alt+Right-click now steps back", KS.GetClick().back == true and KS.ClickStep(L.JUNK, false) == L.LOCK)
CALL("/soc click loop", SlashCmdList.SOC, "click loop")

-- The Disenchant level (1.2.0): kept from vendors, free to disenchant, trade and mail.
CHECK("Disenchant sits between Junk and Mail", L.DISENCHANT > L.JUNK and L.DISENCHANT < L.MAIL and KS.ORDER[2] == L.DISENCHANT)
CHAT = {}
CALL("/soc disenchant 7001", SlashCmdList.SOC, "disenchant 7001")
CHECK("/soc disenchant marks it Disenchant", KS.GetLevel(7001) == L.DISENCHANT, KS.GetLevel(7001))
CHECK("it isn't Locked", not KS.IsLocked(7001))
CHAT = {}
CHECK("selling it is stopped", KS.Guard(7001, nil, "sell") == true)
CHECK("the error says to disenchant it or lower it to Junk", CHAT_HAS("marked Disenchant"), CHAT[1])
CHECK("disenchanting, trading, mailing and destroying it are allowed", not KS.Guard(7001, nil, "disenchant") and not KS.Guard(7001, nil, "trade") and not KS.Guard(7001, nil, "mail") and not KS.Guard(7001, nil, "destroy"))
CALL("/soc de 7001", SlashCmdList.SOC, "de 7001")
CHECK("/soc de works too", KS.GetLevel(7001) == L.DISENCHANT)
CHECK("Disenchant is an advanced mark: offered once the advanced options are shown", (function()
  local was = KS.GetShowAdvanced(); KS.SetShowAdvanced(false)
  local hidden = true; for _, l in ipairs(KS.ShownLevels(L.NORMAL)) do if l == L.DISENCHANT then hidden = false end end
  KS.SetShowAdvanced(true)
  local shown = false; for _, l in ipairs(KS.ShownLevels(L.NORMAL)) do if l == L.DISENCHANT then shown = true end end
  KS.SetShowAdvanced(was); return hidden and shown end)())
KS.SetLevel(7001, L.NORMAL, nil, { quiet = true, scope = "account" })

-- Per-copy marks (Copies.lua, 1.2.0): one exact copy (its item GUID). A soulbound copy takes its item's mark only
-- where it fits: never Mail, and a BoE item's Junk or Disenchant neither.
STUB_ITEMDB[7201] = { name = "Test Bracers", quality = 2, sellPrice = 500, classID = 4, subclassID = 2, bindType = 2, stack = 1, equipLoc = "INVTYPE_WRIST" }
STUB_ITEMDB[7202] = { name = "Test Cloak", quality = 2, sellPrice = 300, classID = 4, subclassID = 1, bindType = 1, stack = 1, equipLoc = "INVTYPE_CLOAK" }
STUB_ITEMDB[7203] = { name = "Test Pebble", quality = 2, sellPrice = 10, classID = 15, subclassID = 0, stack = 5 }
local spare, worn, cloak = { id = 7201, guid = "Item-0-0-A" }, { id = 7201, guid = "Item-0-0-B", bound = true }, { id = 7202, guid = "Item-0-0-C", bound = true }
STUB_BAGS[4] = { spare, worn, cloak, { id = 7203, guid = "Item-0-0-D", bound = true } }
local copyA, copyB = KS.CopyAt(4, 1), KS.CopyAt(4, 2)
CHECK("a copy is one exact item (its GUID), soulbound or not", copyA and copyA.guid == "Item-0-0-A" and not copyA.soulbound and copyB and copyB.soulbound)
CHECK("an item that stacks, or without a GUID, has no copy marks", KS.CopyAt(4, 4) == nil and KS.CopyAt(2, 1) == nil)
local function A(id, level) KS.SetLevel(id, level, nil, { quiet = true, scope = "account" }) end
A(7201, L.MAIL)
CHECK("an unbound copy takes its item's Mail mark", KS.GetSlotLevel(4, 1) == L.MAIL, KS.GetSlotLevel(4, 1))
CHECK("a soulbound copy can't be mailed: no mark", KS.GetSlotLevel(4, 2) == L.NORMAL, KS.GetSlotLevel(4, 2))
A(7201, L.JUNK)
CHECK("a BoE item's soulbound copy doesn't take its Junk mark", KS.GetSlotLevel(4, 1) == L.JUNK and KS.GetSlotLevel(4, 2) == L.NORMAL)
A(7201, L.LOCK)
CHECK("...but does take its protection", KS.GetSlotLevel(4, 2) == L.LOCK)
A(7202, L.JUNK)
CHECK("a BoP item's soulbound copy keeps its Junk mark", KS.GetSlotLevel(4, 3) == L.JUNK)
A(7202, L.MAIL)
CHECK("...but not Mail", KS.GetSlotLevel(4, 3) == L.NORMAL)
A(7202, L.NORMAL)
KS.SetCopyMark(copyB, L.JUNK, { quiet = true })
local rB = StandingOrdersCustodianDB.copyMarks["Item-0-0-B"]
CHECK("a copy mark counts for that copy only", KS.GetSlotLevel(4, 2) == L.JUNK and KS.GetSlotLevel(4, 1) == L.LOCK and KS.GetLevel(7201) == L.LOCK)
CHECK("it's kept by GUID, with the copy's place", rB and rB.level == L.JUNK and rB.bound == true and rB.where == "bags" and rB.owner == "Player-1-0000000A")
STUB_BAGS[4][2], STUB_BAGS[4][5] = nil, worn
CHECK("the mark goes with the copy when it moves", KS.GetSlotLevel(4, 5) == L.JUNK and KS.GetSlotLevel(4, 2) == L.NORMAL)
STUB_BAGS[4][2], STUB_BAGS[4][5] = worn, nil
CHAT = {}
CHECK("the guard goes by the copy's level", KS.Guard(7201, nil, "sell", KS.GetSlotLevel(4, 2)) == false and KS.Guard(7201, nil, "sell", KS.GetSlotLevel(4, 1)) == true)
A(7201, L.NORMAL)
KS.SetCopyMark(copyA, L.LOCK, { quiet = true })
spare.locked = true
CHECK("the copy on its way out (its slot locked) is the one guarded", KS.LockedCopyLevel(7201) == L.LOCK)
spare.locked = nil
CHECK("...and with none on its way out, the item's mark", KS.LockedCopyLevel(7201) == L.NORMAL)
A(7202, L.MAIL)
STUB_BUYBACK = { { id = 7202, bound = true }, 7202 }
CHECK("buyback: a soulbound copy's level comes from its tooltip", KS.BuybackLevel(1, 7202, STUB_LINK(7202)) == L.NORMAL and KS.BuybackLevel(2, 7202, STUB_LINK(7202)) == L.MAIL)
STUB_BUYBACK = {}
A(7202, L.NORMAL)
KS.SetCopyMark(copyA, nil, { quiet = true })
KS.SetCopyMark(copyB, nil, { quiet = true })
CHECK("taking the copy marks off leaves none", next(StandingOrdersCustodianDB.copyMarks) == nil)
-- Trade: a protected item comes back out of the trade, except from "Will not be traded" (slot 7: it stays yours).
A(7202, L.ONME)
STUB_TRADE_PLAYER[1], STUB_TRADE_PLAYER[7] = 7202, 7202
FIRE("TRADE_PLAYER_ITEM_CHANGED", 1)
FIRE("TRADE_PLAYER_ITEM_CHANGED", 7)
CHECK("an Always on me item is taken back out of the trade", STUB_TRADE_PLAYER[1] == nil)
CHECK("...but can go in Will not be traded (to be enchanted)", STUB_TRADE_PLAYER[7] == 7202)
STUB_TRADE_PLAYER[7] = nil
A(7202, L.NORMAL)

-- CopyTrack.lua: soulbound copies stop following their item's mark; a sold copy keeps its mark through a buyback;
-- marks of copies that are gone come off at the next login.
local function scan(event) FIRE(event or "BAG_UPDATE_DELAYED"); RUN_TIMERS() end
local cm = StandingOrdersCustodianDB.copyMarks
A(7201, L.MAIL)
scan()
CHECK("a soulbound copy of a Mail item gets its own mark: none", cm["Item-0-0-B"] and cm["Item-0-0-B"].level == L.NORMAL and cm["Item-0-0-B"].bound == true)
CHECK("...an unbound copy keeps following its item", cm["Item-0-0-A"] == nil and KS.GetSlotLevel(4, 1) == L.MAIL)
CHECK("...and you're told", LOG_HAS("These copies are soulbound"))
A(7201, L.LOCK)
CHECK("from then on the soulbound copy doesn't follow its item's mark", KS.GetSlotLevel(4, 2) == L.NORMAL and KS.GetSlotLevel(4, 1) == L.LOCK)
KS.SetCopyMark(KS.CopyAt(4, 2), L.JUNK, { quiet = true })
scan()
CHECK("a mark given after it's soulbound stays", KS.GetSlotLevel(4, 2) == L.JUNK)
A(7201, L.NORMAL)
KS.SetCopyMark(KS.CopyAt(4, 1), L.JUNK, { quiet = true })
CHECK("an unbound copy can have a Junk mark of its own", KS.GetSlotLevel(4, 1) == L.JUNK and cm["Item-0-0-A"].bound == false)
STUB_BAGS[4][1], spare.bound, STUB_EQUIPPED[9] = nil, true, spare
scan("PLAYER_EQUIPMENT_CHANGED")
CHECK("equipped (now soulbound): its Junk mark comes off", cm["Item-0-0-A"].level == L.NORMAL and cm["Item-0-0-A"].bound == true and cm["Item-0-0-A"].where == "bags")
STUB_EQUIPPED[9], STUB_BAGS[4][1] = nil, spare
KS.SetCopyMark(KS.CopyAt(4, 1), L.LOCK, { quiet = true })
scan("MERCHANT_SHOW")
STUB_BAGS[4][1], STUB_BUYBACK, STUB_BUYBACK_NEWGUID = nil, { spare }, "Item-0-0-E"
CHAT = {}
KS.ScanCopies()
CHECK("a sold copy is remembered", cm["Item-0-0-A"] and cm["Item-0-0-A"].where == "sold", cm["Item-0-0-A"] and cm["Item-0-0-A"].where)
scan("MERCHANT_UPDATE")
CHECK("a Locked copy sold by accident is bought back", #STUB_BUYBACK == 0 and CHAT_HAS("Test Bracers"))
CHECK("...and keeps its mark, even with a new GUID", cm["Item-0-0-E"] and cm["Item-0-0-E"].level == L.LOCK and cm["Item-0-0-E"].where == "bags" and cm["Item-0-0-A"] == nil)
scan("MERCHANT_CLOSED")
STUB_BUYBACK_NEWGUID = nil
for s = 1, 16 do if STUB_BAGS[0][s] == spare then STUB_BAGS[0][s] = nil end end
STUB_TIME = 100 -- a while after the bank closed (earlier): what leaves now isn't on its way to the bank
scan()
STUB_TIME = nil
CHECK("a marked copy that leaves with no window open is gone", cm["Item-0-0-E"].where == "gone", cm["Item-0-0-E"].where)
scan("BANKFRAME_OPENED")
STUB_BAGS[4][2], STUB_BAGS[6] = nil, { worn }
scan()
CHECK("a marked copy put in the bank is in the bank", cm["Item-0-0-B"].where == "bank")
scan("BANKFRAME_CLOSED")
STUB_NOW = 10000000
cm["Item-X"] = { id = 7201, level = L.LOCK, owner = "Player-1-0000000B", where = "bags", seen = 1 }
cm["Item-Y"] = { id = 7201, level = L.LOCK, owner = "Player-1-0000000A", where = "away", seen = 1, left = 1 }
cm["Item-Z"] = { id = 7201, level = L.LOCK, owner = "Player-1-0000000A", where = "away", seen = 1, left = STUB_NOW - 3600 }
FIRE("PLAYER_ENTERING_WORLD", false, true); RUN_TIMERS()
CHECK("after a /reload nothing comes off (the buyback list is still there)", cm["Item-0-0-E"] and cm["Item-Y"])
FIRE("PLAYER_ENTERING_WORLD", true, false); RUN_TIMERS()
CHECK("at login, the gone copy's mark comes off", cm["Item-0-0-E"] == nil, cm["Item-0-0-E"] and cm["Item-0-0-E"].where)
CHECK("...the bank's and another character's stay", cm["Item-0-0-B"] and cm["Item-X"])
CHECK("...and one away (mail, auction) for over 60 days goes, a recent one stays", cm["Item-Y"] == nil and cm["Item-Z"])
cm["Item-P"] = { id = 7201, level = L.LOCK, owner = "Player-1-0000000A", where = "bags", seen = 1 }
cm["Item-Q"] = { id = 7201, level = L.LOCK, owner = "Player-1-0000000A", where = "bags", seen = 1 }
FIRE("PLAYER_ENTERING_WORLD", true, false); RUN_TIMERS()
CHECK("at login, none of two marked copies found in the bags: both kept (GUIDs may have changed)", cm["Item-P"] and cm["Item-P"].where == "bags" and cm["Item-Q"] and LOG_HAS("found in its bags at login; kept"))
STUB_BAGS[6], STUB_BAGS[4], STUB_NOW = {}, nil, nil
for k in pairs(cm) do cm[k] = nil end
A(7201, L.NORMAL)

-- After a mailbox visit on Forever (closed without MAIL_CLOSED), a marked copy that leaves isn't filed as mailed.
do
  local SHOW, HIDE = "PLAYER_INTERACTION_MANAGER_FRAME_SHOW", "PLAYER_INTERACTION_MANAGER_FRAME_HIDE"
  local WINDOW, pass, passes = Enum.PlayerInteractionType, KS.ScanCopies, 0
  local bracers = { id = 7201, guid = "Item-0-0-K" }
  STUB_BAGS[4] = { nil, { id = 7202, guid = "Item-0-0-L" } } -- one that stays, so item GUIDs can be read
  -- The copy is in your bags, the mailbox opens and closes again.
  local function visit()
    STUB_BAGS[4][1] = bracers
    scan()
    scan("MAIL_SHOW")
    FIRE(HIDE, WINDOW.MailInfo)
  end
  STUB_BAGS[4][1], STUB_TIME = bracers, 200
  KS.SetCopyMark(KS.CopyAt(4, 1), L.LOCK, { quiet = true })
  visit()
  STUB_TIME = 260
  scan("BANKFRAME_OPENED")
  STUB_BAGS[4][1], STUB_BAGS[6] = nil, nil -- it goes in the bank, which closes before Custodian has looked there
  FIRE("BANKFRAME_CLOSED")
  CHECK("a marked copy put in the bank after a mailbox visit is filed as banked, not mailed", cm["Item-0-0-K"].where == "bank", cm["Item-0-0-K"].where)
  STUB_BAGS[6], STUB_NOW, STUB_TIME = {}, 1000000 + 61 * 24 * 60 * 60, 400
  FIRE("PLAYER_ENTERING_WORLD", true, false); RUN_TIMERS()
  CHECK("...so it's still marked when you're back at the bank after more than 60 days", cm["Item-0-0-K"] and cm["Item-0-0-K"].level == L.LOCK)
  visit()
  scan("BANKFRAME_OPENED")
  FIRE("BANKFRAME_CLOSED")
  STUB_TIME, STUB_BAGS[4][1] = 402, nil
  scan()
  CHECK("...also when it's put there just before the bank closed", cm["Item-0-0-K"].where == "bank", cm["Item-0-0-K"].where)
  -- What a copy counts as when it leaves with a window open, just before it closes, 1 second after and 10 seconds after.
  -- The guild bank's opening and closing are heard by the same two events.
  for _, w in ipairs({ { "mailed", "away away away gone", "MAIL_SHOW", 0, HIDE, WINDOW.MailInfo },
    { "put up for auction", "away away away gone", "AUCTION_HOUSE_SHOW", 0, "AUCTION_HOUSE_CLOSED" },
    { "put in the guild bank", "away away away gone", SHOW, WINDOW.GuildBanker, HIDE, WINDOW.GuildBanker },
    { "sold", "sold sold gone gone", "MERCHANT_SHOW", 0, "MERCHANT_CLOSED" } }) do
    local places = {}
    for when = 1, 4 do
      visit()
      STUB_TIME = STUB_TIME + 100
      FIRE(w[3], w[4]); RUN_TIMERS()
      if when <= 2 then STUB_BAGS[4][1] = nil end
      if when == 1 then scan() end
      FIRE(w[5], w[6])
      STUB_TIME, STUB_BAGS[4][1] = STUB_TIME + (when == 4 and 10 or 1), nil
      scan()
      places[when] = cm["Item-0-0-K"].where
    end
    places = table.concat(places, " ")
    CHECK("a marked copy " .. w[1] .. ", with the window open, as it closes, 1 second and 10 seconds later: " .. w[2], places == w[2], places)
  end
  scan("MAIL_SHOW")
  KS.ScanCopies = function(...) passes = passes + 1; return pass(...) end
  FIRE(SHOW, WINDOW.Merchant)
  FIRE(HIDE, WINDOW.Merchant)
  RUN_TIMERS()
  CHECK("another window opening or closing is no reason to go over the copies", passes == 0, passes)
  FIRE("MAIL_CLOSED")
  FIRE(HIDE, WINDOW.MailInfo)
  RUN_TIMERS()
  CHECK("a client that sends both closing events: one pass", passes == 1, passes)
  FIRE("GUILDBANKFRAME_OPENED")
  FIRE(SHOW, WINDOW.GuildBanker)
  RUN_TIMERS()
  FIRE(HIDE, WINDOW.GuildBanker)
  FIRE("GUILDBANKFRAME_CLOSED")
  RUN_TIMERS()
  CHECK("...and one each for the guild bank opening and closing", passes == 3, passes)
  KS.ScanCopies, STUB_BAGS[4], STUB_NOW, STUB_TIME, cm["Item-0-0-K"] = pass, nil, nil, nil, nil
end

-- Mailing, trading and destroying: your bags are searched only for an item that may have a marked copy (Copies.lua).
-- The answer has to be that of a search through every slot (searched, as it was), for every mix of marks.
do
  local bags, slots, info, reads = STUB_BAGS, C_Container.GetContainerNumSlots, C_Container.GetContainerItemInfo, 0
  local this, twin, other = { id = 7201, guid = "Item-0-0-S" }, { id = 7201, guid = "Item-0-0-T" }, { id = 7202, guid = "Item-0-0-U" }
  STUB_BAGS = { [0] = { this, twin, other } }
  C_Container.GetContainerNumSlots = function(bag) return STUB_BAGS[bag] and 3 or 0 end -- small bags: there are many mixes
  C_Container.GetContainerItemInfo = function(...) reads = reads + 1; return info(...) end
  local function mark(copy, level) cm[copy.guid] = level and { id = copy.id, level = level, owner = "Player-1-0000000A", where = "bags", seen = 1 } or nil end
  local function searched(id)
    local best
    for slot = 1, 3 do
      local i = C_Container.GetContainerItemInfo(0, slot)
      if i and i.itemID == id and i.isLocked then best = math.max(best or 0, KS.GetSlotLevel(0, slot)) end
    end
    if GetInventoryItemID("player", 9) == id and IsInventoryItemLocked(9) then best = math.max(best or 0, KS.LevelAt(id, KS.ItemLoc(nil, 9))) end
    return best or KS.GetLevel(id)
  end
  local mixes, wrong = 0, nil
  local function compare(set, item, own, bind)
    for _, bound in ipairs({ false, true }) do
      this.bound = bound
      for out = 1, 5 do -- on its way out: no copy, this one, its twin, both, or this one from an equipment slot
        this.locked, twin.locked = out == 2 or out >= 4, out == 3 or out == 4
        if out == 5 then STUB_BAGS[0][1], STUB_EQUIPPED[9] = nil, this end
        local old, new = searched(7201), KS.LockedCopyLevel(7201)
        STUB_BAGS[0][1], STUB_EQUIPPED[9] = this, nil
        mixes = mixes + 1
        if old ~= new and math.max(old, new) >= L.CONFIRM then wrong = wrong or table.concat({ set, item, own, bind, tostring(bound), out, old, new }, " ") end
      end
    end
  end
  scan()
  STUB_SETS[9] = { name = "Test Set", items = { [9] = 7201 } }
  for _, set in ipairs({ "off", L.LOCK, L.ONME }) do
    KS.SetSetChoice(9, set)
    for _, item in ipairs({ L.NORMAL, L.JUNK, L.DISENCHANT, L.MAIL, L.CONFIRM, L.LOCK, L.ONME }) do
      StandingOrdersCustodianDB.items[7201] = item
      for _, own in ipairs({ 0, L.JUNK, L.DISENCHANT, L.MAIL, L.NORMAL, L.LOCK, L.ONME }) do -- 0: no copy has its own mark
        for _, copy in ipairs({ this, twin }) do
          mark(copy, own > 0 and own)
          for bind = 0, 2 do -- the item binds when picked up (1), when equipped (2), or its data isn't there yet
            STUB_LATE[7201], STUB_ITEMDB[7201].bindType = bind == 0, bind
            compare(set, item, own, bind)
          end
          mark(copy, nil)
        end
      end
    end
  end
  CHECK("a copy on its way out is as protected as when every slot is searched, in every mix of marks", mixes == 8820 and not wrong, wrong or mixes)
  local odd
  for _, action in ipairs({ "mail", "trade", "destroy" }) do
    for _, level in ipairs({ L.JUNK, L.DISENCHANT, L.MAIL, L.NORMAL, L.LOCK, L.ONME }) do
      if KS.Guard(7201, nil, action, level) ~= (level >= L.CONFIRM) then odd = action .. " " .. level end
    end
  end
  CHECK("...levels below Confirm, where the two may differ, stop none of the three", not odd, odd)
  STUB_SETS[9], STUB_LATE[7201], STUB_ITEMDB[7201].bindType, this.locked, twin.locked = nil, nil, 2, nil, nil
  KS.SetSetChoice(9, "default")
  A(7201, L.NORMAL)
  -- By the game's own events: how many of the three stop the item.
  local function stopped(id)
    STUB_LETTER[1], STUB_TRADE_PLAYER[1] = id, id
    FIRE("MAIL_SEND_INFO_UPDATE")
    FIRE("TRADE_PLAYER_ITEM_CHANGED", 1)
    STUB_CURSOR = { id = id }
    StaticPopup_Show("DELETE_ITEM")
    local n = (STUB_LETTER[1] and 0 or 1) + (STUB_TRADE_PLAYER[1] and 0 or 1) + (STUB_CURSOR and 0 or 1)
    STUB_LETTER[1], STUB_TRADE_PLAYER[1], STUB_CURSOR = nil, nil, nil
    return n
  end
  mark(other, L.LOCK)
  other.locked, reads = true, 0
  for i = 1, 12 do
    STUB_LETTER[i] = 7201
    FIRE("MAIL_SEND_INFO_UPDATE")
    FIRE("MAIL_SEND_INFO_UPDATE")
  end
  CHECK("a letter filled with 12 items without a marked copy: no bag slot is read", reads == 0 and #STUB_LETTER == 12, reads)
  STUB_LETTER = {}
  CHECK("...an item's marked copy is still found: stopped on a letter, in a trade and before it's destroyed", stopped(7202) == 3 and stopped(7201) == 0)
  -- A copy that turned into another item and kept its GUID, as a gift may when it's wrapped or opened.
  STUB_ITEMDB[7204] = { name = "Test Gift", quality = 1, classID = 15, subclassID = 0, stack = 1 }
  other.id = 7204
  FIRE("BAG_UPDATE") -- BAG_UPDATE_DELAYED comes next, and 0.3 seconds later the pass over the copies
  CHECK("a marked copy that turned into another item is stopped from the first bag event on", stopped(7204) == 3)
  scan()
  CHECK("...and after the next pass over the copies, which notes the new item", stopped(7204) == 3 and cm["Item-0-0-U"].id == 7204)
  FIRE("BAG_UPDATE_DELAYED")
  FIRE("MERCHANT_CLOSED") -- runs a pass at once; the one that's due is still to come
  other.id = 7202
  FIRE("BAG_UPDATE_DELAYED")
  CHECK("...and when it turns while a pass is due and a window closing has just run one", stopped(7202) == 3)
  RUN_TIMERS()
  -- It alone can't be read during the pass (its info, its GUID or both; by turns in bag 1 and worn), nor whether its
  -- slot has an item ("ask"), or no bag shows any slots, or only its own doesn't. A moment later all is there, with no
  -- bag event.
  local wornID, guidAt, has, late, stops = GetInventoryItemID, C_Item.GetItemGUID, C_Container.HasContainerItem, "", ""
  C_Container.GetContainerNumSlots = function(bag) return late ~= "bags" and late ~= "bag " .. bag and STUB_BAGS[bag] and 3 or 0 end
  C_Container.GetContainerItemInfo = function(bag, slot) reads = reads + 1; if slot < 3 or not late:find("info") then return info(bag, slot) end end
  GetInventoryItemID = function(...) if not late:find("info") then return wornID(...) end end
  C_Item.GetItemGUID = function(loc) if (loc.slot or 3) < 3 or not late:find("guid") then return guidAt(loc) end end
  C_Container.HasContainerItem = function(...) assert(not late:find("ask")); return has(...) end
  STUB_BAGS[0][3], STUB_BAGS[1] = nil, {}
  for i, what in ipairs({ "info", "info", "guid", "guid", "info, guid", "info, guid", "info, ask", "bags", "bag 1" }) do
    if i % 2 == 0 then STUB_BAGS[1][3], STUB_EQUIPPED[9] = nil, other else STUB_BAGS[1][3], STUB_EQUIPPED[9] = other, nil end
    scan()
    other.id, late = other.id == 7202 and 7204 or 7202, what
    scan()
    late = ""
    stops = stops .. stopped(other.id)
  end
  STUB_BAGS[0][3], STUB_BAGS[1], STUB_EQUIPPED[9], other.id = other, nil, nil, 7202
  CHECK("...and when it can't be read while the pass goes over it", stops == "333333333", stops)
  -- Marked from a menu that was opened before it turned; redrawing the mark icons then fails.
  mark(other, nil)
  KS.ShowMarkMenu(7202, nil, nil, bagButtons[3])
  SOCustodianMarkMenu.copy:SetChecked(true)
  other.id = 7204
  scan()
  local redraw = KS.RefreshBagIcons
  KS.RefreshBagIcons = error
  pcall(KS.PickMark, L.LOCK)
  KS.RefreshBagIcons = redraw
  SOCustodianMarkMenu:Hide()
  CHECK("...and when its mark comes from a menu that was opened before it turned", stopped(7204) == 3, stopped(7204))
  RUN_TIMERS()
  reads = 0
  CHECK("...once a pass has read it, no bag slot is read for other items again", stopped(7201) == 0 and reads == 0, reads)
  scan("MERCHANT_SHOW")
  STUB_BAGS[0][3] = nil
  scan()
  CHECK("...and sold as its new item, the buyback knows its mark", KS.BuybackLevel(1, 7204, STUB_LINK(7204)) == L.LOCK)
  STUB_BAGS[0][3] = other
  scan("MERCHANT_CLOSED")
  StandingOrdersCustodianDB.copyMarks = { ["Item-0-0-U"] = { id = 7202, level = L.LOCK } }
  CHECK("...and with marks no pass has gone over (put back when the tour ends)", stopped(7204) == 3)
  StandingOrdersCustodianDB.copyMarks = cm
  mark(other, nil)
  STUB_BAGS, C_Container.GetContainerNumSlots, C_Container.GetContainerItemInfo = bags, slots, info
  GetInventoryItemID, C_Item.GetItemGUID, C_Container.HasContainerItem = wornID, guidAt, has
end

-- Marking per copy: Alt+Click on a soulbound copy marks just it; /soc scope copy does that for any copy that doesn't
-- stack; the mark menu's This copy only; Alt+Shift+Left-click; the Default marking dropdown.
local loose, kept = { id = 7201, guid = "Item-0-0-F" }, { id = 7201, guid = "Item-0-0-G", bound = true }
STUB_BAGS[4] = { loose, kept, { id = 7203, guid = "Item-0-0-H" } }
local function elvAt(bag, slot)
  local b = plain({ BagID = bag, SlotID = slot })
  CALL("ElvUI UpdateSlot", ElvB.UpdateSlot, ElvB, { Bags = { [bag] = { [slot] = b } } }, bag, slot)
  return b
end
local function altAt(b, shift)
  STUB_ALT, STUB_SHIFT = true, shift
  CALL("Alt+Left-click", b.__h_PreClick, b, "LeftButton")
  STUB_ALT, STUB_SHIFT = false, false
end
local eLoose, eKept, ePebble = elvAt(4, 1), elvAt(4, 2), elvAt(4, 3)
local up = KS.ClickStep(L.NORMAL, true)
altAt(eKept)
CHECK("Alt+Click on a soulbound copy marks that copy only", KS.CopyMark("Item-0-0-G") == up and KS.GetLevel(7201) == L.NORMAL and KS.GetSlotLevel(4, 1) == L.NORMAL)
altAt(eLoose)
CHECK("...on an unbound copy (Account wide): the item", KS.GetLevel(7201) == up and KS.CopyMark("Item-0-0-F") == nil)
A(7201, L.NORMAL)
CALL("/soc scope copy", SlashCmdList.SOC, "scope copy")
CHECK("/soc scope copy", KS.GetScope() == "copy" and StandingOrdersCustodianDB.scope == "copy")
altAt(eLoose)
CHECK("Per copy: Alt+Click marks just the copy you click", KS.CopyMark("Item-0-0-F") == up and KS.GetLevel(7201) == L.NORMAL)
altAt(ePebble)
CHECK("...an item that stacks gets an item mark", KS.GetLevel(7203) == up and KS.CopyMark("Item-0-0-H") == nil)
CHAT = {}
altAt(eKept, true)
CHECK("Alt+Shift+Left-click on a soulbound copy: its marks stay per copy", CHAT_HAS("its marks are for this copy only") and KS.CopyMark("Item-0-0-G") == up)
altAt(eLoose, true)
CHECK("...on a copy with its own mark: the mark goes to the item, all characters", KS.CopyMark("Item-0-0-F") == nil and KS.GetLevel(7201) == up and KS.GetItemScope(7201) == "account")
CALL("/soc altclick menu", SlashCmdList.SOC, "altclick menu")
altAt(eKept)
local mm = SOCustodianMarkMenu
CHECK("the menu on a soulbound copy: This copy only, ticked and fixed", mm:IsShown() and mm.copy:IsShown() and mm.copy:GetChecked() and not mm.char:IsShown())
CALL("pick Locked", KS.PickMark, L.LOCK)
CHECK("...picking marks that copy", KS.CopyMark("Item-0-0-G") == L.LOCK and KS.GetLevel(7201) == up)
altAt(eLoose)
CHECK("on an unbound copy (Per copy): This copy only ticked, This character only not", mm.copy:IsShown() and mm.copy:GetChecked() and mm.char:IsShown() and not mm.char:GetChecked())
mm.copy:SetChecked(false)
CALL("pick Mail with This copy only unticked", KS.PickMark, L.MAIL)
CHECK("...the pick marks the item", KS.GetLevel(7201) == L.MAIL and KS.CopyMark("Item-0-0-F") == nil)
CALL("/soc mark 7201", SlashCmdList.SOC, "mark 7201")
CHECK("/soc mark (no copy): no This copy only", mm:IsShown() and not mm.copy:IsShown())
mm:Hide()
CALL("/soc altclick cycle", SlashCmdList.SOC, "altclick cycle")
KS.SetCopyMark(KS.CopyAt(4, 1), L.LOCK, { quiet = true })
CALL("/soc list", SlashCmdList.SOC, "list")
local mw = SOCustodianMarks
local function rowOf(key) for i, e in ipairs(mw.entries or {}) do if e.key == key then return mw.rows[i], e end end end
local rG, eG = rowOf("Item-0-0-G")
local rF, eF = rowOf("Item-0-0-F")
CHECK("Marked items: a row for the soulbound copy and for a copy with its own mark", rG and eG.copyMark == L.LOCK and rF and eF.copyMark == L.LOCK and rowOf(7201) ~= nil)
CHECK("...a copy's row has one column (no All characters)", rG and not rG.account:IsShown() and rG.name:GetText():find("this copy", 1, true) ~= nil)
local gMenu, fMenu = MENU_RADIOS(rG.char), MENU_RADIOS(rF.char)
CHECK("...no Item's mark choice for a soulbound copy; there is for another copy", gMenu[1] and gMenu[1].text ~= "|cff9d9d9dItem's mark|r" and fMenu[1] and fMenu[1].text == "|cff9d9d9dItem's mark|r")
CALL("pick Item's mark for the unbound copy", fMenu[1].pick)
CHECK("...which takes its own mark off", KS.CopyMark("Item-0-0-F") == nil and KS.GetSlotLevel(4, 1) == L.MAIL)
for _, radio in ipairs(gMenu) do if radio.text == KS.LevelText(L.JUNK) then CALL("pick Junk for the soulbound copy", radio.pick) end end
CHECK("...and a level there marks the copy", KS.CopyMark("Item-0-0-G") == L.JUNK)
mw:Hide()
KS.ResortMarkList()
CHECK("tooltip: a copy's own mark", KS.TooltipCopyLevel({ id = 7201, guid = "Item-0-0-G" }) == L.JUNK)
CHECK("...a soulbound copy of a Mail item: none", KS.TooltipCopyLevel({ id = 7201, lines = { { leftText = "Soulbound" } } }) == L.NORMAL and KS.TooltipCopyLevel({ id = 7201, lines = {} }) == nil)
CHAT = {}
CALL("/soc list print", SlashCmdList.SOC, "list print")
RUN_TIMERS()
CHECK("/soc list print lists copy marks", CHAT_HAS("(one copy each)"))
-- A long list: 30 loaded Junk items and one the game hasn't loaded. It waits for the name, then shows 24.
for i = 1, 30 do STUB_ITEMDB[90000 + i] = { name = "Test junk " .. i, quality = 0 }; KS.SetMarkIn(90000 + i, "account", L.JUNK) end
KS.SetMarkIn(90031, "account", L.JUNK)
CHAT = {}
CALL("/soc list print, long", SlashCmdList.SOC, "list print")
CHECK("...waits while an item name loads", #CHAT == 0, #CHAT)
RUN_TIMERS()
local junkCount = 0
for _, m in ipairs(KS.MarkedItems()) do if m.level == L.JUNK and m.scope == "account" then junkCount = junkCount + 1 end end
CHECK("...then a heading with the count", CHAT_HAS("(" .. junkCount .. "):"), junkCount)
CHECK("...at most 24 items, the rest counted", CHAT_HAS("...and " .. (junkCount - 24) .. " more"))
CHECK("...8 to a line", select(2, tostring(CHAT[2]):gsub("|Hitem:", "")) == 8, CHAT[2])
for i = 1, 31 do KS.SetMarkIn(90000 + i, "account", nil); STUB_ITEMDB[90000 + i] = nil end
CHECK("simple mode lists Per copy as changed", table.concat(KS.AdvancedOn(), ","):find("new marks per copy", 1, true) ~= nil)
local scopeMenu = MENU_RADIOS(panel.scopeChoice)
CHECK("settings: Default marking offers Account wide, Per character, Per copy", #scopeMenu == 3 and scopeMenu[1].text == "Account wide" and scopeMenu[3].selected(), #scopeMenu)
CALL("settings: pick Account wide", scopeMenu[1] and scopeMenu[1].pick)
CHECK("...back to Account wide (nothing saved)", KS.GetScope() == "account" and StandingOrdersCustodianDB.scope == nil)
for k in pairs(cm) do cm[k] = nil end
STUB_BAGS[4] = nil
A(7201, L.NORMAL)
A(7203, L.NORMAL)

-- Alt+Click can open the mark menu instead; /soc mark <item> opens it for any item
CHECK("Alt+Click cycles by default", KS.GetAltClick() == "cycle" and StandingOrdersCustodianDB.altClick == "cycle")
CALL("/soc altclick menu", SlashCmdList.SOC, "altclick menu")
KS.SetLevel(7001, L.NORMAL, nil, { quiet = true, scope = "account" })
altClick("menu mode: Alt+Left-click opens the menu", elv, 7001, L.NORMAL)
local menu = SOCustodianMarkMenu
CHECK("the mark menu is open on the item", menu and menu:IsShown() and menu.itemID == 7001)
CHECK("the menu has one button per level, own mark ticked", menu and #menu.buttons == #KS.ORDER and menu.buttons[4].check:IsShown() and not menu.buttons[1].check:IsShown())
if menu then
  for _, b in ipairs(menu.buttons) do if b.level == L.LOCK then CALL("pick Locked", b:GetScript("OnClick"), b) end end
end
CHECK("picking Locked marks it and closes the menu", KS.GetLevel(7001) == L.LOCK and not menu:IsShown(), KS.GetLevel(7001))
CALL("/soc mark 7001", SlashCmdList.SOC, "mark 7001")
CHECK("/soc mark opens the menu", menu:IsShown() and menu.itemID == 7001)
CALL("pick the ticked Locked again", KS.PickMark, L.LOCK)
CHECK("picking the ticked mark takes it off", KS.GetLevel(7001) == L.NORMAL and not menu:IsShown(), KS.GetLevel(7001))
CALL("/soc mark 7001", SlashCmdList.SOC, "mark 7001")
menu.char:SetChecked(true)
CALL("pick Mail for this character only", KS.PickMark, L.MAIL)
CHECK("the menu's This character only applies", KS.GetLevel(7001) == L.MAIL and KS.GetItemScope(7001) == "char", KS.GetItemScope(7001))
CALL("/soc altclick cycle", SlashCmdList.SOC, "altclick cycle")
KS.SetLevel(7001, L.ONME, nil, { quiet = true, scope = "account" })

-- The Marked items window: marked items plus bag items; the search narrows as you type; rows open the mark menu
CALL("/soc list", SlashCmdList.SOC, "list")
local marks = SOCustodianMarks
CHECK("/soc list opens the Marked items window", marks and marks:IsShown())
local function shownNames() local t = {} for _, e in ipairs(marks.entries or {}) do t[#t + 1] = e.name end return table.concat(t, ", ") end
CHECK("it lists marked items and unmarked bag items", marks.entries and #marks.entries >= 6 and shownNames():find("Hearthstone", 1, true) and shownNames():find("Silk Cloth", 1, true), shownNames())
CHECK("most protected first", marks.entries[1].level == L.ONME, marks.entries[1] and marks.entries[1].level)
local function search(text)
  marks.search:SetText(text)
  CALL("type " .. text, marks.search:GetScript("OnTextChanged"), marks.search)
end
search("ring")
CHECK("the search narrows as you type", #marks.entries >= 1 and shownNames():find("Test Ring", 1, true) and not shownNames():find("Hearthstone", 1, true), shownNames())
search("always on me")
local allOnMe = #marks.entries > 0
for _, e in ipairs(marks.entries) do if e.level ~= L.ONME then allOnMe = false end end
CHECK("the search matches mark names too", allOnMe, shownNames())
search("no such item")
CHECK("no match: an empty list and a note", #marks.entries == 0 and marks.count:GetText() == "Nothing matches.")
search("silk")
CHECK("an unmarked bag item shows as Normal", #marks.entries == 1 and marks.entries[1].level == L.NORMAL and marks.entries[1].scope == nil)
-- Two dropdown columns (This character, All characters) and the mark that counts.
local row = marks.rows[1]
CHECK("both columns are dropdowns", row.char.isDropdown and row.account.isDropdown)
local charMenu, acctMenu = MENU_RADIOS(row.char), MENU_RADIOS(row.account)
CHECK("This character starts at Account default", charMenu[1] and charMenu[1].text:find("Account default", 1, true) and charMenu[1].selected(), charMenu[1] and charMenu[1].text)
CHECK("All characters has no default choice and starts at Normal", acctMenu[1] and not acctMenu[1].text:find("default", 1, true) and #acctMenu == #charMenu - 1, #acctMenu)
local function pick(menu, level)
  for _, r in ipairs(menu) do if r.text == KS.LevelText(level) then CALL("pick " .. KS.NAMES[level], r.pick); return end end
  CHECK("menu offers " .. KS.NAMES[level], false)
end
pick(acctMenu, L.LOCK)
CHECK("All characters: Locked is saved and the list follows", KS.GetMarkIn(4306, "account") == L.LOCK and KS.GetLevel(4306) == L.LOCK and marks.entries[1].level == L.LOCK, marks.entries[1] and marks.entries[1].level)
CHECK("the Mark column says Locked", row.mark:GetText() == KS.LevelText(L.LOCK), row.mark:GetText())
pick(MENU_RADIOS(row.char), L.JUNK)
CHECK("This character: Junk wins and keeps the account-wide Locked", KS.GetLevel(4306) == L.JUNK and KS.GetMarkIn(4306, "account") == L.LOCK and KS.GetItemScope(4306) == "char", KS.GetLevel(4306))
CALL("pick Account default", MENU_RADIOS(row.char)[1].pick)
CHECK("Account default clears this character's mark: Locked again", KS.GetMarkIn(4306, "char") == nil and KS.GetLevel(4306) == L.LOCK, KS.GetLevel(4306))
-- Rows keep their place while the window is open; Re-sort (and opening it again) sorts afresh.
search("")
local function placeOf(id) for i, e in ipairs(marks.entries) do if e.id == id then return i end end end
local before = placeOf(4306)
KS.SetMarkIn(4306, "account", L.JUNK)
CHECK("changing a mark doesn't move its row", placeOf(4306) == before, placeOf(4306) .. " vs " .. tostring(before))
CALL("Re-sort", marks.resort:GetScript("OnClick"), marks.resort)
CHECK("Re-sort puts it with the other Junk, below the protected items", placeOf(4306) > before, placeOf(4306) .. " vs " .. tostring(before))
KS.SetMarkIn(4306, "account", L.LOCK)
search("silk")
pick(MENU_RADIOS(row.char), L.NORMAL)
CHECK("This character: Normal overrides the account-wide mark", KS.GetLevel(4306) == L.NORMAL and KS.GetMarkIn(4306, "char") == L.NORMAL, KS.GetLevel(4306))
CALL("pick Account default", MENU_RADIOS(row.char)[1].pick)
search("junk")
CHECK("the search matches either column's mark", #marks.entries == 0 or marks.entries[1].id ~= 4306)
search("locked")
local found = false
for _, e in ipairs(marks.entries) do if e.id == 4306 then found = true end end
CHECK("the search finds the account-wide Locked", found)
-- Shift-click an item, or drop one on the search box: it searches for that item.
search("")
CALL("shift-click Silk Cloth", ChatEdit_InsertLink, select(2, GetItemInfo(4306)))
CHECK("a shift-clicked item fills the search", marks.search:GetText() == "Silk Cloth" and #marks.entries == 1 and marks.entries[1].id == 4306, marks.search:GetText())
search("")
STUB_CURSOR = { id = 4306 }
CALL("drop Silk Cloth on the search box", marks.search:GetScript("OnReceiveDrag"), marks.search)
CHECK("a dropped item fills the search and goes back to the bags", marks.search:GetText() == "Silk Cloth" and STUB_CURSOR == nil, marks.search:GetText())
CALL("click the search box with nothing held", marks.search:GetScript("OnReceiveDrag"), marks.search)
CHECK("nothing held: the search is left alone", marks.search:GetText() == "Silk Cloth")
-- Shift+Left-click on a bag button (a stack too): Custodian's own click hook searches, not the game's link insert.
search("")
STUB_SHIFT = true
CALL("Shift+Left-click a bag item", elv.__h_PreClick, elv, "LeftButton")
CALL("its PostClick", elv.__h_PostClick, elv, "LeftButton")
STUB_SHIFT = false
CHECK("a shift-clicked bag item fills the search", marks.search:GetText() == GetItemInfo(7001), marks.search:GetText())
marks:Hide()
CHECK("with the window closed, shift-click is the game's again", not KS.MarkListTakesShiftClick())
marks:Show()
search("")
marks.bags:SetChecked(false)
CALL("untick Items in my bags", marks.bags:GetScript("OnClick"), marks.bags)
search("")
local onlyMarked = true
for _, e in ipairs(marks.entries) do if not e.scope then onlyMarked = false end end
CHECK("untick Items in my bags: only marked items", onlyMarked and #marks.entries > 0)
-- Taking a mark off (Account default and Normal) keeps the row in place until Re-sort.
local function shown(id) for i, e in ipairs(marks.entries) do if e.id == id then return i end end end
local at = shown(4306)
KS.SetMarkIn(4306, "char", nil)
KS.SetMarkIn(4306, "account", L.NORMAL)
CHECK("an unmarked row stays where it was", at and shown(4306) == at, tostring(shown(4306)) .. " vs " .. tostring(at))
CALL("Re-sort", marks.resort:GetScript("OnClick"), marks.resort)
CHECK("Re-sort drops it (Items in my bags is off)", shown(4306) == nil)
KS.SetMarkIn(4306, "account", L.LOCK)
CALL("/soc list print", SlashCmdList.SOC, "list print")
KS.SetLevel(4306, L.NORMAL, nil, { quiet = true, scope = "account" })
CHECK("status lists the hooked bag addons", #KS.BagAddonStatus() == 6, #KS.BagAddonStatus())

-- Back to simple: asks first, naming what changes; then every advanced option is at its simple default; marks stay.
KS.SetChat(true)
STUB_POPUP = nil
CALL("Back to simple", panel.simpleButton:GetScript("OnClick"), panel.simpleButton)
CHECK("Back to simple asks first, naming the options", STUB_POPUP and STUB_POPUP.which == "SOC_BACK_TO_SIMPLE" and tostring(STUB_POPUP.a1):find("chat logging", 1, true) == nil, STUB_POPUP and STUB_POPUP.a1)
local hearth = KS.GetLevel(6948)
CALL("confirm Back to simple", StaticPopupDialogs.SOC_BACK_TO_SIMPLE.OnAccept)
CHECK("your saved chat logging level stays (never reset)", KS.GetChat() == true)
KS.SetChatLevel(nil)
CHECK("every advanced option is back at its simple default", #KS.AdvancedOn() == 0 and not KS.GetAuto("whiteJunk") and KS.ClickPreset() == "loop", table.concat(KS.AdvancedOn(), ", "))
CHECK("marks stay as they are", KS.GetLevel(6948) == hearth, KS.GetLevel(6948))
CHAT = {}
CALL("/soc simple with nothing on", SlashCmdList.SOC, "simple")
CHECK("/soc simple says there's nothing to put back", CHAT_HAS("already at their simple defaults"), CHAT[1])

-- /soc why <item>: the unusable-gear rule for any item, no soulbound copy needed (2.2.5's easy test).
STUB_ITEMDB[7100] = { name = "Test Plate Chest", quality = 2, sellPrice = 100, classID = 4, subclassID = 4, minLevel = 10, equipLoc = "INVTYPE_CHEST" }
STUB_ITEMDB[7101] = { name = "Test Cloth Robe", quality = 1, sellPrice = 10, classID = 4, subclassID = 1, minLevel = 5, equipLoc = "INVTYPE_ROBE" }
STUB_CLASS, STUB_LEVEL = "MAGE", 20
CHAT = {}
CALL("/soc why a plate chest, as a Mage", SlashCmdList.SOC, "why 7100")
CHECK("/soc why: a Mage can never use plate, and the rule is off by default", CHAT_HAS("this class can't use it") and CHAT_HAS("The rule is off"), CHAT[1])
CHAT = {}
CALL("/soc why a cloth robe, as a Mage", SlashCmdList.SOC, "why 7101")
CHECK("/soc why: cloth is usable, left alone", CHAT_HAS("left alone"), CHAT[1])
STUB_CLASS, STUB_LEVEL = "WARRIOR", 60
local undefined = {}
for k in pairs(UNDEFINED) do undefined[#undefined + 1] = k end
table.sort(undefined)
print("info: globals Custodian looked for that the stub doesn't have: " .. table.concat(undefined, ", "))

-- The demo tour (Demo.lua, DemoBag.lua): made-up marks on a demo bag of real game items, in memory only, the same on
-- every character; every item-losing action refused; tooltips built, never set from an item; a vendor or logging out
-- puts the real data back.
do
  STUB_ITEMDB[7203] = { name = "Test Helm", quality = 1, sellPrice = 9, classID = 4, subclassID = 1, equipLoc = "INVTYPE_HEAD" }
  local savedBags = STUB_BAGS
  STUB_BAGS = { [0] = { 7203 } } -- what you carry plays no part in the tour
  KS.SetMarkIn(7203, "account", L.LOCK)
  KS.SetAltClick("menu")
  local real, realChar = StandingOrdersCustodianDB, StandingOrdersCustodianCharDB
  local realBefore = { a = real.items[1482], b = real.items[15210], c = realChar.items[2589], adv = real.showAdvanced }
  local tipCalls = {}
  for _, m in ipairs({ "SetHyperlink", "SetItemByID", "SetBagItem", "SetText" }) do
    rawset(GameTooltip, m, function() tipCalls[m] = (tipCalls[m] or 0) + 1 end)
  end
  CHAT = {}
  CALL("/soc demo off before it runs", SlashCmdList.SOC, "demo off")
  CHECK("/soc demo off says the tour isn't running", CHAT_HAS("isn't running"), CHAT[1])
  CHAT = {}
  CALL("/soc demo", SlashCmdList.SOC, "demo")
  CHECK("the tour starts on a copy of the saved data", KS.demo and StandingOrdersCustodianDB ~= real and StandingOrdersCustodianCharDB ~= realChar)
  CHECK("the demo bag's marks: Shadowfang Locked, Hearthstone Always on me, Raider Shortsword Disenchant, Linen Cloth Mail, Ruined Pelt Junk",
    KS.GetLevel(1482) == L.LOCK and KS.GetLevel(6948) == L.ONME and KS.GetLevel(15210) == L.DISENCHANT
    and KS.GetLevel(2589) == L.MAIL and KS.GetLevel(4865) == L.JUNK)
  CHECK("your own marks are put aside during the tour", KS.GetLevel(7203) == L.NORMAL)
  CHECK("the real data keeps its own marks", real.items[1482] == realBefore.a and real.items[15210] == realBefore.b and realChar.items[2589] == realBefore.c)
  CHECK("the tour panel shows step 1 beside the demo bag", SOCustodianTour and SOCustodianDemoBag and KS.demo.step == 1
    and CHAT_HAS("1/9 Marks on items"), CHAT[2])
  CHECK("Alt+Click cycles during the tour", KS.GetAltClick() == "cycle")
  local bag = SOCustodianDemoBag
  CHECK("the demo bag holds the 12 demo items", bag.buttons and #bag.buttons == #KS.DEMO_ITEMS and #KS.DEMO_ITEMS == 12)
  local pelt
  for _, b in ipairs(bag.buttons) do if b.id == 4865 then pelt = b end end
  STUB_ALT = true
  bag.buttons[1]:GetScript("OnClick")(pelt, "LeftButton")
  STUB_ALT = false
  CHECK("Alt+Click on the demo bag moves the mark along the sequence (Junk to Locked)", KS.GetLevel(4865) == L.LOCK, KS.GetLevel(4865))
  CHECK("...in the tour's copy only", real.items[4865] == nil or real.items[4865] ~= L.LOCK)
  pelt:GetScript("OnEnter")(pelt)
  CHECK("a demo bag tooltip is built (SetText), never set from an item", (tipCalls.SetText or 0) > 0 and not tipCalls.SetHyperlink
    and not tipCalls.SetItemByID and not tipCalls.SetBagItem)
  CHAT = {}
  CHECK("the guard refuses destroying a demo-Locked item", KS.Guard(1482, nil, "destroy") == true and CHAT_HAS("DEMO:"), CHAT[1])
  CHAT = {}
  CHECK("...and selling a Normal one", KS.Guard(858, nil, "sell") == true and CHAT_HAS("Not during the tour"), CHAT[1])
  local before = #STUB_TIMERS
  KS.QueueAutoMark()
  CHECK("auto-marks pause during the tour", #STUB_TIMERS == before)
  CHAT = {}
  for _ = 2, #KS.DEMO_STEPS do CALL("/soc demo next", SlashCmdList.SOC, "demo next") end
  CHECK("every step opens its window", not CHAT_HAS("couldn't open") and CHAT_HAS("9/9 You're set"), CHAT[#CHAT])
  CALL("/soc demo list (Marked items)", SlashCmdList.SOC, "demo list")
  CHECK("/soc demo list opens the Marked items step, not the step list", KS.demo and KS.DEMO_STEPS[KS.demo.step].key == "list")
  CHAT = {}
  CALL("/soc demo steps", SlashCmdList.SOC, "demo steps")
  CHECK("/soc demo steps lists the steps", CHAT_HAS("Tour steps:"), CHAT[1])
  KS.ShowMarkList()
  rawset(SOCustodianMarks, "IsShown", function() return true end)
  rawset(SOCustodianMarks.bags, "GetChecked", function() return true end)
  KS.ResortMarkList() -- opening the window does this in game; rows from before stay put until then
  local listed, carried = {}, false
  for _, e in ipairs(SOCustodianMarks.entries or {}) do listed[e.id] = true; if e.id == 7203 then carried = true end end
  CHECK("Marked items lists the demo bag, not what you carry", listed[1482] and listed[858] and not carried)
  tipCalls = {}
  local row = SOCustodianMarks.rows and SOCustodianMarks.rows[1]
  if row then row:GetScript("OnEnter")(row) end
  CHECK("a Marked items row's tooltip is built too", row and (tipCalls.SetText or 0) > 0 and not tipCalls.SetHyperlink)
  CALL("/soc demo back", SlashCmdList.SOC, "demo back")
  CHECK("Back goes one step back", KS.demo and KS.DEMO_STEPS[KS.demo.step].key == "menu")
  CALL("/soc demo tints", SlashCmdList.SOC, "demo tints")
  CHECK("/soc demo tints: the vendor tints on the demo bag", KS.demo.tint == "vendor" and KS.HighlightColor(L.LOCK, "vendor") ~= nil)
  CALL("/soc demo mailtints", SlashCmdList.SOC, "demo mailtints")
  CHECK("/soc demo mailtints: the mailbox tints", KS.demo.tint == "mail")
  CALL("/soc demo advanced", SlashCmdList.SOC, "demo advanced")
  CHECK("/soc demo advanced: the advanced options, in the tour's copy", KS.GetShowAdvanced() and real.showAdvanced == realBefore.adv)
  local demoSets = KS.EquipmentSets()
  CHECK("the tour shows two made-up equipment sets", #demoSets == 2 and demoSets[1].id < 0 and demoSets[2].id < 0)
  KS.SetSetChoice(-1, L.LOCK)
  CHECK("...a choice on one goes to the tour's copy and protects nothing", not (real.sets or {})[-1] and not (realChar.sets or {})[-1])
  CHAT = {}
  FIRE("MERCHANT_SHOW")
  CHECK("opening a vendor ends the tour and puts the real data back", KS.demo == nil and StandingOrdersCustodianDB == real
    and StandingOrdersCustodianCharDB == realChar and CHAT_HAS("tour ended"), CHAT[1])
  CHECK("...your own marks count again and the demo's are gone", KS.GetLevel(7203) == L.LOCK and KS.GetLevel(1482) == L.NORMAL)
  CHECK("...and your Alt+Click setting is back", KS.GetAltClick() == "menu")
  FIRE("MERCHANT_CLOSED")
  CALL("/soc demo icons", SlashCmdList.SOC, "demo icons")
  FIRE("PLAYER_LOGOUT")
  CHECK("logging out (or /reload) during the tour saves the real data", KS.demo == nil and StandingOrdersCustodianDB == real)
  CHAT = {}
  CALL("/soc demo nonsense", SlashCmdList.SOC, "demo nonsense")
  CHECK("an unknown step says so", CHAT_HAS("Unknown tour step"), CHAT[1])
  local tipLines = {}
  local tip = { SetOwner = function() end, ClearAllPoints = function() end, SetPoint = function() end, Show = function() end,
    SetText = function(_, t) tipLines = { t } end, AddLine = function(_, t) tipLines[#tipLines + 1] = t end }
  CALL("/soc demo menu (for the tooltip checks)", SlashCmdList.SOC, "demo menu")
  KS.DemoTooltip(UIParent, 6948, tip)
  CHECK("a demo tooltip shows (DEMO) outside screenshot mode", table.concat(tipLines, " / "):find("(DEMO)", 1, true), table.concat(tipLines, " / "))
  CALL("/soc demo shots (dev build)", SlashCmdList.SOC, "demo shots")
  KS.DemoTooltip(UIParent, 6948, tip)
  CHECK("...and not in screenshot mode", KS.demo.shots and #tipLines >= 2 and not table.concat(tipLines, " / "):find("DEMO", 1, true), table.concat(tipLines, " / "))
  CALL("/soc demo guards (screenshot mode on)", SlashCmdList.SOC, "demo guards")
  KS.DemoTooltip(UIParent, 6948, tip)
  CHECK("the guards step's tooltip says the click is blocked", table.concat(tipLines, " / "):find("this click is blocked", 1, true), table.concat(tipLines, " / "))
  local errs = {}
  local realAdd = UIErrorsFrame.AddMessage
  rawset(UIErrorsFrame, "AddMessage", function(_, m) errs[#errs + 1] = m end)
  KS.DemoGuard(6948, "[Hearthstone]", "disenchant")
  rawset(UIErrorsFrame, "AddMessage", realAdd)
  CHECK("...and its red error has no DEMO marker in screenshot mode", errs[1] and errs[1]:find("is Always on me", 1, true) and not errs[1]:find("DEMO", 1, true), errs[1])
  CALL("/soc demo off", SlashCmdList.SOC, "demo off")
  rawset(SOCustodianMarks, "IsShown", nil)
  rawset(SOCustodianMarks.bags, "GetChecked", nil)
  for _, m in ipairs({ "SetHyperlink", "SetItemByID", "SetBagItem", "SetText" }) do rawset(GameTooltip, m, nil) end
  KS.SetAltClick("cycle")
  KS.SetMarkIn(7203, "account", nil)
  STUB_BAGS = savedBags
  RUN_TIMERS()
end

-- What's new (WhatsNew.lua): once per version after an update, never for a new install (the intro welcomes).
do
  local function versions(list) local t = {} for _, e in ipairs(list) do t[#t + 1] = e.v end return table.concat(t, " ") end
  CHECK("highlights since 1.1.0 in 1.3.0: 1.3.0 and 1.2.0", versions(KS.WhatsNewSince("1.1.0", "1.3.0", false)) == "1.3.0 1.2.0", versions(KS.WhatsNewSince("1.1.0", "1.3.0", false)))
  CHECK("nothing new when you've seen this version", #KS.WhatsNewSince("1.3.0", "1.3.0", false) == 0)
  CHECK("a release build shows nothing newer than itself", versions(KS.WhatsNewSince("1.1.0", "1.2.0", false)) == "1.2.0")
  CHECK("a dev build past 1.2.0 shows the unreleased 1.3.0", versions(KS.WhatsNewSince("1.2.0", "v1.2.0-3-gabc1234", true)) == "1.3.0")
  CHECK("title: a dev build shows the coming version, not its last tag",
    KS.WhatsNewTitleVersion({ { v = "1.3.0" } }, "v1.2.0-3-gabc1234") == "1.3.0")
  CHECK("title: a fix-only patch keeps its own number", KS.WhatsNewTitleVersion({ { v = "1.2.0" } }, "1.2.1") == "1.2.1")
  CHECK("the highlights table is well formed", #KS.CheckWhatsNew(KS.WhatsNew[1].v, false) == 0, table.concat(KS.CheckWhatsNew(KS.WhatsNew[1].v, false), "; "))
  CHECK("...and the check catches an entry newer than the build", #KS.CheckWhatsNew("0.9.0", false) == 1)
  local db, fresh = StandingOrdersCustodianDB, KS.freshInstall
  KS.freshInstall = false
  db.lastSeenVersion = nil
  KS.CheckForWhatsNew()
  CHECK("an update from before the popup shows What's new", SOCustodianWhatsNew and SOCustodianWhatsNew.seen == KS.WhatsNew[1].v and db.lastSeenVersion == nil)
  SOCustodianWhatsNew:GetScript("OnHide")(SOCustodianWhatsNew)
  CHECK("closing it remembers the version", db.lastSeenVersion == KS.WhatsNew[1].v, db.lastSeenVersion)
  SOCustodianWhatsNew.seen = nil
  KS.CheckForWhatsNew()
  CHECK("...so it doesn't show again", rawget(SOCustodianWhatsNew, "seen") == nil)
  KS.freshInstall, db.lastSeenVersion = true, nil
  KS.CheckForWhatsNew()
  CHECK("a new install gets no What's new, and remembers the version", rawget(SOCustodianWhatsNew, "seen") == nil and db.lastSeenVersion == KS.WhatsNew[1].v, db.lastSeenVersion)
  KS.freshInstall = fresh
  CALL("/soc whatsnew", SlashCmdList.SOC, "whatsnew")
  CHECK("/soc whatsnew shows it again", SOCustodianWhatsNew.seen == KS.WhatsNew[1].v)
end

-- Last, since some words toggle things (debug, highlight): KS.COMMANDS lists every /soc word, and the handler
-- knows each one.
do
  -- Typed alone: a word that needs an argument (scope, a level, ...) says what's missing; any other word must do its
  -- own thing, so a listed word the handler doesn't know shows up as "needs more" where it shouldn't.
  local NEEDS = { scope = true, altclick = true, automail = true }
  local demo = KS.COMMANDS.demo -- /soc demo alone starts the tour: tested above
  KS.COMMANDS.demo = nil
  for word in pairs({ junk = 1, disenchant = 1, de = 1, mail = 1, normal = 1, lock = 1, locked = 1, onme = 1, always = 1 }) do NEEDS[word] = true end
  local open, wrong, n = KS.OpenSettings, {}, 0
  KS.OpenSettings = function() end
  for word in pairs(KS.COMMANDS or {}) do
    n = n + 1
    if word ~= "simple" and word ~= "intro" and word ~= "protect" then -- these ask first or open the intro (tested above)
      CHAT = {}
      CALL("/soc " .. word, SlashCmdList.SOC, word)
      local short = CHAT_HAS("needs more")
      if CHAT_HAS("Unknown command") or short ~= (NEEDS[word] == true) then wrong[#wrong + 1] = word end
    end
  end
  KS.OpenSettings = open
  KS.COMMANDS.demo = demo
  CHECK("KS.COMMANDS lists the words, levels and sets included", n >= 30 and KS.COMMANDS.locked and KS.COMMANDS.always and KS.COMMANDS.onme and KS.COMMANDS.de and KS.COMMANDS.highlight and KS.COMMANDS.selftest, n)
  CHECK("the slash handler knows every word in KS.COMMANDS", #wrong == 0, table.concat(wrong, " "))
  CHAT = {}
  CALL("/soc scope", SlashCmdList.SOC, "scope")
  CHECK("a known word missing what it needs says so", CHAT_HAS("/soc scope needs more"), CHAT[1])
end

-- LagLens reports (LagLensReports.lua): counts and state go to LagLens when it's there, and nothing breaks without it.
do
  local counts, marks = {}, 0
  LagLens = {
    Count = function(addon, key, n) counts[addon .. "/" .. key] = (counts[addon .. "/" .. key] or 0) + (n or 1) end,
    Mark = function() marks = marks + 1 end,
  }
  FIRE("BAG_UPDATE_DELAYED")
  RUN_TIMERS()
  KS.RefreshHighlights()
  CHECK("LagLens: a bag change counts a bag pass under the folder name", (counts["StandingOrders_Custodian/bag passes"] or 0) >= 1, counts["StandingOrders_Custodian/bag passes"])
  CHECK("LagLens: a tint pass is counted", (counts["StandingOrders_Custodian/tint passes"] or 0) >= 1)
  FIRE("MERCHANT_SHOW")
  RUN_TIMERS()
  counts = {}
  FIRE("BAG_UPDATE_DELAYED")
  CHECK("LagLens: a bag change at a vendor is one bag pass, with no tint pass besides", counts["StandingOrders_Custodian/bag passes"] == 1 and not counts["StandingOrders_Custodian/tint passes"], counts["StandingOrders_Custodian/tint passes"])
  FIRE("MERCHANT_CLOSED")
  RUN_TIMERS()
  local s = KS.LagState()
  CHECK("LagLens: state is numbers, booleans and short words", type(s.buttons) == "number" and type(s["tints on"]) == "boolean"
    and type(s.demo) == "boolean" and (s["tint place"] == "none" or s["tint place"] == "vendor" or s["tint place"] == "mail"), s["tint place"])
  -- A buyback that keeps failing (full bags, no gold) retries every 0.7 s: one mark for the run, a count per try.
  local buy, tries = BuybackItem, 0
  BuybackItem = function() tries = tries + 1 end
  KS.SetLevel(4540, L.LOCK, nil, { quiet = true })
  STUB_BUYBACK = { 4540 }
  marks = 0
  FIRE("MERCHANT_SHOW")
  RUN_TIMERS()
  CHECK("LagLens: a failing buyback marks its run once, however often it retries", tries >= 3 and marks == 1, tries .. " tries, " .. marks .. " marks")
  CHECK("LagLens: each buyback try is counted", (counts["StandingOrders_Custodian/buybacks"] or 0) == tries)
  FIRE("MERCHANT_CLOSED")
  BuybackItem, STUB_BUYBACK = buy, {}
  RUN_TIMERS()
  -- The tooltip line (a hook the profiler charges to the game) reports its own time and passes.
  local timed
  LagLens.Time = function(addon, ms) timed = addon == "StandingOrders_Custodian" and ms end
  KS.LagStop(KS.LagStart())
  CHECK("LagLens: the tooltip hook reports its time and a pass", type(timed) == "number" and timed >= 0 and (counts["StandingOrders_Custodian/tooltip passes"] or 0) == 1, timed)
  LagLens = nil
  CALL("bag refresh without LagLens", function() FIRE("BAG_UPDATE_DELAYED"); RUN_TIMERS(); KS.LagMark("x"); KS.LagStop(KS.LagStart()) end)
end

-- Settings during a fight: the game blocks opening them, so Custodian says so once and opens them when it ends.
do
  local opened, inFight = 0, true
  local open, lockdown = Settings and Settings.OpenToCategory, InCombatLockdown
  Settings = Settings or {}
  Settings.OpenToCategory = function() opened = opened + 1 end
  InCombatLockdown = function() return inFight end
  CHAT = {}
  KS.OpenSettings()
  KS.OpenSettings()
  local lines = 0
  for _, l in ipairs(CHAT) do if tostring(l):find("during a fight") then lines = lines + 1 end end
  CHECK("settings in a fight: not opened, one chat line", opened == 0 and lines == 1, opened .. " opened, " .. lines .. " lines")
  inFight = false
  local real, again = KS.OpenSettings, 0
  KS.OpenSettings = function() again = again + 1 end
  FIRE("PLAYER_REGEN_ENABLED")
  CHECK("settings in a fight: they open when it ends", again == 1, again)
  FIRE("PLAYER_REGEN_ENABLED")
  CHECK("settings in a fight: only once", again == 1, again)
  KS.OpenSettings, Settings.OpenToCategory, InCombatLockdown = real, open, lockdown
end
