-- Custodian: tint bag slots at a vendor and at the mailbox, so you see at a glance what can go and what can't.
--   vendor   red: can't be sold (Locked, Always on me, Disenchant); blue: Junk
--   mailbox  red: can't be mailed (Locked, Always on me); blue: Mail
-- A tint only: unlike the disenchant cover it never takes the click. Each slot uses that copy's mark (Copies.lua).
-- On unless turned off (StandingOrdersCustodianDB.highlight = false): /soc highlight on|off, or the switch under
-- Mark icons in the advanced options.

local KS = StandingOrdersCustodian
local L = KS.LEVELS
-- A fill over the item plus a solid 2 px border, so the tint reads in any bag addon and at small sizes (the fill alone
-- was too faint over busy item art).
local RED, BLUE = { 1, 0.1, 0.1, 0.5 }, { 0.2, 0.55, 1, 0.5 }
local EDGE = 2
local tints = setmetatable({}, { __mode = "k" }) -- bag button -> its tint texture (no new fields on other addons' frames)
local where -- "vendor", "mail" or nil

function KS.GetHighlight() local db = StandingOrdersCustodianDB; return not (db and db.highlight == false) end
function KS.SetHighlight(on)
  local db = StandingOrdersCustodianDB
  if db then -- only "off" is saved (not "x and false or nil": that is always nil)
    if on then db.highlight = nil else db.highlight = false end
  end
  KS.RefreshHighlights()
end
-- The window that's open, checked against the game's own frames each time: an event the client skips or another
-- addon closing the window can't leave the tints on. Where a frame doesn't exist (a replacement UI), the events decide.
local FRAMES = { vendor = "MerchantFrame", mail = "MailFrame" }
local watched = {}
local function Watch(frame)
  if watched[frame] or not frame.HookScript then return end
  watched[frame] = true
  frame:HookScript("OnShow", function() KS.RefreshHighlights() end)
  frame:HookScript("OnHide", function() KS.RefreshHighlights() end)
end
function KS.HighlightPlace()
  if KS.demo and KS.demo.tint then return KS.demo.tint end -- the tour shows the vendor tints without a vendor (Demo.lua)
  if not where then return nil end
  local frame = _G[FRAMES[where]]
  if type(frame) == "table" and frame.IsVisible then
    Watch(frame)
    if not frame:IsVisible() then return nil end
  end
  return where
end

-- The tint a level gets here: RED, BLUE or nil.
function KS.HighlightColor(level, place)
  place = place or KS.HighlightPlace()
  if place == "vendor" then
    if level >= L.CONFIRM or level == L.DISENCHANT then return RED end
    if level == L.JUNK then return BLUE end
  elseif place == "mail" then
    if level >= L.CONFIRM then return RED end
    if level == L.MAIL then return BLUE end
  end
end

-- A tint's fill and border pieces together (textures have no OnShow/OnHide to hang them on).
local function Shown(tex, on)
  local verb = on and "Show" or "Hide"
  tex[verb](tex)
  for _, e in ipairs(tex.edges or {}) do e[verb](e) end
end

-- Called for each bag button when its icon is updated (Custodian.lua's UpdateButton) and on a refresh.
function KS.UpdateHighlight(btn, bag, slot)
  local color = KS.GetHighlight() and KS.HighlightPlace() and bag and slot and KS.HighlightColor(KS.GetSlotLevel(bag, slot))
  local tex = tints[btn]
  if not color then
    if tex then Shown(tex, false) end
    return
  end
  if not tex then
    tex = btn:CreateTexture(nil, "OVERLAY", nil, 5) -- under the mark icon (sublevel 7)
    tex:SetAllPoints(btn)
    tex.edges = {}
    for _, side in ipairs({ { "TOPLEFT", "TOPRIGHT", nil, EDGE }, { "BOTTOMLEFT", "BOTTOMRIGHT", nil, EDGE },
        { "TOPLEFT", "BOTTOMLEFT", EDGE, nil }, { "TOPRIGHT", "BOTTOMRIGHT", EDGE, nil } }) do
      local e = btn:CreateTexture(nil, "OVERLAY", nil, 6)
      e:SetPoint(side[1], btn, side[1])
      e:SetPoint(side[2], btn, side[2])
      if side[3] then e:SetWidth(side[3]) else e:SetHeight(side[4]) end
      tex.edges[#tex.edges + 1] = e
    end
    tints[btn] = tex
  end
  tex:SetColorTexture(color[1], color[2], color[3], color[4])
  for _, e in ipairs(tex.edges) do e:SetColorTexture(color[1], color[2], color[3], 1) end
  Shown(tex, true)
end

-- The tint shown on a bag button right now (for the self-test and the smoke test), or nil.
function KS.HighlightShown(btn) local tex = tints[btn]; return (tex and tex:IsShown()) and tex or nil end

function KS.RefreshHighlights()
  if not KS.BagButtons then return end
  if KS.LagCount then KS.LagCount("tint passes") end -- LagLensReports.lua
  for btn in pairs(KS.BagButtons()) do
    local bag, slot = KS.ButtonSlot(btn)
    KS.UpdateHighlight(btn, bag, slot)
  end
end

-- Which window the tints are for, as Custodian last heard ("vendor", "mail" or nil), for LagLensReports.lua.
function KS.TintPlace() return where end

local function SetPlace(place)
  where = place
  KS.RefreshHighlights()
  -- The game shows its window in the same event: look again once it's up.
  if place and C_Timer then C_Timer.After(0, KS.RefreshHighlights) end
end

-- Not BAG_UPDATE_DELAYED: when items move, each button gets its tint together with its icon (RefreshBags in
-- Custodian.lua).
local f = CreateFrame("Frame")
for _, event in ipairs({ "MERCHANT_SHOW", "MERCHANT_CLOSED", "MAIL_SHOW", "MAIL_CLOSED",
  "PLAYER_INTERACTION_MANAGER_FRAME_HIDE" }) do
  pcall(f.RegisterEvent, f, event)
end
f:SetScript("OnEvent", function(_, event, kind)
  if event == "MERCHANT_SHOW" then SetPlace("vendor")
  elseif event == "MAIL_SHOW" then SetPlace("mail")
  elseif event == "MERCHANT_CLOSED" then SetPlace(nil)
  elseif where == "mail" and KS.IsMailboxClose(event, kind) then SetPlace(nil) end -- a vendor's tints stay
end)

-- /soc highlight [on|off]
function KS.HighlightCommand(rest)
  if rest == "on" or rest == "off" then KS.SetHighlight(rest == "on") else KS.SetHighlight(not KS.GetHighlight()) end
  local place = KS.HighlightPlace()
  KS.Print("Vendor and mailbox highlights: %s, %s (red: can't be sold or mailed; blue: Junk at a vendor, Mail at the mailbox).",
    KS.GetHighlight() and "on" or "off",
    place == "vendor" and "showing at this vendor" or place == "mail" and "showing at this mailbox" or "shown only at a vendor or the mailbox")
  if KS.RefreshSettings then KS.RefreshSettings() end
end
