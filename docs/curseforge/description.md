# Standing Orders: Custodian

**Item lock** for World of Warcraft **Forever** (interface 16001): lock the items you care about, and Standing Orders stops you losing them by accident: selling, disenchanting, destroying, trading or mailing them. It also marks junk to sell and materials to send to your bank alt.

Part of **Standing Orders**, a set of addons that deal with the items you've already decided about, so the interesting ones stand out. Each works on its own:

| Addon | Command | Does |
|---|---|---|
| **Standing Orders: Custodian** (this one) | `/soc` | Marks items Junk, Mail, Locked or Always on me, and guards the protected ones |
| [Standing Orders: Vendor](https://www.curseforge.com/wow/addons/standing-orders-vendor) | `/sov` | Sells your junk at any vendor in one click, skipping what Custodian protects |
| [Standing Orders: Mail](https://www.curseforge.com/wow/addons/standing-orders-mail) (**coming soon**) | `/som` | Mails items marked Mail to your bank alt in one click |

Custodian's marks and guards work today on their own; Junk and Mail marks are what Vendor and Mail will act on when they're out.

## What makes Custodian different

- **Every way to lose an item is guarded:** selling (bought straight back), disenchanting, prospecting and milling, destroying, trading and mailing. Always on me also keeps an item out of the bank.
- **More than locked or not:** Junk, Disenchant, Mail, Locked and Always on me. The same marks tell Standing Orders: Vendor what to sell and Standing Orders: Mail what to send.
- **Account wide, per character or per copy:** a soulbound item is marked per copy, so the one you wear stays Locked while a spare of the same item can go.
- **Auto-marks that know your character:** grays, soulbound gear this class can't use, crafting materials none of your professions need, and BoE gear to mail to your bank alt (each rule can be switched off).
- **Works where you look:** Blizzard bags and seven bag addons, Baganator and BetterBags included, plus one Marked items window with search.

Other addons use its API through the `StandingOrdersCustodian` global (see below); its folder is `StandingOrders_Custodian`.

## How to use it

**New here? Type `/soc demo` for a two-minute tour of every feature.** It shows made-up marks on a demo bag of real game items, the same on every character, and each feature in Custodian's real windows, one step at a time (Back, Next, End tour). Nothing you do during the tour is kept, nothing can be sold, destroyed or mailed while it runs, and opening a vendor or the mailbox ends it.

To start for real, **Alt+Click** an item in your bags to mark it, or open `/soc settings`. After an update, a small window shows what's new once (`/soc whatsnew` shows it again).

## Screenshots

![New here? Type /soc demo for a two-minute tour of every feature.](https://raw.githubusercontent.com/MatthewSokol/StandingOrders-Custodian/main/docs/screenshots/demo-tour.png)

*New here? Type /soc demo for a two-minute tour of every feature.*

![Alt+Click an item to change its mark.](https://raw.githubusercontent.com/MatthewSokol/StandingOrders-Custodian/main/docs/screenshots/alt-click.gif)

*Alt+Click an item to change its mark.*

![Each mark has an icon, and the tooltip says which.](https://raw.githubusercontent.com/MatthewSokol/StandingOrders-Custodian/main/docs/screenshots/demo-bag-tooltip.png)

*Each mark has an icon, and the tooltip says which.*

![Pick any mark from a menu: /soc mark <item>, or set Alt+Click to open it.](https://raw.githubusercontent.com/MatthewSokol/StandingOrders-Custodian/main/docs/screenshots/mark-menu.png)

*Pick any mark from a menu: /soc mark <item>, or set Alt+Click to open it.*

![Every marked item in one window: search it, change a mark for this character or all of them.](https://raw.githubusercontent.com/MatthewSokol/StandingOrders-Custodian/main/docs/screenshots/marked-items.png)

*Every marked item in one window: search it, change a mark for this character or all of them.*

![At a vendor, red can't be sold and Junk shows blue.](https://raw.githubusercontent.com/MatthewSokol/StandingOrders-Custodian/main/docs/screenshots/vendor-tints.png)

*At a vendor, red can't be sold and Junk shows blue.*

![Sold by mistake? It's bought straight back.](https://raw.githubusercontent.com/MatthewSokol/StandingOrders-Custodian/main/docs/screenshots/guard.png)

*Sold by mistake? It's bought straight back.*

![Disenchant, Prospect and Mill can't touch a Locked item.](https://raw.githubusercontent.com/MatthewSokol/StandingOrders-Custodian/main/docs/screenshots/disenchant-blocker.png)

*Disenchant, Prospect and Mill can't touch a Locked item.*

## Item levels

A mark applies to all your characters, to one character only, or to one copy of an item (that exact item, wherever it goes):

- **Alt+Shift+Left-click** an item to move its mark between all characters and this character only.
- **Default marking** (advanced options of `/soc settings`, or `/soc scope account|char|copy`): where new marks go. Account wide (the default), Per character, or Per copy (just the item you Alt+Click; an item that stacks gets an item mark instead).
- A character's own mark wins over an account-wide one, so one character can treat an item differently (even as Normal), and a copy's own mark wins over both.
- **Soulbound items are marked per copy.** Alt+Click (or the mark menu) on a soulbound item marks that copy only. A soulbound copy takes its item's mark only where it fits: it can't be mailed, so the item's Mail mark doesn't apply to it, and a BoE item you've equipped (so it's soulbound now) doesn't take its item's Junk or Disenchant mark either, only protection (Locked, Always on me). Such a copy gets a mark of its own, so it no longer follows its item's mark; a mark you give it afterwards (Junk, say) stays. Items that stack (potions, conjured food, quest items) can't be marked per copy.
- Marks of copies that are gone (sold, destroyed, disenchanted, used up) are cleaned up at your next login. A Locked copy sold by mistake is still bought straight back, and keeps its mark.
- Tooltips and `/soc list` show *(this character)* for character marks and *(this copy)* for copy marks; the Marked items window has a row for each soulbound item in your bags and each copy with a mark of its own.

| Level | Icon | What happens |
|---|---|---|
| Junk | coin | Safe to lose. Standing Orders: Vendor sells these when a vendor opens |
| Disenchant | sparkle (the Disenchant spell's icon) | To disenchant. Never sold: if you sell one by mistake it's bought straight back, and Standing Orders: Vendor never sells it. Disenchanting, trading and mailing it are fine. An advanced mark: offered once **Show advanced options** is ticked |
| Mail | letter | To send to your bank character. Standing Orders: Mail (coming soon) will mail these |
| Normal | none | The default |
| Locked | key | Never sold, disenchanted, destroyed, traded or mailed |
| Always on me | purple diamond | Locked, and also kept out of the bank: anything you put in the bank is moved straight back to your bags |

**Alt+Click** in your bags moves an item's mark along a sequence. New installs use the **Quick loop**: **Alt+Left-click** goes Junk, then Locked, then Mail, then no mark again, and **Alt+Right-click** takes the mark off, so a Locked item is never one click from Junk. If you had 1.0.0, you keep its clicks, the **Protection dial** (Alt+Left-click protects more: Junk, Mail, Normal, Locked, Always on me; Alt+Right-click protects less; both ends stop), and Custodian offers you the Quick loop once. Pick either in `/soc settings` or with `/soc click loop` and `/soc click dial`, or make your own: `/soc click order junk lock mail` (any marks, in any order), `/soc click right clear` or `back` (Alt+Right-click takes the mark off or steps back) and `/soc click ends loop` or `stop`. If one click in your sequence can take a Locked or Always on me item straight to Junk while Standing Orders: Vendor sells Junk on its own, Custodian warns you.

Prefer picking from a list? `/soc altclick menu` (or the switch in `/soc settings`) makes Alt+Click open a **mark menu**: every level with its icon, the current one ticked, and "This character only". `/soc mark <item>` opens the same menu for any item. You can also use `/soc junk|disenchant|mail|normal|lock|onme <shift-clicked item or ID> [char|account]`. `/soc list` opens the **Marked items** window: every marked item plus the items in your bags, with a search box that narrows the list as you type (item name or mark; shift-click an item or drag it onto the box to search for it), and three columns for each item: **This character** (a dropdown; Account default means no mark of its own), **All characters** (a dropdown) and **Mark**, the one that counts (this character's mark wins, and an equipment set can raise it). Rows stay put while you change marks; **Re-sort** (or opening the window again) puts the most protected first. Item tooltips show the level.

The icons sit in the bottom left of the item button, 40% of its width across (so they cover about a sixth of it), at 75% opacity, so stack counts stay readable. Change their size (10% to 100% of the button's width), corner (or center) and opacity in `/soc settings` under Mark icons, or with `/soc icon size 50`, `/soc icon position center`, `/soc icon opacity 60` and `/soc icon reset`.

Pick a style too: **Game icons** (the default: the game's coin, letter, key and diamond, with the letter and key's painted border trimmed off and a thin dark edge instead) or **Addon icons** (Custodian's own: a colored circle with a white coin, envelope, padlock or diamond): `/soc icon style addon`, or Style under Mark icons in the advanced options. `/soc icon compare` (or Compare styles) shows each mark in both styles over items from your own bags, and Use puts one on.

## Auto-marks

New items in your bags are marked for you. A new install marks only gray items Junk; the other rules are advanced options, off until you turn them on in `/soc settings` (tick **Show advanced options**). If you had 1.0.0, your rules stay as they were.

| Item | Becomes | On a new install |
|---|---|---|
| Gray | Junk | On |
| White gear, weapons and junk with no profession or quest use | Junk | Off |
| Crafting materials none of this character's professions use (cloth, herbs, ore, leather...) | Mail, on this character only | Off |
| Bind on Equip, green and up, not yet bound | Mail | Off |
| Soulbound gear this character can't use, or not for more than 5 levels | Junk, on this character only | Off |

**Per-character items** are never auto-marked: consumables (food, drink, potions, scrolls...), reagents (ankhs, light feathers, powders...) and trade goods that vendors sell (thread, vials, flux, dyes, salt, spices...). Each character keeps its own stock of these, so when you mark one, the mark is for that character only (add `account` to the command, or Alt+Shift+Left-click it, to share it). Standing Orders knows the common vendor trade goods and learns the rest from every vendor you open.

**Crafting materials follow your professions.** Each character reads the reagents of its known recipes whenever you open one of its profession windows. A material that none of its recipes use is marked Mail for that character only; one that a recipe uses is left alone (and loses an earlier Mail mark). Until a profession's window has been opened once, Standing Orders guesses from the item's kind (cloth for Tailoring and First Aid, herbs for Alchemy...) and leaves items it can't place unmarked until it knows. `/soc status` lists your professions and which ones still need their window opened. Enchanting materials (dusts, essences, shards) are never auto-marked.

Quest items, profession tools (fishing poles, mining picks, blacksmith hammers, spanners, skinning knives, enchanting rods...), bags, ammo, recipes, keys, shirts and tabards are left alone too, and so is anything VendorFlip is holding to flip. **Items you got on purpose are left alone** on the character that got them: traded to you, bought on the AH or from a vendor, or mailed to you by a player (your other characters included). If another character had already auto-marked one, it's Normal on this character.

Only unmarked items are marked, and each item only once: change an auto-marked item's level and it stays changed. Junk and BoE Mail marks apply to all your characters; crafting-material Mail marks to one.

## Guards

Every action that would lose an item goes through one check, `StandingOrdersCustodian.Guard(itemID, link, action)`. When the item is Locked (or Always on me), the action is blocked and an error says so.

| Action | How it's blocked |
|---|---|
| Vendor | Anything that sells it (right-click, dragging it to the vendor, any addon's auto-sell) is **bought straight back** |
| Disenchant / Prospect / Mill | While the spell's targeting cursor is up, protected bag slots are covered in red and the click is blocked |
| Destroy | The delete confirmation is closed and the item goes back to your bag |
| Trade | The item is taken back out of the trade window |
| Mail | The attachment is removed |
| Bank (Always on me only) | While the bank is open, the item is moved straight back to your bags (if they have room) |

**At a vendor or the mailbox** your bags are tinted so you see at a glance what can go: at a vendor, red for what can't be sold (Locked, Always on me, Disenchant) and blue for Junk; at the mailbox, red for what can't be mailed (Locked, Always on me) and blue for Mail. It's only a tint: clicks work as usual. Turn it off with `/soc highlight off` or the switch under Mark icons in the advanced options.

**Limits:** Alt+Click, bag icons and the disenchant guard work in the default bags and the bag addons listed below. The vendor, destroy, trade and mail guards work everywhere. Auction house posting isn't guarded yet.

## Equipment sets

Items in your equipment sets (the game's equipment manager) are protected automatically: **Locked** by default, or Always on me or not at all, for every set or one set: in `/soc settings` (pick a set's level from its dropdown), or `/soc sets onme` and `/soc set <name> lock`. `/soc sets` lists them. It works on top of your marks: an item keeps the higher of its own mark and its set's level, and goes back to its own mark when you take it out of the set. Sets belong to one character, so do their choices; the default is for all characters.

## Bag addons

| Bag addon | Alt+Click, level icons, disenchant blocker |
|---|---|
| Blizzard bags | Yes |
| ArkInventory | Yes (bags and bank; not other characters' offline bags) |
| Bagnon, Bagnonium (was Combuctor), Baganator, AdiBags, BetterBags, ElvUI bags | Yes (live views; not other characters' bags or a closed bank) |

Everything else (the vendor, destroy, trade, mail and bank guards, auto-marks, tooltips, `/soc <level> <item>`) works with any bag addon.

## Marking one specific copy of an item

Supported since 1.2.0: Alt+Click a soulbound item, or set **Default marking** to Per copy, and the mark is for that exact copy (see Item levels).

## For addon developers using Mechanic

If the [Mechanic](https://github.com/Falkicon/Mechanic) dev tool is installed, Standing Orders shows up in its Tests tab (the same checks as `/soc selftest`) and Console (the guard log). Players don't need Mechanic, and Standing Orders doesn't change without it.

## For addon authors

```lua
if StandingOrdersCustodian and StandingOrdersCustodian.IsLocked(itemID) then --[[ skip it ]] end
if StandingOrdersCustodian and StandingOrdersCustodian.Guard(itemID, link, "disenchant") then return end -- shows the error for you
local level = StandingOrdersCustodian and StandingOrdersCustodian.GetLevel(itemID) -- StandingOrdersCustodian.LEVELS.JUNK / DISENCHANT / MAIL / NORMAL / LOCK / ONME (CONFIRM exists but is held back: GetLevel never returns it yet)
-- DISENCHANT is 1.25 and MAIL 1.5 (between JUNK 1 and NORMAL 2), so compare with StandingOrdersCustodian.LEVELS, not with level + 1.
if StandingOrdersCustodian and StandingOrdersCustodian.GetLevel(itemID) == StandingOrdersCustodian.LEVELS.MAIL then --[[ send it to the bank character ]] end
```

## Settings: simple and advanced

`/soc settings` opens with the simple options: how Alt+Click works (with a warning if one click can take a protected item straight to Junk), **Gray items become Junk**, and buttons for the intro and the Marked items window. Tick **Show advanced options** for the rest: the Alt+Click sequence (Quick loop, Protection dial or your own order, with Up and Down for each mark, what Alt+Right-click does, whether the ends loop, or a menu instead), more auto-marks, where new marks go, Custodian's messages in chat, mark icons and equipment sets. Showing or hiding them changes nothing about what Custodian does.

The simple page names the advanced options you have on, and **Back to simple** (or `/soc simple`) puts them back to their simple defaults after asking; your marks stay. **Always on me** is offered (in the mark menu and the intro) once the advanced options are shown, when it's in your Alt+Click sequence, or when an item already has it.

## Commands

Every command also works as `/custodian` instead of `/soc` (handy if another addon has taken `/soc`).

`/soc whatsnew` (what's new in the latest versions), `/soc demo` (the tour: `next`, `back`, `off`, `steps` (lists them), or a step's name such as `/soc demo list`, plus `mailtints` and `advanced`; nothing in it is kept), `/soc selftest` (checks this install and saves the results; handy for bug reports), `/soc settings` (the simple options, and Show advanced options for the rest), `/soc simple` (advanced options back to their simple defaults; asks first), `/soc why <item>` (would a soulbound copy this character can't use become Junk? Any item link, no copy needed), `/soc click` (the Alt+Click sequence; see Item levels), `/soc icon` (mark icon size, position, opacity and style; `/soc icon compare` shows the styles side by side), `/soc` alone (opens the settings), `/soc help` or `/soc ?` (lists the commands; an unknown word points you there), `/soc intro` (a short version by default, with Show details for what's protected, what isn't yet and which bags it works with; also shown once on first login), `/soc status` (which guards are active), `/soc log` (recent guard decisions and Custodian's own messages), `/soc log off|basic|verbose` (chat logging: Basic also shows Custodian's own messages in chat, what it auto-marked, bought back or moved back and actions it blocked; Verbose adds debugging detail; off until you choose, and your choice stays; `/soc chat on|off` and `/soc debug` still work), `/soc debug`.

<!-- feature-status:start -->
## Feature status

### Released

- **Mark icon styles:** **Game icons** (the default) now trim the letter and key's painted border and add a thin dark edge, and **Addon icons** are Custodian's own (a colored circle with a white coin, envelope, padlock or diamond, easier to see at bag size). Pick one with `/soc icon style game` or `addon`, or under Mark icons in the advanced options; `/soc icon compare` shows each mark in both styles over items from your bags.
- **Simple and advanced options:** `/soc settings` opens with the simple options (how Alt+Click works, Gray items become Junk, the intro and Marked items). **Show advanced options** shows the rest, including an editor for the Alt+Click sequence; hiding them changes nothing. The simple page names the advanced options you have on, and **Back to simple** (or `/soc simple`) puts them back after asking. Always on me is offered once the advanced options are shown, when it's in your sequence, or when an item already has it.
- **Marked items window** (`/soc list`, or the Marked items button in `/soc settings`): every item with a mark, plus the unmarked items in your bags, most protected first. The search box narrows the list as you type, by item name or by mark ("locked", "junk"...), or shift-click or drag an item onto it, and each item has a dropdown for this character's mark (Account default: none of its own), one for all characters, and the mark that counts; rows stay put while you change marks, and Re-sort sorts them again. `/soc list print` still lists marks in chat.
- **Mark menu:** pick an item's mark from a menu (the levels with their icons, the current one ticked, and "This character only"). `/soc mark <item>` opens it for any item, and with `/soc altclick menu` (or the switch in `/soc settings`) Alt+Click in your bags opens it instead of moving the mark along the sequence.
- **Unusable soulbound gear becomes Junk** (new auto-mark, off by default; turn it on in `/soc settings`): soulbound weapons and armor this character's class can never use, or not for more than 5 levels, are marked Junk on this character only. Weapon types the class can train count as usable, and so does armor it learns later once it's within 5 levels (Mail at 40 for Hunters and Shamans, Plate at 40 for Warriors and Paladins). Enchanters keep green and better gear to disenchant.
- **Alt+Click sequences:** Alt+Click in your bags moves the mark along a sequence. New installs get the **Quick loop**: Alt+Left-click goes Junk, then Locked, then Mail, then no mark again, and Alt+Right-click takes the mark off. If you had 1.0.0, you keep its clicks (the **Protection dial**) and get a one-time offer to switch. Choose in `/soc settings`, or with `/soc click`, which also takes your own order (`/soc click order junk lock mail`), what Alt+Right-click does (`right clear` or `back`) and whether the ends loop (`ends loop` or `stop`). Custodian warns you when one click can take a Locked or Always on me item straight to Junk while Standing Orders: Vendor sells Junk by itself.
- **Mark icon size, position and opacity:** in `/soc settings` (with a sample button) or `/soc icon`, choose how big the mark is (10% to 100% of the item button's width), which corner it sits in (or the center) and how opaque it is, so it doesn't hide stack counts or other addons' text. The default is now 40% of the button's width, bottom left, 75% opaque (it used to be a small solid icon in the top left).
- **More bag addons:** Alt+Click, level icons and the disenchant blocker now work in Bagnon, Combuctor, Baganator, AdiBags, BetterBags and ElvUI's bags, as well as the default bags and ArkInventory.
- **Equipment sets:** items in your equipment sets are protected automatically, Locked by default. Choose Always on me or off for all sets (`/soc sets <level>`) or per set (`/soc set <name> <level>`), in `/soc settings` or with commands.
- **Item levels**, for all your characters or just one (Alt+Shift+Left-click an item to switch, `/soc scope` for the default): - **Junk** marks items you're happy to lose (Standing Orders: Vendor, formerly SellAll, sells them when a vendor opens). - **Mail** marks items to send to your bank character. - **Normal** is the default. - **Confirm** currently acts as Locked. - **Locked** is protected from everything below. - **Always on me** is Locked and also stays out of the bank.
- **Auto-marks**, each one switchable in `/soc settings`: grays and white gear with no profession or quest use become Junk; crafting materials and unbound BoE items become Mail. Items traded to you, bought (AH or vendor) or mailed to you by a player are left alone.
- **Crafting materials follow your professions:** they're marked Mail only on characters whose known recipes don't use them (read from each profession window), and never for enchanting materials.
- **Per-character items:** consumables, reagents and vendor trade goods (thread, vials, flux, dyes...) are never auto-marked, and marking one marks it for that character only.
- **Guards** for every action that would lose a Locked item: - Vendor: a Locked item sold any way is bought straight back. - Disenchant, Prospecting, Milling: protected bag slots turn red and the click is blocked. - Destroy: the delete popup closes. - Trade and mail: the item is removed from the window. - Bank (Always on me only): the item is moved straight back to your bags.
- **One-time intro** listing what protection covers and what it doesn't yet (`/soc intro` reopens it).
- **ArkInventory bags:** Alt+Click, level icons and the disenchant blocker work in ArkInventory's bag and bank windows too, through its public API. Offline views (another character's bags, the bank away from a banker) are left alone.

### In Beta

In the Beta version. To get Betas in the CurseForge app, right-click the addon and set its release type to Beta.

- **`StandingOrdersCustodian.COMMANDS`:** every `/soc` word, for other addons (Standing Orders: Vendor forwards `/sov <word>` with it, so a new Custodian command needs no Vendor change). A known word typed without what it needs (`/soc scope`) now says so instead of "Unknown command".
- **Per-copy marks, and soulbound items:** a mark can be for one copy of an item, that exact item wherever it goes. Soulbound items are marked per copy: Alt+Click (or the mark menu) on a soulbound item marks just that copy. A soulbound copy takes its item's mark only where it fits: never Mail (it can't be mailed), and a BoE item you've equipped doesn't take its item's Junk or Disenchant mark either, only protection. Such a copy gets a mark of its own, so it stops following its item's mark, and a mark you give it afterwards stays. Marks of copies that are gone (sold, destroyed, disenchanted, used up) are cleaned up at your next login; a Locked copy sold by mistake is still bought back. Items that stack can't be marked per copy. The Marked items window has a row per copy, tooltips say "(this copy)", and `/soc list print` lists copy marks.
- **Default marking** (advanced options): new marks go Account wide (the default), Per character or Per copy (`/soc scope account|char|copy`). The mark menu, opened from an item in your bags, has "This copy only".
- **Vendor and mailbox tints:** at a vendor, items that can't be sold (Locked, Always on me, Disenchant) are tinted red in your bags and Junk blue; at the mailbox, items that can't be mailed (Locked, Always on me) are red and Mail blue. A tint only: clicks work as usual. `/soc highlight off` (or the switch under Mark icons in the advanced options) turns it off.
- **Disenchant mark:** a second kind of junk, for gear you mean to disenchant. A Disenchant item is never sold (if you sell one by mistake it's bought straight back, and Standing Orders: Vendor never sells it), but disenchanting, trading and mailing it are fine. Mark it with `/soc disenchant <item>` (or `/soc de`), the mark menu, the Marked items window or your Alt+Click sequence; it's offered once **Show advanced options** is ticked. Its icon is the Disenchant spell's, or a teal sparkle badge in the Addon icons style.

### In development

Done, not released yet.

- **Demo tour:** `/soc demo` walks you through every feature in two minutes, with made-up marks on a demo bag of real game items (the same on every character; your own marks are put aside until it ends) and Custodian's real windows, one step at a time (Back, Next, End tour on a small panel). Nothing you do in it is kept, nothing can be sold, destroyed, disenchanted or mailed while it runs, every Custodian window says DEMO, and opening a vendor or the mailbox ends it.
- **What's new:** after an update, a small window shows once what's new since the version you last saw, with **Take the tour**; `/soc whatsnew` shows it again. A new install gets the intro, which now has **Take the tour** too.

<!-- feature-status:end -->
