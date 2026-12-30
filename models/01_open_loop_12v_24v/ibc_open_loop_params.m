clear; 
clc;
%% 1. Design Specifications (User Assumptions)
Vin      = 12;      % Input Voltage (V)
Vout     = 24;      % Output Voltage (V)
Pout     = 200;     % Total Output Power (W)
fs       = 50e3;    % Switching Frequency per phase (Hz)
eff      = 0.95;    % Estimated Efficiency (95%)
N        = 2;       % Number of interleaved phases

% Design Ripple Tolerances
delta_IL_pct = 0.30; % Target inductor current ripple percentage (30% of peak phase current)
delta_Vc_pct = 0.01; % Target output voltage ripple percentage (1%)

%% 2. Basic Circuit Calculations
% Duty Cycle (D) ignoring switch/diode drops
D = 1 - (Vin / Vout);

% Output and Input Currents
Iout_total = Pout / Vout;                        % Total Output Current (A)
R_load     = Vout^2 / Pout;                       % Output Load Resistance (Ohm)
Pin        = Pout / eff;                          % Total Input Power (W)
Iin_total  = Pin / Vin;                           % Total Input Current (A)

% Phase Currents
I_phase_avg = Iin_total / N;                      % Average Current per Inductor/Phase (A)
delta_IL    = delta_IL_pct * I_phase_avg;         % Peak-to-peak Inductor Ripple Current (A)
I_L_peak    = I_phase_avg + (delta_IL / 2);        % Peak Inductor Current per Phase (A)

%% 3. Passive Component Calculations

% Minimum Inductance per Phase (L)
% Formula: L = (Vin * D) / (fs * delta_IL)
L_min = (Vin * D) / (fs * delta_IL);              % Minimum Inductance per phase (H)

% Minimum Output Capacitance (C)
% For N=2 phases with 180° phase shift and D <= 0.5, total output ripple frequency is 2*fs
delta_Vc = delta_Vc_pct * Vout;                   % Output Voltage Ripple (V)
C_min    = (Iout_total * D) / (N * fs * delta_Vc); % Minimum Output Capacitance (F)

%% 4. Semiconductor Component Ratings

% MOSFET / IGBT Requirements (per phase)
V_sw_max = Vout;                                  % Voltage Rating (V)
I_sw_rms = (Iin_total / N) * sqrt(D);             % Approx RMS Current per Switch (A)

% Diode Requirements (per phase)
V_d_max  = Vout;                                  % Voltage Rating (V)
I_d_avg  = Iout_total / N;                        % Average Diode Current (A)

%% 5. Output Summary

fprintf('  Input Voltage (Vin)       : %.2f V\n', Vin);
fprintf('  Output Voltage (Vout)     : %.2f V\n', Vout);
fprintf('  Output Power (Pout)       : %.2f W\n', Pout);
fprintf('  Switching Frequency (fs)  : %.2f kHz\n', fs / 1e3);
fprintf('  Duty Cycle (D)            : %.2f %%\n', D * 100);
fprintf('  Phase Shift               : %.2f deg\n', 360 / N);
fprintf('  Inductance per phase (L)  : %.3f uH\n', L_min * 1e6);
fprintf('  Output Capacitance (C)    : %.3f uF\n', C_min * 1e6);
fprintf('  Load Resistance (R_load)  : %.2f Ohms\n', R_load);
fprintf('CURRENT & VOLTAGE STRESSES:\n');
fprintf('  Total Input Current       : %.2f A\n', Iin_total);
fprintf('  Average Phase Current     : %.2f A\n', I_phase_avg);
fprintf('  Peak Inductor Current     : %.2f A\n', I_L_peak);
fprintf('  Switch/Diode Voltage Stress: %.2f V\n', Vout);