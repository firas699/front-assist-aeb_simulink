%------Front Assist (AEB) mit Point of No Return und Abstandswarnung------%
% Parameter-Skript: definiert alle Variablen, die Modell.slx im
% Base Workspace erwartet:
%   cfg  Systemparameter (Fahrzeug, Bremsaktorik, Kaskade, Sensor, Abstandswarner)
%   sc   Szenario (Ego, Ziel, Fahrer, Strasse)
%
% Vorzeichen: Beschleunigungen negativ = Verzoegerung,
%             vRel > 0 = Annaeherung (Ego schneller als Ziel),
%             yLat = seitlicher Versatz der Zielmitte zur Ego-Mitte, links positiv.

%--------------------------<Allgemein>--------------------------%

% Zeitschritt (feste Schrittweite des Modells) [s]
cfg.dt = 0.01;
% Erdbeschleunigung [m/s^2]
cfg.g = 9.81;
% vom System angenommener Kraftschlussbeiwert (trocken) [-]
cfg.mu = 1.0;
% Startwert der Zufallszahlen (Sensorrauschen)
cfg.seed = 42;

%-----------------<Fahrzeug und Bremsaktorik>-----------------%

% Fahrzeugbreite [m]
cfg.egoWidth = 1.85;
% Totzeit Sensor -> Bremsdruck [s]
cfg.deadTime = 0.10;
% Zeitkonstante Druckaufbau (PT1) [s]
cfg.tauBrake = 0.15;

%------------------<Warn- und Bremskaskade>-------------------%

% Teilbremsung [m/s^2]
cfg.aPartial = -4.0;
% Vollbremsung [m/s^2], wird auf -mu*g begrenzt
cfg.aFull = -9.0;
% TTC-Schwellen: Warnung, Teilbremsung, Vollbremsung [s]
cfg.ttcWarn    = 2.6;
cfg.ttcPartial = 1.6;
cfg.ttcFull    = 0.9;
% Hysterese beim Zuruecknehmen einer Stufe [s]
cfg.ttcHyst = 0.3;
% Mindestverweildauer einer Stufe [s]
cfg.minHold = 0.5;
% Vollbremsung bei d <= pnrMargin * Brems-PNR [-]
cfg.pnrMargin = 1.15;
% Funktion aktiv ab 5 km/h [m/s]
cfg.vMinActive = 1.4;
% Stillstand erkannt [m/s]
cfg.vStop = 0.05;
% Gefahr beseitigt, wenn vRel darunter [m/s]
cfg.vRelResolved = 0.2;

%------------------<Ausweichen (nur Bewertung)>----------------%

% nutzbare Querbeschleunigung [m/s^2]
cfg.aLatMax = 5.0;
% seitlicher Sicherheitsabstand beim Vorbeifahren [m]
cfg.latClearance = 0.3;

%-------------------------<Sensormodell>-------------------------%

% Reichweite [m]
cfg.sensorRange = 150;
% Rauschen (Standardabweichung): Abstand [m], Querlage [m],
% Relativgeschwindigkeit [m/s], Objektbreite [m] (nur Kamera/Lidar)
cfg.posNoiseStd   = 0.10;
cfg.latNoiseStd   = 0.05;
cfg.velNoiseStd   = 0.05;
cfg.widthNoiseStd = 0.05;

%----------------<Abstandswarner (nur Anzeige)>----------------%

% aktiv ab ca. 30 km/h [m/s]
cfg.dwVMin = 8.0;
% Zeitluecken-Warnung ein unter / aus ueber [s]
cfg.dwThOn  = 0.9;
cfg.dwThOff = 1.2;
% kritische Annaeherung (TTC) ein unter / aus ueber [s]
cfg.dwTtcOn  = 3.0;
cfg.dwTtcOff = 3.5;
% Mindestanzeigedauer [s]
cfg.dwMinHold = 1.0;

%---------------------------<Szenario>---------------------------%

% Ego-Anfangsgeschwindigkeit [m/s]
sc.v0 = 50/3.6;
% Zielgeschwindigkeit [m/s] (0 = stehendes Hindernis)
sc.vTarget = 0;
% Zielverzoegerung ab tTargetBrake [m/s^2] (z.B. -6 = Vorderfahrzeug bremst)
sc.aTarget = 0;
% Bremsbeginn des Ziels [s]
sc.tTargetBrake = 0;
% Anfangsabstand [m]
sc.d0 = 60;
% seitlicher Versatz der Zielmitte [m]
sc.yLat = 0;
% wahre Zielbreite [m]
sc.objWidth = 1.8;
% Sensor: 1 = Radar (Punktziel, ohne Breite), 2 = Kamera/Lidar (mit Breite),
%         3 = ideal (mit Breite, ohne Rauschen)
sc.sensorMode = 2;
% Front Assist: 1 = an, 0 = aus (Vergleichsfahrt ohne System)
sc.enableAeb = 1;
% Fahrer-/ACC-Anforderung [m/s^2] (0 = unaufmerksamer Fahrer)
sc.aDriver = 0;
% Fahrer uebersteuert ab ... [s] (1e9 = nie)
sc.tOverride = 1e9;
% tatsaechlicher Reibwert der Fahrbahn [-] (z.B. 0.5 = nass)
sc.muRoad = cfg.mu;
% Abbruchzeit [s]
sc.tMax = 30;
