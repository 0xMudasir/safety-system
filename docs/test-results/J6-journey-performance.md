# J6 · Journey monitoring on a phone: workflow and performance (PER-1, PER-2, PER-3)

- **Date:** 2026-12-11
- **Step:** J6 (DECISIONS D-049)
- **Test:** `mobile/integration_test/journey_flow_test.dart`, run with
  `flutter drive --driver=test_driver/integration_test.dart --target=integration_test/journey_flow_test.dart -d emulator-5554` (debug build).
- **Device:** Android emulator `sdk_gphone64_x86_64`, Android 16 (API 36), x86_64, 6 cores, 2 GB RAM, on a Windows 11 laptop.
- **Raw data:** [`J6-integration-response-data.json`](J6-integration-response-data.json) (`build/integration_response_data.json` from the driver).
- **Result:** both tests passed; every limit was met.

## What runs for real, and what is simulated

The test runs on the phone in real time:
- the app's own screens (SCR-10, SCR-11, SCR-12, SCR-13), services and timers;
- an SQLCipher-encrypted database file on the phone.

These are replaced:
- **Fakes:** Firebase sign-in, the backend, the sync queue, Mapbox's search and route, and the map view.
- **The GPS:** a recorded drive (DEP-7). `offRouteTrace`, the J4 test trace, is replayed in real time: one reading every 15 s along the Islamabad test route, then a turn onto a road about 250 m away.

The test user's preferences are the defaults:
- deviation threshold 100 m;
- delay threshold 10 min;
- 60 s to answer a safety check.

## Test 1: start → deviation → safety check → timeout → emergency (UC-05, UC-06, UC-07)

**Steps:**
1. On SCR-10, search "Air University", choose it, wait for the route, and tap Start monitoring. SCR-11 opens.
2. The phone reads the location every 15 s and checks each reading against the route.
3. The 6th, 7th and 8th readings are beyond 100 m. At the 8th (the third in a row), SCR-12 asks "Are you safe?" with "You've left your planned route."
4. No one answers. After 60 s the emergency starts (trigger `safety_check`) and SCR-13 shows.

| Check | Expected | Measured |
|---|---|---|
| Reading that starts the check (FR-16) | the 8th, the third in a row beyond 100 m | the 8th |
| Check's reason and outcome (FR-19, FR-6) | `route_deviation`, `no_response` | `route_deviation`, `no_response` |
| Emergency's trigger | `safety_check` | `safety_check` |
| From the check's start to the emergency (FR-6) | 60 s (+ at most 2 s) | 60.03 s |
| **PER-2:** gap between stored journey locations | ≤ 30 s | 11 gaps, 14.96 s to 15.00 s |
| **PER-3:** from a reading to its evaluation against the route | ≤ 2 s | 8 readings: 10 ms to 208 ms, median 15 ms |
| **PER-3:** from the confirming reading to the safety check started | ≤ 2 s | 62 ms |

**How each figure is measured:**
- **PER-2:** the gaps between the `recordedAt` times of the 12 points kept in JourneyLocations.
- **PER-3, per reading:** from the moment the simulated GPS gives a reading to the moment the app shows the progress worked out from that place. Readings after the check are not counted, because the emergency also reads the location from then on.
- **PER-3, 208 ms:** this was the first reading, which also reads the journey from the database for the first time. The other readings took 10 ms to 18 ms.

## Test 2: manual SOS, 20 activations (FR-1, PER-1, USE-2)

**Steps:**
1. On Home, the test holds the SOS button with a real touch until SCR-13 shows.
2. It lifts the finger, ends the emergency and waits for Home.
3. It does this 20 times.

**How it is timed:** from the end of the 2-second hold (the press time plus 2 s). This includes up to 100 ms before Flutter reports the press, so the real figures are slightly lower.

| Check | Limit | Measured (20 activations) |
|---|---|---|
| **PER-1:** to the emergency state | ≤ 2 s in at least 95 % | 20 of 20: 129 ms to 163 ms, median 142 ms |
| **USE-2:** to the emergency screen | ≤ 3 s | 20 of 20: 152 ms to 205 ms, median 165 ms |
| Activations that started an emergency | 20 | 20 distinct incidents |

## Limits of this run

- **An emulator, not a real phone.** The GPS, the backend, Firebase and Mapbox are simulated. A debug build is slower than a release build, so a release build should only be faster.
- **Not covered here:** background running, the phone locked, and real GPS gaps. J3 checked these on the emulator (62 points in 15 minutes with the screen off, largest gap 15 s). The real-phone drives listed in `CLAUDE.md` §9 still need to be done.
- **Flakiness fixed before the passing run:**
  - The emulator's own keyboard was still closing when the test tapped Start monitoring, so the tap missed. The test now closes the keyboard and waits for it to go before tapping.
  - The 60 s was first timed from the screen's change, which comes a few milliseconds after the check's recorded start. It is now timed from the check's start time to the emergency's, both on the phone's clock.

## Running it again

1. Start an Android phone or emulator.
2. On the emulator, uninstall PINGO first if it is short of storage. If an install still fails for lack of room, restart the emulator: that clears leftovers of earlier installs.
3. In `mobile/`, run the `flutter drive` command above. It takes about 4 minutes after the build.
4. The figures are written to `build/integration_response_data.json`.
