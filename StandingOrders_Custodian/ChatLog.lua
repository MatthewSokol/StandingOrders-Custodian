-- Custodian: chat logging levels (wow-mod-dev's standard, ui.md section 5). This limits logging, not chat output:
--   always in chat   warnings and errors (the red error when a guard blocks something), replies to typed commands
--   basic            Custodian's own routine lines (KS.Notify): auto-marks, buybacks, items moved back, the chat
--                    copy of a blocked action, and the replies to your Alt+Clicks ("... is now Junk.")
--   verbose          debugging detail (the old /soc debug lines)
-- Everything also goes to the log (/soc log) and Mechanic's console, whatever the level.
--
-- Off unless you choose otherwise, on every build (wow-mod-dev 1.13.0). Your choice is saved
-- (StandingOrdersCustodianDB.chatLog) and never reset: not by updates, not by Back to simple, and /soc debug goes back
-- to it. 1.1.0's "Show Custodian's own messages in chat" (db.chat = true) carries over as basic, and a dev install
-- that ran at the old dev default (basic, unsaved) gets basic saved once (MigrateChat).

local ADDON = ...
local KS = StandingOrdersCustodian
local RANK = { off = 0, basic = 1, verbose = 2 }
KS.CHAT_LEVEL_NAMES = { off = "Off", basic = "Basic", verbose = "Verbose" }

-- A version string from a dev build (wow-mod-dev 1.9.2): empty, "dev", the unfilled packager token, git describe
-- (-g<hash>), a bare hash, a candidate tag or dirty.
-- Plain finds take the token literally: "@project%-version@" with plain = true would never match.
function KS.IsDevVersion(v)
  v = v or ""
  return v == "" or v == "dev"
    or v:find("@project-version@", 1, true) ~= nil -- the unfilled packager token
    or v:find("%-g%x+") ~= nil                      -- git describe past a tag (v1.2.0-3-gabc1234)
    or v:find("^%x+$") ~= nil                       -- a bare hash, before the first tag
    or v:find("candidate/", 1, true) ~= nil         -- installed exactly at a candidate tag
    or v:find("dirty", 1, true) ~= nil
end

-- A dev build: the version says so, or the install script stamped ## X-Dev-Build (release zips never have it).
function KS.IsDevBuild()
  local get = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
  if get and get(ADDON, "X-Dev-Build") then return true end
  return KS.IsDevVersion(get and get(ADDON, "Version"))
end

function KS.ChatLevel()
  local db = StandingOrdersCustodianDB
  local saved = db and db.chatLog
  if RANK[saved] then return saved end
  return "off"
end

-- level: "off", "basic", "verbose", or nil for the default (off).
function KS.SetChatLevel(level)
  local db = StandingOrdersCustodianDB
  if not db then return false end
  if level ~= nil and not RANK[level] then return false end
  db.chatLog = level
  return true
end

-- True when a line of this level ("basic" or "verbose") goes to chat.
function KS.ChatAllows(level) return RANK[KS.ChatLevel()] >= (RANK[level] or 1) end

-- The levels the settings dropdown offers: Verbose only on dev builds (or when it's already chosen).
function KS.ChatLevels()
  if KS.IsDevBuild() or KS.ChatLevel() == "verbose" then return { "off", "basic", "verbose" } end
  return { "off", "basic" }
end

-- /soc debug and Mechanic's debug toggle: verbose on, and off again back to the level you had before (saved, so a
-- /reload in between keeps it).
function KS.SetVerbose(on)
  local db = StandingOrdersCustodianDB
  if not db then return false end
  if on then
    if KS.ChatLevel() ~= "verbose" then db.chatLogBefore = db.chatLog or "off" end
    db.chatLog = "verbose"
  elseif KS.ChatLevel() == "verbose" then
    db.chatLog = (db.chatLogBefore ~= "verbose" and RANK[db.chatLogBefore]) and db.chatLogBefore or "basic"
    db.chatLogBefore = nil
  end
  return true
end

-- 1.1.0's switch, kept for /soc chat on|off and the code that asks "are Custodian's messages in chat?".
function KS.GetChat() return KS.ChatAllows("basic") end
function KS.SetChat(on) return KS.SetChatLevel(on and "basic" or "off") end

-- At load: 1.1.0's db.chat = true becomes basic and db.debug = true verbose; the old false values (the defaults
-- then) are dropped. Once (db.chatOffDefault): a dev install with no saved choice was at basic under the old dev
-- default, so basic is saved for it; a new install (fresh) starts at off.
function KS.MigrateChat(db, fresh)
  if db.debug == true and db.chatLog == nil then db.chatLog = "verbose" end -- the old /soc debug switch
  if db.chat == true and db.chatLog == nil then db.chatLog = "basic" end
  db.chat = nil
  db.debug = nil
  if not db.chatOffDefault then
    if not fresh and db.chatLog == nil and KS.IsDevBuild() then db.chatLog = "basic" end
    db.chatOffDefault = true
  end
end
