# Front Assist (AEB) with Point of No Return and Distance Warning – MATLAB/Simulink

A MATLAB/Simulink model of a **forward collision warning and autonomous emergency braking (AEB)**
system in closed loop. The ego vehicle approaches a target (standing or braking). A front sensor
measures distance, lateral offset and closing speed; from these the model computes the time to
collision (TTC) and the braking point of no return and runs a warning/braking cascade
**IDLE → WARNING → PARTIAL BRAKING → FULL BRAKING**. A separate distance (headway) warning only informs the driver.

The model was created by Firas Ben Fraj.

![Simulink model](images/modell.png)

## Contents

| File | Description |
|---|---|
| [`Parameter.m`](Parameter.m) | System parameters (`cfg`) and scenario (`sc`): vehicle, brake actuator, cascade thresholds, sensor, distance warning, ego/target/driver/road. |
| [`Start.m`](Start.m) | Start script: changes into the project folder, clears the workspace, loads the parameters, opens and simulates the model, prints key figures and plots the result. |
| [`Modell.slx`](Modell.slx) | Simulink model. Self-contained: all logic is in MATLAB Function blocks, all values come from `Parameter.m`. |
| [`images/`](images) | Figures used in this README. |

## Model description

Blocks in `Modell.slx` (German block names):

| Block | What it does |
|---|---|
| **Target** (`Zielbremsung`, `Ziel_faehrt`, `v_Ziel`) | Target speed `v_Ziel` starts at `sc.vTarget` and decelerates with `sc.aTarget` from `sc.tTargetBrake` until it stops. |
| **Ego / distance** (`v_Ego`, `vRel`, `dv`, `Abstand`) | Discrete integrators: v_Ego from the ego acceleration, distance d = ∫(v_Ziel − v_Ego) dt starting at `sc.d0`. |
| **Sensor noise** (`Sensorrauschen`) | Random Number block, 4 channels, variance 1, seed `cfg.seed`. |
| **Front sensor** (`Frontsensor`) | Radar (point target, no width) or camera/lidar (with object width) or ideal; adds noise `cfg.*NoiseStd`. |
| **Threat metrics** (`Bedrohung`) | TTC = d/vRel, TTC with target deceleration, time gap th = d/v_Ego, braking point of no return d_PNR = vRel·t_lat + vRel²/(2·a_max), overlap with the driving corridor. |
| **AEB cascade** (`AEB_Kaskade`) | State machine 0 IDLE, 1 WARNING, 2 PARTIAL (`cfg.aPartial`), 3 FULL (`cfg.aFull`, limited to μ·g). Escalates immediately; braking stages stay latched until the danger is resolved; driver override → IDLE. |
| **Distance warning** (`Abstandswarner`) | 0 OK, 1 time gap too small, 2 critical approach (TTC); hysteresis and minimum display time. |
| **Arbitration and brake** (`Arbitrierung`, `Totzeit`, `Druckaufbau_PT1`, `Kraftschlussgrenze`) | a = min(a_driver, a_AEB) → dead time `cfg.deadTime` → PT1 `cfg.tauBrake` → friction limit −`sc.muRoad`·g. |
| **Stop** (`Aufprall`, `Stillstand`, `Ende`) | Stops the simulation at d ≤ 0 (collision) or v_Ego ≤ `cfg.vStop` (standstill). |
| **Logging** (`Log` → `aebLog`, scope `Verlauf`) | d, v_Ego, v_Ziel, a_Ego, a_AEB, TTC, AEB stage, distance warning stage. |

### Main parameters (`Parameter.m`)

| Symbol | Value | Meaning |
|---|---|---|
| `cfg.dt` | 0.01 s | Fixed step size |
| `cfg.ttcWarn` / `ttcPartial` / `ttcFull` | 2.6 / 1.6 / 0.9 s | TTC thresholds of the cascade |
| `cfg.aPartial` / `aFull` | −4 / −9 m/s² | Partial and full braking |
| `cfg.deadTime`, `cfg.tauBrake` | 0.10 s, 0.15 s | Brake actuator dead time and PT1 time constant |
| `cfg.mu` | 1.0 | Friction coefficient assumed by the system |
| `cfg.dwThOn` / `dwThOff` | 0.9 / 1.2 s | Time gap warning on / off |
| `sc.v0`, `sc.d0` | 50 km/h, 60 m | Ego start speed and start distance |
| `sc.sensorMode` | 2 | 1 radar, 2 camera/lidar, 3 ideal |
| `sc.enableAeb` | 1 | 0 = baseline without Front Assist |
| `sc.muRoad` | 1.0 | Real road friction (e.g. 0.5 wet) |

Example scenarios (edit `sc` in `Parameter.m`):

- **Braking vehicle ahead:** `sc.vTarget = 50/3.6; sc.aTarget = -6; sc.tTargetBrake = 1; sc.d0 = 12;`
- **Offset target, radar vs. camera:** `sc.yLat = 1.2; sc.objWidth = 1.9;` with `sc.sensorMode = 1` and `2`
- **Wet road:** `sc.muRoad = 0.5;`

## Requirements

- MATLAB and Simulink (no further toolboxes)

## Usage

The model reads all its parameters (`cfg`, `sc`) from the MATLAB base workspace.

**Quick start (also works in MATLAB Online):**

1. Put `Modell.slx`, `Parameter.m` and `Start.m` into one folder.
2. Open that folder in MATLAB.
3. Run:
   ```matlab
   Start
   ```

**Manual start:**

```matlab
Parameter
open_system('Modell')
sim('Modell')
```

Then double-click the scope **Verlauf**. If `cfg`/`sc` are missing, the model's *InitFcn* runs `Parameter.m` itself.

## Simulation result

![Result](images/ergebnis.png)

(Created with `bilderSpeichern = true` in `Start.m`.)

## Limitations

- Longitudinal model only (point masses, Euler integration, no tyre or pitch dynamics).
- The evasion point of no return is only evaluated, there is no steering intervention.
- Sensor model: white noise, no false targets, no tracking.

## License

This project is licensed under the [MIT License](LICENSE).
