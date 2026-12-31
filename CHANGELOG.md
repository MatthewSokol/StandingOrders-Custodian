# Changelog

All notable changes to Custodian (Quartermaster before 1.0.0). The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/); versions
follow [Semantic Versioning](https://semver.org/) and come from git tags: each merged change
gets its own version, and a release publishes one of them.

## [Unreleased]

### Added

- **LagLens reports:** with LagLens installed (optional), its lag snapshots show what Custodian was doing: bag and tint passes and copy scans, buybacks and bank moves per second, the time its tooltip line takes, the start of a buyback or bank-move run as a moment, and its state (buttons drawn on, which window the tints are for, tints and demo on or off). Without LagLens nothing changes.

### Changed

- **Letters fill faster:** each time you put an item on a letter, Custodian searched all your bags for every item already on it, over 150 times for a letter of 12. Now it only does that for an item that may have a copy with a mark of its own. What can't be mailed, traded or destroyed is the same as before.
- **Quicker bag changes at a vendor and after opening the mailbox:** each time an item moved, Custodian went over all your bag buttons twice, for the mark icons and again for the tints. Now it does both in one go.

### Fixed

- **Custodian sees the mailbox close:** it waited for an event that WoW Forever doesn't always send, so after a visit it could take the mailbox for open until you logged out, and note marked copies that left your bags as mailed. One you destroyed then stayed in Marked items for 60 days, and one you put in the bank could lose its mark if you didn't open the bank for 60 days.
- **Settings during a fight:** the game won't open them then, so the command did nothing and left an error. Now Custodian says so and opens them when the fight ends.

## [1.3.0] - 2026-12-19

### Added

- **Demo tour:** `/soc demo` walks you through every feature in two minutes, with made-up marks on a demo bag of real game items (the same on every character; your own marks are put aside until it ends) and Custodian's real windows, one step at a time (Back, Next, End tour on a small panel). Nothing you do in it is kept, nothing can be sold, destroyed, disenchanted or mailed while it runs, every Custodian window says DEMO, and opening a vendor or the mailbox ends it.
- **What's new:** after an update, a small window shows once what's new since the version you last saw, with **Take the tour**; `/soc whatsnew` shows it again. A new install gets the intro, which now has **Take the tour** too.

### Changed

- **Stronger vendor and mailbox tints:** a solid red or blue border around each tinted item and a deeper fill, so they show in every bag addon and over busy item art. The settings page's longer notes also wrap clear of its scroll bar.

### Fixed

- **`/soc list print` fits in chat:** a heading per mark with its count, then its items 8 to a line, at most 24 per mark (the Marked items window, `/soc list`, has them all). Items the game hadn't loaded showed as "item:12345"; the list now waits a moment for their names.

### Known issues

Released without the usual in-game play-through, so these weren't checked in game for this version (report anything odd on the project page):

- The demo tour end to end, a vendor ending it, and the What's new window after an upgrade.
- First login on a fresh install (the intro), and an upgrade keeping your marks and your chat logging choice.
- Disenchant marks (menu, list, `/soc disenchant`, the sell guard), per-copy marks on soulbound items, Default marking and This copy only, and a sold Locked copy being bought back.

## [1.2.0] - 2026-12-07

### Changed

- **Room to grow (internal):** 48 helper functions in Custodian.lua moved onto the addon's own table, taking the file from 199 to 151 of Lua's 200 top-level locals. Nothing works differently.
- **`/soc` alone opens the settings** instead of printing every command; `/soc help` (or `/soc ?`) lists them, and a mistyped command says so in one line.
- **Chat logging levels:** Off, Basic and Verbose (`/soc log off|basic|verbose`, or Chat logging in the advanced options of `/soc settings`). Off shows only warnings and replies to your commands; Basic adds Custodian's own messages (auto-marks, buybacks, blocked actions, Alt+Click replies); Verbose adds debugging detail. Off by default, and your choice is never reset (Back to simple leaves it); if you had turned 1.1.0's chat messages on, you're at Basic. `/soc chat on|off` and `/soc debug` still work.

### Added

- **`StandingOrdersCustodian.COMMANDS`:** every `/soc` word, for other addons (Standing Orders: Vendor forwards `/sov <word>` with it, so a new Custodian command needs no Vendor change). A known word typed without what it needs (`/soc scope`) now says so instead of "Unknown command".
- **Per-copy marks, and soulbound items:** a mark can be for one copy of an item, that exact item wherever it goes. Soulbound items are marked per copy: Alt+Click (or the mark menu) on a soulbound item marks just that copy. A soulbound copy takes its item's mark only where it fits: never Mail (it can't be mailed), and a BoE item you've equipped doesn't take its item's Junk or Disenchant mark either, only protection. Such a copy gets a mark of its own, so it stops following its item's mark, and a mark you give it afterwards stays. Marks of copies that are gone (sold, destroyed, disenchanted, used up) are cleaned up at your next login; a Locked copy sold by mistake is still bought back. Items that stack can't be marked per copy. The Marked items window has a row per copy, tooltips say "(this copy)", and `/soc list print` lists copy marks.
- **Default marking** (advanced options): new marks go Account wide (the default), Per character or Per copy (`/soc scope account|char|copy`). The mark menu, opened from an item in your bags, has "This copy only".
- **Vendor and mailbox tints:** at a vendor, items that can't be sold (Locked, Always on me, Disenchant) are tinted red in your bags and Junk blue; at the mailbox, items that can't be mailed (Locked, Always on me) are red and Mail blue. A tint only: clicks work as usual. `/soc highlight off` (or the switch under Mark icons in the advanced options) turns it off.
- **Disenchant mark:** a second kind of junk, for gear you mean to disenchant. A Disenchant item is never sold (if you sell one by mistake it's bought straight back, and Standing Orders: Vendor never sells it), but disenchanting, trading and mailing it are fine. Mark it with `/soc disenchant <item>` (or `/soc de`), the mark menu, the Marked items window or your Alt+Click sequence; it's offered once **Show advanced options** is ticked. Its icon is the Disenchant spell's, or a teal sparkle badge in the Addon icons style.

### Fixed

- **Trade: "Will not be traded" works with protected items.** A Locked or Always on me item put in the trade window's last slot (to have it enchanted) is no longer taken back out: it stays yours.

## [1.1.0] - 2026-11-23

### Added

- **Mark icon styles:** **Game icons** (the default) now trim the letter and key's painted border and add a thin dark edge, and **Addon icons** are Custodian's own (a colored circle with a white coin, envelope, padlock or diamond, easier to see at bag size). Pick one with `/soc icon style game` or `addon`, or under Mark icons in the advanced options; `/soc icon compare` shows each mark in both styles over items from your bags.
- **Simple and advanced options:** `/soc settings` opens with the simple options (how Alt+Click works, Gray items become Junk, the intro and Marked items). **Show advanced options** shows the rest, including an editor for the Alt+Click sequence; hiding them changes nothing. The simple page names the advanced options you have on, and **Back to simple** (or `/soc simple`) puts them back after asking. Always on me is offered once the advanced options are shown, when it's in your sequence, or when an item already has it.
- **Marked items window** (`/soc list`, or the Marked items button in `/soc settings`): every item with a mark, plus the unmarked items in your bags, most protected first. The search box narrows the list as you type, by item name or by mark ("locked", "junk"...), or shift-click or drag an item onto it, and each item has a dropdown for this character's mark (Account default: none of its own), one for all characters, and the mark that counts; rows stay put while you change marks, and Re-sort sorts them again. `/soc list print` still lists marks in chat.
- **Mark menu:** pick an item's mark from a menu (the levels with their icons, the current one ticked, and "This character only"). `/soc mark <item>` opens it for any item, and with `/soc altclick menu` (or the switch in `/soc settings`) Alt+Click in your bags opens it instead of moving the mark along the sequence.
- **Unusable soulbound gear becomes Junk** (new auto-mark, off by default; turn it on in `/soc settings`): soulbound weapons and armor this character's class can never use, or not for more than 5 levels, are marked Junk on this character only. Weapon types the class can train count as usable, and so does armor it learns later once it's within 5 levels (Mail at 40 for Hunters and Shamans, Plate at 40 for Warriors and Paladins). Enchanters keep green and better gear to disenchant.
- **Alt+Click sequences:** Alt+Click in your bags moves the mark along a sequence. New installs get the **Quick loop**: Alt+Left-click goes Junk, then Locked, then Mail, then no mark again, and Alt+Right-click takes the mark off. If you had 1.0.0, you keep its clicks (the **Protection dial**) and get a one-time offer to switch. Choose in `/soc settings`, or with `/soc click`, which also takes your own order (`/soc click order junk lock mail`), what Alt+Right-click does (`right clear` or `back`) and whether the ends loop (`ends loop` or `stop`). Custodian warns you when one click can take a Locked or Always on me item straight to Junk while Standing Orders: Vendor sells Junk by itself.

### Changed

- **New installs auto-mark only grays:** white gear, Bind on Equip items and crafting materials are advanced options now, off on a new install. If you had 1.0.0, your rules stay as they were.
- **Shorter intro:** it opens with a short version (how to change a mark, the marks, where to see them all); **Show details** brings back everything, and Custodian remembers which one you like. It shows once more at your next login.
- **Quieter chat:** Custodian's own messages (what it auto-marked, bought back or moved back, and actions it blocked) and the replies to your Alt+Clicks ("... is now Junk.") now go to the log only (`/soc log`). Turn them back on in chat with `/soc chat on` or the **Chat** switch in `/soc settings` (advanced options). The red error on screen still shows when an action is blocked, and typed commands always answer in chat.

### Fixed

- **Profession tools aren't Junk:** auto-marks no longer mark fishing poles, mining picks, blacksmith hammers, spanners, skinning knives, enchanting rods and other profession tools Junk (white ones looked like plain white weapons). A Junk auto-mark 1.0.0 put on one comes off at your next login.
- **Mailbox with Postal or Posty:** on the Send Mail page, Alt+Left-click in the default bags is left to Postal's (or Posty's) Express module when Express has hooked that click (it attaches the item, or sends it with AutoSend), so Custodian no longer also changes the item's mark. In a bag addon, or when Express isn't hooked, Custodian keeps the click. Alt+Right-click and the `/soc` commands still work there, and with Express turned off Custodian keeps Alt+Left-click.

## [1.0.0] - 2026-11-21

### Changed

- **New name: Standing Orders: Custodian.** Quartermaster made players think of reputation vendors. The command is `/soc`, or `/custodian` (`/soq` is gone), the folder is `StandingOrders_Custodian` and the API global is `StandingOrdersCustodian` (`StandingOrdersQuartermaster` still works for now). It stays under Standing Orders in the AddOn list.
- **Bagnonium:** Combuctor's new name is supported (Combuctor itself still works).
- **Intro:** split into sections with headings, each mark level on its own line with its icon, and the auto-marks as bullets; it ends with the bags Custodian works with, and shows which of them you have loaded. It shows once more at your next login.

### Fixed

- **Guard message:** blocking a Locked item said "Unfavorite it" (a test-build word); it now says to lower it to Normal (or to Locked, to bank an Always on me item).
- **Intro:** Standing Orders: Vendor and Mail are marked as coming soon.
- **Settings:** the "Except items you got on purpose" switch label no longer runs past the panel's edge.

## [0.2.0] - 2026-11-20

### Fixed

- **Settings panel:** it scrolls instead of running past the bottom of the settings window.
- **Settings panel:** the "What Standing Orders protects" button is now wide enough for its label.
- **Old auto-marks on reagents:** a Mail mark an earlier test build put on a reagent (such as Light Feather) for one character now comes off at login, like the account-wide ones already did.
- **Disenchant guard error:** clicking a protected item while Disenchant targeting was up gave an "AddOn tried to call the protected function SpellStopTargeting()" error. The click is still blocked and the item kept; press Esc or right-click to end targeting.

### Changed

- **Confirm is held back for a later version:** its "allow once" didn't reliably let a sale through. Nothing offers Confirm now, and an item already marked Confirm is protected as Locked (its mark is kept, so it comes back when Confirm does).
- **New icon:** a quartermaster's ledger with Locked, Junk and Mail tags, in the AddOn List, the settings panel, the intro, the hold window and on the project page.
- **New name: Standing Orders: Quartermaster.** Faves (its test-build name) is now part of the Standing Orders suite, with Standing Orders: Vendor (selling) and Standing Orders: Mail (mailing to alts). The command is `/soq` (`/faves` is gone), the folder is `StandingOrders_Quartermaster` and the API global is `StandingOrdersQuartermaster`.

### Added

- **Mark icon size, position and opacity:** in `/soc settings` (with a sample button) or `/soc icon`, choose how big the mark is (10% to 100% of the item button's width), which corner it sits in (or the center) and how opaque it is, so it doesn't hide stack counts or other addons' text. The default is now 40% of the button's width, bottom left, 75% opaque (it used to be a small solid icon in the top left).
- **More bag addons:** Alt+Click, level icons and the disenchant blocker now work in Bagnon, Combuctor, Baganator, AdiBags, BetterBags and ElvUI's bags, as well as the default bags and ArkInventory.
- **Equipment sets:** items in your equipment sets are protected automatically, Locked by default. Choose Always on me or off for all sets (`/soc sets <level>`) or per set (`/soc set <name> <level>`), in `/soc settings` or with commands.

## [0.1.0] - 2026-11-13

### Added

First release. Item protection used to be part of SellAll; it's now its own addon so it works with any vendor addon.

- **Item levels**, for all your characters or just one (Alt+Shift+Left-click an item to switch, `/soc scope` for the default):
  - **Junk** marks items you're happy to lose (Standing Orders: Vendor, formerly SellAll, sells them when a vendor opens).
  - **Mail** marks items to send to your bank character.
  - **Normal** is the default.
  - **Confirm** currently acts as Locked.
  - **Locked** is protected from everything below.
  - **Always on me** is Locked and also stays out of the bank.

  Alt+Left-click an item in your bags to make it more protected, Alt+Right-click to make it less protected. Bag icons and a tooltip line show each item's level.
- **Auto-marks**, each one switchable in `/soc settings`: grays and white gear with no profession or quest use become Junk; crafting materials and unbound BoE items become Mail. Items traded to you, bought (AH or vendor) or mailed to you by a player are left alone.
- **Crafting materials follow your professions:** they're marked Mail only on characters whose known recipes don't use them (read from each profession window), and never for enchanting materials.
- **Per-character items:** consumables, reagents and vendor trade goods (thread, vials, flux, dyes...) are never auto-marked, and marking one marks it for that character only.
- **Guards** for every action that would lose a Locked item:
  - Vendor: a Locked item sold any way is bought straight back.
  - Disenchant, Prospecting, Milling: protected bag slots turn red and the click is blocked.
  - Destroy: the delete popup closes.
  - Trade and mail: the item is removed from the window.
  - Bank (Always on me only): the item is moved straight back to your bags.
- **One-time intro** listing what protection covers and what it doesn't yet (`/soc intro` reopens it).
- **ArkInventory bags:** Alt+Click, level icons and the disenchant blocker work in ArkInventory's bag and bank windows too, through its public API. Offline views (another character's bags, the bank away from a banker) are left alone.

### Changed

- Levels set in earlier SellAll test builds are brought over automatically.

### For developers

- `/soq selftest` checks the install and saves the results. With the optional Mechanic dev tool, Quartermaster shows its checks and log there.
- `StandingOrdersQuartermaster.IsLocked`, `StandingOrdersQuartermaster.GetLevel` and `StandingOrdersQuartermaster.Guard` for other addons.

### Known limits

- Auction house posting isn't guarded yet.
- Alt+Click, bag icons and the disenchant guard work in the default bags and ArkInventory; other bag addons are planned (see README).

