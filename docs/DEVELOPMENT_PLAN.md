# Prius Gen 2 (2004, NHW20) Li-ion Battery Pack — Development Plan

Status: draft for review, written before any lab work.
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
| R4 | Pack fully charged voltage 260 V | Not a whole number of 16.8 V modules. See section 3.1. |
| R5 | Pack handles 120 A | Sets the parallel count. See section 3.2. |
| R6 | Every module has its own BMS board and charger controller | Changes shape once modules are in series. See section 4. |
| R7 | Charge current limited to 15 A per module | Works for an external charger, not for regen. See section 4.2. |
| R8 | Temperature sensor per module disables charging below 0 °C | Matches the datasheet charge range of 0 to 60 °C (3.14, 3.15). |
| R9 | Built in stages, lab with one engineer and one technician | Section 6. |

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

### 3.1 Number of modules in series

A 4-series module is 16.8 V full, so 260 V ÷ 16.8 V = 15.5 modules. The choice is 14, 15 or 16.

| Modules | Cells in series | Nominal | Full at 4.20 V | At 4.25 V protection trip | At 3.0 V | Fits 260 V ceiling |
|---|---|---|---|---|---|---|
| 14 | 56 | 201.6 V | 235.2 V | 238.0 V | 168 V | Yes |
| **15** | **60** | **216.0 V** | **252.0 V** | **255.0 V** | **180 V** | **Yes** |
| 16 | 64 | 230.4 V | 268.8 V | 272.0 V | 192 V | Only if cells are held to 4.06 V |

Calculated from 3.3, 3.4, 3.9.

**Baseline: 15 modules, 60 cells in series.** It is the largest count that stays under 260 V with
every cell at full charge and still under 260 V at the over-voltage trip point.

Two reasons to revisit this after Stage 0:

- 14 modules gives exactly the OEM nominal voltage and one module per OEM voltage-sense block
  (the OEM battery ECU reads 14 blocks). If the OEM battery ECU is kept, 14 is the natural fit.
- The real ceiling is whatever the car tolerates. 260 V is treated as the owner's limit until the
  stock pack's highest voltage has been logged. **To verify.**

The choice does not affect Stage 1, which tests one module.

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
Five in parallel is the smallest count that keeps 120 A inside the 25 A rating, with 4 % margin.

Two things Stage 1 has to settle before 5P is accepted:

1. **Heat at 120 A.** At 24 A a cell dissipates about 8 W and, with no cooling, warms about
   1.2 °C per 10 s. A full discharge held at 120 A would add roughly 88 °C, so sustained 120 A
   is thermally limited to a few minutes. This plan assumes 120 A is a **peak of about 10 s**, as
   it is in a hybrid. If 120 A has to be continuous, 5P is not enough.
2. **Charge acceptance.** This is the tighter limit — see 4.2.

### 3.3 Baseline pack

| Item | 15 modules of 4S5P |
|---|---|
| Configuration | 60S5P, 300 cells |
| Nominal voltage / capacity / energy | 216 V / 25 Ah / 5.4 kWh |
| Full / operating minimum / absolute minimum | 252 V / 198 V at 3.3 V per cell / 150 V at 2.5 V per cell |
| Power at 120 A | about 26 kW |
| Cell mass | 21.6 kg |

For comparison the OEM pack is 201.6 V, 6.5 Ah, 1.3 kWh, with 28 modules of about 1.04 kg each.

---

## 4. Architecture — two requirements that need rework

### 4.1 A module BMS cannot switch the series string

A normal 4-cell BMS protects by opening MOSFETs rated for a few tens of volts. With 15 modules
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
or the engine through the generator — that current flows through all 15 modules and is set by the
hybrid control ECU, not by anything in a module. A module board can only stop it by opening the
string, which is the failure in 4.1 and also drops the high-voltage bus while the car is driving.

So the 15 A limit and the 0 °C cut-off each split into two cases:

| Case | Who controls the current | How the limit is enforced |
|---|---|---|
| External charging (bench, maintenance, plug-in) | The per-module charger | Charger regulates to 15 A; module BMS disables the charger below 0 °C. This is the requirement as written and Stage 1 tests it. |
| In-vehicle charging (regen, engine) | The Prius hybrid control ECU | A pack master controller reports a charge current limit to the car and drops it to zero below 0 °C. The car then stops regen and uses friction brakes. |

The in-vehicle case needs a decision the requirements do not yet contain: the OEM battery ECU
assumes NiMH and will ask for whatever NiMH can take. Published Gen 2 logs show regen and engine
charging peaks far above 15 A, commonly quoted in the region of 80 to 100 A. **To verify in
Stage 0.** Against that:

- 5P accepts 30 A continuously and 50 A in the datasheet's "step charge" sense (3.8).
- The 10 A per cell figure is defined for step charging, not for regen pulses at any state of
  charge. Using it as a regen pulse limit is an extrapolation that Stage 1 tests on single cells
  and that should also be put to the cell supplier.
- Holding the car to 15 A of charging is about 3 kW of regen. The OEM pack is rated at about
  21 kW, and its charge power is of the same order (**to verify**). The car should still drive,
  with much less regen and worse fuel economy; that is an expectation, not a test result.

The 50S is a power-tool cell: strong on discharge (5 C), modest on charge (1.2 C continuous). A
hybrid battery needs both. **Charge acceptance, not the 120 A discharge, is the main technical
risk in this project**, and it is what decides between 5P and a larger parallel count.

Recommended reading of R7, used in this plan: **15 A is the limit for the per-module external
charger. Regen gets its own limit, set from Stage 0 and Stage 1 data and enforced through the
vehicle interface.**

### 4.3 Per-module chargers sit at different voltages

In the assembled pack, module 1 is near 0 V and module 15 is near 235 V relative to pack
negative. Fifteen chargers fed from one source therefore each need a galvanically isolated
output rated for the full pack voltage, and the module boards need isolated communication
(isoSPI, isolated CAN or optocouplers). Fifteen chargers at 16.8 V and 15 A is 3.8 kW in total,
so the source is realistically mains, not the car's 12 V system.

Where that power comes from is an open question (section 8, Q3).

### 4.4 Baseline architecture

```
 Module x15 (4S5P)                                  Pack level
 +-------------------------------+      +--------------------------------------+
 | 20 cells, fused cell links    |      | Master controller                    |
 | Monitor board:                | iso  |  - collects all module data          |
 |  - 4 cell voltages            |<---->|  - pack current and voltage          |
 |  - 2 to 3 temperature sensors | link |  - charge / discharge current limits |
 |  - balancing                  |      |  - talks to the car (battery ECU     |
 | Isolated charger, 15 A max    |      |    emulation) - see 5                |
 |  (external charging only)     |      |  - blower, heater, logging           |
 +-------------------------------+      | Contactors + pre-charge (OEM block)  |
    no switch in the HV path            | Pack fuse, service disconnect        |
                                        | Insulation monitoring, interlock     |
                                        +--------------------------------------+
```

---

## 5. Vehicle interface

What the OEM system does, from published Toyota service information. **To verify on the donor car.**

- Battery ECU reads 14 block voltages (two NiMH modules per block), three battery thermistors,
  one intake-air thermistor and a pack current sensor.
- It estimates state of charge for NiMH, calculates charge and discharge power limits, runs the
  cooling blower, and sends all of this to the hybrid control ECU over CAN.
- The hybrid control ECU operates the three system main relays and the pre-charge.
- The service plug carries the pack fuse.
- The system monitors insulation resistance between the high-voltage circuit and the body.

A lithium pack breaks the NiMH assumptions in the state-of-charge model, the block voltages and
the charge limits. Two routes:

| Route | What it involves | Trade-off |
|---|---|---|
| A. Keep the OEM battery ECU | Feed it 14 block voltages and temperatures it accepts | Least work. No control over charge limits, so no real 0 °C charge inhibit and no regen limit. State of charge will be wrong. |
| **B. Replace or emulate the battery ECU** | Master controller sends the battery CAN messages with lithium-correct state of charge and limits | Meets R7 and R8 in the car. Needs reverse-engineering and bench testing against the hybrid ECU. |

Route B is the baseline because R8 cannot be met in the car without it. The community has
documented Gen 2 battery messages at CAN IDs 0x03B, 0x3C9, 0x3CB and 0x3CD (current, voltage,
state of charge, charge and discharge limits). **To verify by logging the car's own bus.**

---

## 6. Stages

Each stage ends at a gate. Nothing moves to the next voltage level until the gate is passed.

| Stage | Voltage | What is built and tested | Gate to pass |
|---|---|---|---|
| **0. Vehicle baseline** (runs alongside Stage 1) | OEM pack, logging only | Log the stock car: pack voltage, current, temperatures, state of charge, charge and discharge limits over city, highway, hill and hard-braking drives. Capture raw CAN between battery ECU and hybrid ECU. Measure the pack case, mounts, duct and connectors. | Peak and RMS current in both directions, voltage window, and envelope are known. Series count and regen limit decided. |
| **1. Cells and one module** | up to 16.8 V | Incoming inspection, single-cell characterisation, one 4S5P module, BMS protections, 15 A charger, 0 °C charge inhibit, 120 A pulses, thermal behaviour. Procedure: [STAGE1_TEST_PROCEDURE.md](STAGE1_TEST_PROCEDURE.md). | The exit gate in the procedure. Parallel count decided. |
| **2. Module rev B and a short string** | 3 modules, 50.4 V | Monitor board without a series switch, isolated link, isolated charger, cell-level fusing, final interconnect and holder. Three modules in series with a master controller: balancing between modules, communication under load, fault handling, short-circuit fixture test. | String runs the Stage 0 current profile within limits. Still below 60 V DC. |
| **3. Full pack on the bench** | 252 V | 15 modules, contactors, pre-charge, fuse, service disconnect, insulation monitoring, enclosure, cooling with the OEM blower. Tested with a bidirectional high-voltage supply at ±120 A. | Pack runs the drive profile, all pack-level protections demonstrated, insulation and hipot passed. |
| **4. Vehicle integration** | 252 V | Battery ECU emulation tested against a hybrid ECU on the bench, then in the car: READY with no drive, then closed-course driving with logging. | No fault codes, limits respected, cold-start behaviour proven. |
| **5. Validation** | 252 V | Hot and cold chamber, vibration, cycle and calendar ageing, fault injection. Thermal runaway propagation test at a facility equipped for destructive testing. | Evidence for road use. |

High-voltage work starts at Stage 3. From there the pack is lethal: insulated tools, rated
gloves, a second person present, and a written lock-out procedure.

---

## 7. What is missing from the requirements

Ordered by how much each one changes the design.

1. **Regen charge acceptance and the vehicle interface** — section 4.2 and 5. The largest gap.
2. **Series count** — 260 V is not a multiple of the module voltage. Section 3.1.
3. **Parallel count, and whether 120 A is peak or continuous** — section 3.2.
4. **No series switch on module boards; pack-level contactors, fuse and service disconnect** — section 4.1.
5. **Isolation** — isolated chargers and isolated communication for every module; creepage and
   clearance for 250 V and above; insulation monitoring kept working if the OEM ECU is replaced.
6. **Cell-level fusing** — with five cells in parallel, one internally shorted cell is fed by the
   other four. Each cell needs a fusible link.
7. **Thermal runaway and venting** — the pack is in the cabin envelope. Lithium-ion vent gas is
   toxic and flammable; the OEM NiMH vent hose is not sized for it. Samsung requires a
   propagation-resistant design, V0 materials and a steel case above 1 kWh (guideline 2.6.4).
8. **More than one temperature sensor per module** — charge inhibit needs the *coldest* cell,
   over-temperature needs the *hottest* (note 2 under 3.17). Two or three sensors per module.
9. **Upper temperature limits** — charge inhibit above 45 °C, discharge cut below 80 °C, and a
   parked-car soak limit of 60 °C.
10. **Heating** — below 0 °C the car gets no regen and no engine charging. A cold-climate car
    needs a pack heater or a defined warm-up strategy.
11. **Operating window** — a hybrid never fully charges. Suggested 30 to 80 % state of charge
    and no more than 4.10 V per cell. Partial cycling at mid charge is generally much gentler
    than the full cycles behind the 250-cycle figure in 3.10; the real life is measured in Stage 5.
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
19. **Missing numbers** — target capacity, climate range, target life, whether the OEM case,
    blower and junction block are kept, and any plug-in or EV-mode ambition.
20. **Road legality, insurance and crash safety** of a modified high-voltage battery.

---

## 8. Questions for the project owner

| # | Question | Why it matters |
|---|---|---|
| Q1 | Is 120 A a peak of a few seconds, or must the pack hold it continuously? | Decides whether 5P is viable at all. |
| Q2 | Is 260 V a limit you measured or were given for the car, or a target? | Decides 14, 15 or 16 modules. |
| Q3 | What feeds the per-module chargers — mains (plug-in), a bench supply for service only, or something in the car? | Decides charger type, isolation and whether the chargers ride in the car. |
| Q4 | Is the 15 A limit meant for those chargers only, or did you intend it to limit regen too? | If regen too, the car is held to about 3 kW of regen, or the limit has to rise. |
| Q5 | Keep the OEM battery ECU, or replace it with a controller that emulates it? | Route A or B in section 5. |
| Q6 | Reuse the OEM case, blower, junction block and service plug? | Sets the mechanical envelope. |
| Q7 | Coldest and hottest climate the car will see? | Heater, cooling, and how often the 0 °C inhibit is active. |
| Q8 | How many cells are on hand, and are they one lot? | Stage 1 needs 30 at minimum, 60 preferred. |
| Q9 | Is a donor Prius available for logging now? | Stage 0 can start immediately. |

---

## 9. Risks

| Risk | Consequence | How the plan handles it |
|---|---|---|
| Regen current exceeds cell charge rating | Lithium plating, capacity loss, internal short over time | Stage 0 measures it; Stage 1 phase B tests charge pulses; route B gives control of the limit |
| 5P at 24 A per cell runs hot | Over-temperature trips, short life | Stage 1 phase F measures it; 6P is the fallback |
| Module BMS used as series switch | Board failure, loss of protection | Excluded by architecture, section 4.1 |
| Thermal runaway in the cabin | Fire, toxic gas | Cell fusing, spacing, V0 and steel, vent path, propagation test in Stage 5 |
| Charging a cold cell | Lithium plating | Two-sensor inhibit with margin; controlled limit to the car; heater |
| Counterfeit or mixed-lot cells | Imbalance, unpredictable behaviour | Incoming inspection and single-lot purchase |
| Battery ECU emulation rejected by the car | Fault codes, no READY | Bench test against a hybrid ECU before the car, Stage 4 |
| Hot parked car above 60 °C | Accelerated ageing | Soak measurement in Stage 5; state of charge kept mid-range |
