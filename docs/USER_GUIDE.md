# Revizo user guide

[Version française](USER_GUIDE.fr.md)

Revizo is a maintenance log and part-reference book for your cars. You
note what was done, when and at what mileage; you keep the part numbers
that fit each car; and you open a shop's search for a part in one tap.

Everything stays on your phone. There is no account, no ads and no
tracking, and the app works offline.

- [Installing](#installing)
- [First launch](#first-launch)
- [Your cars](#your-cars)
- [Logging a maintenance](#logging-a-maintenance)
- [Part references and Buy](#part-references-and-buy)
- [Settings](#settings)
- [Backup and restore](#backup-and-restore)
- [Updates](#updates)
- [Starting again](#starting-again)
- [Privacy](#privacy)
- [Reporting a bug](#reporting-a-bug)

## Installing

Revizo is not in a store. Download the APK from the
[latest release](https://github.com/FlorianRuen/Revizo/releases/latest)
on GitHub, on your phone:

- `revizo-<version>-arm64-v8a.apk` for almost every phone of the last
  years;
- `revizo-<version>-universal.apk` if you are unsure: it works on every
  phone, and is bigger;
- `armeabi-v7a` for old 32-bit phones, `x86_64` for emulators.

Open the file. The first time, Android asks you to allow your browser to
install apps: allow it, then go back. Revizo needs Android 8.0 or later.

## First launch

Four slides show what Revizo does: the history of each car, part
references, your data staying on your phone, and updates without a store.
Swipe them or tap **Next**; **Skip** goes straight to the last one.

The last slide asks whether Revizo should **look for new versions once a
day on GitHub**. **Turn on** or **Not now**: both are fine, and you can
change it later in **Settings → Updates**. Nothing is sent to GitHub
before you say yes, and the first check happens at the next launch.

Then **Add your first car**: the plate, a nickname, the make, the model
and the current mileage. **Save** opens your garage with that car.
**Later** opens an empty garage; you add a car from there.

The slides are shown once. They come back only after
[Reset everything](#starting-again).

## Your cars

The garage is the first screen. It lists your cars in the order you added
them. Each card shows the plate, the name, the make, model and version,
the mileage, and the date of the last maintenance:

> `[F| AB-123-CD]` **Clio** · Renault Clio 1.0 TCe 90 · 84,200 km ·
> Last maintenance: 2 March 2026

The name is the nickname; without one, the make and model; without them,
the plate. The gear at the top opens Settings.

**Add a car** asks for:

- **Plate** and its **format**:
  - **French**, for plates since 2009, `AA-123-AA`. Type it as you like
    (`ab123cd`, `AB 123 CD`): Revizo writes it `AB-123-CD`. Plates that are
    never issued are refused (letters I, O or U, `SS` or `WW`, `000`).
  - **Other**, for any other plate: a foreign one, or an old French one
    (`123 ABC 45`). Up to 15 letters, digits, spaces or dashes.

  For a new car, the format follows what you type: a plate that reads as
  French selects French. Tap a format to keep it. French plates show a
  blue band with an "F"; other plates show without it.
- **Nickname**, **Make**, **Model**, **Version** (the engine: "1.0 TCe
  90"), all optional. Make and model are chosen from a list: tap
  **Make**, type `citro` to find Citroën, then tap **Model** for that
  make's models. For the most common models, the list gives each
  generation with its years: type `corsa` for Corsa A (1982–1993) to
  Corsa F (2019–), and pick yours by its year. Changing the make clears
  the model. The body ("SW", "Estate") goes in **Version**, and the
  generation too when the list has none. For a generation sold from 2012
  on (Clio IV, 208 I, Golf VII…), **Version** is a list of its engines,
  by fuel, from ADEME's open data: tap "dCi 90 ch" and **Fuel** becomes
  Diesel. **Other** types any version, **Engine missing?** asks for one
  on GitHub, and a version you typed before stays. A make or model is missing?
  **Make or model missing?** at the bottom of the list asks for it on
  GitHub.
- **Fuel**, **First registration** and **VIN**, optional. A VIN has 17
  letters and digits, without I, O or Q.
- **Roadworthiness test**: which rule gives the date of the next test.
  **French rule: 4 years, then every 2 years**; **Collection car: every 5
  years**, for a car registered as a collection car (tested on 14 May
  2025: by 13 May 2030; nothing for a car put on the road before 1960);
  **Licence-free car: 5 years, then every 3 years**, for a licence-free
  car (registered on 2 March 2023: first test by 1 March 2028; tested on
  14 May 2025: by 13 May 2028); or **Don't show**, which hides the due date, the **Roadworthiness
  test** section and its reminder (the tests logged are kept). Until you
  choose, it follows the plate: French rule for a French plate,
  Licence-free car for an Aixam, Chatenet, Ligier, Microcar or Citroën
  Ami with a French plate, Collection car for a French plate put on the
  road before 1960, Don't show for any other plate. A car with an old French plate (`123 ABC 75`) is filed as
  Other: choose French rule to see its date.
- **Mileage**, required: `84200`, `84 200` and `84.200` all read
  84,200 km.

Two cars cannot have the same plate.

Tap a car to open its page, one screen that scrolls:

- the plate, the description, the mileage, and three figures: the date of
  the **last maintenance**, the number of **maintenance** entries, and the
  distance **per year** (from the oldest to the newest entry, once they
  are at least 6 months apart: 52,000 km in March 2022 and 84,200 km in
  March 2026 make 8,090 km per year);
- unless its **Roadworthiness test** is **Don't show**, the last day for
  its next **roadworthiness test** (contrôle technique), as the law sets
  it (here, the French rule; a collection car is due 5 years after its
  last test): the
  first one before the 4th anniversary of the first registration, then
  every 2 years after the last test. Tested on 14 May 2025: by
  13 May 2027. It turns amber 2 months before, and red when it is late. A
  re-inspection does not move the date.
  With no date to count from, Details asks for the first registration
  date; a car over 4 years old with no test logged asks for its last test.
  After a failed test, the line shows the re-inspection's date, 2 months
  after the test: failed on 14 May 2026, re-inspection by 13 Jul 2026.
  With critical defects, a red line says not to drive until repaired;
- **+ Maintenance** and **+ Part**, to add one;
- **Roadworthiness test**: the tests logged, newest first, with their
  result and test centre. A test is not a maintenance: it is not in the
  history and has no parts fitted. **Log a test** asks for the date, the
  mileage, the **Result** (Passed, Failed: major defects, Failed: critical
  defects), and if you want the **Test centre**, its **Location**, the
  **Cost** and **Notes**. Its mileage raises the car's and is a point of
  the chart. Under a failed test: "Re-inspection by 13 Jul 2026" and
  **Log the re-inspection**, which opens the same form with the centre
  filled in; once one passes, "Re-inspection passed on 4 Jul 2026". Tap a
  test to change it, or delete it from its menu (its re-inspections go
  with it). Tests logged as maintenance before v0.5.0 moved here, with
  their date, mileage, result, cost and garage as centre;
- **Next maintenance**: the reminders you asked for, one line per job,
  soonest first. When you log a maintenance, turn on **Remind me of the
  next one**: each job you chose gets its own **Every … months** and
  **Every … km**, filled with a common value when there is one (engine
  oil and oil filter: 12 months or 15,000 km; air filter: 24 months or
  30,000 km; check your service book), empty otherwise (front pads, brake
  fluid). Leave both empty for no reminder on that job. Engine oil on
  2 Mar 2026 at 84,200 km: "Oil change: Engine oil, by 2 Mar 2027 or
  99,200 km", whichever comes first; the mileage turns into a date at the
  car's distance per year. Amber 1 month or 1,000 km before, red when
  late. Tap one to change how often, or **Delete** it. When you log that
  job again, its reminder is offered with the same values, and the old
  one ends; the other jobs' reminders stay;
- **Mileage**: a chart of the mileage at each maintenance, over **1
  year**, **3 years** or **All**. Tap a point to read its date and
  mileage. With several readings on one day, it shows the highest. It
  needs maintenance on two different dates in the period;
- the **History**, grouped by year;
- **Costs**, once a maintenance or a roadworthiness test has a cost: the
  total since the first year with a cost ("Total: €668.90, since 2025"),
  then each year, newest first, with its **Maintenance** and
  **Roadworthiness tests** (re-inspections included). A cost of 0 counts.
  Only the costs you entered are counted: work you did yourself counts
  for the parts you paid, not your time. A line says how many maintenances
  have no cost ("1 maintenance without a cost is not counted");
- **Parts**, with the number of references, which opens the car's parts;
- **Details**: fuel, first registration and VIN. A long press on the VIN
  copies it. **Tyres** shows the size of the tyres last fitted:
  "205/55 R16 91V", or "Front 225/40 R18 92Y, rear 255/35 R18 94Y" when
  they differ; without a tyre fitted, the last tyre reference added. **See it online** opens, in your browser:
  - **HistoVec**, the government's service where the owner gets the car's
    history and its roadworthiness tests, with the registration
    certificate;
  - **L'argus**: the technical sheet (engines, specifications) or the
    price guide of the car's make and model. L'argus covers cars up to
    15 years old: for an older car, a line says so instead.

  These sites receive only the make and model, never your plate, and
  Revizo earns nothing.

The car's mileage is the one of its latest maintenance, or the one typed
in the car's details. **Edit** changes its details.

**The favourite car.** The star in a car's page, or on its card in the
garage, makes it the favourite: Revizo opens on it, and Back leads to the
garage, where it comes first. Only one car is the favourite; tap its star
again to have none. The first car you add is the favourite; after the
update from 0.1.0, your first car is.

**The history as a PDF.** **Export as PDF**, in the car's menu (⋮), makes
a PDF to hand to a buyer or to print: the car, its maintenance newest
first with the parts fitted, its roadworthiness tests with their
re-inspections, and its other part references. Costs are left out unless
you turn on **Include costs** (off each time): then each maintenance and
test shows its cost, and the PDF ends with the costs per year. You choose where to save
it, as a backup: for example `revizo-ab123cd-2026-12-20.pdf`. The notes
of maintenances and tests are not in it.

**Delete**, in the menu, deletes the car **with its maintenance and its
part references**, after a confirmation.

## Logging a maintenance

On a car's page, tap **+ Maintenance**. The editor starts with the
**Date** (today by default) and the **Mileage** (the car's current
mileage by default), side by side, then **What was done** and **Add an
operation**. **Save** stays greyed out until an operation is added.

- **Add an operation** opens one sheet, nearly the screen's height, with
  the parts of the car not chosen yet as a grid of icons: oil change,
  brakes, tyres, timing, cooling, air conditioning, ignition, battery,
  lights, wipers, suspension, clutch, gearbox and drivetrain, exhaust,
  and other. Nothing opens over this sheet until **Done**.
- Picking one shows its usual jobs to check, in the same sheet, under
  "Add an operation › Brakes"; the back arrow returns to the grid and
  drops it. Brakes: front pads, rear pads, front discs, rear discs, rear
  drums, rear brake shoes, brake fluid, calipers, brake hoses, handbrake
  cable. Oil change: engine oil, oil filter, air filter, fuel filter,
  cabin filter, service indicator reset. Lights: each bulb, left and
  right apart. **Other** opens a text field for what is not listed; the
  operation **Other** has the text field only. **Done** needs at least
  one job or a text: "Choose what was done" otherwise. Closing the sheet
  another way drops the operation.
- Under each job checked that is a part (oil filter, front pads, front
  tyres…), the car's references of that job show as chips, the last one
  fitted first. It comes checked: the same oil filter is usually fitted
  each time. Tap another chip to fit that one instead; one reference per
  job. Tap the checked chip to fit none.
- **+** at the end of the chips adds a new reference, in place: the
  **Brand**, from a list with a search (the car maker's original part,
  the brands made for this part, and **Other** for the one you typed),
  and what tells it apart: the size and
  model of a tyre (the size starts with the car's), the product and
  viscosity of an oil, the bulb type, the length of a wiper blade, the
  capacity of a battery, the reference of any other part. While you fill
  it in, **Cancel** and **Add the reference** replace **Done** at the
  bottom: **Add the reference** saves it and checks it. The back arrow
  goes back one step at a time; going back or closing the sheet asks
  "Drop this reference?" when you typed something. Its other details (index, season, notes…) are added
  later from the part's screen.
- Each operation then shows as a card: its icon, its name, what was done
  ("Front pads, front discs"), and each part fitted on its own line
  ("Front pads · Bosch · 0 986 494 096"). Tap the card to change what
  was done: the sheet opens on its jobs; the cross removes it, with what
  was checked under it. Once all 15 are chosen, **Add an operation** is
  hidden.

Once an operation is added, the rest of the form appears:

- **Cost**, in euros, optional: `89` or `89,90`. One cost for the whole
  maintenance.
- **Done by**: **Garage**, with its name if you want, or **Myself**. The
  name opens a list: the garages you used before, most recent first, then
  the national chains (Feu Vert, Midas, Norauto…). Type `nor` in its search
  to find Norauto. **Other** lets you type any name, such as "Garage
  Martin" or "Norauto Cesson".
- **Remind me of the next one**: on, a line sums it up ("Engine oil, oil
  filter: 12 months or 15,000 km"); tap it to change the months and
  kilometres of each job (see Next maintenance above).
- **Notes**.

Example: the Clio is at 80,000 km. You log an **Oil change** (engine oil,
oil filter, with the Purflux LS 973 under Oil filter) and **Brakes**
(front pads) on 2 March 2026, at 84,200 km, at Garage Martin, for 189 €. The history shows "Oil change: engine oil, oil
filter · Brakes: front pads", and the Clio now shows 84,200 km.

**The mileage rule.** Saving a maintenance raises the car's mileage when
the maintenance's is higher. It never lowers it. You can log an old
invoice (14 May 2024, 61,000 km, Timing: timing belt, 650 €): Revizo says the
mileage is lower than the car's, and saves it; the Clio stays at
84,200 km. Editing or deleting a maintenance never changes the car's
mileage either: correct it in the car's **Edit** if needed.

The history is grouped by year, newest first. Each line shows the date,
mileage, the operations with their icons and what was done, the cost and
who did it. Tap one to see everything, one line per operation with its
jobs, the parts fitted during it, and **Edit** to change them. **Delete**
keeps the part references: they are no longer fitted during it.

**Logged before v0.6.0.** Maintenances logged with an older version are
not converted. They keep their operations, their text and their reminder.
An old operation that is now a job shows under its operation: oil filter
as "Oil change: oil filter", spark plugs under Ignition, timing belt
under Timing; brake pads and brake discs show as Brakes, shock absorbers
as Suspension, with no job. Editing one asks what was done for each
operation, as for a new one.

## Part references and Buy

A car's **Parts** page lists the references that fit it, grouped by type:
oil filter, front pads, front tyres… **Add a part** asks for:

- the **type**: a job, listed under its operation (Brakes › Front pads).
  Jobs that are not parts, such as wheel alignment or gas recharge, are
  not in the list. A reference added before v0.6.0 keeps its type: an oil
  filter stays an oil filter; brake pads, tyres, wipers, bulbs, battery
  and clutch show as their operation, and editing one asks for a job;
- then the fields of that kind of part:
  - **tyres**: the **Size** (`205/55 R16`, required; `205/55r16` or
    `205 55 16` are read the same), the **Load and speed index** (`91V`),
    the **Brand**, the **Model** (`CrossClimate 2`) and the **Season**
    (Summer, Winter, All season). No reference;
  - **engine oil**: the **Brand**, the **Product** (`Quartz Ineo ECS`),
    the **Viscosity** (required, from 0W-16 to 15W-40, or **Other**), the
    **Standard** (`ACEA C3`) and the **Reference**;
  - **bulbs**: the **Bulb type** (required: H7, H4, W5W, LED… or
    **Other**), the **Brand** and the **Reference**;
  - **wiper blades**: the **Length** in mm (required), and for the front
    the **Passenger side length** (`600` and `400`), the **Brand** and the
    **Reference**;
  - **battery**: the **Capacity** in Ah (required, `70`), the **Cold
    cranking** in A (`640`), the **Brand** and the **Reference**;
  - any other part: the **Reference** ("LS 973", required) and the
    **Brand** ("Purflux"), as written on the box or the invoice;
- the brand is chosen from a list. For a part with makers listed (tyres,
  filters, pads, oil…), the list holds only them ("Renault (original
  part)" first, then Michelin, Continental… for tyres), then the brands
  you typed before for that kind of part. For the others, the makers of
  the part come first, then the ones you typed before, then all the
  others. **Other**, at the bottom, lets you type a brand that is not
  listed;
- **notes**: "from 03/2019", the VIN range, front or rear.

A part reads as it is written on the shelf: "Michelin CrossClimate 2 ·
205/55 R16 91V · All season", "Total Quartz Ineo ECS · 5W-30", "Philips
H7", "Bosch · 600 + 400 mm", "Varta · 70 Ah, 640 A", "Purflux · LS 973".
A reference added before v0.7.0 reads as before; editing it shows the
fields of its kind, empty, with its old reference kept in **Reference**.

Which maintenances a part was fitted during is chosen in the maintenance
editor, under each job. The part's page lists them under **Fitted
during**, newest first ("2 Mar 2026 · 84,200 km · Oil change"), each
opening that maintenance, or "Not fitted during a logged maintenance".
Changing a reference changes it in every maintenance it was fitted
during: a part that really changed is a new reference. Deleting a
reference fitted during maintenances says from how many it is removed.

On a part, **Buy at Oscaro** opens Oscaro's search in your browser: for
an oil filter, its brand and reference (`Purflux LS 973`,
`https://www.oscaro.com/search?q=Purflux+LS+973`); for tyres, oil and bulbs, the
brand, then the model or product, then the size, viscosity or bulb type
(`Michelin CrossClimate 2 205/55 R16 91V`, `Total Quartz Ineo ECS 5W-30`,
`Philips H7`); for wiper blades and batteries, the brand and the
reference. The menu next to it searches Autodoc, Mister Auto,
Piecesauto24 or Carter-Cash instead, or **copies the reference** (the same
text). Revizo earns nothing from these links, and they carry nothing but
that text. Choose the shop of the button in **Settings → Preferred
shop**.

## Settings

The gear on the garage opens Settings:

- **Appearance**: System, Light or Dark.
- **Language**: System, English or Français.
- **Preferred shop**: the shop of the **Buy** button. Oscaro by default.
- **Reminders**: notifications, off at first. Turning them on asks
  Android for the permission; if you refuse, the page says so, with a
  button to the phone's settings. **Roadworthiness test**: when to be
  told before the test of the cars that asked for it (**Remind me of the
  roadworthiness test**, in the car's editor or when you log a test): 3
  months, 1 month and 1 week before by default, from 6 months to the day
  itself. A maintenance reminder comes 1 week before and on the day.
  **Reminders set** lists them all: tap a maintenance to change or delete
  it, or turn a test reminder off. A notification comes at 9:00, "Clio:
  Oil change, By 2 Mar 2027 or 99,200 km", and opens the car. Revizo
  plans them on your phone: no server, nothing sent.
- **Data and backup**: [backups](#backup-and-restore) and
  [Reset everything](#starting-again).
- **Updates**: [see below](#updates).
- **About**: the version, the licence (GPL-3.0-only), the source code,
  **Report a bug**, and what Revizo does with your data.

## Backup and restore

Your data is only on your phone, unless you turn on the automatic backup.
Back it up before you change phones or reset it.

- **Settings → Data and backup → Back up** saves one file, for example
  `revizo-backup-2026-12-17.json`, where you choose: your phone, a cloud
  drive, a USB key. The file holds your plates and VINs in clear text:
  keep it somewhere safe.
- **Automatic backup** does it for you, in a folder you choose, each time
  something changed: in Google Drive, for example. Off until you choose a
  folder. A folder that stays on the phone does not protect you if you lose
  it. The section shows the last backup; when changes have waited 7 days for
  one, your garage says so. [How to turn it on](AUTOMATIC_BACKUP.md), check it and
  restore on a new phone.
- **Restore** reads such a file. Revizo first checks it, then shows what
  it holds ("2 cars, 14 maintenance entries, 9 part references") and asks
  to **replace all the cars on this phone**. Restoring does not merge:
  what was on the phone is replaced.

If the file is not a Revizo backup, comes from a newer Revizo (update the
app first), or is damaged, Revizo says so and changes nothing.

Theme, language, shop and updates are settings of the phone: they are
not in the backup.

## Updates

If you turned them on, Revizo asks GitHub once a day, when it starts,
whether a new version is out. In **Settings → Updates**:

- **Check automatically** turns the daily check on or off.
- **Check** looks once, now, even with the switch off.
- When a version is available, **What's new** shows its notes in your
  language, and **Update** downloads the APK for your phone, checks it,
  and hands it to Android, which asks you to confirm. Your cars stay.

You can also download a new APK from GitHub Releases yourself and install
it over the old one.

## Starting again

**Settings → Data and backup → Reset everything** erases, on this phone:
every car, its maintenance and its parts, and the settings (theme,
language, shop, your answer about updates, reminders), and cancels the
reminders. It also turns the automatic backup off. Back up first if you may
want your data back: there is no undo. Backup files are not touched, those
of the automatic backup included. Revizo then starts as on the first day, with the slides.

## Privacy

- No account, no ads, no analytics, no crash reports.
- Your data stays on your phone, in the app's private storage, and in the
  backup folder if you choose one: the app that folder belongs to may send
  the files online.
- The phone's Google backup does not hold your cars. When you set up a new
  phone, a direct transfer from the old one brings them (Android 9 and
  later); check that they are there before you erase the old phone.
- The only network call Revizo makes is the update check, if you turned
  it on, or when you tap **Check**. It sends nothing else.
- Reminders are planned and shown by your phone: nothing goes through a
  server, and on a locked phone that hides content, only "Revizo"
  shows.
- **Buy** opens your browser on the shop's site, with the part's text only
  (brand, reference, size):
  from there, it is the shop's site, under its own rules.

## Reporting a bug

Open an issue on [GitHub](https://github.com/FlorianRuen/Revizo/issues/new/choose),
with the **Bug report** form: what happened, the steps, and your version
(in **Settings → About**; **Report a bug** there fills it in). Ideas go in
the **Feature request** form, and impressions after trying Revizo in
**Feedback from a tester**. You may write in French or English. Issues
are public: never write your plate or VIN in them.
