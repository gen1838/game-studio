# Pulling back Gullwing Post 1.4.0

**This plan cannot be used yet.** It depends on a recovery build that does not exist. Do not release 1.4.0 until that build has been made and tested.

The kept 1.3.2 package (132) will not work. The store refuses a lower build number, phones will not install it over 1.4.0, and it cannot read the version 9 saves that 1.4.0 writes.

## Prepare before 1.4.0 goes out

- **Make the recovery build, 1.3.3.** The programmer starts from the 1.3.2 revision `40ab97e` and adds only the ability to read version 9 saves. It must also handle a save made on the Outer Skerries, a route 1.3.2 does not have.
- **Number it above the new 1.4.0,** for example 142 if 1.4.0 becomes 141. Upload 1.4.0 first, because the store would refuse 141 after 142.
- **Rehearse it on a Tern A12.** QA plays 1.3.2 and notes the progress, updates to 1.4.0, opens it, and delivers parcels on an old route and on the Outer Skerries. QA then installs 1.3.3 over the top, without wiping, and compares the progress. Finally, QA updates to a later 1.4 build and checks again.

## What starts a pull-back

These are proposals for the owner to agree before release:

- One confirmed case of lost progress or a save that will not open.
- Crashes affecting 1% or more of players in a day.
- A fault that stops players from making deliveries.

The release engineer watches reports and crash figures daily for the first week and tells the owner at once if a trigger is met.

## Steps

| # | Who | Action | Tested? |
|---|---|---|---|
| 1 | Owner | Stop the 1.4.0 release in the store. This protects phones that do not have it yet. Phones that have it keep it. | No |
| 2 | Release engineer | Record the time, the trigger and the share of players reached. Confirm that 1.3.3 is the rehearsed package. | No |
| 3 | Owner | Submit 1.3.3 and release it to everyone. Phones on 1.4.0 receive it as a normal update. | No |
| 4 | Owner | Tell players to update, and **not to delete the game**, because that may erase their save. | No |
| 5 | QA | Update a phone from 1.4.0 through the store and check that its progress is still there. | No |
| 6 | Release engineer | Watch until the trigger has cleared, then report to the owner. The next 1.4 build needs a number above 1.3.3. | No |

**The only thing tested so far** is that 1.3.2 installs by cable on a wiped Tern A12 and starts a new game. That took 6 minutes. It does not test any step above.

## What players keep and lose

| Player | Keeps | Loses |
|---|---|---|
| Never received 1.4.0 | Everything | Nothing |
| Received 1.4.0 but never opened it | Everything; the save has not been changed | The new 1.4.0 features |
| Opened 1.4.0, then gets 1.3.3 | Progress, including deliveries made in 1.4.0, **if the rehearsal passes** | The Outer Skerries route, the new storms, and the record of who sent each parcel |
| Opened 1.4.0, and 1.3.3 is not ready | Can keep playing 1.4.0 with its fault | Any way back with progress |
