% Start.m - Startskript fuer Modell.slx (Front Assist / AEB)
% Ausfuehren: Start im Command Window eingeben oder auf "Run" klicken.

% 1) In den Ordner wechseln, in dem dieses Skript liegt
cd(fileparts(mfilename('fullpath')));

% 2) Workspace aufraeumen (alte Variablen cfg/sc koennten sonst stoeren)
close all;
clear;
clc;

% Ergebnisbild nach images/ergebnis.png speichern?
bilderSpeichern = false;

% 3) Parameter laden (Szenario in Parameter.m anpassen)
Parameter;

% 4) Modell oeffnen und simulieren
open_system('Modell');
out = sim('Modell');

% 5) Ergebnisse auswerten
lg = out.aebLog;
t  = lg.Time(:);
X  = squeeze(lg.Data);
if size(X, 1) ~= numel(t), X = X.'; end
% Spalten: 1 d, 2 vEgo, 3 vZiel, 4 aEgo, 5 aAEB, 6 TTC, 7 AEB-Stufe, 8 Abstandswarnung

ersteZeit = @(bed) min([t(find(bed, 1)); NaN]);
ueberdeckung = 0.5 * (cfg.egoWidth + sc.objWidth) - abs(sc.yLat);
kollision = X(end, 1) <= 0 && ueberdeckung > 0;
sensorNamen = {'Radar', 'Kamera/Lidar', 'ideal'};

fprintf('=== Front Assist (AEB) ===\n');
fprintf('Szenario : v0 = %.0f km/h, d0 = %.0f m, Sensor %s, AEB %d\n', ...
    3.6 * sc.v0, sc.d0, sensorNamen{sc.sensorMode}, sc.enableAeb);
fprintf('Abstandswarnung (Zeitluecke / TTC) ab t = %.2f s / %.2f s\n', ...
    ersteZeit(X(:, 8) >= 1), ersteZeit(X(:, 8) >= 2));
fprintf('AEB: Warnung %.2f s, Teilbremsung %.2f s, Vollbremsung %.2f s\n', ...
    ersteZeit(X(:, 7) >= 1), ersteZeit(X(:, 7) >= 2), ersteZeit(X(:, 7) >= 3));
fprintf('Kollision: %d', kollision);
if kollision
    fprintf(', Aufprall mit %.1f km/h', 3.6 * X(end, 2));
end
fprintf(', kleinster Abstand %.2f m\n', min(X(:, 1)));

% 6) Diagramme
f = figure('Name', 'Front Assist - Simulation', 'Color', 'w');
subplot(4, 1, 1); plot(t, X(:, 1), 'LineWidth', 1.4); grid on; ylabel('Abstand [m]');
title('Front Assist: Warnung -> Teilbremsung -> Vollbremsung');
subplot(4, 1, 2); plot(t, 3.6 * X(:, 2), t, 3.6 * X(:, 3), 'LineWidth', 1.4); grid on;
ylabel('v [km/h]'); legend('Ego', 'Ziel', 'Location', 'best');
subplot(4, 1, 3); plot(t, X(:, 6), 'LineWidth', 1.4); grid on; hold on;
yline(cfg.ttcWarn, ':', 'Warnung'); yline(cfg.ttcPartial, ':', 'Teilbremsung'); yline(cfg.ttcFull, ':', 'Vollbremsung');
ylabel('TTC [s]'); ylim([0 6]);
subplot(4, 1, 4); stairs(t, X(:, 7), 'LineWidth', 1.4); hold on; plot(t, X(:, 4), 'LineWidth', 1.2);
stairs(t, X(:, 8), '--', 'LineWidth', 1.0);
grid on; ylabel('Stufe / a [m/s^2]'); xlabel('t [s]');
legend({'AEB-Stufe (0..3)', 'Ego-Beschleunigung', 'Abstandswarnung (0..2)'}, 'Location', 'southwest');

if bilderSpeichern
    if ~exist('images', 'dir'), mkdir('images'); end
    saveas(f, fullfile('images', 'ergebnis.png'));
end

disp('Simulation fertig. Scope "Verlauf" doppelklicken, um die Signale im Modell zu sehen.');
