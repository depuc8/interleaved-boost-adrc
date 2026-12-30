# Robust Adaptive Control of a Two-Phase Interleaved Boost Converter

MATLAB/Simulink models, report and slides for my B.Tech project (Semester VII) at IIT Patna, supervised by Dr. Bussa Vinod Kumar.

A fuel cell gives a low voltage that drops as the load rises, so it needs a step-up converter to feed a fixed DC bus. This project

1. **reproduces** the robust adaptive controller of Zhuo et al. [[1]](#references) for a 16 V → 48 V interleaved boost converter,
2. **tests** it against reference, input-voltage and load disturbances, with an ideal source and with a fuel cell stack, using two phases and only one, and
3. **applies** it to a new 12 V → 48 V, 100 W converter designed here.

The full write-up is in the [project report](docs/report/BTP_Report.pdf); the [slides](docs/presentation/BTP_Presentation.pdf) are a short overview.

![Reference step with two and one active phase](docs/figures/ibc16_reference_step.png)

*Output voltage for a 40 V → 56 V reference step. Losing a phase barely changes the response.*

## How it works

![Converter topology](docs/figures/topology.png)

Two boost phases share one output capacitor and switch half a period apart, so their current ripples partly cancel at the input. The converter can also keep running on one phase.

![Control structure](docs/figures/control_structure.png)

| Loop | Method | Job |
| --- | --- | --- |
| Outer | Linear active disturbance rejection control (ADRC) on the capacitor energy $y = \tfrac{1}{2} C v_o^2$ | Regulates the output voltage and sets the current reference $I_{Lref}$ |
| Inner, one per phase | Super-twisting sliding mode control | Makes each inductor current follow $I_{Lref}$ and sets the duty cycle |

**Outer loop.** An extended state observer (ESO) estimates the energy $z_1$ and the total disturbance $z_2$ (load, losses, model error), and the control law cancels it:

$$\dot z_1 = z_2 + b_0 I_{Lref} + 2\omega_o (y - z_1), \qquad \dot z_2 = \omega_o^2 (y - z_1)$$

$$I_{Lref} = \frac{k_p (E_{ref} - z_1) - z_2}{b_0}, \qquad E_{ref} = \tfrac{1}{2} C V_{ref}^2$$

**Inner loops.** With $s_k = I_{Lref} - i_{Lk}$:

$$d_k = \lambda \sqrt{|s_k|}\ \mathrm{sign}(s_k) + \alpha \int \mathrm{sign}(s_k)\, dt$$

**Adaptive gain.** The key idea of the paper is $b_0 = n\, v_{in}$, where $n$ is the number of active phases. The controller gain then matches the plant gain at any input voltage and for one or two phases.

## Results

Values are from the report.

![Start-up and inductor currents](docs/figures/ibc16_steady_state.png)

*16 V → 48 V start-up: (a) output voltage, (b) inductor currents and their reference.*

**16 V → 48 V converter (reproduction of the paper)**

| Test | Measure | Two phases | One phase |
| --- | --- | --- | --- |
| Start-up | 2% settling time | 56 ms | – |
| Reference step 40 → 56 V | Settling time (no overshoot) | 70 ms | 66 ms |
| Input voltage 16 ± 4 V, 10 Hz | Output peak-to-peak | 0.26 V | 0.17 V |
| Load current 0.7 ± 0.2 A, 10 Hz | Output peak-to-peak | 1.62 V | 1.72 V |
| Same load, fuel cell supply | Output peak-to-peak | 1.64 V | 1.77 V |
| Same load, fuel cell supply | Stack voltage ripple | 0.6 V | 1.1 V |

**12 V → 48 V, 100 W converter (new design, two phases)**

| Test | Result |
| --- | --- |
| Start-up | Settles within 2% in 39 ms |
| Reference step 40 → 56 V | Settles in 57 ms, no overshoot |
| Input voltage 12 ± 3 V, 10 Hz | Output peak-to-peak 0.23 V |

**Open-loop 12 V → 24 V converter.** With a fixed duty cycle the output overshoots to about 37 V and settles at 22.2 V instead of 24 V, which shows why feedback is needed.

| Input voltage disturbance | Load current disturbance |
| --- | --- |
| ![Input voltage test](docs/figures/ibc16_input_voltage.png) | ![Load current test](docs/figures/ibc16_load_current.png) |

| Fuel cell supply: output voltage | Fuel cell supply: stack voltage |
| --- | --- |
| ![Output voltage with fuel cell](docs/figures/ibc16_fuel_cell_vo.png) | ![Stack voltage](docs/figures/ibc16_fuel_cell_vin.png) |

| New design: reference step | New design: input voltage disturbance |
| --- | --- |
| ![New design reference step](docs/figures/ibc12_reference_step.png) | ![New design input voltage test](docs/figures/ibc12_input_voltage.png) |

## Repository layout

```
models/
  01_open_loop_12v_24v/   Design script and open-loop model
  02_adrc_16v_48v/        Reproduction of the paper: 5 closed-loop tests
  03_redesign_12v_48v/    New 100 W design: 4 closed-loop tests
docs/
  report/                 Project report (PDF)
  presentation/           Project slides (PPTX and PDF)
  figures/                Figures used in the READMEs
```

[`models/README.md`](models/README.md) lists every model with its parameters and known differences from the report.

## Running the models

You need **MATLAB/Simulink R2023b** or later with **Simscape** and **Simscape Electrical**, including its Specialized Power Systems library, which every model uses.

Closed-loop models contain all their values, so just open one and run it:

```matlab
open_system('models/02_adrc_16v_48v/ibc16_reference_step.slx')
sim('ibc16_reference_step')
```

The open-loop model reads its values from the workspace, so run its script first:

```matlab
run('models/01_open_loop_12v_24v/ibc_open_loop_params.m')
open_system('models/01_open_loop_12v_24v/ibc_open_loop.slx')
sim('ibc_open_loop')
```

Results appear in the Scope blocks. The models simulate every switching event with a 0.1 µs step, so expect runs to be slow. To try single-phase operation, see [Running with one phase](models/README.md#running-with-one-phase).

## References

1. S. Zhuo, L. Xu, Y. Huangfu, A. Gaillard, D. Paire and F. Gao, "Robust adaptive control of interleaved boost converter for fuel cell application," *IEEE Trans. Ind. Appl.*, vol. 57, no. 6, pp. 6603–6610, 2021. [doi:10.1109/TIA.2021.3113262](https://doi.org/10.1109/TIA.2021.3113262)

The report has the full reference list.

## Author

Praveen Deepak Koripalli, Department of Electrical Engineering, IIT Patna

## License

Released under the [MIT License](LICENSE).
