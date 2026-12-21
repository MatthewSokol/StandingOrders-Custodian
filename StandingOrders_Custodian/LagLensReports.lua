-- Custodian: reports to LagLens (optional, `## OptionalDeps: LagLens`), so a lag snapshot shows what Custodian was
-- doing. LagLens's API.md has the calls. Without LagLens (or with it off) every helper does nothing.
-- Counts (per second): "bag passes" (mark icons redrawn on every bag button), "tint passes" (vendor and mailbox
-- tints redrawn), "copy scans" (per-copy mark bookkeeping), "buybacks", "bank moves". Marks (rare moments), once per
-- run, not per item: "buyback started", "bank moves started". Time: the tooltip line (KS.LagStart/LagStop).
-- State, read only at snapshots and /laglens api, from values Custodian already keeps (no scans).
-- No item, character or player names ever go to LagLens: only these constant words and numbers.
local KS = StandingOrdersCustodian
local ADDON = "StandingOrders_Custodian"

function KS.LagCount(key, n)
  local LL = LagLens
  if LL and LL.Count then LL.Count(ADDON, key, n) end
end

function KS.LagMark(text)
  local LL = LagLens
  if LL and LL.Mark then LL.Mark(ADDON, text) end
end

-- The bag buttons Custodian draws on, counted (a few hundred at most; only at a snapshot).
local function ButtonCount()
  local n = 0
  for _ in pairs(KS.BagButtons and KS.BagButtons() or {}) do n = n + 1 end
  return n
end

local function State()
  return {
    buttons = ButtonCount(),
    ["tint place"] = KS.TintPlace and KS.TintPlace() or "none", -- "vendor", "mail" or "none"
    ["tints on"] = KS.GetHighlight and KS.GetHighlight() or false,
    demo = KS.demo ~= nil,
  }
end
KS.LagState = State -- for the smoke test

if LagLens and LagLens.Provide then LagLens.Provide(ADDON, State) end

-- Time in the tooltip line's post-call (a hook on the game's tooltips, which the profiler charges to the game, not to
-- Custodian), and its passes as "tooltip passes". Nil start when LagLens or its Time is missing: then nothing's timed.
local clock = GetTimePreciseSec
function KS.LagStart()
  local LL = LagLens
  return LL and LL.Time and clock and clock()
end
function KS.LagStop(t0)
  local LL = LagLens
  if t0 and LL and LL.Time then LL.Time(ADDON, (clock() - t0) * 1000) end
  KS.LagCount("tooltip passes")
end
