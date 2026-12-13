-- Custodian: the What's new popup (wow-mod-dev references/whats-new.md). After an update it shows, once, the highlights
-- of every version since the one you last saw (StandingOrdersCustodianDB.lastSeenVersion), with Take the tour
-- (/soc demo) and Close. A new install gets the intro instead (Custodian.lua: it has Take the tour too). /soc whatsnew
-- shows it again.

local KS = StandingOrdersCustodian
local ADDON = ...

-- Highlights, newest first: at most 3 short lines per version, in players' words (from the changelog's Added and
-- Changed bullets). A fix-only version adds none. Add a version's lines when its candidate is made.
KS.WhatsNew = {
  { v = "1.3.0", "A two-minute tour of every feature: type /soc demo (nothing in it is kept)." },
  { v = "1.2.0", "Disenchant mark: kept from vendors, free to disenchant.",
    "Per-copy marks: a soulbound item is marked one copy at a time.",
    "At a vendor or the mailbox, red shows what can't go and blue what's marked for it." },
  { v = "1.1.0", "Marked items window (/soc list) with search, and a mark menu.",
    "Pick your mark icons: the game's or Custodian's own (/soc icon compare)." },
}
-- Installs from before this popup have no lastSeenVersion: they show what came after the last release before it.
local BEFORE_POPUP = "1.1.0"
local MAX_LINES = 8

local function Parse(v)
  local a, b, c = tostring(v or ""):match("(%d+)%.(%d+)%.(%d+)")
  if a then return tonumber(a) * 1000000 + tonumber(b) * 1000 + tonumber(c) end
end

local function Running()
  local v = (C_AddOns and C_AddOns.GetAddOnMetadata and C_AddOns.GetAddOnMetadata(ADDON, "Version"))
    or (GetAddOnMetadata and GetAddOnMetadata(ADDON, "Version")) or ""
  return v, KS.IsDevVersion and KS.IsDevVersion(v)
end

-- The entries newer than since (a version string, or nil for all) that this build has: up to the running version, or
-- all of them in a development build (it carries the unreleased work the newest entry describes). Returns the
-- entries and the newest version among them.
function KS.WhatsNewSince(since, running, dev)
  local from, upto = Parse(since) or 0, (not dev) and Parse(running) or nil
  local list, newest = {}, nil
  for _, e in ipairs(KS.WhatsNew) do
    local n = Parse(e.v)
    if n and n > from and (not upto or n <= upto) then
      list[#list + 1] = e
      newest = newest or e.v
    end
  end
  return list, newest
end

-- The self-test's checks: versions descending and X.Y.Z, 1 to 3 lines of at most 90 characters, and (in a release
-- build) the newest entry not newer than this version. Returns a list of problems (empty when all is well).
function KS.CheckWhatsNew(running, dev)
  local problems, last = {}, nil
  for i, e in ipairs(KS.WhatsNew) do
    local n = Parse(e.v)
    if not (n and e.v:match("^%d+%.%d+%.%d+$")) then problems[#problems + 1] = ("entry %d: %s isn't X.Y.Z"):format(i, tostring(e.v)) end
    if n and last and n >= last then problems[#problems + 1] = e.v .. " isn't older than the entry above it" end
    last = n or last
    if #e < 1 or #e > 3 then problems[#problems + 1] = ("%s has %d lines (1 to 3)"):format(e.v, #e) end
    for _, line in ipairs(e) do
      if #line > 90 then problems[#problems + 1] = ("%s: a line has %d characters (90 at most)"):format(e.v, #line) end
    end
  end
  local top, mine = KS.WhatsNew[1] and Parse(KS.WhatsNew[1].v), Parse(running)
  if not dev and top and mine and top > mine then
    problems[#problems + 1] = ("the newest entry (%s) is newer than this version (%s)"):format(KS.WhatsNew[1].v, running)
  end
  return problems
end

---------------------------------------------------------------------------------------------------
-- The popup

local win

local function Build()
  win = CreateFrame("Frame", "SOCustodianWhatsNew", UIParent, "BasicFrameTemplateWithInset")
  win:SetSize(380, 200)
  win:SetPoint("CENTER", 0, 80)
  win:SetFrameStrata("DIALOG")
  win:SetClampedToScreen(true)
  win:EnableMouse(true)
  win:SetMovable(true)
  win:RegisterForDrag("LeftButton")
  win:SetScript("OnDragStart", win.StartMoving)
  win:SetScript("OnDragStop", win.StopMovingOrSizing)
  win.title = win:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  win.title:SetPoint("TOP", 8, -5)
  local icon = win:CreateTexture(nil, "OVERLAY")
  icon:SetSize(16, 16)
  icon:SetPoint("RIGHT", win.title, "LEFT", -4, 0)
  icon:SetTexture(KS.ICON)
  win.text = win:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  win.text:SetPoint("TOPLEFT", 20, -36)
  win.text:SetWidth(340)
  win.text:SetJustifyH("LEFT")
  win.text:SetSpacing(3)
  local tour = CreateFrame("Button", nil, win, "UIPanelButtonTemplate")
  tour:SetSize(120, 24)
  tour:SetPoint("BOTTOMLEFT", 18, 14)
  tour:SetText("Take the tour")
  tour:SetScript("OnClick", function()
    win:Hide() -- saves lastSeenVersion first: the tour works on a copy of the saved data
    KS.DemoCommand("")
  end)
  local close = CreateFrame("Button", nil, win, "UIPanelButtonTemplate")
  close:SetSize(100, 24)
  close:SetPoint("BOTTOMRIGHT", -18, 14)
  close:SetText("Close")
  close:SetScript("OnClick", function() win:Hide() end)
  win:SetScript("OnHide", function()
    local db = StandingOrdersCustodianDB
    if db and win.seen and not KS.demo then db.lastSeenVersion = win.seen end
  end)
  tinsert(UISpecialFrames, "SOCustodianWhatsNew") -- Escape closes it (and counts as seen)
end

-- Shows the highlights in list (entries, newest first); seen: the version to remember when it closes.
local function Show(list, seen, heading)
  if not win then Build() end
  local lines, n, more = {}, 0, false
  for _, e in ipairs(list) do
    if n >= MAX_LINES then more = true break end
    lines[#lines + 1] = "|cffffd100" .. e.v .. "|r" -- pipes:ok
    for _, line in ipairs(e) do
      if n < MAX_LINES then lines[#lines + 1] = "  - " .. line; n = n + 1 else more = true end
    end
  end
  if more then lines[#lines + 1] = "...and more: see the changelog on the addon's page." end
  win.title:SetText(heading)
  win.text:SetText(table.concat(lines, "\n"))
  win:SetHeight(math.max(140, (win.text:GetStringHeight() or 0) + 96))
  win.seen = seen
  win:Show()
end

-- The title's version (wow-mod-dev whats-new.md): the newest entry shown when it's newer than the running X.Y.Z (a
-- dev build's X.Y.Z is the last tag, under the coming version's lines), else the running version (a fix-only patch
-- keeps its own number over the previous version's lines).
function KS.WhatsNewTitleVersion(list, running)
  local version = running and running:match("%d+%.%d+%.%d+")
  local newest = list and list[1] and list[1].v
  if newest and (not version or Parse(newest) > Parse(version)) then version = newest end
  return version or ""
end

local function Heading(list, running)
  return ("What's new in Standing Orders: Custodian %s"):format(KS.WhatsNewTitleVersion(list, running))
end

-- /soc whatsnew: the latest highlights, whatever you've seen.
function KS.ShowWhatsNew()
  local running, dev = Running()
  local list, newest = KS.WhatsNewSince(nil, running, dev)
  if #list == 0 then return KS.Print("Nothing new to show yet.") end
  Show(list, newest, Heading(list, running))
end

-- After login: once per version, never in combat or over the intro.
local function Check()
  local db = StandingOrdersCustodianDB
  if not db or KS.demo then return end
  local running, dev = Running()
  local mine = (not dev) and running:match("%d+%.%d+%.%d+") or nil
  if KS.freshInstall then -- the intro is the welcome (with Take the tour): nothing new to tell
    local _, newest = KS.WhatsNewSince(nil, running, dev)
    db.lastSeenVersion = mine or newest or db.lastSeenVersion
    return
  end
  local list, newest = KS.WhatsNewSince(db.lastSeenVersion or BEFORE_POPUP, running, dev)
  local remember = newest
  if mine and (not remember or Parse(mine) > Parse(remember)) then remember = mine end
  if #list == 0 then
    if remember then db.lastSeenVersion = remember end -- a fix-only update: nothing to show
    return
  end
  Show(list, remember, Heading(list, running))
end

local function TryShow()
  if InCombatLockdown and InCombatLockdown() then return KS.WhatsNewFrame:RegisterEvent("PLAYER_REGEN_ENABLED") end
  local intro = _G.SOCustodianIntro
  if type(intro) == "table" and intro.IsShown and intro:IsShown() then return C_Timer.After(3, TryShow) end
  Check()
end

KS.CheckForWhatsNew = TryShow -- for the smoke test

local f = CreateFrame("Frame")
KS.WhatsNewFrame = f
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:SetScript("OnEvent", function(self, event, isLogin, isReload)
  if event == "PLAYER_REGEN_ENABLED" then
    self:UnregisterEvent("PLAYER_REGEN_ENABLED")
    return TryShow()
  end
  self:UnregisterEvent("PLAYER_ENTERING_WORLD") -- once per session
  C_Timer.After(8, TryShow) -- after the intro (4 s) and the Quick loop offer (5 s) have had their turn
end)
