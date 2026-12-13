-- Custodian: the demo tour (/soc demo). It puts made-up marks on items in your bags and walks you through each
-- feature in the real frames, one step at a time, with a tour panel beside each step's window (the step's lines, Back,
-- Next, End tour).
--
-- It never costs anything (wow-mod-dev references/demo.md):
--   * In-memory data only: the tour swaps in a copy of the saved data (KS.SwapData), so marks and settings you change
--     during it are thrown away, and the real tables come back when it ends, at /reload and at logout.
--   * Demo marks go only on items with no mark of their own, so nothing you protect is ever lowered.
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
-- Demo marks: on items in your bags that have no mark (so a real mark is never lowered), one of each kind where
-- your bags allow, plus a few common items for the Marked items window.

local EXTRA = { { 6948, L.ONME }, { 2589, L.MAIL, "char" }, { 4306, L.MAIL, "char" }, { 2770, L.MAIL }, { 4865, L.JUNK } }

local function Pick(id)
  local _, _, quality, _, _, _, _, _, equipLoc, _, _, classID = GetItemInfo(id)
  if id == 6948 then return L.ONME end
  if quality == 0 then return L.JUNK end
  if classID == 7 then return L.MAIL end
  if equipLoc and equipLoc ~= "" then return (quality or 0) >= 2 and L.DISENCHANT or L.LOCK end
end

-- Runs on the real data, before the swap. Returns { [level] = itemID } for the tour's lines.
-- Every kind should show in your bags, even when auto-marks have marked nearly everything: a kind your bags already
-- have a real mark of counts as shown; otherwise an unmarked item gets it; otherwise Locked, Always on me and
-- Disenchant may go on an item whose own mark protects less (Junk or Mail: raising protection, never lowering it).
local function Stage(demoDB, demoCDB)
  local shown, free, used, real, lower = {}, {}, {}, {}, {}
  for bag = 0, NUM_BAGS do
    for slot = 1, (C.GetContainerNumSlots(bag) or 0) do
      local info = C.GetContainerItemInfo(bag, slot)
      local id = info and info.itemID
      if id and not used[id] then
        used[id] = true
        local level, own = KS.GetSlotLevel(bag, slot), KS.GetLevel(id)
        if level == L.NORMAL and own == L.NORMAL then
          local want = Pick(id)
          if want and not shown[want] then
            shown[want] = id
          else
            free[#free + 1] = id
          end
        elseif level == own then -- an item mark (not a copy's own mark, which an item mark couldn't change)
          real[level] = real[level] or id
          if level < L.NORMAL then lower[#lower + 1] = { id = id, level = level } end
        end
      end
    end
  end
  local raised = {}
  for _, level in ipairs({ L.LOCK, L.JUNK, L.MAIL, L.ONME, L.DISENCHANT }) do
    if not shown[level] then
      if real[level] then
        shown[level], raised[real[level]] = real[level], true -- already marked so: nothing to stage
      elseif #free > 0 then
        shown[level] = table.remove(free, 1)
      else
        for k, e in ipairs(lower) do
          if e.level < level and not raised[e.id] then
            shown[level], raised[e.id] = e.id, true
            table.remove(lower, k)
            break
          end
        end
      end
    end
  end
  for level, id in pairs(shown) do
    if level ~= KS.GetLevel(id) then
      -- This character's mark wins over an account one, so a raised item shows its demo mark.
      if level == L.MAIL or KS.GetLevel(id) ~= L.NORMAL then demoCDB.items[id] = level else demoDB.items[id] = level end
    end
  end
  for _, e in ipairs(EXTRA) do
    local id, level, scope = e[1], e[2], e[3]
    if not used[id] and KS.GetLevel(id) == L.NORMAL then
      if scope == "char" then demoCDB.items[id] = level else demoDB.items[id] = level end
      shown[level] = shown[level] or id
    end
  end
  return shown
end

---------------------------------------------------------------------------------------------------
-- The DEMO marker on every Custodian window (created when the window first exists, shown while the tour runs).

local WINDOWS = { "SOCustodianMarks", "SOCustodianMarkMenu", "SOCustodianIconCompare", "SOCustodianIntro",
  "SOCustodianSettings", "SOCustodianTour" }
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
-- Demo tooltips are drawn here (wow-mod-dev demo.md 4): during the tour a bag item's tooltip is rebuilt from its
-- icon, name and quality plus its demo mark, after the game and every other addon have filled it, so no other
-- addon's lines (prices, alt counts, character names) show in a tour screenshot.

function KS.DemoTooltip(tip, bag, slot)
  if not KS.demo or tip ~= GameTooltip or not (bag and slot) then return end
  local info = C.GetContainerItemInfo(bag, slot)
  local id = info and info.itemID
  if not id then return end
  local name, _, quality, _, _, _, _, _, _, icon = GetItemInfo(id)
  local r, g, b = 1, 1, 1
  if quality and GetItemQualityColor then r, g, b = GetItemQualityColor(quality) end
  tip:ClearLines()
  tip:SetText((icon and ("|T%s:16|t "):format(icon) or "") .. (name or ("Item " .. id)), r, g, b) -- pipes:ok (a texture code)
  local level = KS.GetSlotLevel(bag, slot)
  if level ~= L.NORMAL then
    tip:AddLine("Standing Orders: " .. KS.LevelText(level) .. " |cffff8000(DEMO)|r") -- pipes:ok
  end
  tip:AddLine("Tour tooltip: other addons' lines come back when the tour ends.", 0.6, 0.6, 0.6, true)
  tip:Show()
end
if GameTooltip and hooksecurefunc then hooksecurefunc(GameTooltip, "SetBagItem", KS.DemoTooltip) end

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
    msg = ("DEMO: %s is %s, so Custodian stops this. Nothing is %s during the tour."):format(link, KS.NAMES[level],
      VERB[action] or "lost")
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
  for _, name in ipairs({ "SOCustodianMarks", "SOCustodianMarkMenu", "SOCustodianIconCompare", "SOCustodianIntro" }) do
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

local function Bags() if OpenAllBags then pcall(OpenAllBags) end end

local function Name(level)
  local id = KS.demo and KS.demo.shown[level]
  return id and Link(id) or ("an item marked " .. KS.NAMES[level])
end

-- One step per main feature, in the README's order. show() stages it and returns its lines (shown in the tour panel
-- and repeated in chat); frames: the windows it shows, the first one open is the one the panel sits beside.
local STEPS = {
  { key = "marks", title = "Marks in your bags", frames = { "ContainerFrameCombinedBags", "ContainerFrame1" }, show = function()
    Bags()
    return { "Some items in your bags have demo marks now: coin Junk, sparkle Disenchant, letter Mail, key Locked, purple diamond Always on me. Hover one: its tooltip says its mark.",
      "They're for the tour only: your own marks come back when it ends." }
  end },
  { key = "click", title = "Alt+Click", frames = { "ContainerFrameCombinedBags", "ContainerFrame1" }, show = function()
    Bags()
    return { "Change a mark with Alt+Click in your bags. " .. KS.ClickText(),
      "Try it on any item: changes during the tour aren't kept. Alt+Shift+Left-click moves a mark between all characters and this character only." }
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
  { key = "guards", title = "Guards", frames = { "ContainerFrameCombinedBags", "ContainerFrame1" }, show = function()
    Bags()
    return { ("Locked and Always on me items can't be sold (they're bought straight back), disenchanted, destroyed, traded or mailed. Try it: drag %s out of your bags to destroy it."):format(Name(L.LOCK)),
      "During the tour nothing is sold, destroyed or disenchanted at all, and opening a vendor or the mailbox ends it." }
  end },
  { key = "tints", title = "Vendor and mailbox tints", frames = { "ContainerFrameCombinedBags", "ContainerFrame1" }, show = function()
    Bags()
    SetTint("vendor")
    return { "At a vendor your bags show what can't be sold in red and Junk in blue (shown here without a vendor). At the mailbox, red can't be mailed and Mail is blue.",
      "Turn it off with /soc highlight off." }
  end },
  { key = "automarks", title = "Auto-marks", frames = { "SettingsPanel", "InterfaceOptionsFrame" }, show = function()
    KS.OpenSettings()
    return { "New items are marked for you: on a new install, gray items become Junk. Tick Show advanced options for the other rules: white gear, gear this class can't use, crafting materials and Bind on Equip gear.",
      "Settings you change during the tour aren't kept." }
  end },
  { key = "icons", title = "Mark icon styles", frames = { "SOCustodianIconCompare" }, show = function()
    KS.ShowIconCompare()
    return { "Pick how marks look: Game icons or Addon icons, shown over items from your bags. Size, corner and opacity are under Mark icons in /soc settings (advanced options)." }
  end },
  { key = "done", title = "You're set", show = function()
    return { "That's the tour. To start for real, Alt+Click an item in your bags, or open /soc settings.",
      "/soc demo replays the tour, and /soc help lists every command. Next ends the tour and brings your own marks back." }
  end },
}
KS.DEMO_STEPS = STEPS -- for the smoke test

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
  demoDB.items, demoCDB.items = demoDB.items or {}, demoCDB.items or {}
  -- The tour shows Alt+Click moving the mark along the sequence even if you have it open the menu (/soc altclick
  -- menu): the menu has its own step. Your setting is untouched (this is the tour's copy).
  demoDB.altClick = "cycle"
  local shown = Stage(demoDB, demoCDB)
  KS.demo = { realDB = realDB, realCDB = realCDB, shown = shown, step = 1 }
  KS.SwapData(demoDB, demoCDB)
  Say("Demo started: made-up marks in your real windows. Nothing you do in it is kept, and nothing can be sold, destroyed or mailed.")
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
  if KS.RefreshBagIcons then KS.RefreshBagIcons() end
  if KS.RefreshMarkList then pcall(KS.RefreshMarkList) end
  Markers()
  if why then Say("%s", why) end
end

local function StepOf(word)
  for i, s in ipairs(STEPS) do if s.key == word then return i end end
end

-- /soc demo [next|back|off|list|<scenario>]
function KS.DemoCommand(rest)
  local word = (rest or ""):lower():match("^%s*(%S*)")
  if word == "off" or word == "end" or word == "stop" then
    if KS.demo then KS.EndDemo("Tour over: your own marks are back. /soc demo replays it.")
    else KS.Print("The tour isn't running. /soc demo starts it.") end
  elseif word == "list" then
    local names = {}
    for _, s in ipairs(STEPS) do names[#names + 1] = s.key end
    KS.Print("Tour steps: %s (/soc demo <step> jumps to one).", table.concat(names, ", "))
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
  else
    KS.Print("Unknown tour step \"%s\". /soc demo list shows them.", word)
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
