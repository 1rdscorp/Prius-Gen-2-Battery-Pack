# VOLT SURGE

![VOLT SURGE gameplay](screenshot.png)

A neon twin-stick arena shooter for **Batocera on a Raspberry Pi 4**. It is one
Python/pygame file. Graphics, sound effects and the synthwave music loop are all
generated in code, so there are no asset files to copy.

You're a spark guarding a 28-module battery pack (the arena floor is the pack).
Waves of corrosion pour in. Shooting is automatic, so you just steer and aim.

## Install (Batocera pygame system), recommended

1. Copy `voltsurge.pygame` to **`/userdata/roms/pygame/`**
   (over the network share: `\\BATOCERA\share\roms\pygame\`).
2. In EmulationStation: *Main Menu → Game Settings → Update Gamelists*.
3. Launch it from the **Pygame** system.

High scores are saved next to the game file as `voltsurge_scores.txt`.

### Alternative: Ports

If the Pygame system doesn't show up on your build:

```
/userdata/roms/ports/VoltSurge.sh
/userdata/roms/ports/volt-surge/voltsurge.pygame
```

Make sure `VoltSurge.sh` is executable, then update the gamelists.

## Controls

| Action      | Gamepad                         | Keyboard        |
|-------------|---------------------------------|-----------------|
| Move        | Left stick / D-pad              | WASD            |
| Aim         | Right stick (auto-aim if idle)  | Arrow keys      |
| Fire        | Automatic                       | Automatic       |
| EMP bomb    | A, B, or RB / RT                | Space / Shift   |
| Pause       | Start                           | P / Esc         |
| Quit        | Select + Start (Hotkey + Start) | Alt+F4, Esc on title |

Pads without a right stick (SNES-style) work fine: auto-aim targets the nearest enemy.

## How to play

- **Charge cells** (little green batteries) drop from enemies. Each one adds
  score, every 6 raises your **multiplier** (up to x20), and they fill the
  **CHARGE** meter. When it's full you get 8 seconds of **OVERDRIVE** (5-way spread shot).
  Dying resets the multiplier.
- **EMP** sends out a shockwave that destroys everything it touches and clears
  enemy bullets. You start with 3. You get one more for each Dead Cell you destroy
  and each extra life.
- **Extra life** at 75,000 points, then every 100,000.
- Every 5th wave a **DEAD CELL** boss shows up. It fires bullet rings and calls in seekers.

### Enemies

| Shape            | Name     | Behaviour |
|------------------|----------|-----------|
| Green diamond    | Drifter  | Bounces around the arena |
| Pink square      | Seeker   | Homes in on you |
| Orange hexagon   | Splitter | Tough; bursts into 3 fast minis |
| Yellow arrow     | Dasher   | Stops, shows its aim line, then charges |
| Purple star      | Turret   | Fires aimed shots (spread from wave 8) |
| Red battery      | Dead Cell| Boss, every 5th wave |

## Testing on a PC

```
pip install pygame
python3 voltsurge.pygame --window --fps
```

It renders at 640×360 and lets SDL scale that to your screen on the GPU.
That keeps it at 60 fps on a Pi 4.
