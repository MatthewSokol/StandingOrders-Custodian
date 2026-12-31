# Release testing checklist

**Tiers** (wow-mod-dev 1.16.0, capped 2026-12-01): **[beta]** rows (about 5) are the bar for shipping a candidate as a CurseForge Beta: a clean install, the upgrade from the last release, one quick test of the core guard and one of the headline new feature; none needs another player. **[release]** rows (3 to 8) are the bar for promoting that Beta to Release: the new features' main rows and the saved-data upgrade, with no open problem and a few days in Beta without a new bug. **[backlog]** rows never block: a failure becomes a fix in the next Beta. Feature ideas aren't test rows: they live in [BACKLOG.md](BACKLOG.md).

Run through this before each CurseForge release. To check items off, open a GitHub issue with this list as its body: GitHub makes the boxes clickable and remembers them.

Part of the release pipeline in `RELEASING.md`. Before you start: `node tools/green.js` is green, `/reload`, `/soc debug`, and keep BugSack open (and Mechanic, if installed). At the end: `/soc selftest`, `/reload`, then `node tools/green.js --game`. Each row has an outline id (`3.2`) to point at; this is the full regression suite, one row per behaviour (rows other steps already prove were dropped, so ids have gaps). The release checklist in `RELEASING.md` (stage 2.2) lists which of these rows each change since the last release needs.

<details open>
<summary><b>1 Fresh install</b> · 0 / 5</summary>

- [ ] 1.2 [backlog] [P3] Esc closes the intro without acknowledging it, so it shows again next login
- [x] 1.3 [backlog] `/soc intro` reopens it
- [ ] 1.4 [backlog] [P3] The intro opens short ("In short": how Alt+Click works now, the marks with their icons (Always on me only once the advanced options are shown or it's in your sequence), what Locked does, /soc list); Show details shows the full intro (only the auto-mark rules that are on) and the bag list, Show less goes back; after a /reload, `/soc intro` opens in the view you left it in; with "Alt+Click opens a menu" on, the short view says Alt+Click opens a menu
- [ ] 1.5 [backlog] [P3] `/soc list` says nothing is marked and `/soc status` shows every guard on (on the clean install)
- [ ] 1.7 [backlog] [P3] Mark an item, log in a second character: the mark is there too (levels are account wide)

</details>

<details open>
<summary><b>2 Per-character marks</b> · 0 / 7</summary>

- [x] 2.1 [backlog] Alt+Shift+Left-click a marked item: chat says it's now for this character only; the tooltip shows "(this character)"
- [x] 2.2 [backlog] Log in a second character: that item isn't marked there (2026-12-06: passed; the row is only the first half: mark it on one character in 2.1, then log in another)
- [x] 2.3 [backlog] Alt+Shift+Left-click it again on the first character: back to all characters
- [ ] 2.4 [backlog] [P3] `/soc scope char`, then Alt+Click a new piece of gear (not a potion, food, reagent or vendor trade good: those are always per character, see 5.20): it's marked for this character only; `/soc scope account`, then Alt+Click another piece of gear: no "(this character)"
- [x] 2.5 [backlog] A typed mark for this character only: pick an item in your bags with no mark (Alt+Right-click takes one off). In chat type `/soc lock ` (with the space), shift-click the item into the line, type ` char` after it and press Enter: chat answers "... is now Locked (this character).", the item's tooltip shows Locked (this character), and `/soc list` shows Locked under This character with All characters at Normal. Finish with `/soc normal `, the shift-clicked item, Enter
- [ ] 2.6 [backlog] [P3] Mark an item Locked account wide, then `/soc normal <item> char`: Normal on this character, still Locked on others
- [ ] 2.7 [backlog] [P3] `/soc list print` shows both kinds, character marks labelled: a heading per mark with its count, items 8 to a line, at most 24 per mark ("...and N more: /soc list"), every item by name (it waits a moment for names the game hasn't loaded). Was a problem on 2026-12-06 (too long for chat, "item:nnnnn" names), fixed in 1.2.1

</details>

<details open>
<summary><b>3 Moving from SellAll test builds</b> · 0 / 2</summary>

- [ ] 3.1 [backlog] [P5] Items marked in an older SellAll build show the same levels after updating both addons
- [ ] 3.2 [backlog] [P5] SellAll prints how many levels it moved, once; it doesn't repeat after `/reload`

</details>

<details open>
<summary><b>4 Disenchant guard</b> · 0 / 7</summary>

- [ ] 4.1 [backlog] [P3] With Disenchant targeting up, Locked bag slots turn red; hovering one shows the tooltip plus a "blocked" line
- [ ] 4.2 [backlog] [P3] `/soc log` shows "targeting started: destructive" and "blocker caught click" lines
- [ ] 4.3 [backlog] [P4] Disenchant from an action bar button, a `/cast Disenchant` macro or the spellbook (try at least two), then click a Locked item: the click is blocked, error shown, item kept, and no "AddOn tried to call the protected function" error; the cursor stays until Esc or right-click
- [ ] 4.6 [backlog] [P3] Disenchanting a Normal item still works
- [ ] 4.7 [backlog] [P4] An enchant from the profession window can still go on a Locked item
- [ ] 4.8 [backlog] [P4] An oil or scroll can still be applied to a Locked item
- [ ] 4.9 [backlog] [P4] VendorFlip's Disenchant button refuses a Locked item

</details>

<details open>
<summary><b>5 Other guards</b> · 0 / 43</summary>

- [x] 5.1 [beta] A Locked item sold by right-click or dragged onto the vendor is bought straight back (2026-12-06: a Locked copy sold at a vendor was bought straight back, in 5.54)
- [ ] 5.3 [backlog] [P3] Buyback only ever buys back the Locked item, never a neighbouring buyback slot
- [ ] 5.4 [backlog] [P4] With ForeverPlus / Leatrix junk-selling on, a Locked gray item is bought back
- [ ] 5.5 [backlog] [P3] Destroy: dragging a Locked item out of the bags closes the delete popup, item kept
- [ ] 5.6 [backlog] [P3] Trade: a Locked item put into a trade pops back out, Normal items stay
- [ ] 5.7 [backlog] [P3] Mail: a Locked attachment is removed, Normal attachments stay
- [ ] 5.8 [backlog] [P3] Alt+Left-click steps an item through Junk, Mail, Normal, Locked, Always on me (no Confirm: it's held back for a later version); Alt+Right-click steps it back down
- [ ] 5.9 [backlog] [P5] (Deferred with Confirm, BACKLOG.md) Confirm item sold: it's bought back and the hold window asks; Allow once, sell it again: it stays sold; close and reopen the vendor and it's held again
- [ ] 5.10 [backlog] [P5] (Deferred with Confirm) Confirm item disenchanted: the click is caught and the window asks; Allow once, Disenchant again: it works once, the next try is caught
- [ ] 5.11 [backlog] [P5] (Deferred with Confirm) Confirm item put in a trade or mail: taken back out; Allow once, put it in again: it stays until the window closes
- [ ] 5.12 [backlog] [P5] (Deferred with Confirm) "Keep it" (or Esc) leaves everything blocked; Locked items never show the window
- [ ] 5.13 [backlog] [P3] Auto-marks: a gray becomes Junk; with the advanced rules on (an install from 1.0.0 has them; on a new install tick them under `/soc settings` > Show advanced options), a white weapon/armor piece becomes Junk and an unbound BoE green or blue becomes Mail
- [ ] 5.14 [backlog] [P3] Crafting materials (with that advanced rule on): on a character without Tailoring, Linen Cloth becomes Mail "(this character)"; on a tailor it's left alone once the Tailoring window has been opened
- [ ] 5.15 [backlog] [P3] Opening a profession window takes the **auto-marked** Mail off materials its recipes use (a Mail mark you set yourself stays); /soc status lists professions and which still need their window opened
- [ ] 5.17 [backlog] [P3] Auto-marks leave alone: quest items, enchanting materials (Strange Dust, essences, shards), food/drink, bags, ammo, shirts, tabards, soulbound gear, VendorFlip's held items
- [ ] 5.18 [backlog] [P3] Items traded to you, bought from a vendor or the AH, or mailed by a player aren't auto-marked; one already auto-marked elsewhere becomes Normal on this character
- [ ] 5.19 [backlog] [P2] (Retest deferred, BACKLOG.md: Light Feathers can still be auto-marked Mail) Consumables, reagents (Ankh, Light Feather) and vendor trade goods (thread, vials) are never auto-marked; old auto-marks on them, account-wide or "(this character)", are removed at login
- [ ] 5.20 [backlog] [P3] Alt+Clicking one of those marks it "(this character)" even with new marks set to all characters
- [ ] 5.21 [backlog] [P3] A trade good first seen on a vendor (not in the built-in list) becomes per-character after opening that vendor
- [ ] 5.22 [backlog] [P3] Changing an auto-marked item's level sticks after /reload and more loot
- [ ] 5.23 [backlog] [P3] /soc settings: each switch stops its rule; turning one back on marks matching items in your bags
- [ ] 5.24 [backlog] [P3] With Custodian auto-marks, Standing Orders: Vendor's own auto-mark Junk doesn't run and its panel points to /soc settings
- [ ] 5.26 [backlog] [P3] At a vendor, Alt+Right-click changes the level without selling the item
- [ ] 5.27 [backlog] [P3] Icons and tooltip lines show in the combined bag, separate bags and bank bags
- [ ] 5.30 [backlog] [P3] Bank: an Always on me item right-clicked or dragged into the bank (or a bank bag), or already there when you open it, is moved back to your bags; a Locked item stays banked
- [ ] 5.31 [backlog] [P3] Bank with full bags: one "bags are full" error, the item stays in the bank
- [ ] 5.33 [backlog] [P3] Save an equipment set with an item in it: its tooltip says "Standing Orders: Locked (equipment set "<name>")"; selling it is bought back
- [ ] 5.34 [backlog] [P3] `/soc set <name> lock`, `onme` or `off` changes that set's items; `/soc sets onme` changes the default for sets
- [ ] 5.35 [backlog] [P3] Save the set again without the item: it goes back to its own mark
- [ ] 5.36 [backlog] [P3] Alt+Right-click an item in a set: chat says it stays protected while it's in the set
- [ ] 5.37 [backlog] [P3] `/soc settings`, Equipment sets: each row is a dropdown: pick a level and the row shows it (a set also offers "default"); the default row changes every set left on "default"
- [ ] 5.38 [backlog] [P4] Mailbox with Posty Forever (or Postal) and its Express module on, in the **default bags** (Express only hooks those): open the Send Mail page and Alt+Left-click an unmarked item: if Express attaches it, its mark stays unchanged (chat says once that Alt+Left-click belongs to Express there); if Express attaches nothing on this client, Custodian changes the mark as usual, so the click is never dead. In a bag addon (ArkInventory, Bagnon...) Alt+Left-click at the mailbox always changes the mark. Alt+Right-click still changes marks everywhere; with Express turned off in Posty's options, Alt+Left-click at the mailbox changes the mark as usual
- [ ] 5.39 [backlog] [P3] Profession tools: put a Fishing Pole (and, if you have them, a Mining Pick, Blacksmith Hammer or Skinning Knife) in your bags: it isn't auto-marked Junk (no coin icon); a fishing pole that 1.0.0 had auto-marked Junk is unmarked after logging in on this build
- [ ] 5.40 [backlog] [P3] Chat logging: `/soc log off` (or Chat logging Off in the advanced options of `/soc settings`): looting a gray item marks it with no "Marked as" line in chat, and selling a Locked item shows the red error on screen but no chat line; `/soc log` names the level and lists both. `/soc log basic` (or `/soc chat on`) brings those lines back to chat, and so do Alt+Click replies ("... is now Locked."); typed commands such as `/soc lock <item>` always answer in chat. `/soc log verbose` (or `/soc debug`) adds `[debug]` lines; `/soc debug` again goes back to the default. A fresh install starts at Off; your saved Basic or Verbose stays after updates (Back to simple leaves it, and `/soc debug` twice comes back to it)
- [ ] 5.41 [backlog] [P3] Alt+Click sequence, the Quick loop (a new install, or `/soc click loop`): Alt+Left-click a Normal item: Junk, then Locked, then Mail, then no mark again; Alt+Right-click on any mark takes it off. `/soc click dial`: Alt+Left-click protects more and stops at Always on me ("... is already ..."), Alt+Right-click protects less and stops at Junk. `/soc click order lock junk`: Alt+Left-click goes Locked, then Junk. With Standing Orders: Vendor installed and selling Junk by itself, that order prints an orange warning (also under the sequence in `/soc settings`, and once at the next login), and an Alt+Left-click from Locked to Junk says Vendor will sell it. `/soc click loop` to finish
- [ ] 5.42 [backlog] [P3] Unusable soulbound gear, with `/soc why <item>` (shift-click any item link: from chat, the auction house or a vendor; you don't need to own it). On a cloth class (Mage, Priest, Warlock): `/soc why` a plate or mail armor piece says "this class can't use it" and that the rule is off; `/soc why` a cloth piece says it's left alone; `/soc why` a weapon type the class can train (a staff) says left alone, one it can't (a two-handed axe) says "can't use it"; an item whose required level is more than 5 above yours says "not usable for 5+ levels". Turn the rule on (`/soc settings` > Show advanced options > More auto-marks > Soulbound gear this character can't use) and the "rule is off" note goes away. On a character with Enchanting, a green or blue unusable piece says it stays Normal to disenchant. If you happen to have a soulbound piece this class can't use in your bags, it becomes Junk "(this character)" once the rule is on
- [ ] 5.43 [backlog] [P3] Mark menu: `/soc settings` > Show advanced options > "Alt+Click opens a menu to pick the mark instead" (or `/soc altclick menu`): Alt+Left-click and Alt+Right-click on an item open a small menu right next to the item (like a right-click menu, and always on the screen) with the item's name, the levels with icons (its own mark ticked; Always on me with the advanced options shown, in your sequence, or as the item's mark) and "This character only"; clicking a level sets it and closes the menu, and clicking the ticked one again takes the mark off; Esc or the X closes it without a change; the item isn't picked up. `/soc mark <shift-clicked item>` opens the same menu. Ticking "Alt+Click moves the mark along a sequence" again brings the sequence back
- [ ] 5.44 [backlog] [P3] Marked items window: `/soc list` (or Marked items in `/soc settings`) opens it: your marked items, most protected first, then the items in your bags; typing in the search box narrows the list with each letter (try part of an item name, then "locked"); shift-clicking an item in your bags (or a chat link) while the window is open, or dragging an item onto the search box, searches for that item, and a dragged item goes back to your bags; each row has a This character dropdown (starting at Account default), an All characters dropdown and the Mark that counts: set All characters to Locked and Mark says Locked (and the bag icon follows); set This character to Junk and Mark says Junk while All characters stays Locked (your other characters still see Locked); set This character back to Account default and Mark is Locked again; an item in an equipment set shows "(set)" next to its Mark; a row stays where it is when you change its mark, and Re-sort (or closing and opening the window) puts the most protected first again; unticking Items in my bags leaves only marked items; hovering a row shows the item's tooltip; Esc closes the window
- [ ] 5.45 [backlog] [P3] Upgrade from 1.0.0 (during 2.1.8): Alt+Click still works like 1.0.0 (the Protection dial); once the intro is closed (or right away when it doesn't show), a popup offers the Quick loop. Keep mine leaves your clicks, Switch changes to the Quick loop (`/soc click` says which), and either way it doesn't come back after a /reload
- [ ] 5.46 [backlog] [P3] Simple and advanced options: on a new install `/soc settings` shows how Alt+Click works, Gray items become Junk, the two buttons and Show advanced options ("All advanced options are at their simple defaults.", Back to simple greyed out). Ticking Show advanced options shows the rest (Alt+Click sequence, More auto-marks, New marks, Chat, Mark icons, Equipment sets); unticking hides them and changes nothing. Turn on Chat: the simple page names it; Back to simple asks (naming it), then Chat is off again and your marks are unchanged
- [ ] 5.47 [backlog] [P3] The sequence editor (Show advanced options > Alt+Click sequence): Up and Down move a mark, the box takes a mark out or puts it back (Normal can't be taken out), the dropdown says Custom after a change, and picking Quick loop or Protection dial brings a preset back; "Alt+Right-click goes back one step" and "Loop around at the ends" change what Alt+Click does at once; the note at the top of the page always says how Alt+Click works now
- [ ] 5.48 [backlog] [P3] New install (during 2.1.4): only gray items are auto-marked; the mark menu (`/soc mark <item>`) and the intro's short view offer Junk, Mail, Normal and Locked, and Always on me only after Show advanced options is ticked
- [ ] 5.49 [backlog] [P3] Mark icon styles: `/soc icon compare` opens Mark icon styles with Junk, Mail, Locked and Always on me over items from your bags in two columns, Game icons and Addon icons (no green missing-texture squares); Game icons (the default) show the letter and key without their painted border, with a thin dark edge; Use under Addon icons puts Custodian's badges on your bag items at once (and in the mark menu and the intro); Style under Mark icons (advanced options) offers the same two; `/soc icon reset` goes back to Game icons
- [ ] 5.50 [backlog] [P3] Disenchant mark: with Show advanced options ticked, `/soc mark <item>` and the Marked items window offer Disenchant (between Junk and Mail, with the Disenchant spell's icon); `/soc disenchant <item>` (or `/soc de <item>`) marks it and the bag icon shows; at a vendor, selling it shows the red error "... is marked Disenchant. Disenchant it, or lower it to Junk to sell it" and it's bought straight back; disenchanting it works (no red cover, no block); with the advanced options hidden, the mark menu doesn't offer Disenchant unless the item has it; `/soc icon compare` shows a Disenchant row with a teal sparkle badge
- [x] 5.51 [backlog] Vendor and mailbox tints: with a Locked, a Junk, a Mail and (advanced options) a Disenchant item in your bags, open a vendor: Locked and Disenchant are tinted red, Junk blue, Mail untinted; the mark icons still show on top and clicking a tinted item works as usual (selling Junk sells it; selling Locked is still bought back); change a mark with Alt+Click and the tint follows; close the vendor and the tints go. At the mailbox: Locked red, Mail blue, Junk and Disenchant untinted. `/soc highlight off` (or the switch under Mark icons) turns them off; `/soc highlight on` brings them back. Works in the default bags and the bag addons Custodian supports (ArkInventory, Baganator...)
- [x] 5.52 [beta] Soulbound copies (needs a green Bind on Equip item you can wear and haven't worn: buy the cheapest one at the auction house, and `/soc mail <item>` it if auto-marks didn't): take a green BoE item whose mark is Mail (auto-marks give BoE greens Mail) or Junk and equip it, so it's soulbound: chat (Basic) says its Junk, Mail or Disenchant mark is off it, and when you take it off again its bag icon is gone and its tooltip shows no mark, while a spare unbound copy of the same item keeps the item's mark. Alt+Click the soulbound copy: the reply says "(this copy)" and only that copy changes, not the spare; mark it Junk and it stays Junk. Alt+Shift+Left-click it: "its marks are for this copy only". A soulbound item (a quest reward) whose item you mark Mail shows no Mail icon. Log out and back in: the copy marks are still there (`/soc status` counts them under "copy marks on this character") (2026-12-06: played by the user)
- [x] 5.53 [release] Default marking: `/soc settings` > Show advanced options > Default marking offers Account wide (picked on a new install), Per character and Per copy. Pick Per copy (or `/soc scope copy`) and Alt+Click an unbound item that doesn't stack: only that copy gets the mark ("(this copy)"), a second copy of the same item doesn't; Alt+Click a stack (cloth, potions): the item gets the mark, as before. With `/soc altclick menu`, the menu from an item in your bags has "This copy only" (ticked and greyed out for a soulbound item, with "(soulbound)"). `/soc list` shows a "(this copy)" row for each soulbound item in your bags and each copy with a mark of its own, with one dropdown; Item's mark takes an unbound copy's own mark off. Set Default marking back to Account wide, and `/soc altclick cycle`
- [x] 5.54 [release] Copy marks and selling: Alt+Click a soulbound item to Locked (this copy) and sell it at a vendor: the red error shows and it's bought straight back, still Locked. Mark another soulbound item Junk and sell it: it stays sold. Log out and back in (not `/reload`): `/soc status` counts one copy mark fewer and `/soc list print` doesn't list the sold one
- [x] 5.55 [backlog] Trade, Will not be traded: open a trade with another player (or your own second account) and put an Always on me (or Locked) item in the bottom slot, "Will not be traded": it stays there (no red error), so they can enchant it. Put it in one of the six slots above instead: the red error shows and it's taken back out. Cancel the trade

</details>

<details open>
<summary><b>6 Edge cases</b> · 0 / 3</summary>

- [ ] 6.1 [backlog] [P3] In combat: opening bags and Alt+Click give no "action blocked" errors
- [ ] 6.2 [backlog] [P3] In combat: potions can still be used from the bags
- [ ] 6.8 [backlog] [P3] After a selling session, opening the bank, the auction house and talents shows no "AddOn has been blocked" messages

</details>

<details open>
<summary><b>8 Bag addons</b> · 0 / 9</summary>

- [ ] 8.1 [backlog] [P4] `<env> snapshot pre-bag-addons` (`<env>` as in RELEASING.md) `auto executed · game closed` `auto validated · snapshot saved`
- [ ] 8.2 [backlog] [P4] ArkInventory: `<env> profile only StandingOrders_Custodian ArkInventory !BugGrabber BugSack` `auto executed · game closed`; full restart; in its bag window: Alt+Click marks an item and the icon shows, Disenchant targeting turns Locked slots red, `/soc status` lists ArkInventory as supported, and in another character's bags Alt+Click does nothing; no Custodian errors
- [ ] 8.3 [backlog] [P4] Bagnon: `<env> profile only StandingOrders_Custodian Bagnon BagBrother !BugGrabber BugSack` `auto executed · game closed`; full restart; in its bag window: Alt+Click marks an item and the icon shows, Disenchant targeting turns Locked slots red, `/soc status` lists Bagnon as supported, and in another character's bags Alt+Click does nothing; no Custodian errors
- [ ] 8.3.1 [backlog] [P4] Bagnonium (Combuctor's new name): `<env> profile only StandingOrders_Custodian Bagnonium BagBrother !BugGrabber BugSack` `auto executed · game closed`; full restart; in its bag window: Alt+Click marks an item and the icon shows, Disenchant targeting turns Locked slots red, `/soc status` lists Bagnonium as supported, and `/soc intro` shows Bagnonium (was Combuctor) in green with its own icon and a check at the end, on one line; no Custodian errors
- [ ] 8.4 [backlog] [P4] Baganator: `<env> profile only StandingOrders_Custodian Baganator Syndicator !BugGrabber BugSack` `auto executed · game closed` (Baganator needs Syndicator, though its .toc lists it as optional); full restart; in its bag window: Alt+Click marks an item and the icon shows, Disenchant targeting turns Locked slots red, `/soc status` lists Baganator as supported, and in another character's bags Alt+Click does nothing; no Custodian errors
- [ ] 8.5 [backlog] [P4] AdiBags: `<env> profile only StandingOrders_Custodian AdiBags !BugGrabber BugSack` `auto executed · game closed`; full restart; in its bag window: Alt+Click marks an item and the icon shows, Disenchant targeting turns Locked slots red, `/soc status` lists AdiBags as supported; no Custodian errors
- [ ] 8.6 [backlog] [P4] BetterBags: `<env> profile only StandingOrders_Custodian BetterBags !BugGrabber BugSack` `auto executed · game closed`; full restart; in its bag window: Alt+Click marks an item and the icon shows, Disenchant targeting turns Locked slots red, `/soc status` lists BetterBags as supported; no Custodian errors
- [ ] 8.7 [backlog] [P4] ElvUI bags: `<env> profile only StandingOrders_Custodian ElvUI ElvUI_Libraries !BugGrabber BugSack` `auto executed · game closed`; full restart; in its bag window: Alt+Click marks an item and the icon shows, Disenchant targeting turns Locked slots red, `/soc status` lists ElvUI bags as supported; no Custodian errors
- [ ] 8.8 [backlog] [P4] `<env> restore` puts your addons back as they were `auto executed · after the last pass` `auto validated · restore verified`

</details>

<details open>
<summary><b>9 Mark icons</b> · 0 / 5</summary>

- [ ] 9.1 [backlog] [P3] Upgrade or fresh install: marked items' icons sit in the bottom left of the item button, 40% of its width across (a test build's old 30% moves to 40% once), slightly see-through, and stack counts stay readable
- [ ] 9.2 [backlog] [P3] `/soc settings`, Mark icons on bag items: Size reads "N% of the button's width" and -/+ moves it by 5% (10% to 100%); at 50% the icon is half the button across; the sample button and your open bags change at once
- [ ] 9.3 [backlog] [P3] Position is a dropdown: Bottom left, Top left, Top right, Bottom right, Center; pick one and the dropdown shows it; the sample and your bags follow
- [ ] 9.4 [backlog] [P3] Opacity -/+ moves by 5% (10% to 100%); at 100% the icon is solid; `/soc icon size 50`, `/soc icon position center`, `/soc icon opacity 60` do the same, and `/soc icon reset` goes back to 40%, bottom left, 75%
- [ ] 9.5 [backlog] [P3] The settings panel still shows every equipment set row below the mark icon controls (scroll if the panel scrolls); after `/reload` and on another character the icon settings are kept

</details>

<details open>
<summary><b>10 Demo tour and What's new</b> · 0 / 5</summary>

- [ ] 10.1 [backlog] [P3] The whole tour: `/soc demo`, then Next through every step (9). The bag steps show a Demo bag window of 12 real items (Shadowfang, Hearthstone, Linen Cloth...) with every mark; the tour panel sits beside each step's window; every Custodian window shows DEMO; hovering a demo item shows only its name, its mark and "(DEMO)", no other addon's lines. Alt+Click a demo item: its mark moves along the sequence. In the Guards step, click Shadowfang: refused ("DEMO: ... Custodian stops this"). Your own bags show none of your marks during the tour. Finish (or End tour): "Tour over", your own marks are back as before; no Lua errors
- [ ] 10.2 [backlog] [P3] Talk to a vendor during the tour: chat says the tour ended, the tour panel closes, and your own marks work there as usual (a Locked item you sell is bought straight back)
- [ ] 10.3 [backlog] [P3] `/reload` during the tour: afterwards no demo marks are left and `/soc list` shows only your own
- [ ] 10.4 [backlog] [P3] What's new after the upgrade: log in with this build over 1.2.0 (or 1.1.0): about 8 seconds in (after the intro, if it shows), a What's new window lists 1.3.0 and 1.2.0 highlights (the tour first); Take the tour closes it and starts `/soc demo`. `/reload`: it doesn't show again. `/soc whatsnew` shows it again
- [ ] 10.5 [backlog] [P3] A new install (`<env> profile clean`): the intro shows with Take the tour (it starts the tour and counts as Got it), and no What's new window

</details>

<details open>
<summary><b>11 LagLens reports</b> · 0 / 2</summary>

- [ ] 11.1 [beta] [P1] Litmus (with LagLens on): restart the game (this build adds a file, so `/reload` isn't enough), open your bags, move an item, then `/laglens api`: StandingOrders_Custodian is listed with bag passes (and tint passes at a vendor) and its numbers (buttons, tint place, tints on, demo); no Lua errors
- [ ] 11.2 [release] [P2] At a vendor, sell a Locked item: `/laglens snap test`, then `/laglens`: the seconds before show one "buyback started" mark for Custodian and a "buybacks" count; with LagLens disabled Custodian works as before

</details>

<details open>
<summary><b>12 Faster letters, one tint pass, mailbox close, settings in a fight</b> · 0 / 5</summary>

- [ ] 12.1 [beta] [P1] Litmus: `/reload`. With new marks set to the copy (`/soc scope copy`), Alt+Click an unbound green item until it's Locked. Right-click it at an open letter, then drag it out of the bags to delete it. Pass: refused both times with the red "is Locked"; no Lua errors. Set the scope back
- [ ] 12.2 [release] [P2] Fill a letter with 7 or more unmarked items (Standing Orders: Mail, or by hand). Pass: no hitch, an item marked Locked is still refused, and two seconds after the last bag change `/run print(StandingOrdersCustodian.CopyIDsCurrent())` prints true
- [ ] 12.3 [release] [P2] At a vendor, sell a Junk item and buy it back; at the mailbox, move a Locked item to another slot. Pass: the tint goes and comes with the item
- [ ] 12.4 [release] [P2] Open and close the mailbox, then open the bags away from it. Pass: no red or blue tints; `/laglens api` shows tint place none
- [ ] 12.5 [release] [P3] Hit a target dummy or a mob and type `/soc settings`. Pass: one chat line, no error in BugSack, and the settings open when the fight ends

</details>
