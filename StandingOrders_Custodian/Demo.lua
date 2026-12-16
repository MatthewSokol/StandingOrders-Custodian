-- Custodian: the demo tour (/soc demo). It shows made-up marks on a demo bag of real game items (DemoBag.lua) and
-- walks you through each feature in the real frames, one step at a time, with a tour panel beside each step's window (the step's lines, Back,
-- Next, End tour).
--
-- It never costs anything (wow-mod-dev references/demo.md):
--   * In-memory data only: the tour swaps in a copy of the saved data (KS.SwapData), so marks and settings you change
--     during it are thrown away, and the real tables come back when it ends, at /reload and at logout.
--   * It never relies on what you carry: its marks are on the demo bag's items, the same on every character, and
--     during it your own marks are put aside (the copy starts with none), so every screenshot can be staged anywhere.
--   * One guard refuses every item-losing action while it runs (KS.DemoGuard, called from KS.Guard), the disenchant
--     cover takes every bag slot, and buybacks, the bank guard and auto-marks pause.
--   * Opening a vendor, the mailbox, the bank, a trade or the auction house ends the tour first, so nothing acts on
--     demo marks.
--   * Every Custodian window shows a DEMO marker (the dev-only screenshot mode, DemoShots.lua, can hide it).

local KS = StandingOrdersCustodian
local L = KS.LEVELS
local C = C_Container
local GetItemInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
local NUM_BAGS = NUM_BAG_SLOTS or 4

local function Say(msg, ...) KS.Print("|cffffd100Tour:|r " .. msg, ...) end -- pipes:ok (tour lines print at any chat logging level)

local function Copy(t, seen)
  if type(t) ~= "table" then return t end
  seen = seen or {}
  if seen[t] then return seen[t] end
  local c = {}
  seen[t] = c
  for k, v in pairs(t) do c[Copy(k, seen)] = Copy(v, seen) end
  return c
end

local function Link(id) return select(2, GetItemInfo(id)) or ("item:" .. id) end

---------------------------------------------------------------------------------------------------
-- The DEMO marker on every Custodian window (created when the window first exists, shown while the tour runs).

local WINDOWS = { "SOCustodianMarks", "SOCustodianMarkMenu", "SOCustodianIconCompare", "SOCustodianIntro",
  "SOCustodianSettings", "SOCustodianTour", "SOCustodianDemoBag" }
local markers = {}

function KS.DemoMarkerShown() return KS.demo ~= nil and not KS.demo.shots end

local function Markers()
  local on = KS.DemoMarkerShown()
  for _, name in ipairs(WINDOWS) do
    local w = _G[name]
    if type(w) == "table" and w.CreateFontString then
      local m = markers[name]
      if not m and on then
        -- The tour panel's marker sits in its title row (the title stops 64 px short of the right edge for it), so it
        -- never covers the step's text; the other windows keep it below their close button.
        local tour = name == "SOCustodianTour"
        m = w:CreateFontString(nil, "OVERLAY", tour and "GameFontNormal" or "GameFontNormalLarge")
        m:SetPoint("TOPRIGHT", w, "TOPRIGHT", tour and -10 or -28, tour and -10 or -28)
        m:SetText("|cffff8000DEMO|r") -- pipes:ok
        markers[name] = m
      end
      if m then m[on and "Show" or "Hide"](m) end
    end
  end
end
KS.DemoMarkers = Markers

---------------------------------------------------------------------------------------------------
-- The guard: while the tour runs, nothing that would lose an item goes ahead (KS.Guard calls this first).

local VERB = { sell = "sold", destroy = "destroyed", disenchant = "disenchanted", trade = "traded", mail = "mailed",
  bank = "banked", auction = "put up for auction" }

-- Always returns true (refused). quiet: no message (the self-test).
function KS.DemoGuard(id, link, action, level, quiet)
  if quiet then return true end
  level = (type(level) == "number") and level or KS.GetLevel(id)
  link = link or (id and Link(id)) or "That item"
  local msg
  if level >= L.CONFIRM or (level == L.DISENCHANT and action == "sell") then
    msg = ((KS.DemoMarkerShown() and "DEMO: " or "") .. "%s is %s, so Custodian stops this. Nothing is %s during the tour.")
      :format(link, KS.NAMES[level], VERB[action] or "lost") -- screenshot mode drops the marker
  else
    msg = "Not during the tour: end it first (/soc demo off)."
  end
  UIErrorsFrame:AddMessage(msg, 1, 0.2, 0.2)
  KS.Print("|cffff4040%s|r", msg) -- pipes:ok
  return true
end

---------------------------------------------------------------------------------------------------
-- The tour

local function CloseWindows()
  for _, name in ipairs({ "SOCustodianMarks", "SOCustodianMarkMenu", "SOCustodianIconCompare", "SOCustodianIntro",
    "SOCustodianDemoBag" }) do
    local w = _G[name]
    if type(w) == "table" and w.Hide then w:Hide() end
  end
  for _, name in ipairs({ "SettingsPanel", "InterfaceOptionsFrame" }) do
    local w = _G[name]
    if type(w) == "table" and w.IsShown and w:IsShown() and HideUIPanel then pcall(HideUIPanel, w) end
  end
end

local function SetTint(place)
  if KS.demo then KS.demo.tint = place end
  if KS.RefreshHighlights then KS.RefreshHighlights() end
end


local function Name(level)
  local id = KS.demo and KS.demo.shown[level]
  return id and Link(id) or ("an item marked " .. KS.NAMES[level])
end

-- One step per main feature, in the README's order. show() stages it and returns its lines (shown in the tour panel
-- and repeated in chat); frames: the windows it shows, the first one open is the one the panel sits beside.
local STEPS = {
  { key = "marks", title = "Marks on items", frames = { "SOCustodianDemoBag" }, show = function()
    KS.ShowDemoBag()
    return { "This demo bag shows each mark: coin Junk, sparkle Disenchant, letter Mail, key Locked, purple diamond Always on me. Hover an item: its tooltip says its mark.",
      "The marks are made up, and your own are put aside until the tour ends." }
  end },
  { key = "click", title = "Alt+Click", frames = { "SOCustodianDemoBag" }, show = function()
    KS.ShowDemoBag()
    return { "In your bags, Alt+Click changes a mark. " .. KS.ClickText(),
      "A new mark goes to all your characters, this one, or just that copy: Default marking in the settings decides. Soulbound items are always marked one copy at a time. Alt+Shift+Left-click moves a mark between all characters and this character only.",
      "Try it here on the demo bag: changes during the tour aren't kept." }
  end },
  { key = "menu", title = "The mark menu", frames = { "SOCustodianMarkMenu" }, show = function()
    local id = KS.demo.shown[L.LOCK] or KS.demo.shown[L.JUNK] or 6948
    KS.ShowMarkMenu(id, Link(id))
    return { "The mark menu lists every mark with its icon, the current one ticked. Open it for any item with /soc mark <item>, or make Alt+Click open it: /soc altclick menu." }
  end },
  { key = "list", title = "Marked items", frames = { "SOCustodianMarks" }, show = function()
    KS.ShowMarkList()
    return { "/soc list shows every marked item plus your bags, most protected first. Type in the search box (a name, or \"locked\", \"junk\"...).",
      "Change a mark with the dropdowns: This character, All characters, and Mark, the one that counts." }
  end },
  { key = "guards", title = "Guards", frames = { "SOCustodianDemoBag" }, show = function()
    KS.ShowDemoBag(nil, true)
    return { ("Locked and Always on me items can't be sold (they're bought straight back), disenchanted, destroyed, traded or mailed. With Disenchant ready, their slots turn red like these: click %s to try."):format(Name(L.LOCK)),
      "During the tour nothing is sold, destroyed or disenchanted at all, and opening a vendor or the mailbox ends it." }
  end },
  { key = "tints", title = "Vendor and mailbox tints", frames = { "SOCustodianDemoBag" }, show = function()
    KS.ShowDemoBag("vendor")
    SetTint("vendor")
    return { "At a vendor your bags show what can't be sold in red and Junk in blue (shown here without a vendor). At the mailbox, red can't be mailed and Mail is blue: /soc demo mailtints.",
      "Turn it off with /soc highlight off." }
  end },
  { key = "automarks", title = "Auto-marks", frames = { "SettingsPanel", "InterfaceOptionsFrame" }, show = function()
    KS.OpenSettings()
    return { "New items are marked for you: on a new install, gray items become Junk. Tick Show advanced options for the other rules: white gear, gear this class can't use, crafting materials and Bind on Equip gear.",
      "Settings you change during the tour aren't kept." }
  end },
  { key = "icons", title = "Mark icon styles", frames = { "SOCustodianIconCompare" }, show = function()
    KS.ShowIconCompare()
    return { "Pick how marks look: Game icons or Addon icons, shown over the demo bag's items. Size, corner and opacity are under Mark icons in /soc settings (advanced options)." }
  end },
  { key = "done", title = "You're set", show = function()
    return { "That's the tour. To start for real, Alt+Click an item in your bags, or open /soc settings.",
      "/soc demo replays the tour, and /soc help lists every command. Next ends the tour and brings your own marks back." }
  end },
}
KS.DEMO_STEPS = STEPS -- for the smoke test

-- Scenarios outside the tour, for screenshots and checks (/soc demo <name>, listed by /soc demo steps).
local EXTRA = {
  { key = "mailtints", title = "Mailbox tints", frames = { "SOCustodianDemoBag" }, show = function()
    KS.ShowDemoBag("mail")
    SetTint("mail")
    return { "At the mailbox: red can't be mailed (Locked, Always on me), blue is marked Mail." }
  end },
  { key = "advanced", title = "Advanced options", frames = { "SettingsPanel", "InterfaceOptionsFrame" }, show = function()
    KS.SetShowAdvanced(true) -- the tour's copy of your settings
    KS.OpenSettings()
    if KS.RefreshSettings then KS.RefreshSettings() end
    return { "The advanced options: the Alt+Click sequence, more auto-marks, Default marking (Account wide, Per character, Per copy), chat logging, mark icons and equipment sets." }
  end },
}
KS.DEMO_EXTRA = EXTRA

local panel
local PANEL_W, TEXT_W = 320, 296

-- The panel's place (wow-mod-dev demo.md 2): beside the right edge of the window the step shows, so it moves with it
-- (beside its left edge when there's no room on the right), or at the top center for a step with none. Players can
-- drag it; the next step places it again.
local function Place(step)
  if not panel then return end
  local target
  for _, name in ipairs(step.frames or {}) do
    local w = _G[name]
    if type(w) == "table" and w.IsVisible and w:IsVisible() then target = w break end
  end
  panel:ClearAllPoints()
  if not target then return panel:SetPoint("TOP", UIParent, "TOP", 0, -110) end
  local right, screen = target.GetRight and target:GetRight(), UIParent.GetRight and UIParent:GetRight()
  if right and screen and right + PANEL_W + 8 > screen then
    panel:SetPoint("TOPRIGHT", target, "TOPLEFT", -8, 0)
  else
    panel:SetPoint("TOPLEFT", target, "TOPRIGHT", 8, 0)
  end
end

local function BuildPanel()
  panel = CreateFrame("Frame", "SOCustodianTour", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
  panel:SetSize(PANEL_W, 74)
  panel:SetPoint("TOP", UIParent, "TOP", 0, -110)
  panel:SetFrameStrata("FULLSCREEN_DIALOG")
  panel:SetClampedToScreen(true)
  panel:EnableMouse(true)
  panel:SetMovable(true)
  panel:RegisterForDrag("LeftButton")
  panel:SetScript("OnDragStart", panel.StartMoving)
  panel:SetScript("OnDragStop", panel.StopMovingOrSizing)
  local bg = panel:CreateTexture(nil, "BACKGROUND")
  bg:SetAllPoints()
  bg:SetColorTexture(0.05, 0.05, 0.08, 0.95)
  if panel.SetBackdrop then
    panel:SetBackdrop({ edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 14,
      insets = { left = 3, right = 3, top = 3, bottom = 3 } })
  end
  local icon = panel:CreateTexture(nil, "OVERLAY")
  icon:SetSize(16, 16)
  icon:SetPoint("TOPLEFT", 10, -9)
  icon:SetTexture(KS.ICON)
  panel.title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  panel.title:SetPoint("LEFT", icon, "RIGHT", 6, 0)
  panel.title:SetPoint("RIGHT", panel, "RIGHT", -64, 0)
  panel.title:SetJustifyH("LEFT")
  panel.text = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  panel.text:SetPoint("TOPLEFT", 12, -32)
  panel.text:SetWidth(TEXT_W)
  panel.text:SetJustifyH("LEFT")
  panel.text:SetSpacing(2)
  local function Button(text, x, fn)
    local b = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    b:SetSize(88, 22)
    b:SetPoint("BOTTOMLEFT", x, 10)
    b:SetText(text)
    b:SetScript("OnClick", fn)
    return b
  end
  panel.back = Button("Back", 12, function() KS.DemoCommand("back") end)
  panel.next = Button("Next", 116, function() KS.DemoCommand("next") end)
  panel.stop = Button("End tour", 220, function() KS.DemoCommand("off") end)
end

local function Go(i)
  local d = KS.demo
  i = math.max(1, math.min(#STEPS, i))
  d.step = i
  CloseWindows()
  SetTint(nil)
  if not panel then BuildPanel() end
  local step = STEPS[i]
  panel.title:SetText(("Custodian tour %d/%d: %s"):format(i, #STEPS, step.title))
  if panel.back.SetEnabled then panel.back:SetEnabled(i > 1) end
  panel.next:SetText(i == #STEPS and "Finish" or "Next")
  local ok, lines = pcall(step.show)
  lines = ok and lines or { "This step couldn't open its window: " .. tostring(lines) }
  panel.text:SetText(table.concat(lines, "\n\n"))
  panel:SetHeight(math.max(74, (panel.text:GetStringHeight() or 0) + 76))
  panel:Show()
  Place(step)
  C_Timer.After(0, function() if KS.demo and KS.demo.step == i then Place(step) end end) -- once the window has its size
  Say("|cffffffff%d/%d %s|r", i, #STEPS, step.title) -- pipes:ok
  for _, line in ipairs(lines) do Say("%s", line) end
  if i < #STEPS then Say("Next: the Next button, or /soc demo next.") end
  if KS.RefreshBagIcons then KS.RefreshBagIcons() end
  Markers()
end

-- An extra scenario: shown like a step, outside the count (Next goes on with the tour from where it was).
local function GoExtra(step)
  CloseWindows()
  SetTint(nil)
  if not panel then BuildPanel() end
  panel.title:SetText(("Custodian tour: %s"):format(step.title))
  local ok, lines = pcall(step.show)
  lines = ok and lines or { "This scenario couldn't open its window: " .. tostring(lines) }
  panel.text:SetText(table.concat(lines, "\n\n"))
  panel:SetHeight(math.max(74, (panel.text:GetStringHeight() or 0) + 76))
  panel:Show()
  Place(step)
  C_Timer.After(0, function() if KS.demo then Place(step) end end)
  for _, line in ipairs(lines) do Say("%s", line) end
  Markers()
end

local function Start()
  if KS.demo then return true end
  if InCombatLockdown and InCombatLockdown() then KS.Err("The tour can't start in combat.") return false end
  for _, name in ipairs({ "MerchantFrame", "MailFrame", "BankFrame", "TradeFrame", "AuctionFrame", "AuctionHouseFrame" }) do
    local w = _G[name]
    if type(w) == "table" and w.IsShown and w:IsShown() then
      KS.Err("Close the vendor, mailbox, bank, trade or auction house first: the tour can't run while items can leave your bags.")
      return false
    end
  end
  local realDB, realCDB = StandingOrdersCustodianDB, StandingOrdersCustodianCharDB
  if not (realDB and realCDB) then return false end
  local demoDB, demoCDB = Copy(realDB), Copy(realCDB)
  -- Your own marks are put aside: the tour's marks are the demo bag's (DemoBag.lua), the same on every character.
  demoDB.items, demoCDB.items, demoDB.copyMarks = {}, {}, {}
  -- The tour shows Alt+Click moving the mark along the sequence even if you have it open the menu (/soc altclick
  -- menu): the menu has its own step. Your setting is untouched (this is the tour's copy).
  demoDB.altClick = "cycle"
  local shown = KS.SeedDemoMarks(demoDB, demoCDB)
  KS.demo = { realDB = realDB, realCDB = realCDB, shown = shown, step = 1 }
  KS.SwapData(demoDB, demoCDB)
  Say("Demo started: made-up marks on a demo bag and in your real windows. Nothing you do in it is kept, and nothing can be sold, destroyed or mailed.")
  return true
end

-- Ends the tour and puts the real data back. why: the chat line (nil at logout).
function KS.EndDemo(why)
  local d = KS.demo
  if not d then return end
  KS.SwapData(d.realDB, d.realCDB)
  KS.demo = nil
  if panel then panel:Hide() end
  CloseWindows()
  SetTint(nil)
  if KS.RefreshSets then KS.RefreshSets() end -- real sets again (a change on the tour's made-up sets cleared them)
  if KS.RefreshBagIcons then KS.RefreshBagIcons() end
  if KS.RefreshMarkList then pcall(KS.RefreshMarkList) end
  Markers()
  if why then Say("%s", why) end
end

local function StepOf(word)
  for i, s in ipairs(STEPS) do if s.key == word then return i end end
end
local function ExtraOf(word)
  for _, s in ipairs(EXTRA) do if s.key == word then return s end end
end

-- /soc demo [next|back|off|steps|<scenario>]
function KS.DemoCommand(rest)
  local word = (rest or ""):lower():match("^%s*(%S*)")
  if word == "off" or word == "end" or word == "stop" then
    if KS.demo then KS.EndDemo("Tour over: your own marks are back. /soc demo replays it.")
    else KS.Print("The tour isn't running. /soc demo starts it.") end
  elseif word == "steps" then
    local names = {}
    for _, st in ipairs(STEPS) do names[#names + 1] = st.key end
    local extra = {}
    for _, st in ipairs(EXTRA) do extra[#extra + 1] = st.key end
    KS.Print("Tour steps: %s; more scenarios: %s (/soc demo <name> shows one).", table.concat(names, ", "), table.concat(extra, ", "))
  elseif word == "shots" then
    if KS.DemoShots then KS.DemoShots() else KS.Print("Screenshot mode is only in development builds.") end
  elseif word == "next" or word == "back" then
    if not KS.demo then return KS.Print("The tour isn't running. /soc demo starts it.") end
    local i = KS.demo.step + (word == "next" and 1 or -1)
    if i > #STEPS then return KS.EndDemo("Tour over: your own marks are back. /soc demo replays it.") end
    Go(i)
  elseif word == "" then
    if Start() then Go(KS.demo.step) end
  elseif StepOf(word) then
    if Start() then Go(StepOf(word)) end
  elseif ExtraOf(word) then
    if Start() then GoExtra(ExtraOf(word)) end
  else
    KS.Print("Unknown tour step \"%s\". /soc demo steps lists them.", word)
  end
end

function KS.IsDemo() return KS.demo ~= nil end -- for other addons: true while the tour's made-up marks are in use

-- Windows where items can leave your bags end the tour (Custodian.lua's own events end it first too, so nothing of
-- Custodian acts on demo marks), and logging out or /reload puts the real data back before it's saved.
local ENDS = { MERCHANT_SHOW = "a vendor", MAIL_SHOW = "the mailbox", BANKFRAME_OPENED = "the bank", TRADE_SHOW = "a trade",
  AUCTION_HOUSE_SHOW = "the auction house", GUILDBANKFRAME_OPENED = "the guild bank" }
KS.DEMO_ENDS = ENDS
local f = CreateFrame("Frame")
for event in pairs(ENDS) do pcall(f.RegisterEvent, f, event) end
f:RegisterEvent("PLAYER_LOGOUT")
f:SetScript("OnEvent", function(_, event)
  if not KS.demo then return end
  if event == "PLAYER_LOGOUT" then return KS.EndDemo(nil) end
  KS.EndDemo(("You opened %s, so the tour ended: your own marks are back and work as usual."):format(ENDS[event]))
end)
