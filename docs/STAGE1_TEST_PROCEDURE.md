# Stage 1 Test Procedure — Cells and One 4S5P Module

Scope: bench work at 16.8 V and below. One engineer (E) and one technician (T).
Cell data: Samsung INR21700-50S specification v0.2, cited by section number.
Background and reasoning: [DEVELOPMENT_PLAN.md](DEVELOPMENT_PLAN.md).

## 0. What Stage 1 answers

1. Do the cells we bought meet the datasheet?
2. Can a 4S5P module deliver 120 A within the cell's voltage and temperature limits, and for how long?
3. How much charge current can a cell take in short pulses at mid state of charge? (This sizes regen later.)
4. Does the BMS trip at every threshold we set?
5. How does the module behave when charged at 15 A and at 20 A, the range the car's charge limit will be chosen from?
6. Is charging blocked below 0 °C on the *coldest* cell, and does it come back cleanly?
7. Is five in parallel enough, or do we need six?

Not in Stage 1: series connection of modules, isolation, vehicle communication, live short-circuit tests.

## 1. Safety rules for this stage

The module is not a shock hazard at 16.8 V. It is a burn and fire hazard: a dead short delivers
over 1000 A (calculated from 7.5).

- Insulated tools only. No rings, watches or bracelets. Safety glasses at all times, face shield when working on live terminals.
- Module terminals stay capped except when a cable is being fitted.
- The main fuse is mounted directly on the module positive terminal before any other cable is connected.
- All charge and discharge tests run inside a fire-resistant enclosure with fume extraction, on a non-combustible surface.
- No unattended charging or discharging in Stage 1.
- A way to cut the test from outside the enclosure: the bench contactor's coil supply on an emergency-stop button.
- Cells and the module are stored at 30 to 50 % charge in a fire-safe cabinet (handling 3.2.2).
- Written plan for a venting cell, agreed before the first test: stop the test with the emergency stop, leave the room, ventilate, do not breathe the fumes, cool with large amounts of water only from a distance. Vent gas is toxic and flammable.

**Abort any test immediately if:** a cell exceeds 4.25 V or drops below 2.5 V; any cell surface
exceeds 70 °C; temperature climbs faster than 0.5 °C per second; one parallel group's voltage
moves away from the others without explanation; there is any smell, hiss, smoke or swelling.

## 2. Equipment and materials

Fitted to the lab's hardware as reported up to 2026-12-01. Charger figures are the maker's
published specification; BMS figures are from the Enepaq Tiny BMS s516 datasheet, Revision B.

### 2.1 On hand

| Item | Use in Stage 1 | Limits that affect the procedure |
|---|---|---|
| Spot welder | Module build, Phase C | |
| Electronic load, 30 A | Single-cell discharge and pulse tests in Phase B; module discharges up to 25 A in Phase E | Power rating and lowest working voltage still needed. It has to hold 24 A down to 2.5 V on one cell, and 25 A at 16 V (400 W) on the module |
| 1 kHz battery resistance meter | A6, C1, C10 | |
| Fire-resistant enclosure with emergency stop | Every test with cells | |
| ISDT X16 charger | Charges the 4-series module at 1 to 20 A to 4.20 V per cell (LiPo setting) and counts Ah | Two cells in series minimum, so it cannot charge a single cell. 1.0 A minimum. Discharge only 3 A, 50 W. Its own 1.5 A balancer has to be unplugged while the BMS's balancing is under test |
| Tiny BMS s516, 30 A version | The Stage 1 BMS. 4 to 16 cells, adjustable voltage, current and temperature limits, two external temperature sensors, charging disabled at low temperature, balancing at 100 to 150 mA, UART and CAN data, event log | 30 A continuous and 60 A peak discharge; 20 A continuous and 30 A peak charge. Minimum battery voltage 9.0 V. Sleep current 74 to 250 µA at 15 V depending on mode |
| 60 V power supply | If it is adjustable in voltage and current: source for the cell simulator in Phase D, single-cell charging in Phase B, charge pulses in B6 | Model and current rating still needed |
| Multimeter | Open-circuit voltages, calibration checks, standby current | Per-cell readings need 1 mV resolution (6.2) |
| Oscilloscope | Trip timing in Phase D | |
| Digilent Analog Discovery Studio | Records cell voltage and shunt voltage through each pulse for DC resistance; decodes CAN through a transceiver | |
| Arduino | Times the 120 A load pulses; logs the temperature sensors | |
| Raspberry Pi 4 | Logs the BMS's live data. With a CAN board it becomes the Stage 0A logger and the Stage 0B gateway | |
| Cyclone V FPGA board, frequency counter | Not needed in Stage 1 | |

### 2.2 Still missing

| # | Item | Minimum | Needed for | Note |
|---|---|---|---|---|
| 1 | Temperature sensors | 8 points, ±0.5 °C around 0 °C | B, E, F | DS18B20 digital sensors on the Arduino are enough. Needed before any cell is loaded: the abort limits in section 1 depend on them |
| 2 | 120 A load for the module | About 0.1 Ω, able to take 1.7 kW for 10 s in every 60 s | F | Suggested build: ten 1 Ω, 100 W aluminium-housed wirewound resistors in parallel on an aluminium plate with a fan. Each takes about 170 W during a pulse and under 30 W on average; check the resistor's datasheet allows that overload for 10 s. The current follows the voltage, so remove one resistor for tests above 70 % charge and take the real current from the shunt |
| 3 | Contactor, 12 V coil | 200 A DC | F | Switches the 120 A load. Its coil is fed through two switches in series, section 2.3 |
| 4 | Current shunt | 200 A, 50 or 75 mV | F | Read with the Analog Discovery |
| 5 | Scale 0.01 g; caliper 0.01 mm | (6.2) | A3, A4 | |
| 6 | Potentiometers or a decade box | Covers the thermistor's resistance range | D, E | |
| 7 | Freezer with a thermostat, or a thermal chamber | Holds -5 °C and fits the module | E9 to E11 | |
| 8 | Single-cell charge source, only if the 60 V supply is not adjustable | 0 to 5 V, 10 A, adjustable voltage and current | B | |
| 9 | Two-channel CAN board for the Raspberry Pi; OBD-II breakout lead | 500 kbit/s | Stage 0A, 0B | Not Stage 1 |

A thermal camera is useful in Phase F and is optional.

Materials: the 60 cells on hand (5 for characterisation, 20 for this module, 20 for a second
module in Stage 2, 15 spare); V0-rated cell holders with at least 1 mm between cells (guideline
2.2.3); nickel strip and copper bus bar; insulating rings for the positive ends; fish paper;
150 A fuse and holder; 1 A fuses for sense leads; 35 mm² cable and lugs; the two temperature
sensors the Tiny BMS uses; a few scrap cells for weld practice.

### 2.3 How the lab's hardware changes the method

- **Single cells (Phase B).** The X16 cannot charge one cell. Charge single cells from the
  adjustable supply set to 4.20 V and the step's current, and stop by hand when the current has
  fallen to the step's cut-off. If no adjustable supply is available, test cells as pairs in
  series on the X16 and halve the pair's result; that hides differences between the two cells.
  Discharge with the electronic load.
- **Module charging (Phases E to G).** The X16 is the charge source, at 15 A and at its 20 A
  maximum. 20 A is also the 30 A Tiny BMS's continuous charge rating, so E7 and F6b run the BMS
  at its limit: mount it on a metal plate and watch its temperature.
- **Two current paths, because the BMS is the 30 A version.**
  - *Through the BMS:* the X16's charge current, and discharges into the electronic load at
    25 A or less. The BMS measures and protects these.
  - *Around the BMS:* the 120 A pulses, from the module terminals through the fuse, contactor,
    shunt and resistor bank. The BMS does not measure this current.
  - The contactor coil is fed through two switches in series: one driven by the Arduino, which
    times the pulse and has a fixed 12 s maximum on-time in its code, and a relay driven by the
    BMS output that follows its fault state. Either one drops the load, so the BMS still stops a
    pulse on low cell voltage or high temperature. Step D11 confirms which BMS output to use.
  - Over-current protection on the bypass path is the 150 A fuse and the pulse timer. The
    BMS's discharge over-current trip is tested only on the path through it, and step F7 is not done.
- **Micro-cycles (F5, F6, F6b).** The X16 cannot be switched by the Arduino, so it charges
  continuously through the BMS while the Arduino switches the load. During a pulse the charger
  supplies its share of the load, so the cells give 105 A with the X16 at 15 A and 100 A with it
  at 20 A. If the X16 stops with an error on the voltage steps, use an adjustable supply in
  constant-current mode in its place.
- **Sustained 120 A (F3, F4).** Optional. 120 A is confirmed as a peak, and a resistor bank
  sized for pulses cannot hold it.

### 2.4 What can run now

1. On the car: full-throttle peak discharge current in Dr. Prius (Stage 0A). Others have logged
   up to 172 A.
2. Phase A, except weighing and dimensions (A3, A4), which wait for the scale and caliper.
3. Phase D: the Tiny BMS on a resistor-ladder cell simulator, with potentiometers in place of
   its temperature sensors. Needs an adjustable 9 to 18 V supply.
4. Phase B, once temperature sensors are on the cells and the single-cell charge source is settled.
5. Phase C after B, then Phase E charges and discharges up to 25 A. The cold tests wait for the
   freezer, and Phase F waits for the 120 A load, contactor and shunt.

## 3. Module under test and its limits

4S5P: 20 cells, 14.4 V nominal, 25 Ah typical, 360 Wh.

| Parameter | Cell datasheet | Module absolute limit | Stage 1 setting |
|---|---|---|---|
| Charge voltage | 4.20 V (3.4) | 16.80 V | X16 on its LiPo setting, 4.20 V per cell |
| Over-voltage trip | — | — | 4.25 V per cell, 2 s; release 4.15 V |
| Discharge cut-off | 2.5 V (3.9) | 10.0 V | Trip 2.80 V per cell, 2 s; release 3.0 V |
| Charge current | 6 A continuous (3.8) | 30 A | X16 at 15 A, and 20 A in E7 and F6b; over-current trip 23 A, 2 s |
| Discharge current | 25 A continuous (3.7) | 125 A | Through the BMS: trip 30 A, its continuous rating; tests run at 25 A or less. Bypass path: 150 A fuse and the pulse timer |
| Charge, low temperature | 0 °C (3.15) | — | Inhibit when the colder of the two cell sensors (T1, T2) is below +2 °C; release at +5 °C |
| Charge, high temperature | 60 °C; release below 45 °C (3.15); guideline 50 °C | — | Inhibit when the hotter cell sensor is above 45 °C; release at 40 °C |
| Discharge, high temperature | 80 °C; release below 60 °C (3.15) | — | Warn 60 °C; trip 70 °C; release 55 °C |
| Low-voltage charging | 0.1 to 0.5 C between 1.0 and 3.0 V; none below 1.0 V (guideline 1.1.7, 1.1.8) | 2.5 to 12.5 A | Any cell below 3.0 V: charge at 2.5 A. Any cell below 2.0 V: lock out and quarantine |
| Charge termination | 250 mA (3.4) | 1.25 A | Terminate at 1.25 A; safety timer 4 h |
| Recharge restart | 0.1 V below charge voltage (guideline 1.1.6) | — | Restart only below 4.10 V per cell |
| Thermistor open or shorted | — | — | Treated as a fault: charging inhibited |

The +2 °C setting, not 0 °C, covers thermistor tolerance and the gap between the sensor and the
cell. The 70 °C trip, not 80 °C, covers the sensor not being on the hottest spot. Only the cell
sensors T1 and T2 decide the cold inhibit; the bus bar and air sensors warm up before the cells do.

---

## Phase A — Incoming inspection (T, all cells)

| Step | Action | Accept |
|---|---|---|
| A1 | Number every cell with a marker on the sleeve. Record the code printed on the can. | All cells carry the same lot code. Set aside any that differ (handling 6.5.2). |
| A2 | Visual check: sleeve, can, both ends. | No sleeve damage, dents, rust, leakage or electrolyte smell (handling 5.1.2). |
| A3 | Weigh each cell. | 72.0 g or less (3.12), and within 1 g of the lot median. |
| A4 | Measure diameter and height on 5 cells. | 21.25 mm and 70.62 mm or less (3.13). |
| A5 | Measure open-circuit voltage after cells have sat 2 h at room temperature. | Fresh factory stock ships at 3.440 to 3.490 V (7.12). Stock from a distributor may differ; reject any cell below 3.0 V or more than 30 mV from the lot median. |
| A6 | Measure AC 1 kHz impedance. | 14 mΩ or less (7.5), and within 1.5 mΩ of the lot median. |
| A7 | Enter everything in the cell log. | — |

A lot with mixed codes, a spread of weights, or voltages all over the range is a sign of
counterfeit or re-wrapped cells. Stop and tell E before going further.

## Phase B — Single-cell characterisation (E and T, 5 cells)

Room at 23 ± 3 °C (6.1). Charging method as in section 2.3. Temperature sensor taped to the middle of each cell. These five cells are
not used in the module afterwards.

| Step | Action | Record | Accept |
|---|---|---|---|
| B1 | Standard charge: 2.5 A to 4.20 V, hold until 250 mA (7.1). Rest 30 min. | Time, Ah in | About 150 min (3.6) |
| B2 | Standard discharge: 1.0 A to 2.5 V (7.3). Rest 30 min. | Ah out | 4900 mAh or more (7.3 allows 2 % under the 5000 typical) |
| B3 | Rated charge: 6 A to 4.20 V, hold until 100 mA (7.2). Rest 30 min. | Time, Ah in, peak temperature | About 100 min (3.6) |
| B4 | Rated discharge: 10 A to 2.5 V (7.4). Rest 30 min. | Ah out, peak temperature | 4800 mAh or more (7.4) |
| B5 | DC resistance: bring the cell to 50 % charge, rest 1 h. Apply 10 s discharge pulses at 5, 10 and 24 A with 5 min rest between. Repeat at 20 % and 80 % charge. | Voltage just before, and at 0.1, 2 and 10 s | No limit; this is design data |
| B6 | Charge acceptance: at 30, 50, 70 and 80 % charge apply charge pulses at 3, 4, 6 and 10 A, each for 10 s and then for 30 s, 5 min rest between. Stop a pulse if voltage reaches 4.20 V. | Peak voltage, temperature | Design data: the highest pulse current at each state of charge and duration that stays at or under 4.20 V |
| B7 | Sustained high rate: from full, discharge at 24 A in free air. Stop at 2.5 V **or 75 °C**, whichever comes first. | Ah out, time, temperature curve, which limit ended the test | Design data. Expect the temperature limit to be close. |
| B8 | Hybrid micro-cycle from 50 % charge: 24 A discharge 10 s, rest 10 s, 6 A charge 40 s, rest 10 s. Repeat for 60 min. This is charge-neutral, about 10 A RMS. | Voltage window, temperature until it levels off | Voltage stays inside 2.8 to 4.20 V; temperature levels off below 60 °C |
| B9 | Repeat B2 on all five cells. | Ah out | Within 2 % of the first B2 result |

B6 is the data the car's charge limit is chosen from. The owner measured regen peaks lasting 10
to 30 s, which is why both durations are tested. 3, 4 and 6 A per cell are 15, 20 and 30 A for
five in parallel. The 10 A figure in the datasheet is defined for step charging (3.8), so
results above 6 A are our own data, not a Samsung rating. No test in this procedure charges a
cell above 10 A.

When the Stage 0A vehicle log exists, B8 is replaced by the logged pack current divided by five,
with the charge current clipped to the planned limit (no more than 6 A per cell).

## Phase C — Module build (T builds, E inspects)

| Step | Action | Accept |
|---|---|---|
| C1 | Pick 20 cells. Sort into four groups of five so the groups have matched total capacity (if measured) and similar impedance. | Group impedance sums within 2 % of each other |
| C2 | Charge each of the 20 cells individually to 3.65 V, hold to 250 mA. Rest 1 h. | All 20 within 5 mV before any are joined in parallel |
| C3 | On scrap cells, set the weld schedule. Pull-test until the strip tears and leaves the weld nugget on the cell. | Nugget stays on the can every time, no burn-through, no spatter |
| C4 | Fit insulating rings on all positive ends. Load cells into holders. Check polarity of every cell against the drawing **twice**, second check by E. | Layout matches drawing |
| C5 | Weld the parallel straps and series links. Each cell end gets at least two weld pairs. Series links carry 120 A: nickel alone is not enough, use copper bus bar on the nickel. No soldering on cells (guideline 2.1.1). | Visual check of every weld |
| C6 | Fit sense leads B0 to B4, each with a 1 A fuse at the cell end. | Continuity and correct order confirmed with a meter |
| C7 | Fit thermistors: T1 on the centre cell (hottest), T2 on a corner cell (coldest), T3 on the positive bus bar, T4 free air near the board. | Each reads room temperature ± 2 °C |
| C8 | Fit reference temperature sensors next to T1 and T2, plus centre and edge of each group as channels allow. | — |
| C9 | Fit terminals and the 150 A fuse on the positive terminal. Cap both terminals. | — |
| C10 | Measure each group voltage, module voltage, and module AC impedance terminal to terminal. | Groups within 5 mV. Impedance 14 mΩ or less; the cells account for at most 11.2 mΩ (calculated), so the interconnect should add under 3 mΩ |
| C11 | Photograph the module and record which cell is in which position. | — |

## Phase D — BMS on a cell simulator, no cells connected (E)

Thresholds are proven here, on a resistor ladder or four floating supplies, so that no real
cell is ever pushed past its limit to test protection.

| Step | Action | Accept |
|---|---|---|
| D1 | Load the settings from section 3. Save the configuration file to the repository. | — |
| D2 | Compare each BMS cell reading with the multimeter at 3.0, 3.6 and 4.2 V. | Within 5 mV |
| D3 | Raise one simulated cell slowly. Note the trip voltage and delay. Lower it and note the release. Repeat for all four cells. | 4.25 V ± 20 mV, 2 s; release 4.15 V |
| D4 | Lower one simulated cell slowly. Same record. | 2.80 V ± 20 mV, 2 s; release 3.0 V |
| D5 | Replace each thermistor with the decade box. Using the thermistor maker's resistance table, sweep through the cold charge limit, the hot charge limit and the hot discharge limit. | Each trips and releases within 1 °C of its setting |
| D6 | Open-circuit and short-circuit each thermistor input. | Fault flagged, charging inhibited |
| D7 | Pass current through the BMS current sensor from the supply into the load. Compare with the multimeter or shunt at 5, 15 and 25 A. | Within 1 % or 0.2 A |
| D8 | Step the current above each over-current setting. Capture trip time on the oscilloscope. If the supply cannot reach a setting, lower the setting for the test and **restore it** afterwards. | Trips at the set level and delay |
| D9 | Record the BMS's built-in short-circuit protection setting from its manual and configuration. It is not tested live in Stage 1. | Recorded |
| D11 | Find the BMS output that follows its fault state. Wire it to the relay that will hold the contactor coil. Repeat D3, D4, D5 and D6 and watch the relay. | Relay drops on every fault and does not re-close until the fault releases |
| D10 | Set the X16 profile: LiPo, 4 cells, 4.20 V per cell, 15.0 A. Its real current and end voltage are checked against the shunt and multimeter during E4. | Settings read back |

## Phase E — Module functional tests (E and T)

Connect the BMS to the module, wired as section 2.3 describes for the version in hand. The emergency stop is in the contactor coil supply.

| Step | Action | Accept |
|---|---|---|
| E1 | Compare BMS readings with the multimeter and reference sensors on the real module. | Cells within 5 mV, temperatures within 2 °C |
| E2 | Over-voltage on real cells, shifted threshold: set the trip to 4.00 V, charge at 5 A until it trips, confirm the contactor opens and charge current falls to zero. **Restore 4.25 V** and confirm by reading the setting back. | Trips at 4.00 V ± 20 mV |
| E3 | Under-voltage, shifted threshold: set the trip to 3.50 V, discharge at 10 A until it trips. **Restore 2.80 V** and read back. | Trips at 3.50 V ± 20 mV |
| E4 | Full charge with the bench supply: 15 A to 16.80 V, terminate at 1.25 A. | Record time, Ah in, temperature rise, cell spread at the end. Spread 20 mV or less |
| E5 | Capacity at low rate. For E5 and E6 only, set the under-voltage trip to 2.55 V with the shortest delay, so the BMS ends the discharge at the datasheet cut-off. Discharge at 5 A until it trips. Recharge as E4. | 24.5 Ah or more |
| E6 | Capacity at 25 A (5 A per cell) until the BMS trips. Recharge. **Restore 2.80 V, 2 s** and read back. | 24.0 Ah or more |
| E7 | Repeat E4 at 20 A (4 A per cell), the X16's maximum. | Record time, Ah in, temperature rise, cell spread. Hottest cell stays below 45 °C |
| E8 | Low-temperature inhibit, simulated: with the module at room temperature and charging at 15 A, swap T2 for the decade box and sweep from +10 °C down to -5 °C and back. | Charging stops at +2 °C, restarts at +5 °C |
| E9 | Low-temperature inhibit, real, starting cold: module at 50 % charge in the chamber at -5 °C until the centre-cell reference sensor is within 1 °C of the chamber (allow at least 3 h, per the soak time in 7.6). Request a charge. | No charge current flows |
| E10 | Warm the chamber slowly, about 5 °C per hour, with the charge request held. | Charging starts only when **every** cell reference sensor reads 0 °C or more. Record every sensor at that moment |
| E11 | Low-temperature inhibit, real, during a charge: start at +10 °C charging at 15 A, ramp the chamber down. | Charging stops while the coldest cell reference sensor still reads 0 °C or more |
| E12 | High-temperature charge inhibit, simulated on T1 with the decade box. | Stops at 45 °C, restarts at 40 °C |
| E13 | Low-voltage charging: discharge to 3.0 V per cell, set the low-voltage threshold to 3.2 V for the test, request a charge. Restore afterwards. | Charge current limited to 2.5 A until all cells pass the threshold |

E10 and E11 are the ones that matter for requirement R8. If charging is ever seen with a cell
reference sensor below 0 °C, the sensor position or the +2 °C margin is wrong and has to change.

## Phase F — Power and thermal tests (E and T)

Thermal camera on the module for every test in this phase. Start each test at 23 ± 3 °C.

| Step | Action | Record | Accept |
|---|---|---|---|
| F1 | Charger disconnected. 120 A through the bypass path for 10 s, then 60 s rest, at 80 %, 50 % and 30 % charge. | Lowest cell voltage, module sag, temperature rise, hottest joint | No cell under 2.8 V. Rise 3 °C or less per pulse. No joint more than 10 °C hotter than the cells. Sag is design data: estimated 1.3 to 2.0 V, calculated from the AC impedance limit, and 10 s DC resistance runs higher than AC impedance |
| F2 | Module DC resistance from F1: sag divided by current, at 2 s and 10 s. | mΩ | Design data; compare with five-parallel B5 results to find the interconnect's share |
| F3 | Optional (section 2.3). Sustained 120 A from full, still air. Stop at the first of: BMS under-voltage trip (2.80 V), **any sensor 60 °C**, 12 min. | Time to stop, which limit, Ah out, temperature map | Design data: how long 120 A can be held. Expect a thermal stop after roughly 5 min (calculated) |
| F4 | Repeat F3 with a fan across the module. | Same | Design data for cooling |
| F5 | Hybrid micro-cycle from 50 % charge: X16 charging at 15 A throughout, load switched on for 10 s in every 80 s. The cells give about 105 A for 10 s and take 15 A for 70 s: charge-neutral, about 40 A RMS. Run 60 min in still air. | Voltage window, all temperatures until level | Voltage inside limits; hottest cell levels off below 60 °C |
| F6 | Repeat F5 with the fan. | Same | Same, with margin recorded |
| F6b | Repeat F5 and F6 with the X16 at 20 A and the load on for 10 s in every 60 s: about 100 A out, 20 A in, charge-neutral, about 45 A RMS. | Same | Same |
| F7 | Not done with the 30 A BMS (section 2.3). | — | — |
| F8 | After F1 to F7: repeat E5. | Ah | Within 2 % of the first E5 |

F3 would show how long 120 A can be held; it is optional now that 120 A is confirmed as a peak. F5 and F6 answer whether five in parallel is
thermally comfortable in hybrid duty. If the hottest cell in F6 does not settle well below
60 °C, the recommendation to Stage 2 is six in parallel.

## Phase G — Balancing, standby drain, soak (T)

| Step | Action | Accept |
|---|---|---|
| G1 | With the module at 50 %, discharge one group alone by 0.5 Ah through a resistor. Charge as E4 with balancing on. Repeat charges until the spread is under 10 mV. | Record hours of balancing needed; this gives the real balancing current |
| G2 | With the BMS in its lowest-power state, measure the current it draws from the module. | Record. Samsung's figure is under 10 µA after shutdown (guideline 2.6.1); anything above 100 µA needs a design change |
| G3 | Leave the module at 50 % for 7 days, disconnected. Log each group voltage at 0, 24 h and 7 days. | No group falls more than 5 mV further than the others |

## 4. Exit gate

Stage 1 is complete when all of the following are true and written up:

- [ ] Phase A log complete; rejected cells explained.
- [ ] Sample cells meet 4900 mAh at 1 A and 4800 mAh at 10 A.
- [ ] Module built, impedance within the C10 limit.
- [ ] Every protection in section 3 demonstrated in Phase D, and the shifted-threshold checks passed in Phase E with settings restored.
- [ ] Full charges at 15 A and 20 A recorded, with the end voltage and end current the X16 actually reached.
- [ ] No charge current observed with any cell below 0 °C in E9 to E11.
- [ ] 120 A pulse data at three states of charge.
- [ ] Optional: time-to-limit at sustained 120 A.
- [ ] Charge-acceptance table from B6.
- [ ] Balancing current and standby drain measured.
- [ ] Raw data files committed to the repository under `data/stage1/`.

Decisions the report must make for Stage 2:

1. Number of cells in parallel, taken together with the Stage 0B result.
2. Operating voltage window per cell.
3. The charge limit for the car, between 10 and 20 A from module tests (single-cell data extends to 30 A), and how it tapers with cell voltage and temperature.
4. Thermistor count and positions.
5. Bus bar and weld design changes.
6. Which monitor IC goes on the rev B board.

## 5. Results summary (fill in)

| Measurement | Expected | Measured | Pass |
|---|---|---|---|
| Cell capacity at 1 A (mean of 5) | ≥ 4900 mAh | | |
| Cell capacity at 10 A (mean of 5) | ≥ 4800 mAh | | |
| Cell AC impedance (lot median) | ≤ 14 mΩ | | |
| Cell DC resistance, 10 s, 50 % | design data | | |
| Highest 10 s / 30 s charge pulse at 50 % and 80 % staying ≤ 4.20 V | design data | | |
| Cell peak temperature, 24 A sustained | ≤ 75 °C | | |
| Module capacity at 5 A | ≥ 24.5 Ah | | |
| Module capacity at 50 A | ≥ 24.0 Ah | | |
| Module AC impedance | ≤ 14 mΩ | | |
| Module sag at 120 A, 10 s, 50 % | estimate 1.3 to 2.0 V | | |
| Optional: time to 60 °C at sustained 120 A, still air | about 5 min | | |
| Hottest cell, micro-cycle, still air / fan | < 60 °C | | |
| Hottest cell during a 20 A charge | < 45 °C | | |
| Cold charge inhibit / release (sensor) | +2 °C / +5 °C | | |
| Coldest cell when charging resumed | ≥ 0 °C | | |
| Balancing current | design data | | |
| Standby drain, BMS | record | | |
