-- Custodian: the demo tour's bag (wow-mod-dev demo.md 3 and 4). The tour never relies on what the player carries: its
-- bag steps show this window, twelve real game items (their real name, icon and quality) with made-up marks, the same
-- on every character. Their tooltips are built here with SetText and AddLine, never SetItemByID, SetHyperlink or
-- SetBagItem, so no other addon can add the player's real data (alt counts, character names) to a tour screenshot.

local KS = StandingOrdersCustodian
local L = KS.LEVELS
local GetItemInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
local GetIcon = (C_Item and C_Item.GetItemIconByID) or GetItemIcon

-- Real items, made-up marks (scope "char": this character's mark, the way crafting materials are marked).
KS.DEMO_ITEMS = {
  { id = 1482, level = L.LOCK },                             -- Shadowfang
  { id = 6948, level = L.ONME },                             -- Hearthstone
  { id = 15210, level = L.DISENCHANT },                      -- Raider Shortsword
  { id = 2589, level = L.MAIL, count = 20, scope = "char" }, -- Linen Cloth
  { id = 2770, level = L.MAIL, count = 12 },                 -- Copper Ore
  { id = 4865, level = L.JUNK, count = 3 },                  -- Ruined Pelt
  { id = 2934, level = L.JUNK, count = 5 },                  -- Ruined Leather Scraps
  { id = 858, count = 5 },                                   -- Lesser Healing Potion
  { id = 4540, count = 10 },                                 -- Tough Hunk of Bread
  { id = 6256 },                                             -- Fishing Pole
  { id = 2901 },                                             -- Mining Pick
  { id = 25 },                                               -- Worn Shortsword
}
KS.DEMO_ITEM = {} -- itemID -> its entry
for _, e in ipairs(KS.DEMO_ITEMS) do KS.DEMO_ITEM[e.id] = e end

-- The tour's marks, into its copy of the saved data. Returns { [level] = itemID } for the tour's lines.
function KS.SeedDemoMarks(demoDB, demoCDB)
  local shown = {}
  for _, e in ipairs(KS.DEMO_ITEMS) do
    if C_Item and C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(e.id) end
    if e.level then
      if e.scope == "char" then demoCDB.items[e.id] = e.level else demoDB.items[e.id] = e.level end
      shown[e.level] = shown[e.level] or e.id
    end
  end
  return shown
end

function KS.DemoItemName(id)
  local name, _, quality = GetItemInfo(id)
  local r, g, b = 1, 1, 1
  if quality and GetItemQualityColor then r, g, b = GetItemQualityColor(quality) end
  return name or ("Item " .. id), r, g, b, quality
end

-- A demo item's tooltip, built from scratch: its name in its quality color, its demo mark, and a note. tip: GameTooltip
-- unless given (the self-test passes its own).
function KS.DemoTooltip(owner, id, tip)
  tip = tip or GameTooltip
  if not (tip and id) then return end
  -- Below the demo bag, so it never covers the bag's title or the tour panel beside it.
  tip:SetOwner(owner, "ANCHOR_NONE")
  tip:ClearAllPoints()
  tip:SetPoint("TOPLEFT", SOCustodianDemoBag or owner, "BOTTOMLEFT", 0, -4)
  local name, r, g, b = KS.DemoItemName(id)
  tip:SetText(name, r, g, b)
  local level = KS.GetLevel(id)
  if level ~= L.NORMAL then
    -- Screenshot mode (/soc demo shots) hides the marker here too, and the note with it.
    tip:AddLine("Standing Orders: " .. KS.LevelText(level) .. (KS.DemoMarkerShown() and " |cffff8000(DEMO)|r" or "")) -- pipes:ok
  end
  if KS.demo and KS.demo.cover and level >= L.CONFIRM then -- the guards step: Disenchant ready, this slot covered
    tip:AddLine("Protected by Standing Orders: this click is blocked.", 1, 0.3, 0.3)
  end
  if KS.DemoMarkerShown() then tip:AddLine("A demo item: tour tooltips show only this.", 0.6, 0.6, 0.6, true) end
  tip:Show()
end

---------------------------------------------------------------------------------------------------
-- The window

local COLS, SIZE, GAP = 4, 37, 5
local bag

local function Paint(btn)
  local id = btn.id
  local level = KS.GetLevel(id)
  local _, r, g, b, quality = KS.DemoItemName(id)
  btn.icon:SetTexture(GetIcon and GetIcon(id) or "Interface\\Icons\\INV_Misc_QuestionMark")
  if quality and quality >= 2 then
    btn.border:SetVertexColor(r, g, b)
    btn.border:Show()
  else
    btn.border:Hide()
  end
  if KS.ICONS[level] then
    KS.StyleIcon(btn.mark, btn)
    KS.MarkTexture(btn.mark, level)
    btn.mark:Show()
  else
    btn.mark:Hide()
  end
  if KS.MarkEdge then KS.MarkEdge(btn, btn.mark, level) end
  local d = KS.demo
  local color = d and d.tint and KS.HighlightColor and KS.HighlightColor(level, d.tint)
  if d and d.cover and level >= L.CONFIRM then color = { 1, 0.1, 0.1 } end -- the disenchant cover
  -- The tints' look (Highlights.lua): a 2 px solid border and a half-strength fill.
  for _, t in ipairs(btn.edges) do
    if color then t:SetColorTexture(color[1], color[2], color[3], 1); t:Show() else t:Hide() end
  end
  if color then
    btn.tint:SetColorTexture(color[1], color[2], color[3], 0.5)
    btn.tint:Show()
  else
    btn.tint:Hide()
  end
end

function KS.RefreshDemoBag()
  if not (bag and bag:IsShown()) then return end
  for _, btn in ipairs(bag.buttons) do Paint(btn) end
end

local function OnClick(btn, button)
  local id = btn.id
  local link = select(2, GetItemInfo(id)) or KS.DemoItemName(id)
  if IsAltKeyDown and IsAltKeyDown() then
    local forward = button == "LeftButton"
    if forward and IsShiftKeyDown and IsShiftKeyDown() then
      KS.ToggleItemScope(id, link)
    else
      local cur = KS.GetLevel(id)
      local new = KS.ClickStep(cur, forward)
      if new ~= cur then KS.SetLevel(id, new, link, { quiet = true }) end
      KS.Print("|cffffd100Tour:|r %s is now %s.", link, KS.LevelText(KS.GetLevel(id))) -- pipes:ok
    end
  elseif KS.GetLevel(id) >= L.CONFIRM or (KS.demo and KS.demo.cover) then
    KS.DemoGuard(id, link, (KS.demo and KS.demo.cover) and "disenchant" or "destroy")
  end
  KS.RefreshDemoBag()
  if GameTooltip and GameTooltip:IsOwned(btn) then KS.DemoTooltip(btn, id) end
end

local function Build()
  local rows = math.ceil(#KS.DEMO_ITEMS / COLS)
  bag = CreateFrame("Frame", "SOCustodianDemoBag", UIParent, "BasicFrameTemplateWithInset")
  bag:SetSize(COLS * (SIZE + GAP) + 26, rows * (SIZE + GAP) + 44)
  bag:SetPoint("RIGHT", UIParent, "CENTER", -60, 40)
  bag:SetFrameStrata("DIALOG")
  bag:SetClampedToScreen(true)
  bag:EnableMouse(true)
  bag:SetMovable(true)
  bag:RegisterForDrag("LeftButton")
  bag:SetScript("OnDragStart", bag.StartMoving)
  bag:SetScript("OnDragStop", bag.StopMovingOrSizing)
  local title = bag:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  title:SetPoint("TOP", 0, -5)
  title:SetText("Demo bag")
  bag.buttons = {}
  for i, e in ipairs(KS.DEMO_ITEMS) do
    local btn = CreateFrame("Button", nil, bag)
    btn:SetSize(SIZE, SIZE)
    btn:SetPoint("TOPLEFT", 13 + ((i - 1) % COLS) * (SIZE + GAP), -32 - math.floor((i - 1) / COLS) * (SIZE + GAP))
    btn.id = e.id
    btn.icon = btn:CreateTexture(nil, "ARTWORK")
    btn.icon:SetAllPoints()
    btn.border = btn:CreateTexture(nil, "OVERLAY", nil, 1)
    btn.border:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
    btn.border:SetBlendMode("ADD")
    btn.border:SetPoint("CENTER")
    btn.border:SetSize(SIZE * 1.8, SIZE * 1.8)
    btn.tint = btn:CreateTexture(nil, "OVERLAY", nil, 5)
    btn.tint:SetAllPoints()
    btn.edges = {}
    for k, pts in ipairs({ { "TOPLEFT", "TOPRIGHT" }, { "BOTTOMLEFT", "BOTTOMRIGHT" }, { "TOPLEFT", "BOTTOMLEFT" }, { "TOPRIGHT", "BOTTOMRIGHT" } }) do
      local t = btn:CreateTexture(nil, "OVERLAY", nil, 6)
      t:SetPoint(pts[1])
      t:SetPoint(pts[2])
      if k <= 2 then t:SetHeight(2) else t:SetWidth(2) end
      btn.edges[k] = t
    end
    btn.mark = btn:CreateTexture(nil, "OVERLAY", nil, 7)
    if e.count then
      local count = btn:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
      count:SetPoint("BOTTOMRIGHT", -2, 2)
      count:SetText(e.count)
    end
    btn:RegisterForClicks("AnyUp")
    btn:SetScript("OnClick", OnClick)
    btn:SetScript("OnEnter", function(self) KS.DemoTooltip(self, self.id) end)
    btn:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    bag.buttons[i] = btn
  end
end

-- Shows the demo bag (tint: "vendor" or "mail" for the tints step; cover: the disenchant cover for the guards step).
function KS.ShowDemoBag(tint, cover)
  if not KS.demo then return end
  if not bag then Build() end
  KS.demo.tint, KS.demo.cover = tint, cover
  bag:Show()
  KS.RefreshDemoBag()
end
