# Prius Gen 2 (2004, NHW20) Li-ion Battery Pack — Development Plan

Status: draft for review, written before any lab work. Revised after the owner's first answers.
Cell: Samsung SDI INR21700-50S. All cell figures below come from the Samsung specification
"INR21700-50S, Version 0.2, Sep. 2020" and are cited by section number, for example (3.8).

Three kinds of statement appear in this plan and they are marked so they are not confused:

- **Datasheet** — a figure taken from the Samsung specification.
- **Calculated** — arithmetic on datasheet figures.
- **To verify** — something about the car, or about cell behaviour outside the datasheet's
  test conditions, that has to be measured before it is relied on.

---

## 1. What was asked for

| # | Requirement as given | Notes |
|---|---|---|
| R1 | Vehicle: Toyota Prius 2004 | Gen 2, NHW20. OEM pack is 28 NiMH modules, 201.6 V nominal, 6.5 Ah. |
| R2 | Cell: Samsung 50S 21700, 5000 mAh, 25 A | Datasheet confirms 5000 mAh typical, 25 A continuous discharge (3.1, 3.7). |
| R3 | Module voltage 16.5 V to 18 V | A 4-series module is 16.8 V at full charge (4 x 4.20 V). |
| R4 | Pack fully charged voltage 260 V | Owner's design ceiling; the car's measured limit is 270 V. See section 3.1. |
| R5 | Pack handles 120 A | Confirmed as a peak. Sets the parallel count. See section 3.2. |
| R6 | Every module has its own BMS board and charger controller | Changes shape once modules are in series. See section 4. |
| R7 | Charge current limited to 15 A per module | Works for an external charger, not for regen. See section 4.2. |
| R8 | Temperature sensor per module disables charging below 0 °C | Matches the datasheet charge range of 0 to 60 °C (3.14, 3.15). |
| R9 | Built in stages, lab with one engineer and one technician | Section 6. |
| R10 | Keep the OEM battery ECU first; build a controller that emulates it later | Has large consequences for sizing and protection. See section 5. |

### Decisions so far

| Date | Decision | Effect |
|---|---|---|
| 2026-11-30 | 120 A is a peak, not continuous | Five cells in parallel meets the discharge requirement. |
| 2026-11-30 | 270 V is a measured limit for the car; 260 V is the design ceiling | What kind of limit 270 V is still has to be pinned down (section 8, Q1). |
| 2026-11-30 | OEM battery ECU kept at first, emulator later | Series count reopened; the car's NiMH rules govern charging until the emulator exists. |
| 2026-11-30 | 60 cells on hand | Enough for Stage 1 and a second module. |

---

## 2. What the datasheet allows

### 2.1 Cell limits

| Item | Value | Section |
|---|---|---|
| Typical capacity | 5000 mAh (charge 2.5 A to 4.20 V, discharge 1 A to 2.5 V) | 3.1 |
| Rated (minimum) capacity | 4800 mAh (charge 6 A, discharge 10 A to 2.5 V) | 3.2 |
| Nominal voltage | 3.6 V | 3.3 |
| Charge voltage | 4.20 V | 3.4, guideline 1.1.4 |
| Discharge cut-off | 2.5 V | 3.9 |
| Continuous charge current | **6 A** | 3.8 |
| Maximum charge current | **10 A, "for step charge" only** | 3.8 |
| Continuous discharge, no temperature cut | 25 A | 3.7 |
| Continuous discharge, with 80 °C cut | 45 A | 3.7 |
| Charge temperature, cell surface | 0 to 60 °C, recharge release recommended below 45 °C | 3.15 |
| Charge temperature, pack design guideline | 0 to 50 °C | guideline 1.1.2 |
| Discharge temperature, cell surface | -20 to 80 °C, re-discharge release below 60 °C | 3.15 |
| Internal impedance, AC 1 kHz | 14 mΩ or less | 7.5 |
| Mass | 72.0 g maximum | 3.12 |
| Size | 21.25 mm diameter, 70.62 mm height, maximum | 3.13 |
| Shipping voltage | 3.440 to 3.490 V (30 % charge) | 7.12 |
| Cycle life, 6 A charge / 25 A discharge | 60 % capacity left after 250 full cycles | 3.10 |
| Cycle life, 6 A charge / 45 A discharge | 60 % capacity left after 100 full cycles | 3.10 |
| Discharge capacity at 0 °C / -20 °C | 85 % / 80 % of the 23 °C value | 7.6 |
| Capacity at 15 A / 20 A / 30 A | 95 % / 95 % / 93 % of the 10 A value | 7.9 |

### 2.2 Pack design rules Samsung attaches to the cell

- Protection thresholds are set from the cell surface at the **hottest** point of the pack (note 2 under 3.17).
- Pre-charge at 0.1 C to 0.5 C when a cell is between 1.0 V and 3.0 V; never charge a cell below 1.0 V (guideline 1.1.7, 1.1.8).
- Restart of charging only once the voltage is at least 0.1 V below the charge voltage (guideline 1.1.6).
- A charge timer is required (handling 1.3, guideline 1.1.1).
- Two independent protection devices, so one failure does not leave the cell unprotected (guideline 1.5).
- Cells are welded to leads, never soldered directly, and ultrasonic welding is not used (guideline 2.1.1, 2.3.3).
- More than 1 mm between cells (guideline 2.2.3).
- Pack current drain after shutdown under 10 µA (guideline 2.6.1).
- Every cell block is voltage-monitored (guideline 2.6.2).
- For EV packs above 1 kWh: partition between BMS and cells, a design that avoids thermal runaway
  spreading, thermal distribution analysis, non-flammable (V0) and steel case (guideline 2.6.4 table).
- Cells from different batches or ranks are not mixed (handling 6.5.2).
- The battery is not left, charged or used in a car interior that may exceed 60 °C (precautions 2.2.3).

The last point matters here: the Prius pack sits inside the cabin envelope behind the rear seat.

---

## 3. Sizing

### 3.1 Number of modules in series — open

A 4-series module is 16.8 V full, so 260 V ÷ 16.8 V = 15.5 modules. The choice is 14, 15 or 16.

With the OEM battery ECU kept (R10), the car decides when charging stops, and it decides by
NiMH rules. So the series count has to be judged on two more things than the full-charge
voltage: what each cell sees if the car takes the pack to the car's own ceiling, and whether
the pack can be wired to the ECU's 14 voltage-sense inputs.

| Modules | Cells in series | Nominal | Full at 4.20 V | Volts per cell at 260 V | Volts per cell at 270 V | Volts per cell at 220 V | Wires directly to the 14 sense inputs |
|---|---|---|---|---|---|---|---|
| 14 | 56 | 201.6 V | 235.2 V | 4.64 V | 4.82 V | 3.93 V | Yes, one module per block |
| 15 | 60 | 216.0 V | 252.0 V | 4.33 V | 4.50 V | 3.67 V | No |
| 16 | 64 | 230.4 V | 268.8 V | 4.06 V | 4.22 V | 3.44 V | No |

Calculated. The cell limit is 4.20 V (3.4). 220 V is roughly where a stock pack rests — **to verify**.

No count satisfies everything at once:

- **14** plugs straight into the OEM ECU, and at the stock resting voltage the cells would sit
  near 3.9 V, which is high on the lithium curve. If the car ever drove the pack to 270 V the
  cells would see 4.8 V.
- **15** gives the best match to the stock resting voltage (about 3.7 V per cell, mid charge)
  and stays under the 260 V ceiling when full. It does not fit 14 sense inputs, and 270 V
  would be 4.5 V per cell.
- **16** is the only count where the car's 270 V equals the cell limit, so the car's own ceiling
  would protect the cells. It is 268.8 V full, above the 260 V design ceiling, it rests low on
  the lithium curve, and it does not fit 14 sense inputs.

**Fitting 15 or 16 modules to 14 sense inputs.** Blocks of unequal cell count are not an option:
a four-cell block and a five-cell block differ by about 3.6 V, and the ECU compares its blocks
and is expected to read that as a failed block (**to verify**). The inputs would need a
translator that presents pack voltage ÷ 14 on each one — a resistor ladder at its simplest, more
likely an isolated active circuit. That translator is effectively the first piece of the emulator.

**What decides it.** Two facts, neither of which needs cells:

1. What the 270 V figure is — the voltage at which the car stops charging, or the most the
   car's electronics tolerate (section 8, Q1). If it is where the car stops charging, any count
   below 16 relies on the lithium BMS to stop every charge that the car would otherwise continue.
2. How the OEM ECU actually behaves across block voltage, measured on the bench (Stage 0B).

The series count stays open until both are known. It does not affect Stage 1, which tests one module.

### 3.2 Number of cells in parallel

| Parallel | Capacity | Cell current at 120 A | Continuous charge limit (6 A/cell) | Step charge limit (10 A/cell) | Cells per module | Heat per cell at 120 A |
|---|---|---|---|---|---|---|
| 4 | 20 Ah | 30 A — above the 25 A rating | 24 A | 40 A | 16 | 12.6 W |
| **5** | **25 Ah** | **24 A — 96 % of the rating** | **30 A** | **50 A** | **20** | **8.1 W** |
| 6 | 30 Ah | 20 A | 36 A | 60 A | 24 | 5.6 W |
| 8 | 40 Ah | 15 A | 48 A | 80 A | 32 | 3.1 W |
| 10 | 50 Ah | 12 A | 60 A | 100 A | 40 | 2.0 W |

Calculated. Heat uses the 14 mΩ impedance limit (7.5); real DC resistance is measured in Stage 1.

**Baseline for Stage 1: 4S5P** (20 cells, 14.4 V nominal, 25 Ah, 360 Wh, 1.44 kg of cells).

**Discharge.** 120 A is confirmed as a peak. Five in parallel keeps it inside the 25 A rating
with 4 % margin. At 24 A a cell dissipates about 8 W and warms about 1.2 °C per 10 s with no
cooling, which is acceptable for a peak. Stage 1 measures it.

**Charge.** This is now the deciding limit. With the OEM ECU kept there is no clean way to cap
regen (section 4.2), so the pack has to accept whatever the car pushes. Five in parallel accepts
30 A continuously and 50 A by the step-charge figure. If the car's regen peaks are in the 80 to
100 A region that is commonly quoted (**to verify, Stage 0A**), staying inside the datasheet
charge figures needs 8 to 10 cells in parallel, which is 450 to 640 cells for the pack.

So the parallel count cannot be closed on Stage 1 results alone. It needs the car's measured
charge current as well.

### 3.3 Pack figures for each series count, five in parallel

| Item | 14 modules | 15 modules | 16 modules |
|---|---|---|---|
| Configuration | 56S5P, 280 cells | 60S5P, 300 cells | 64S5P, 320 cells |
| Nominal voltage | 201.6 V | 216.0 V | 230.4 V |
| Energy at 25 Ah | 5.0 kWh | 5.4 kWh | 5.8 kWh |
| Full at 4.20 V per cell | 235.2 V | 252.0 V | 268.8 V |
| At 3.3 V per cell | 185 V | 198 V | 211 V |
| Cell mass | 20.2 kg | 21.6 kg | 23.0 kg |

For comparison the OEM pack is 201.6 V, 6.5 Ah, 1.3 kWh, with 28 modules of about 1.04 kg each.

---

## 4. Architecture — two requirements that need rework

### 4.1 A module BMS cannot switch the series string

A normal 4-cell BMS protects by opening MOSFETs rated for a few tens of volts. With the modules
in series, the first board to open has the whole pack voltage across its MOSFETs — 250 V and
more, plus the inductive spike from the inverter. The MOSFETs fail, usually short, and the
protection is gone.

So in the pack, each module board **measures, balances and reports**, and does not interrupt
the high-voltage path. Disconnection is done once, at pack level, by contactors rated for the
full voltage (the OEM junction block already has three system main relays and a pre-charge
resistor), a pack fuse, and a service disconnect.

On the Stage 1 bench a single module is only 16.8 V, so a module BMS with its own switch, or
one driving a bench contactor, is fine. Stage 1 uses the contactor arrangement because it
matches the final architecture.

### 4.2 A per-module charge limit cannot limit regen

Modules in series carry the same current. When the car charges the pack — regenerative braking,
or the engine through the generator — that current flows through every module and is set by the
hybrid control ECU, not by anything in a module. A module board can only stop it by opening the
string, which is the failure in 4.1 and also drops the high-voltage bus while the car is driving.

So the 15 A limit and the 0 °C cut-off each split into cases:

| Case | Who controls the current | How the limit is enforced |
|---|---|---|
| External charging (bench, maintenance, plug-in) | The per-module charger | Charger regulates to 15 A; module BMS disables the charger below 0 °C. This is the requirement as written and Stage 1 tests it. |
| In the car, OEM battery ECU kept | The Prius hybrid control ECU, on limits from the OEM battery ECU | **Not enforced.** The car uses NiMH limits. The pack has to be sized for the car's current, and cold-weather use needs an interim rule (section 5.2). |
| In the car, with the emulator | The Prius hybrid control ECU, on limits from the emulator | The emulator reports a charge current limit and drops it to zero below 0 °C. The car then stops regen and uses friction brakes. |

Background for the sizing:

- The 10 A per cell figure is defined for step charging, not for regen pulses at any state of
  charge (3.8). Using it as a regen pulse limit is an extrapolation that Stage 1 tests on single
  cells and that should also be put to the cell supplier.
- Holding the car to 15 A of charging would be about 3 kW of regen. The OEM pack is rated at about
  21 kW, and its charge power is of the same order (**to verify**).

The 50S is a power-tool cell: strong on discharge (5 C), modest on charge (1.2 C continuous). A
hybrid battery needs both. **Charge acceptance, not the 120 A discharge, is the main technical
risk in this project.**

Reading of R7 used in this plan: **15 A is the limit for the per-module external charger.**
Whether that is what the owner intends is still open (section 8, Q4).

### 4.3 Per-module chargers sit at different voltages

In the assembled pack the modules sit at different potentials, the top one about 220 to 250 V
above pack negative. Chargers fed from one source therefore each need a galvanically isolated
output rated for the full pack voltage, and the module boards need isolated communication
(isoSPI, isolated CAN or optocouplers). Fifteen chargers at 16.8 V and 15 A is 3.8 kW in total,
so the source is realistically mains, not the car's 12 V system.

Where that power comes from is an open question (section 8, Q3).

### 4.4 Baseline architecture

```
 Module (4S5P)                                      Pack level
 +-------------------------------+      +--------------------------------------+
 | 20 cells, fused cell links    |      | Master controller                    |
 | Monitor board:                | iso  |  - collects all module data          |
 |  - 4 cell voltages            |<---->|  - pack current and voltage          |
 |  - 2 to 3 temperature sensors | link |  - its own hard stop (section 5.2)   |
 |  - balancing                  |      |  - phase 1: works beside OEM ECU     |
 | Isolated charger, 15 A max    |      |  - phase 2: emulates OEM ECU on CAN  |
 |  (external charging only)     |      |  - blower, heater, logging           |
 +-------------------------------+      | Contactors + pre-charge (OEM block)  |
    no switch in the HV path            | Pack fuse, service disconnect        |
                                        | Insulation monitoring, interlock     |
                                        +--------------------------------------+
```

---

## 5. Vehicle interface

### 5.1 What the OEM system does

From published Toyota service information. **To verify on the donor car.**

- Battery ECU reads 14 block voltages (two NiMH modules per block), three battery thermistors,
  one intake-air thermistor and a pack current sensor.
- It estimates state of charge for a 6.5 Ah NiMH pack, calculates charge and discharge power
  limits, runs the cooling blower, and sends all of this to the hybrid control ECU over CAN.
- The hybrid control ECU operates the three system main relays and the pre-charge.
- The service plug carries the pack fuse.
- The system monitors insulation resistance between the high-voltage circuit and the body.

### 5.2 Phase 1 — OEM battery ECU kept

Decided by the owner. What follows from it:

1. **The car's stop-voltage is a NiMH stop-voltage.** Nothing in the OEM ECU knows that a
   lithium cell must stop at 4.20 V. Section 3.1 shows what each series count sees at the car's
   ceiling.
2. **Regen current is not capped for lithium.** Section 3.2.
3. **The 0 °C charge inhibit cannot be enforced through the car.** The OEM ECU reduces limits
   when cold, by NiMH rules, not to zero at 0 °C. Interim rule for this phase: the master
   controller blocks start-up (through the interlock circuit) while any cell is below the
   threshold, and a pack heater brings it up first. This stops the car being driven on a cold
   pack; it does not handle a pack that cools below 0 °C during a drive.
4. **State of charge will be wrong, and is expected to creep.** The ECU counts current against
   6.5 Ah, so it will see state of charge move about four times faster than a 25 Ah pack really
   does. It also assumes NiMH charging losses that lithium does not have, so the real state of
   charge is expected to drift upward over time until a voltage limit stops it. **Expectation,
   to verify.** If it holds, the pack will regularly be driven to whatever voltage the ECU
   treats as its ceiling, which makes point 1 a routine event and not a rare fault.
5. **The lithium system needs its own way to stop a charge**, independent of the OEM ECU
   (guideline 1.5 asks for two protections in any case):
   - Hard stop: the master opens a pack contactor or the interlock. Certain to work, but the
     car loses its high-voltage battery, sets faults, and may lose drive. Last resort only.
   - Soft levers, each to be characterised on the bench before it is trusted: the ECU's
     temperature inputs (it cuts limits when it believes the pack is hot), and the reported
     block voltages if a translator is fitted (raising them makes the ECU believe the pack is full).

Phase 1 is therefore safe only if the series count and state-of-charge behaviour keep the cells
inside limits in normal driving without the hard stop being used. That is what Stage 0B is for.

### 5.3 Phase 2 — emulator

A master controller replaces the OEM battery ECU on CAN and sends lithium-correct state of
charge and current limits. This is the phase in which R7 and R8 are fully met in the car. The
community has documented Gen 2 battery messages at CAN IDs 0x03B, 0x3C9, 0x3CB and 0x3CD
(current, voltage, state of charge, charge and discharge limits). **To verify by logging the
car's own bus.** Stage 0A and 0B produce the recordings the emulator is built from.

### 5.4 Stage 0B — the OEM battery ECU on the bench

A spare Gen 2 battery ECU, powered from 12 V, with every input simulated and its CAN output logged:

- 14 block inputs from a 15-tap resistor ladder across an adjustable 0 to 300 V supply.
- Thermistor inputs from decade resistance boxes.
- Current sensor input from an adjustable low-voltage source.

Sweep block voltage, temperature and current, and record reported state of charge, charge limit
and discharge limit. Questions it answers:

- At what block voltage does the ECU cut the charge limit to zero, and at what voltage the discharge limit?
- Does state of charge follow voltage in the mid-range, or only current?
- How far apart can two blocks be before it flags a block fault?
- How much do the limits fall as the temperature inputs rise or fall?
- What load does each sense input put on a resistor ladder?

The ladder runs at up to 270 V. It is low current, but it is a lethal voltage: high-voltage
bench rules apply even though this is Stage 0. A detailed procedure will be written once the
lab hardware list is known.

---

## 6. Stages

Each stage ends at a gate. Nothing moves to the next voltage level until the gate is passed.

| Stage | Voltage | What is built and tested | Gate to pass |
|---|---|---|---|
| **0A. Vehicle baseline** (alongside Stage 1) | OEM pack, logging only | Log the stock car: pack voltage, current, temperatures, state of charge, charge and discharge limits over city, highway, hill and hard-braking drives. Capture raw CAN between battery ECU and hybrid ECU. Measure the pack case, mounts, duct and connectors. | Peak and RMS current in both directions, voltage window and envelope are known. |
| **0B. OEM battery ECU on the bench** (alongside Stage 1) | up to 270 V, milliamps | Section 5.4. | The ECU's voltage, temperature and block-difference thresholds are known. Series count decided. |
| **1. Cells and one module** | up to 16.8 V | Incoming inspection, single-cell characterisation, one 4S5P module, BMS protections, 15 A charger, 0 °C charge inhibit, 120 A pulses, thermal behaviour. Procedure: [STAGE1_TEST_PROCEDURE.md](STAGE1_TEST_PROCEDURE.md). | The exit gate in the procedure. With 0A, parallel count decided. |
| **2. Module rev B and a short string** | 2 modules, 33.6 V | Monitor board without a series switch, isolated link, isolated charger, cell-level fusing, final interconnect and holder. Two modules in series with a master controller: balancing between modules, communication under load, fault handling, short-circuit fixture test. Uses the 60 cells on hand. | String runs the Stage 0A current profile within limits. |
| **3. Full pack on the bench** | 235 to 269 V | All modules, contactors, pre-charge, fuse, service disconnect, insulation monitoring, enclosure, cooling with the OEM blower. Tested with a bidirectional high-voltage supply at ±120 A, then connected to the bench OEM ECU. | Pack runs the drive profile, all pack-level protections demonstrated, insulation and hipot passed. |
| **4A. In the car, OEM ECU** | pack voltage | READY with no drive, then closed-course driving with logging. Master controller's hard stop armed. | No fault codes; no cell leaves its limits; hard stop never needed in normal driving. |
| **4B. In the car, emulator** | pack voltage | Emulator tested against a hybrid ECU on the bench, then in the car. | Charge limit and 0 °C inhibit proven in the car. |
| **5. Validation** | pack voltage | Hot and cold chamber, vibration, cycle and calendar ageing, fault injection. Thermal runaway propagation test at a facility equipped for destructive testing. | Evidence for road use. |

High-voltage work starts at Stage 0B and Stage 3. From there the hazard is lethal: insulated
tools, rated gloves, a second person present, and a written lock-out procedure.

The cells for the full pack are bought as one production lot (handling 6.5.2). The 60 on hand
are development cells and do not go into the final pack unless they are from that lot.

---

## 7. What was missing from the requirements

Ordered by how much each one changes the design.

1. **Regen charge acceptance** — section 3.2 and 4.2. The largest gap, and larger now that the
   OEM ECU is kept.
2. **Series count** — reopened by the OEM ECU decision. Section 3.1.
3. **Overcharge protection that does not depend on the car** — section 5.2.
4. **No series switch on module boards; pack-level contactors, fuse and service disconnect** — section 4.1.
5. **Isolation** — isolated chargers and isolated communication for every module; creepage and
   clearance for 250 V and above; insulation monitoring kept working when the OEM ECU is replaced.
6. **Cell-level fusing** — with five cells in parallel, one internally shorted cell is fed by the
   other four. Each cell needs a fusible link.
7. **Thermal runaway and venting** — the pack is in the cabin envelope. Lithium-ion vent gas is
   toxic and flammable; the OEM NiMH vent hose is not sized for it. Samsung requires a
   propagation-resistant design, V0 materials and a steel case above 1 kWh (guideline 2.6.4).
8. **More than one temperature sensor per module** — charge inhibit needs the *coldest* cell,
   over-temperature needs the *hottest* (note 2 under 3.17). Two or three sensors per module.
9. **Upper temperature limits** — charge inhibit above 45 °C, discharge cut below 80 °C, and a
   parked-car soak limit of 60 °C.
10. **Heating** — needed for the cold-start rule in section 5.2, and later so the car is not
    left without regen below 0 °C.
11. **Operating window** — a hybrid never fully charges. Suggested 30 to 80 % state of charge
    and no more than 4.10 V per cell. Partial cycling at mid charge is generally much gentler
    than the full cycles behind the 250-cycle figure in 3.10; the real life is measured in Stage 5.
    Under the OEM ECU the window is whatever the ECU settles on, which is why 0B matters.
12. **Balancing strategy** — the pack rarely reaches full charge, so top-balancing rarely runs.
    The per-module chargers are a good way to balance; that should be an explicit role.
13. **Standby drain** — a BMS and charger on every module must draw almost nothing and draw the
    same on every module, or the modules drift apart while parked (guideline 2.6.1).
14. **Pre-charge** — keep the OEM pre-charge path and check its resistor against the new pack voltage.
15. **Charger power source** — section 4.3.
16. **Cell sourcing** — one production lot for the whole pack, from a supplier that can show
    traceability. Counterfeit 50S cells are common. Incoming inspection is the first step of Stage 1.
17. **Interconnect design** — spot-welded only, sized for 24 A per cell and 120 A between groups.
18. **Fault response in a moving car** — warn, then reduce limits, and open contactors only for
    a critical fault. Opening under load at speed is itself a hazard.
19. **Missing numbers** — climate range, target life, and whether the OEM case, blower and
    junction block are kept.
20. **Road legality, insurance and crash safety** of a modified high-voltage battery.

---

## 8. Questions for the project owner

| # | Question | Why it matters |
|---|---|---|
| Q1 | What exactly is the 270 V figure: the highest voltage the car reached on the stock pack, the voltage at which it stopped charging, or the voltage at which it set a fault? How was it measured? | With the OEM ECU kept, this decides the series count (section 3.1). |
| Q2 | Was peak charging current (regen) measured too, and for how long does it last? | Decides the parallel count now that regen cannot be capped (section 3.2). |
| Q3 | What feeds the per-module chargers — mains (plug-in), a bench supply for service only, or something in the car? | Decides charger type, isolation and whether the chargers ride in the car. |
| Q4 | Is the 15 A limit meant for those chargers only, or was it meant to limit regen too? | If regen too, it cannot be met until the emulator exists. |
| Q5 | Is there a spare Gen 2 battery ECU and a 0 to 300 V bench supply for Stage 0B? | 0B can start now and decides the series count. |
| Q6 | Reuse the OEM case, blower, junction block and service plug? | Sets the mechanical envelope. |
| Q7 | Coldest and hottest climate the car will see? | Heater, cooling, and how often the cold-start rule bites. |
| Q8 | Are the 60 cells one production lot? | Phase A of Stage 1 will show it either way. |
| Q9 | The lab hardware list, with make and model. | Stage 1 and 0B procedures are fitted to it. |

---

## 9. Risks

| Risk | Consequence | How the plan handles it |
|---|---|---|
| Car charges past 4.20 V per cell under the OEM ECU | Overcharge, fire | Series count chosen from Q1 and Stage 0B; independent hard stop; proven at Stage 3 against the bench ECU before the car |
| Regen current exceeds cell charge rating, with no cap under the OEM ECU | Lithium plating, capacity loss, internal short over time | Stage 0A measures it; Stage 1 phase B tests charge pulses; parallel count sized to it; emulator gives control later |
| State of charge creeps to the ECU's ceiling | Cells held near full, short life, frequent protection events | Stage 0B characterises it; soft levers; emulator removes it |
| Cold pack charged in the car | Lithium plating | Cold-start block and heater in phase 1; controlled limit in phase 2 |
| 5P at 24 A per cell runs hot | Over-temperature trips, short life | Stage 1 phase F measures it; more cells in parallel is the fallback |
| Module BMS used as series switch | Board failure, loss of protection | Excluded by architecture, section 4.1 |
| Thermal runaway in the cabin | Fire, toxic gas | Cell fusing, spacing, V0 and steel, vent path, propagation test in Stage 5 |
| Counterfeit or mixed-lot cells | Imbalance, unpredictable behaviour | Incoming inspection and single-lot purchase |
| Emulator rejected by the car | Fault codes, no READY | Bench test against a hybrid ECU before the car, Stage 4B |
| Hot parked car above 60 °C | Accelerated ageing | Soak measurement in Stage 5; state of charge kept mid-range |
