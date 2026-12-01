# Prius Gen 2 (2004, NHW20) Li-ion Battery Pack — Development Plan

Status: draft for review, written before any lab work. Revision 4, after a search of prior work
([PRIOR_WORK.md](PRIOR_WORK.md)).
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
| R4 | Pack fully charged voltage 260 V | Owner's design ceiling. See section 3.1. |
| R5 | Pack handles 120 A | Confirmed as a peak. Sets the parallel count. See section 3.2. |
| R6 | Every module has its own BMS board and charger controller | BMS board per module: kept. Charging comes from regen only, so there is no per-module charger; the current limit moves to the car. See section 4. |
| R7 | Charge current limited to 10 to 20 A while the car regenerates at 110 A | Cannot be done inside a module. Done by lowering the charge limit the car works to. See section 4.2. |
| R8 | Temperature sensor per module disables charging below 0 °C | Matches the datasheet charge range of 0 to 60 °C (3.14, 3.15). Enforced the same way as R7. |
| R9 | Built in stages, lab with one engineer and one technician | Section 6. |
| R10 | Keep the OEM battery ECU first; build a controller that emulates it later | Section 5. |

### Measurements from the owner (stock NiMH pack, Dr. Prius app)

| Quantity | Value |
|---|---|
| Peak voltage during regen | 270 V |
| Peak regen current | 110 A |
| Duration of a regen peak | 10 to 30 s |

That is about 30 kW of charging power at the peak (calculated: 110 A x 270 V).

### Decisions so far

| Date | Decision | Effect |
|---|---|---|
| 2026-11-30 | 120 A is a peak, not continuous | Five cells in parallel meets the discharge requirement. |
| 2026-11-30 | OEM battery ECU kept at first, emulator later | The car's NiMH rules govern charging unless the limit it works to is changed. |
| 2026-11-30 | 60 cells on hand | Enough for Stage 1 and a second module. |
| 2026-11-30 | 270 V is the peak regen voltage on the stock pack; 260 V is the design ceiling | 270 V is how far the NiMH pack rises under 110 A, not a level the car aims for. Section 3.1. |
| 2026-11-30 | Charging comes from regeneration only | No per-module chargers and no external charging source in the car. |
| 2026-11-30 | Cells must not see the 110 A regen; limit of 10 to 20 A wanted | Charge limit enforced through the car. Section 4.2. |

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

### 3.1 Number of modules in series — 14 recommended

A 4-series module is 16.8 V full, so 260 V ÷ 16.8 V = 15.5 modules. The choice is 14, 15 or 16.

| Modules | Cells in series | Nominal | Full at 4.20 V | At 4.25 V protection trip | At 3.3 V | Wires directly to the OEM ECU's 14 sense inputs |
|---|---|---|---|---|---|---|
| **14** | **56** | **201.6 V** | **235.2 V** | **238.0 V** | **185 V** | **Yes, one module per block** |
| 15 | 60 | 216.0 V | 252.0 V | 255.0 V | 198 V | No |
| 16 | 64 | 230.4 V | 268.8 V | 272.0 V | 211 V | No |

Calculated from 3.3, 3.4.

**Recommended: 14 modules, 56 cells in series.**

- It is the only count that connects to the OEM battery ECU as it is. The ECU reads 14 blocks,
  and a 4-series lithium module spans 12.0 to 16.8 V, which is the range a 12-cell NiMH block
  works in. 15 or 16 modules would need a translator circuit on the sense inputs.
- It has the same nominal voltage as the OEM pack.
- At 235.2 V full it is well under the 260 V ceiling.

**The condition attached to 14.** The two builders found with NMC cars running chose 58 to 60
cells in series, not 56 ([PRIOR_WORK.md](PRIOR_WORK.md)). The likely reason: the OEM ECU, left
to itself, steers the pack toward the voltage a NiMH pack rests at, about 220 to 228 V. Across
56 cells that is 3.9 to 4.1 V per cell, nearly full, with little room left for regen. Across 60
cells it is 3.7 to 3.8 V, mid charge. So 14 modules works only if the gateway also takes over
the state-of-charge field and holds the pack where lithium cells should sit (section 5.2). If
Stage 0B shows the car does not follow a rewritten state of charge, the fallback is 15 modules
with a translator on the sense inputs, which is what those builders did.

**Low-voltage margin.** One source reports that the car faults when the pack falls to about
175 V (**to verify**). A 56-cell pack resting at 3.8 V per cell is 213 V, and at 120 A it sags
roughly 20 to 30 V (calculated from 7.5; Stage 1 measures the real figure). That is workable
but not generous, so the gateway also caps the discharge limit and the pack is not run at low
state of charge.

**About the 270 V measurement.** 270 V is what the stock NiMH pack rose to while taking 110 A.
That rise comes from the NiMH pack's own internal resistance, and the car was still charging at
that voltage, so the car's own ceiling is at or above 270 V. It follows that the car will not
stop charging a 14-module lithium pack at 235 V by itself: 270 V across 56 cells would be 4.82 V
per cell. Protection therefore cannot be left to the car's voltage ceiling at any practical
module count (16 modules would be 4.22 V per cell at 270 V, still over the limit). It has to come
from the charge limit in section 4.2 with a hard stop behind it. Once the charge current is held
to 20 or 30 A, a lithium pack rises only about 3 to 5 V above its resting voltage (calculated
from 7.5), so the 270 V figure stops being relevant to the new pack.

### 3.2 Number of cells in parallel

| Parallel | Capacity | Cell current at 120 A discharge | Cell current at 110 A regen | Continuous charge limit (6 A/cell) | Step charge limit (10 A/cell) | Cells per module |
|---|---|---|---|---|---|---|
| 4 | 20 Ah | 30 A — above the 25 A rating | 27.5 A | 24 A | 40 A | 16 |
| **5** | **25 Ah** | **24 A — 96 % of the rating** | **22 A** | **30 A** | **50 A** | **20** |
| 6 | 30 Ah | 20 A | 18.3 A | 36 A | 60 A | 24 |
| 8 | 40 Ah | 15 A | 13.8 A | 48 A | 80 A | 32 |
| 11 | 55 Ah | 10.9 A | 10 A | 66 A | 110 A | 44 |
| 19 | 95 Ah | 6.3 A | 5.8 A | 114 A | 190 A | 76 |

Calculated from 3.7 and 3.8.

**Discharge.** 120 A is a peak. Five in parallel keeps it inside the 25 A rating with 4 %
margin. At 24 A a cell dissipates about 8 W and warms about 1.2 °C per 10 s with no cooling
(calculated from 7.5). Stage 1 measures it.

**Charge.** The owner's concern is correct. At 110 A, five in parallel puts 22 A into each cell,
against 6 A continuous and 10 A as the absolute maximum (3.8). Taking the car's full regen inside
the datasheet would need 11 in parallel by the step-charge figure (616 cells for 14 modules) or
19 by the continuous figure (1064 cells). Neither fits the car.

**Baseline: 4S5P**, with the car's charge current held to what five in parallel is rated for.
The datasheet continuous figure for 5P is 30 A; the owner's range of 10 to 20 A sits inside it
with margin. Stage 1 produces the data to choose the number.

### 3.3 Baseline pack

| Item | 14 modules of 4S5P |
|---|---|
| Configuration | 56S5P, 280 cells |
| Nominal voltage / capacity / energy | 201.6 V / 25 Ah / 5.0 kWh |
| Full / operating minimum / absolute minimum | 235.2 V / 185 V at 3.3 V per cell / 140 V at 2.5 V per cell |
| Discharge power at 120 A | about 24 kW |
| Charge power at a 20 A / 30 A limit | about 4.5 kW / 6.8 kW |
| Cell mass | 20.2 kg |

For comparison the OEM pack is 201.6 V, 6.5 Ah, 1.3 kWh, with 28 modules of about 1.04 kg each.

---

## 4. Architecture

### 4.1 A module BMS cannot switch the series string

A normal 4-cell BMS protects by opening MOSFETs rated for a few tens of volts. With the modules
in series, the first board to open has the whole pack voltage across its MOSFETs — 235 V and
more, plus the inductive spike from the inverter. The MOSFETs fail, usually short, and the
protection is gone.

So in the pack, each module board **measures, balances and reports**, and does not interrupt
the high-voltage path. Disconnection is done once, at pack level, by contactors rated for the
full voltage (the OEM junction block already has three system main relays and a pre-charge
resistor), a pack fuse, and a service disconnect.

On the Stage 1 bench a single module is only 16.8 V, so a module BMS with its own switch, or
one driving a bench contactor, is fine. Stage 1 uses the contactor arrangement because it
matches the final architecture.

### 4.2 Where the regen power goes

The requirement is that the cells see 10 to 20 A while the car regenerates at 110 A. A board
on each module cannot do that, and the reason is an energy balance, not a limitation of any
particular BMS.

At the peak the car is delivering about 30 kW to the battery for 10 to 30 s. A pack held to
20 A absorbs about 4.5 kW. The other 25 kW has to go somewhere, and there are only four places:

| Where the excess goes | What it takes | Verdict |
|---|---|---|
| Nowhere: block it inside the module | A regulator or switch in series with the cells | Not possible. All modules are in series, so they carry the same 110 A. A module that refuses it drives the bus voltage up until something fails or the car faults, and the board sees the whole pack voltage (4.1). |
| Heat: bypass it around the cells | A shunt across every module carrying 90 A, about 1.5 kW per module and over 20 kW in total | Not practical, and pointless: the car already has a 25 kW heat dump in its brake discs. |
| Another store: keep the NiMH pack or add supercapacitors to take the peaks, and feed the lithium through a current-limited DC/DC converter | A second energy store and a converter | Works in principle. It is an add-on pack, not a replacement pack — a different project. |
| **It is never generated: the car is told the battery accepts less** | **Lower the charge limit the hybrid control ECU works to** | **Recommended.** The car then regenerates up to the limit and does the rest of the braking with the friction brakes, which is what it already does whenever its battery is full or cold. |

So the 10 to 20 A limit is real and achievable, but it is enforced by the car, at pack level,
and the module boards supply the information it is set from.

**How, with the OEM battery ECU kept.** The OEM battery ECU broadcasts one CAN frame every
100 ms that carries its discharge limit, charge limit and state of charge (section 5.1). A small
gateway is wired between the battery ECU and the rest of the bus. It passes every message
through unchanged except that frame, in which it replaces the two limits with the lower of the
OEM value and the value the lithium master controller allows, replaces the state of charge with
the master's own figure, and recalculates the checksum. Section 5.2.

**What the charge limit is set from.** Each module board reports cell voltages and temperatures
to the master. The master allows:

| Condition | Charge limit |
|---|---|
| Normal | The chosen figure, 10 to 30 A |
| Highest cell approaching 4.10 V | Tapered down, zero at 4.15 V |
| Coldest cell below +2 °C | Zero (R8) |
| Hottest cell above 45 °C | Zero |
| Any module board not reporting | Zero |

**What it costs.** Regen recovery falls from about 30 kW at the peak to about 4.5 kW at a 20 A
limit, or 6.8 kW at 30 A. Gentle braking is still recovered; hard braking mostly goes to the
friction brakes. Fuel economy will be worse than with a battery that takes the full regen. By
how much is not known and is measured in Stage 0B. More cells in parallel raise the limit in
proportion, so the parallel count is now a direct trade between pack size and recovered energy.

**Not yet proven.** That the car honours a rewritten charge limit without setting faults is the
assumption the whole 50S design rests on. Stage 0B tests it on the stock car before any pack
is built.

### 4.3 No per-module chargers

Charging comes from regeneration only, so the isolated per-module chargers in the earlier draft
are removed. Two things they would have done still need covering:

- **Balancing.** Passive balancing on each module board, run whenever the cells are above a
  set voltage and differ by more than a threshold.
- **Service charging.** A module that has been replaced or has sat for a long time is brought
  to the pack's level with one bench charger, off the car, before the pack is closed.

Module boards still need isolated communication, because the modules sit at different
potentials, the top one about 220 V above pack negative.

### 4.4 Baseline architecture

```
 Module x14 (4S5P)                                  Pack level
 +-------------------------------+      +--------------------------------------+
 | 20 cells, fused cell links    |      | Master controller                    |
 | BMS board:                    | iso  |  - collects all module data          |
 |  - 4 cell voltages            |<---->|  - works out allowed charge and      |
 |  - 2 to 3 temperature sensors | link |    discharge current                 |
 |  - balancing                  |      |  - its own hard stop                 |
 +-------------------------------+      |  - heater, logging                   |
    no switch in the HV path            +------------------+-------------------+
                                                           |
 14 module voltages --> OEM battery ECU --CAN--> [ limit gateway ] --CAN--> car
 (existing sense harness)                         charge limit replaced

 Contactors + pre-charge (OEM junction block), pack fuse, service disconnect,
 insulation monitoring, interlock.
```

---

## 5. Vehicle interface

### 5.1 What the OEM system does

From published Toyota service information. **To verify on the donor car.**

- Battery ECU reads 14 block voltages (two NiMH modules per block), three battery thermistors,
  one intake-air thermistor and a pack current sensor.
- It estimates state of charge for a 6.5 Ah NiMH pack, calculates charge and discharge limits,
  runs the cooling blower, and sends all of this to the hybrid control ECU over CAN.
- The hybrid control ECU operates the three system main relays and the pre-charge.
- The service plug carries the pack fuse.
- The system monitors insulation resistance between the high-voltage circuit and the body.

The battery ECU's CAN messages are documented by the EAA-PHEV community from a 2006 Prius
(details and sources in [PRIOR_WORK.md](PRIOR_WORK.md), section 3). **To verify on our car's
own bus** before anything is built on them:

| Item | Documented value |
|---|---|
| Bus | 500 kbit/s. The battery ECU is the last device and holds a 120 Ω termination. It broadcasts and does not need to receive. |
| Frame 0x3CB, every 100 ms | Byte 0 discharge limit (A), byte 1 charge limit (A), byte 3 state of charge (0.5 % per count), bytes 4 and 5 temperatures, last byte checksum |
| Charge limit | Seen from 0 to 125 A, normally 115 A, reduced at high state of charge |
| Discharge limit | Seen from 46 to 105 A, reduced when cold and at low state of charge |
| Frame 0x03B, every 8 ms | Pack current (0.1 A) and voltage |
| Checksum | Sum of the ID bytes, data bytes and data length, modulo 256 |

The owner's measured 110 A regen peak sits just under the 115 A the ECU normally reports. That
is consistent with the car regenerating up to the reported limit, which is what the gateway
relies on. It is not proof.

### 5.2 Phase 1 — OEM battery ECU kept, with a limit gateway

The OEM ECU stays connected to the 14 modules through the existing sense harness, to its
thermistors and to the current sensor. One thing is added: the gateway of section 4.2.

Requirements on the gateway:

1. Two CAN ports. Battery ECU on one, the car on the other. Every frame forwarded both ways.
   The car-side port carries the 120 Ω termination the battery ECU used to provide.
2. In frame 0x3CB the limits are only ever lowered: the output is never higher than the OEM
   ECU's own value. State of charge is replaced with the master's figure. Nothing else is touched.
3. **Fails silent, never fails open.** If the gateway or the master stops, it stops forwarding.
   The car then loses the battery ECU and faults, which is safe. Passing the OEM limit through
   unmodified after a failure would put 110 A into the cells.
4. Fitted as a plug-in harness so the car can be returned to stock by unplugging it.

What is still imperfect in this phase:

- **State of charge.** The OEM ECU counts current against 6.5 Ah, and at rest corrects itself
  from a NiMH voltage table, so its own figure will be wrong for lithium (**to verify**). That
  is why the gateway replaces it from the start: the car then holds the pack at the state of
  charge the master reports, not at a NiMH voltage. Rewriting state of charge is the one change
  the plug-in conversions of 2006 to 2010 are documented to have made successfully.
- **OEM discharge limit.** The OEM ECU lowers its discharge limit when it believes state of
  charge is low. If its internal figure drifts low on lithium, the car will lose assist even
  though the cells are fine. If Stage 0B or Stage 3 shows this, the gateway takes over the
  discharge limit completely instead of only lowering it.
- **Overshoot.** The car regulates to the limit with some lag. How far regen overshoots a 20 A
  limit, and for how long, is measured in Stage 0B and sets the margin.
- **Hard stop.** The master keeps an independent stop (pack contactor or interlock) for a cell
  that passes 4.25 V or any other limit despite the charge limit. Guideline 1.5 requires a second
  protection. Opening it in a moving car is a last resort (section 7, item 18).

### 5.3 Phase 2 — emulator

The gateway grows field by field — charge limit, discharge limit, state of charge, voltages,
temperatures — until it generates every battery message itself. At that point the OEM battery
ECU can be unplugged and the gateway has become the emulator. This is the route from "keep the
original" to "emulate it later" without a step where everything changes at once.

### 5.4 A spare battery ECU

Not needed for Stage 1 or for Stage 0B, which runs on the car.

Needed from Stage 2, so the gateway and master can be developed on a bench instead of in the
car. The practical purchase is a complete used Gen 2 pack assembly, not the ECU alone: it brings
the ECU, the sense harness and connectors, the junction block with its relays and pre-charge
resistor, the current sensor, the service plug, the blower and the case the new modules have to
fit in.

---

## 6. Stages

Each stage ends at a gate. Nothing moves to the next voltage level until the gate is passed.

| Stage | Voltage | What is built and tested | Gate to pass |
|---|---|---|---|
| **0A. Vehicle baseline** (alongside Stage 1) | Stock car, logging only | Partly done: 270 V, 110 A, 10 to 30 s. Still needed: a raw CAN capture of the battery ECU messages over city, highway, hill and hard-braking drives, checked against the documented layout in 5.1; peak discharge current at full throttle (others have logged up to 172 A, above the 120 A this pack is sized for); RMS current; pack temperatures; and the pack case, mounts, duct and connector dimensions. | The message and field carrying the charge limit are identified, with scaling. |
| **0B. Limit gateway on the stock car** (alongside Stage 1) | Stock car, stock NiMH pack | Step 1, no wires cut: one CAN node sends a modified copy of frame 0x3CB straight after each original, the documented method. Lower the charge limit in steps — 80, 50, 30, 20 A — on a closed course, logging regen current, voltage, brake behaviour and fault codes. Step 2: the same with the two-port gateway in the battery ECU's CAN lines, then repeat for the discharge limit and for state of charge. | Regen current follows the limit, overshoot is known, braking stays normal, no fault codes. **This is the go or no-go for the 50S design.** |
| **1. Cells and one module** | up to 16.8 V | Incoming inspection, single-cell characterisation, one 4S5P module, BMS protections, 0 °C charge inhibit, charging at 15 and 20 A, 120 A pulses, thermal behaviour. Procedure: [STAGE1_TEST_PROCEDURE.md](STAGE1_TEST_PROCEDURE.md). | The exit gate in the procedure. Charge limit figure chosen. |
| **2. Module rev B and a short string** | 2 modules, 33.6 V | Module BMS board without a series switch, isolated link, cell-level fusing, final interconnect and holder. Two modules in series with the master, the gateway and a bench OEM battery ECU. Uses the 60 cells on hand. | Master sets the charge limit correctly from module data for every condition in 4.2; gateway fails silent. |
| **3. Full pack on the bench** | 235 V | 14 modules in the OEM case, contactors, pre-charge, fuse, service disconnect, insulation monitoring, cooling with the OEM blower. Tested with a bidirectional high-voltage supply at 120 A discharge and the chosen charge limit. | Pack runs the drive profile, all pack-level protections demonstrated, insulation and hipot passed. |
| **4A. In the car, OEM ECU and gateway** | 235 V | READY with no drive, then closed-course driving with logging. | No fault codes; no cell leaves its limits; hard stop never needed. |
| **4B. In the car, emulator** | 235 V | Gateway extended to a full emulator, OEM battery ECU unplugged. | Same as 4A without the OEM ECU. |
| **5. Validation** | 235 V | Hot and cold chamber, vibration, cycle and calendar ageing, fault injection. Thermal runaway propagation test at a facility equipped for destructive testing. | Evidence for road use. |

High-voltage work starts at Stage 3. From there the pack is lethal: insulated tools, rated
gloves, a second person present, and a written lock-out procedure.

Stage 0B changes a signal the car uses when it blends regen with the friction brakes. Reduced
regen is a condition the car already handles whenever its battery is full or cold, but the
first runs are at low speed on a closed course, with the plug-in harness ready to be removed.

The cells for the full pack are bought as one production lot (handling 6.5.2). The 60 on hand
are development cells and do not go into the final pack unless they are from that lot.

---

## 7. What was missing from the requirements

Ordered by how much each one changes the design.

1. **A way to make the car regenerate less** — section 4.2. Without it the cell cannot be used
   at any practical pack size.
2. **Overcharge protection that does not depend on the car's voltage ceiling** — section 3.1 and 5.2.
3. **No series switch on module boards; pack-level contactors, fuse and service disconnect** — section 4.1.
4. **Isolation** — isolated communication for every module board; creepage and clearance for
   250 V; insulation monitoring kept working when the OEM ECU is eventually replaced.
5. **Cell-level fusing** — with five cells in parallel, one internally shorted cell is fed by the
   other four. Each cell needs a fusible link.
6. **Thermal runaway and venting** — the pack is in the cabin envelope. Lithium-ion vent gas is
   toxic and flammable; the OEM NiMH vent hose is not sized for it. Samsung requires a
   propagation-resistant design, V0 materials and a steel case above 1 kWh (guideline 2.6.4).
7. **More than one temperature sensor per module** — charge inhibit needs the *coldest* cell,
   over-temperature needs the *hottest* (note 2 under 3.17). Two or three sensors per module.
8. **Upper temperature limits** — charge inhibit above 45 °C, discharge cut below 80 °C, and a
   parked-car soak limit of 60 °C.
9. **Heating** — below 0 °C the charge limit is zero, so the car has no regen and cannot
   recharge the pack from the engine. A cold-climate car needs a pack heater.
10. **Operating window** — a hybrid never fully charges. Suggested 30 to 80 % state of charge
    and no more than 4.10 V per cell. Partial cycling at mid charge is generally much gentler
    than the full cycles behind the 250-cycle figure in 3.10; the real life is measured in Stage 5.
11. **Balancing and service charging** — section 4.3.
12. **Standby drain** — a BMS board on every module must draw almost nothing and draw the same
    on every module, or the modules drift apart while parked (guideline 2.6.1).
13. **Pre-charge** — keep the OEM pre-charge path. At 14 modules the pack voltage matches the OEM pack.
14. **Cell sourcing** — one production lot for the whole pack, from a supplier that can show
    traceability. Counterfeit 50S cells are common. Incoming inspection is the first step of Stage 1.
15. **Interconnect design** — spot-welded only, sized for 24 A per cell and 120 A between groups.
16. **Packaging** — published OEM sizes, which differ between sources and are **to verify** on
    the real case: each NiMH module 19.6 x 106 x 275 mm, so the 28-module stack is 549 x 275 x
    106 mm; whole pack case about 864 x 406 x 191 mm (other listings give 940 to 1016 mm long).
    A 4S5P module of upright cells in two staggered rows comes to about 45 x 270 x 89 mm, so 14
    of them stack to about 626 mm: 77 mm longer than the OEM stack. They fit only if that length
    can be found inside the case. The lab model shows this; measuring the case settles it.
17. **Fuel economy** — reduced regen costs fuel. Measured in Stage 0B before committing.
18. **Fault response in a moving car** — warn, then reduce limits, and open contactors only for
    a critical fault. Opening under load at speed is itself a hazard.
19. **Missing numbers** — climate range and target life.
20. **Road legality, insurance and crash safety** of a modified high-voltage battery.

---

## 8. Questions for the project owner

| # | Question | Why it matters |
|---|---|---|
| Q1 | Is 14 modules (201.6 V nominal, 235 V full) acceptable, or is there a reason the pack has to be nearer 260 V? | 14 is the only count that connects to the OEM ECU directly. |
| Q2 | Is the loss of most hard-braking regen acceptable? | It is the price of using this cell at five in parallel. Stage 0B puts a number on it. |
| Q3 | Can the lab build a two-port CAN gateway (a microcontroller board with two CAN interfaces), and is there a CAN logger? | Stage 0A and 0B. |
| Q4 | Is the car available for Stage 0B on a closed course? | Go or no-go test. |
| Q5 | Reuse the OEM case, blower, junction block and service plug? | Sets the mechanical envelope. |
| Q6 | Coldest and hottest climate the car will see? | Heater and cooling. |
| Q7 | Are the 60 cells one production lot? | Phase A of Stage 1 will show it either way. |
| Q8 | The lab hardware list, with make and model. | Stage 1 procedure is fitted to it. |

---

## 9. Risks

| Risk | Consequence | How the plan handles it |
|---|---|---|
| The car does not honour a lowered charge limit, or faults | The 50S cannot be used at a practical pack size | Stage 0B tests it on the stock car before anything is built |
| The approach is untried: builders with running lithium cars used cells rated for full regen | Unknown problems; no one to copy | Stage 0B first; Stage 1 charge data; a higher-charge-rate cell remains the fallback |
| Peak discharge is above 120 A (172 A logged by others) | 34 A per cell at 5P, above the 25 A rating | Stage 0A measures it; gateway caps the discharge limit; Stage 0B checks the car obeys it |
| Regen overshoots the limit | Cells briefly above their charge rating | Stage 0B measures overshoot; limit set with margin below the 30 A rating |
| Gateway fails and passes the OEM limit through | 110 A into the cells | Fail-silent design; independent hard stop; demonstrated in Stage 2 |
| Car charges past 4.20 V per cell | Overcharge, fire | Charge limit tapered to zero from cell voltage; independent hard stop at 4.25 V |
| Cold pack charged in the car | Lithium plating | Charge limit zero below +2 °C on the coldest cell; heater |
| OEM state of charge wrong | Poor drivability, engine running to charge a pack that refuses | Gateway takes over the state-of-charge field; emulator later |
| 5P at 24 A per cell runs hot | Over-temperature trips, short life | Stage 1 phase F measures it; more cells in parallel is the fallback |
| Module BMS used as series switch | Board failure, loss of protection | Excluded by architecture, section 4.1 |
| Thermal runaway in the cabin | Fire, toxic gas | Cell fusing, spacing, V0 and steel, vent path, propagation test in Stage 5 |
| Counterfeit or mixed-lot cells | Imbalance, unpredictable behaviour | Incoming inspection and single-lot purchase |
| Fuel economy worse than with the stock pack | Project does not meet its purpose | Measured in Stage 0B; more cells in parallel raise the limit |
| Hot parked car above 60 °C | Accelerated ageing | Soak measurement in Stage 5; state of charge kept mid-range |
