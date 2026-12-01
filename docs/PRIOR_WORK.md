# Prior Work — Lithium Packs in NiMH Prius Cars

Search date: 2026-11-30. Sources are forum threads, one community wiki, GitHub and two news
articles. Everything here is what those sources say; none of it has been checked on our car.
Several forum pages were only partly readable, and items resting on a partial read are marked
**(partial)**.

## Summary

- **Nobody was found who has built this design**: 21700 power-tool cells with the car's regen
  held down over CAN on a Gen 2.
- **The builders whose lithium cars are running solved regen with the cell, not with a limit.**
  They used cells made to take 80 to 100 A of charge: hybrid-vehicle cells, lithium titanate,
  or high-rate LiFePO4. Using the Samsung 50S and limiting the car instead is untried.
- **The one build that matches the original concept** — 21700 cells, a MOSFET BMS on each module,
  nothing talking to the car — was strongly criticised by an engineer who sells a lithium
  battery computer for hybrids, for the same reasons given in the development plan.
- **The CAN message that carries the Gen 2 charge limit is documented**: ID, byte, units, period
  and checksum. Nobody was found who lowered it and measured the result.
- **Fires and failures are on record**, mostly from packs with no per-cell monitoring, no
  balancing, or nothing able to stop the car charging.

## 1. Builds

| Who, where, when | Car | Cells and layout | Battery ECU | Protection | Outcome |
|---|---|---|---|---|---|
| Xeico, PriusChat, 2024–2026 | 2005, Gen 2 | "Automotive grade" high-current lithium, 4.6 to 5.5 Ah; "about 58 to 60 cells in series" | OEM kept. A plug-in board between pack and ECU that "emulates the original NiMH battery while monitoring the Li-ion cells" | Per-cell voltage monitoring with a warning on the dash; temperature sensors. No charge limit or cut-off described | 8,000 miles on the first prototype at about 40 MPG; several test cars; on hold since Aug 2026. Nothing published. His verdict: easier to buy a new car |
| Vencedor, PriusChat, 2025 | 2010, Gen 3 | Unnamed 21700 "rated at 50A", 56S3P, 12 Ah | Not answered | A switching MOSFET BMS on each module, bought ready-made. No link to the car | No in-car results posted. See section 2 |
| mudder (LiBSU), PriusChat, 2024–2026 | Gen 3; Gen 2 "on the roadmap" | NMC; 60 in series in testing, "wouldn't go below 56S", car tolerated 60 and 64. "I would never run a lithium cell at 4.2 volts" | **Replaced** by his own computer | Full BMS. Reports he "can completely disable regen and/or assist as needed" | Unreleased as of Mar 2026. His Honda Insight equivalent, LiBCM, is a finished product with its design on GitHub |
| OBJUAN, PriusChat, 2021–2022 | 2005, Gen 2 | Used Headway 38120HP LiFePO4, 8 Ah, 70 in series, 5 per sense input | OEM kept, unmodified | None. No BMS, no balancing | Ran. Charge "40-60 A typical, about 80 A peak"; "charging is the weakest part". One cell shorted and vented, others overheated, limp mode on a mountain drive. Does not trust it for long trips. Advice: new, matched cells |
| T1 Terry, PriusChat, 2022 | 2006, Gen 2 plug-in conversion | Earlier LiFePO4 pack; rebuilding with 55 Ah lithium titanate, 84 in series | OEM kept | Cell monitors and balancers planned | The LiFePO4 pack caught fire ("of my own making"). A loose sense wire stopped the car on a test drive. Moved to titanate because small LiFePO4 cells do not suit regen current **(partial)** |
| jacktheripper (NexPower), PriusChat, 2024 | Gen 2 and Gen 3 | Lithium titanate, 3 to 10 Ah | Not stated | Added balance boards after blocks drifted | First pack (98 cells, 2019) swelled within an hour because charging was never stopped. Later packs: fault codes, no fuel saving. Company moved to sodium-ion |
| Project Lithium / NexPower (commercial) | Gen 2, Gen 3 | Reported as LiFePO4, 14 blocks | OEM kept | Critics say no per-cell BMS; the maker says the OEM computer provides the protection | Sold in volume. One owner fire and other failures reported by The Autopian. Company has moved to sodium-ion |
| Yuriy, in T1 Terry's thread | Gen 2 | LiFePO4, 13 Ah, 70 in series | OEM kept | Not stated | About 228 V in normal running, 260 to 270 V on regen above 20 kW, about 180 V on hard acceleration **(partial)** |

Not found: any build using Samsung 50S cells, any build using a power-tool cell with a low charge
rating, and any second-life EV module (Leaf, Volt, Tesla) build with usable detail.

## 2. The criticism of per-module MOSFET BMS boards

From the Vencedor thread. The reviewer, mudder, designs and sells a lithium battery computer
for the Honda Insight.

- A BMS that only opens a switch cannot make the car stop regenerating: he asks how the BMS
  would tell the car to stop charging, and gets no answer.
- Each MOSFET that opens has to withstand "the entire HVDC bus voltage", about 300 V, and absorb
  the turn-off energy; a failed-short MOSFET leaves no protection.
- A pack that disconnects itself leaves the car "dead on the side of the road". Another member
  adds that a battery cannot simply shut off in traffic.
- "NMC lithium cells will absolutely go into thermal runaway if you overcharge them."
- No balancing and no per-cell measurement is "a disaster waiting to happen"; the OEM computer
  only reacts to about a 1.2 V difference between blocks.

These are the same points as sections 4.1 and 4.2 of the development plan, reached independently.

## 3. Gen 2 battery ECU on CAN

From the EAA-PHEV wiki, measured on a 2006 Prius, and matched by a 2025 ESP32 decoder on GitHub.

| Item | Value |
|---|---|
| Bus | 500 kbit/s, 11-bit IDs, all data broadcast periodically, active in READY |
| Battery ECU position | Last device on the bus; holds one of the two 120 Ω terminations |
| Battery ECU behaviour | "Only needs to talk, and doesn't need to listen" |
| 0x03B, every 8 ms | Pack current (12-bit signed, 0.1 A, positive = discharge), pack voltage (V), checksum |
| **0x3CB, every 100 ms, 7 bytes** | **Discharge limit, charge limit, delta SOC, SOC, temperature 1, temperature 2, checksum** |
| Charge limit (byte 1) | 8-bit, amps. "Range seen: 0 to 125 A, normally 115 A." Reduced at high state of charge |
| Discharge limit (byte 0) | 8-bit, amps. Range seen 46 to 105 A. Reduced when cold and at low state of charge |
| State of charge (byte 3) | 8-bit, 0.5 % per count |
| 0x3CD, every 100 ms | Fault code, pack voltage, checksum |
| Checksum | Sum of the two ID bytes, the data bytes and the data length, modulo 256 |
| Block voltages | By diagnostic request: send `02 21 CE` to 0x7E3, answer on 0x7EB |

Two things follow for this project:

- The owner's measured 110 A regen peak sits just under the 115 A the ECU normally reports as
  its charge limit. That is consistent with the car regenerating up to the reported limit. It
  is not proof.
- The wiki documents changing what the car believes without cutting any wires: transmit a
  modified copy of the frame, with a new checksum, immediately after each original; the hybrid
  ECU acts on the last one it received. The wiki describes this for state of charge. It is not
  described for the charge limit.

Not found: anyone lowering the charge limit and measuring regen. The plug-in conversions of
2006 to 2010 changed state of charge; what they did with the limits is not on the pages read.

## 4. Measurements reported by others

| Quantity | Value | Source |
|---|---|---|
| Peak regen current, Gen 2 | 102 to 104 A | TMR-JWAP, 2017 |
| Peak discharge current, Gen 2 | **172 A** logged at full throttle; 157 A on another run | TMR-JWAP, 2017 |
| Peak discharge, Toyota hybrids generally | "can easily pull 150 amps" | mudder |
| Regen voltage spike | About 270 V, attributed to NiMH resistance: 0.5 Ω at 60 A is 30 V | mudder |
| Block voltage on regen | Over 18 V | Isaac Zachary |
| Pack voltage limits | 258.1 V and 174.7 V, from documents he had seen | Isaac Zachary |
| Low-voltage fault | Pack at or below about 175 V stops the car **(partial)** | EAA-PHEV wiki |
| Block difference that sets a fault | About 1.2 V | strawbrad, mudder |
| How the ECU tracks state of charge | Counts current under load; at rest slowly corrects from open-circuit voltage | mudder (Gen 3) |

The 172 A discharge figure is above the 120 A this project is sized for.

## 5. What this changes in the plan

1. **The charge-limit gateway is better grounded.** Message, byte, units, period and checksum
   are known, so Stage 0B is a short experiment, and its first step needs no cut wires.
2. **The gateway should own the whole 0x3CB frame** — charge limit, discharge limit and state of
   charge — not the charge limit alone. Section 3.1 and 5.2 of the plan explain why.
3. **Peak discharge may be higher than 120 A.** At 172 A five cells in parallel would carry 34 A
   each. Stage 0A has to log full-throttle current on our car, and the gateway should cap the
   discharge limit.
4. **Series count.** The two builders with NMC cars running chose 58 to 60 cells in series, not
   56. The plan keeps 14 modules as its baseline, with the reason and the condition attached.
5. **Low-voltage margin.** If the car faults near 175 V, a 56-cell pack has less room to sag than
   a 60-cell one. Stage 1 measures the resistance this depends on.
6. **Sense wiring is a known failure point.** A loose or corroded sense wire has stopped cars
   and burnt ECU connectors. Fused sense leads and good connectors are requirements, not details.

## 6. Worth following or reusing

- **EAA-PHEV wiki, Prius PHEV TechInfo** — the reference for the Gen 2 battery messages.
- **hakanrolsson/PriusGen2BatteryMonitor** (GitHub) — ESP32 code that decodes these frames and
  reads the 14 block voltages. No licence stated, so read it, do not copy it.
- **doppelhub/Honda_Insight_LiBCM** (GitHub) — schematics and firmware of a working lithium
  battery computer for another NiMH hybrid.
- **mudder's LiBSU thread** — if a Gen 2 version is released it could replace the emulator stage.
- **pEEf's battery ECU teardown** — how the ECU samples its 14 inputs and where the current
  sensor connects.

## 7. Not reached

The Project Lithium FAQ, the Reddit report of a Project Lithium fire, the NexCell product page,
batterydesign.net's Gen 2 pack page and Ewert Energy's Hybrid Energy Manager could not be
read. Several long forum threads were read only in part.

## Sources

- [PriusChat: \[PROJECT\] Lithium battery for Prius (Xeico)](https://www.priuschat.com/threads/project-lithium-battery-for-prius.246956/)
- [PriusChat: My version of Li-ion modules for Toyota/Prius NiMH (Vencedor)](https://priuschat.com/posts/3566081)
- [PriusChat: LiBSU - Redesigning the "Battery Support Unit" to Support Lithium (mudder)](https://priuschat.com/goto/post?id=3456457)
- [PriusChat: HV Battery Headway 38120HP LiFePo4 70S pack (OBJUAN)](https://priuschat.com/threads/hv-battery-headway-38120hp-lifepo4-70s-pack.228124/)
- [PriusChat: '06 Prius battery upgrade to LTO 55Ah cells (T1 Terry)](https://priuschat.com/threads/06-prius-battery-upgrade-to-lto-55ah-cells.234677/)
- [PriusChat: Exploring the Possibility of LTO Batteries for Toyota Prius: Lessons Learned](https://priuschat.com/threads/exploring-the-possibility-of-lithium-titanate-lto-batteries-for-toyota-prius-lessons-learned.252743/)
- [PriusChat: Lithium or sodium for replacement](https://priuschat.com/threads/lithium-or-sodium-for-replacement.250307/)
- [PriusChat: Just Another HV Battery Thread and Experiments (TMR-JWAP)](https://priuschat.com/threads/just-another-hv-battery-thread-and-experiments.187119/page-2)
- [PriusChat: Battery ECU secrets and teardown (pEEf)](https://www.priuschat.com/threads/battery-ecu-secrets-and-teardown-warning-geek-content.85987/)
- [PriusChat: Landspeed's HV battery + ECU teardown thread](https://priuschat.com/threads/landspeeds-hv-battery-ecu-teardown-analysis-experiment-upgrade-thread.203934/)
- [PriusChat: Plug and play Hybrid Vehicle Control ECU man in the middle](https://priuschat.com/threads/plug-and-play-hybrid-vehicle-control-ecu-man-in-the-middle.234517/page-2)
- [EAA-PHEV wiki: Prius PHEV TechInfo](http://www.eaa-phev.org/wiki/Prius_PHEV_TechInfo)
- [GitHub: hakanrolsson/PriusGen2BatteryMonitor](https://github.com/hakanrolsson/PriusGen2BatteryMonitor)
- [GitHub: doppelhub/Honda_Insight_LiBCM](https://github.com/doppelhub/Honda_Insight_LiBCM)
- [openinverter forum: Toyota Prius gen2 plug and play](https://openinverter.org/forum/viewtopic.php?t=2516)
- [The Autopian: Prius owners swapping to lithium-ion](https://theautopian.com/toyota-prius-owners-are-swapping-tired-old-batteries-for-lithium-ion-ones-and-seeing-big-gains/)
- [The Autopian: sodium-ion packs and the dispute over them](https://www.theautopian.com/toyota-prius-owners-can-soon-swap-tired-old-batteries-for-sodium-ion-cells-but-drama-rages/)
- [Hackaday: Old Prius Gets Upgraded Batteries](https://hackaday.com/2023/12/18/old-prius-gets-upgraded-batteries)
