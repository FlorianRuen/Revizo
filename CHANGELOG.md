# What's new

What changed in each version of Revizo, for the people who use it. The
release notes and the app's "What's new" are built from this file
([spec 0002](docs/specs/0002-release-notes-changelog.md)).

## Unreleased

## 0.10.0 (2026-12-30)

an automatic backup to a folder you choose, and Revizo opens again on Android 8 to 10

- **Automatic backup**, in Settings, Data and backup: choose a folder, for example in Google Drive, and Revizo saves your cars there each time something changed. It keeps the last 5 days, or only the latest. Off until you choose a folder. A folder that stays on the phone does not protect you if you lose it. Neither Google Drive nor Nextcloud was tried on a phone yet: check that the files arrive
- Your cars are no longer copied in **the phone's Google backup**, which could hold them without Revizo saying so. If you counted on it to get them back, turn on the automatic backup instead. A direct transfer from your old phone to a new one still brings your cars, on Android 9 and later
- Fix: Revizo opens again on Android 8, 9 and 10; version 0.9.1 closed as soon as it started. Install this version over it, without uninstalling: your cars are still there

Your cars, their history and your backups do not change. The automatic backup is off until you choose a folder.

## 0.9.1 (2026-12-23)

no more empty space at the bottom once the keyboard is closed

- Fix: pages take the whole screen again once the keyboard is closed; the bottom could stay empty, at the keyboard's height

Your cars, their history and your backups do not change.

## 0.9.0 (2026-12-22)

a new part added without the wrong button, icons drawn for Revizo, and a mileage chart with one point per day

- Adding a new part while logging a maintenance: **Add the reference** takes the place of **Done** at the bottom of the sheet, above the keyboard, so the wrong button is no longer the one in view. The brand is chosen from a list with a search, and **Other** takes a brand that is not in it. Going back or closing the sheet asks before dropping what was typed
- Icons drawn for Revizo: each operation shows its part, a brake disc and its caliper, a belt on its pulleys, a thermometer in the coolant, and the roadworthiness test a car with a tick
- The mileage chart shows one point per day, the highest mileage, and no line when everything is on the same date: 202,325, 202,500 and 245,000 km logged on one day no longer draw a square

Your cars, their history and your backups do not change.

## 0.8.0 (2026-12-21)

one sheet to log a maintenance, with the parts picked under each job, and the test of licence-free cars

- Logging a maintenance takes one sheet, with nothing opening over it: pick the operation from a grid, check what was done, and the part fitted is a chip under its job, the last one fitted already checked. **+** adds a new reference right there, with its brand and what tells it apart (a tyre's size starts with the car's); its other details come later from the part's screen. One reference per job
- Licence-free cars get their own roadworthiness rule: **Licence-free car: 5 years, then every 3 years**, chosen by default for an Aixam, Chatenet, Ligier, Microcar or Citroën Ami. Registered on 2 March 2023: first test by 1 March 2028
- **Buy at…** for a filter, pads, discs and the other parts without their own fields searches for the brand and the reference: "Purflux LS 973"

Backups made with 0.8.0 cannot be restored by an older version: update every phone you restore on.

## 0.7.0 (2026-12-20)

a compact maintenance editor, parts picked from the car's references, and tyres by their size

- A compact maintenance editor: date and mileage, then one card per operation with what was done and the parts fitted. **Add an operation** opens a list, then a sheet to check what was done; the cost, who did it, the reminder and the notes come once an operation is chosen, and the reminder reads on one line ("Engine oil, oil filter: 12 months or 15,000 km")
- The parts fitted are picked from the car's references, under each job of a maintenance: **Choose the part fitted** offers the last one fitted first, or a **New reference**. One reference can be fitted during several maintenances, and its page lists them all
- Tyres, engine oil, bulbs, wiper blades and batteries get their own fields: a tyre has its size, index, model and season ("Michelin CrossClimate 2 · 205/55 R16 91V · All season"), an oil its product and viscosity. **Buy at…** searches for them, the brand list shows only the makers of the part, and the car's details show its tyre size

Your maintenances and references do not change: a part linked to a maintenance stays linked to it, and a reference added before keeps its brand and reference. Backups made with 0.7.0 cannot be restored by an older version: update every phone you restore on.

## 0.6.0 (2026-12-20)

operations in two levels, with what was done picked from a list

- Operations in two levels: choose the part of the car (Oil change, Brakes, Lights…), then what was done from its usual jobs (engine oil, oil filter; front pads, brake fluid; left dipped beam…), or **Other** to type it. The history reads "Brakes: front pads, brake fluid", and reminders and part references are now per job

Maintenances and part references you logged before keep their operations, text and reminder as they were; editing one asks for what was done. Backups made with 0.6.0 cannot be restored by an older version: update every phone you restore on.

## 0.5.0 (2026-12-20)

the roadworthiness test on its own, the costs per year and the history as a PDF

- The roadworthiness test is now its own record, apart from maintenance: date, mileage, result, and optional test centre, location, cost and notes. A failed test offers **Log the re-inspection**, and shows its status. Tests no longer appear in the history or have parts fitted; those you logged as maintenance move to the Roadworthiness test section
- A car's editor now says which roadworthiness rule applies: the French rule, every 5 years for a collection car, or Don't show. A car with an old French plate (`123 ABC 75`) can now show its next test: choose the French rule. Until you choose, it follows the plate, as before
- A Costs section on a car's page adds up the costs you entered: the total, then each year with its maintenance and its roadworthiness tests, and how many maintenances have no cost
- A car's history as a PDF, to hand to a buyer or print: **Export as PDF** in the car's menu, with its maintenance, parts fitted, roadworthiness tests and part references; costs only if you turn on **Include costs**
- Licence-free cars are in the list of makes: Aixam, Chatenet, Ligier and Microcar, with their models

Your roadworthiness tests logged as maintenance move to the Roadworthiness test section on their own; a maintenance that also had other operations stays in the history without the test. Backups made with 0.5.0 cannot be restored by an older version: update every phone you restore on.

## 0.4.1 (2026-12-19)

reminders you ask for, per maintenance and per car

- Reminders are now the ones you ask for: turn on Remind me of the next one when you log a maintenance and say how often (filled with the usual value), and get a notification 1 week before and on the day; the roadworthiness test reminder is turned on per car, in its editor or when you log a test; Settings → Reminders lists them all. Intervals you changed by hand in 0.4.0 become reminders; the others stop
- Fixed: in Settings, the Reminders row is now part of the App card, under Preferred shop, instead of a separate card stuck to it

Your cars, their history and their parts do not change. The test reminder is off for every car after the update: turn it on in the car's editor if you want it. Reminders from the default intervals of 0.4.0 stop.

## 0.4.0 (2026-12-19)

reminders before a maintenance or the roadworthiness test, and a section for your tests

- Reminders: a car's page shows when each maintenance is next due, by date or mileage, with intervals you can change; turn on notifications in Settings to be told 3 months, 1 month and 1 week before, or when you choose, and before the roadworthiness test
- A Roadworthiness test section on a car's page lists your tests and logs one in a tap, with its result; after a failed test, the car shows the re-inspection's date, and a warning for critical defects
- See it online no longer offers L'argus for a car over 15 years old, which L'argus does not cover, and says why

Your cars, their history and their parts do not change. The roadworthiness tests you logged before have no result and count as passed. Reminders stay off until you turn them on in Settings → Reminders.

## 0.3.1 (2026-12-18)

the engine of your car, from a list

- Choose your car's engine from a list, for the generations sold from 2012 on (Clio IV, 208 I, Golf VII…): "dCi 90 ch" also fills the fuel; Other types any version

## 0.3.0 (2026-12-18)

the next roadworthiness test, model generations, and a car seen online

- A car's page shows when its next roadworthiness test is due, from its first registration and the tests logged, in amber 2 months before and in red when late
- Choose your car's generation, with its years, for the most common models: Corsa A to Corsa F, Clio I to Clio VI, Golf III to Golf VIII…
- See a car online, from its Details: HistoVec for its history and roadworthiness tests, L'argus for its technical sheet or its value; only the make and model are sent, never the plate
- The garage of a maintenance is chosen from a list, like the make and the part brand: the garages you used, then the chains, and Other for any name; its search works with the keyboard open (fixed)
- The buttons of a car's page are shorter, + Maintenance and + Part, and fit on one line
- Fixed: the end of a car's page, and of other screens, was hidden under Android's navigation bar and could not be reached

Your cars, their history and their parts do not change. A model chosen or typed before keeps its name; choose its generation in the car's editor if you like.

## 0.2.0 (2026-12-18)

a page per car with its mileage chart, a favourite car, and lists for makes, part brands and garages

- Star your favourite car: Revizo opens on it, and it comes first in the garage; your first car is the favourite to start with
- A car's page is now one screen: its mileage, last maintenance, distance per year, a chart of the mileage over 1 year, 3 years or all, its history, and two buttons to add a maintenance or a part; the parts have their own page
- Choose a part's brand from a list, with the brands for that part first and your car maker's original part; Other lets you type any brand
- Choose your car's make, then its model, from a list of about 70 makes sold in France and Europe since 1990, with a search that ignores accents
- The garage name suggests the garages you used before, then the national chains (Feu Vert, Midas, Norauto…); any name can still be typed
- Buy searches car-parts shops only: Oscaro, Autodoc, Mister Auto (fixed, it opened an error page), Piecesauto24 and Carter-Cash; Amazon and eBay are gone

Your cars, their history and their parts do not change. Makes, models and brands typed in 0.1.0 stay as they are. If you had chosen Amazon or eBay for Buy, it now opens Oscaro; pick another shop in Settings.

## 0.1.0 (2026-12-18)

a maintenance log and part references for your cars

- Keep every car of the household in one garage: French plates (AB-123-CD) are checked and formatted, other plates are free; nickname, make, model, version, fuel, first registration, VIN and mileage.
- Log each maintenance: date, mileage, operations from a list of 19 (oil change, filters, brakes, tyres, timing belt, roadworthiness test…) or your own words, cost, garage or done yourself, notes. The history is grouped by year with its total, and a higher mileage updates the car's.
- Keep the part references that fit your car (brand, reference, notes, the maintenance they were fitted at) and tap Buy to search one at Oscaro, or Autodoc, Mister Auto, Amazon or eBay, in your browser. Revizo earns nothing from these shops.
- Back up the whole garage to one file and restore it on another phone.
- Light and dark themes, English and French, a short intro and a quick start to add your first car.
- If you turn it on, Revizo looks for a new version on GitHub once a day and installs it; it never contacts anything else.
