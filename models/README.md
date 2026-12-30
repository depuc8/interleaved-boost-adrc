# Simulink models

All models were saved in MATLAB R2023b and use the Specialized Power Systems library of Simscape Electrical. Each is a switched (not averaged) model with the power stage and controller on one sheet, connected by Goto/From tags.

![Simulink model](../docs/figures/simulink_model.png)

*Top: inner current loops and PWM. Middle: power stage. Bottom: outer ADRC loop with the observer.*

## Model list

### 01 – Open loop, 12 V → 24 V, 200 W

| File | What it does | Report |
| --- | --- | --- |
| `ibc_open_loop_params.m` | Calculates duty cycle, L, C, load and device stresses from the specification. **Run this first.** | 5.1 |
| `ibc_open_loop.slx` | Fixed duty cycle, gates 180° apart, 15 ms run | 5.1 |

### 02 – Closed loop, 16 V → 48 V (converter from the paper)

| File | Test | Run time | Report |
| --- | --- | --- | --- |
| `ibc16_steady_state.slx` | Start-up and steady state, no disturbance | 0.3 s | 5.2 |
| `ibc16_reference_step.slx` | Reference 40 → 56 V at 0.3 s | 0.6 s | 5.3 |
| `ibc16_input_voltage.slx` | Input 16 + 4 sin(20πt) V | 0.3 s | 5.4 |
| `ibc16_load_current.slx` | Load 0.7 + 0.2 sin(20πt) A | 0.3 s | 5.5 |
| `ibc16_fuel_cell.slx` | Same load, supplied by a fuel cell stack | 0.6 s | 5.6 |

### 03 – Closed loop, 12 V → 48 V, 100 W (new design)

| File | Test | Run time | Report |
| --- | --- | --- | --- |
| `ibc12_steady_state.slx` | Start-up and steady state | 0.6 s | 6.4 |
| `ibc12_reference_step.slx` | Reference 40 → 56 V at 0.6 s. [Settings differ from the report](#known-differences-from-the-report) | 1.2 s | 6.4 |
| `ibc12_input_voltage.slx` | Input 12 + 3 sin(20πt) V | 0.6 s | 6.4 |
| `ibc12_load_current.slx` | Load 2.08 + 0.6 sin(20πt) A | 0.6 s | Not in report |

## Parameters

Design values, as given in the report:

| Parameter | 16 V → 48 V | 12 V → 48 V |
| --- | --- | --- |
| Output power | 23 W | 100 W |
| Switching frequency | 25 kHz | 20 kHz |
| L per phase, resistance | 400 µH, 0.4 Ω | 540 µH, 0.1 Ω |
| C, ESR | 1000 µF, 0.04 Ω | 1000 µF, 0.02 Ω |
| Load | 100 Ω | 23.04 Ω |
| Super-twisting gains λ, α | 0.05, 60 | 0.05, 60 |
| Observer bandwidth ω<sub>o</sub> | 400 rad/s | 600 rad/s |
| Outer-loop gain k<sub>p</sub> | 60 s⁻¹ | 100 s⁻¹ |
| Current reference limit | 5 A (4 A with fuel cell) | 20 A |
| Duty cycle limit | 0–0.9 | 0–0.9 |

If you change C, also update every value that depends on it: the C/2 gains (`halfC` or `halfC1`, and `Eref`) and the initial value of the z<sub>1</sub> integrator, ½CV<sub>in</sub>². In `ibc16_steady_state.slx`, `Eref` is a constant equal to ½CV<sub>ref</sub>². The observer gains 2ω<sub>o</sub> and ω<sub>o</sub>² are set in the code of the ESO block.

## Running with one phase

The closed-loop models are saved with two active phases. For one phase, change two things together:

1. Set the upper limit of `Sat_d2` to 0, which keeps switch 2 off.
2. Set the phase-count gain to 1. It is called `n` in `ibc16_steady_state` and all `ibc12_*` models, and `n1` in the other `ibc16_*` models.

```matlab
addpath('models/02_adrc_16v_48v')   % from the repository root
mdl = 'ibc16_reference_step';
load_system(mdl)
set_param([mdl '/Sat_d2'], 'UpperLimit', '0')
set_param([mdl '/n1'], 'Gain', '1')
sim(mdl)
```

Leaving the gain at 2 with one phase running gives the conventional, non-adaptive controller, which is useful for comparison.

## Known differences from the report

Some saved models do not have exactly the settings listed in the report. They are kept as saved; change these values to match the report.

| Model | Setting | In the model | In the report |
| --- | --- | --- | --- |
| `ibc12_reference_step` | C | 162.8 µF | 1000 µF |
| | k<sub>p</sub> | 60 s⁻¹ | 100 s⁻¹ |
| | Current reference limit | 10 A | 20 A |
| `ibc12_steady_state`, `ibc12_input_voltage` | Observer gain g<sub>2</sub> | 320 000 | 360 000 |
| `ibc16_fuel_cell` | Stack voltage at 1 A | 17.6 V | 17.2 V |
| | Stack nominal point | 2.4 A, 15.8 V | 2.2 A, 16.0 V |
| `ibc16_input_voltage`, `ibc12_reference_step` | Solver | Automatic | Fixed-step ode4, 0.1 µs |

The `ibc12_reference_step` settings matter most: with them the step settles much more slowly than the 57 ms in the report.

The comment in the ESO code of the `ibc12_*` models still says 400 rad/s, but their gains are for about 600 rad/s.
