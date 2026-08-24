%% CFD Post-Processing: Smart Detection + Bulletproof Math
clear; clc; close all;

% 1. Simulation Parameters
D = 1.0;         
U = 1.0;         
filename = 'coeff.xlsx'; 

% 2. Load Data 
data = readmatrix(filename, 'NumHeaderLines', 1);
time = data(:, 1);  
Cd   = data(:, 2); 
Cl   = data(:, 3); 
Cl_smooth = smoothdata(Cl, 'movmean', 20);

% 3. Smart Auto-Detect t_stable
t_stable = time(end) * 0.6; % Default fallback
t_blind = time(end) * 0.10;
valid_idx = time > t_blind;
t_valid = time(valid_idx);
Cl_valid = Cl_smooth(valid_idx);

idx_all_peaks = find(Cl_valid(2:end-1) > Cl_valid(1:end-2) & Cl_valid(2:end-1) > Cl_valid(3:end) & Cl_valid(2:end-1) > 0) + 1;
t_peaks = t_valid(idx_all_peaks);
val_peaks = Cl_valid(idx_all_peaks);

if length(t_peaks) > 5
    t_anchor = time(end) * 0.75;
    steady_peaks = val_peaks(t_peaks > t_anchor);
    if ~isempty(steady_peaks)
        target_amplitude = mean(steady_peaks);
        idx_stable = find(val_peaks >= 0.95 * target_amplitude, 1, 'first');
        if ~isempty(idx_stable)
            t_stable = t_peaks(idx_stable);
        end
    end
end

% 4. The Bulletproof Math (Mean, RMS, Amplitude)
stable_idx = time >= t_stable;
t_s  = time(stable_idx);
Cd_s = Cd(stable_idx);
Cl_s = Cl(stable_idx); 

threshold = mean(Cl_s); 
idx_raw_peaks = find(Cl_s(2:end-1) > Cl_s(1:end-2) & Cl_s(2:end-1) > Cl_s(3:end) & Cl_s(2:end-1) > threshold) + 1;
locs = t_s(idx_raw_peaks);
peaks = Cl_s(idx_raw_peaks);

if length(locs) >= 2
    % Debounce to prevent micro-peak counting
    final_idx = 1;
    for i = 2:length(locs)
        if (locs(i) - locs(final_idx(end))) > 1.0 
            final_idx = [final_idx, i];
        end
    end
    locs = locs(final_idx);
    peaks = peaks(final_idx);

    % --- NEW RESEARCH-GRADE METRICS ---
    % Drag Calculations
    meanCd = mean(Cd_s);
    Cd_rms = std(Cd_s); % RMS of fluctuations around the mean
    Cd_amp = (max(Cd_s) - min(Cd_s)) / 2; % Amplitude

    % Lift Calculations
    meanCl = mean(Cl_s);
    Cl_rms = std(Cl_s); % RMS of fluctuations around the mean
    Cl_amp = (max(Cl_s) - min(Cl_s)) / 2; % Amplitude (replaces old peakCl)
    
    % Strouhal Number
    f_shedding = 1 / mean(diff(locs));
    St = (f_shedding * D) / U;
else
    meanCd = mean(Cd_s); Cd_rms = NaN; Cd_amp = NaN;
    meanCl = mean(Cl_s); Cl_rms = NaN; Cl_amp = NaN;
    St = NaN;
end

% 5. Print Results
fprintf('\n====================================\n');
fprintf('Flow Stabilized At:       %.2f s\n', t_stable);
fprintf('------------------------------------\n');
fprintf('Mean Drag (Cd):           %.5f\n', meanCd);
fprintf('Drag Fluctuation (RMS):   %.5f\n', Cd_rms);
fprintf('Drag Amplitude:           %.5f\n', Cd_amp);
fprintf('------------------------------------\n');
fprintf('Mean Lift (Cl):           %.5f\n', meanCl);
fprintf('Lift Fluctuation (RMS):   %.5f\n', Cl_rms);
fprintf('Lift Amplitude:           %.5f\n', Cl_amp);
fprintf('------------------------------------\n');
fprintf('Calculated Strouhal (St): %.5f\n', St);
fprintf('====================================\n');

% =========================================================================
% 6. PLOTTING & AUTO-SAVE (Optimized for Visibility)
% =========================================================================
colorDrag = [0.85, 0.16, 0.25];
colorLift = [0.12, 0.47, 0.71];
colorLine = [0.2, 0.2, 0.2];
x_offset = time(end) * 0.02; % Dynamic spacing for the text box

% ---- FIGURE 1: DRAG PLOT ----
fig1 = figure('Color', 'w', 'Units', 'inches', 'Position', [1, 1, 7, 4]);
set(fig1, 'InvertHardcopy', 'off'); 

plot(time, Cd, 'Color', colorDrag, 'LineWidth', 1.5); hold on; grid on;
set(gca, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', 'FontSize', 11);

xline(t_stable, '--', 'Color', colorLine, 'LineWidth', 1.5);
yline(meanCd, ':', 'Color', colorLine, 'LineWidth', 1.5);

% High-Visibility Text Box
y_lims = ylim;
text(t_stable + x_offset, y_lims(1) + 0.15*(y_lims(2)-y_lims(1)), ...
    '$\rightarrow$ \textbf{Stable Region Begins}', ...
    'Interpreter', 'latex', 'FontSize', 12, 'BackgroundColor', 'w', 'EdgeColor', 'k', 'Margin', 4);

ylabel('Drag ($C_d$)', 'Interpreter', 'latex', 'FontSize', 13); 
xlabel('Time (s)', 'Interpreter', 'latex', 'FontSize', 13);
title('Aerodynamic Diagnostics: Drag Coefficient', 'Interpreter', 'latex', 'FontSize', 14);
xlim([0, time(end)]);

% Auto-Save Drag Plot
exportgraphics(fig1, 'dragplot.png', 'Resolution', 300);

% ---- FIGURE 2: LIFT PLOT ----
fig2 = figure('Color', 'w', 'Units', 'inches', 'Position', [1, 1, 7, 4]);
set(fig2, 'InvertHardcopy', 'off'); 

plot(time, Cl, 'Color', colorLift, 'LineWidth', 1.5); hold on; grid on;
set(gca, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', 'FontSize', 11);

xline(t_stable, '--', 'Color', colorLine, 'LineWidth', 1.5);
if ~isnan(St)
    plot(locs, peaks, 'o', 'MarkerEdgeColor', colorLine, 'MarkerFaceColor', colorLine, 'MarkerSize', 5);
end

% High-Visibility Text Box
y_lims = ylim;
text(t_stable + x_offset, y_lims(1) + 0.15*(y_lims(2)-y_lims(1)), ...
    '$\rightarrow$ \textbf{Stable Region Begins}', ...
    'Interpreter', 'latex', 'FontSize', 12, 'BackgroundColor', 'w', 'EdgeColor', 'k', 'Margin', 4);

ylabel('Lift ($C_l$)', 'Interpreter', 'latex', 'FontSize', 13); 
xlabel('Time (s)', 'Interpreter', 'latex', 'FontSize', 13);
title('Aerodynamic Diagnostics: Lift Coefficient', 'Interpreter', 'latex', 'FontSize', 14);
xlim([0, time(end)]);

% Auto-Save Lift Plot
exportgraphics(fig2, 'liftplot.png', 'Resolution', 300);