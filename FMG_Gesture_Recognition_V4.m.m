% FMG real-time gesture recognition - presentation version 4
% Run this script after mounting the cuff. Close the figure to stop.
% Revised flexion thresholds after live testing feedback.
% Retrospectively checked on mountings 1-5; requires fresh live validation.
clear a;
clc;

% Same settings as the labelled data acquisition script.
a = arduino('COM3','UnoR4Minima');
pins = {'A0','A1','A2'};
calDuration = 10;
settleTime = 2;
windowDuration = 0.5;
plotDuration = 15;

%% Neutral calibration
fprintf('Keep your wrist straight and fingers relaxed.\n');
input('Press ENTER when ready for 10-second calibration: ','s');
cal = zeros(0,3);
t0 = tic;
while toc(t0) < calDuration
    v = [readVoltage(a,pins{1}), readVoltage(a,pins{2}), ...
         readVoltage(a,pins{3})];
    t = toc(t0);
    if t >= settleTime && t < calDuration
        cal(end+1,:) = v;
    end
end
assert(~isempty(cal),'No usable calibration samples acquired.');
B = mean(cal,1);
fprintf('Baseline: %.3f, %.3f, %.3f V\n',B);
beep;

%% Real-time display
fig = figure('Name','FMG Gesture Recognition','NumberTitle','off');
ax = axes(fig);
hold(ax,'on');
h = gobjects(1,3);
colors = [0 0.45 0.85; 0.85 0.25 0.20; 0.20 0.65 0.30];
for i = 1:3
    h(i) = animatedline(ax,'Color',colors(i,:),'LineWidth',1.5, ...
        'MaximumNumPoints',1000,'DisplayName',sprintf('FSR %d',i));
end
xlabel(ax,'Time (s)');
ylabel(ax,'Voltage (V)');
ylim(ax,[0 5]);
xlim(ax,[0 plotDuration]);
grid(ax,'on');
legend(ax,'show','Location','northeast');
% Large, live gesture title and smaller diagnostic subtitle.
status = title(ax,'Waiting for samples...', ...
    'FontSize',36,'FontWeight','bold','Interpreter','none');
details = subtitle(ax,'','FontSize',14,'Interpreter','none');
drawnow;
fprintf('Live recognition started. Close the figure to stop.\n');

%% Acquisition and classification
times = zeros(0,1);
values = zeros(0,3);
lastGesture = "";
lastPrint = -Inf;
t0 = tic;
while isgraphics(fig)
    v = [readVoltage(a,pins{1}), readVoltage(a,pins{2}), ...
         readVoltage(a,pins{3})];
    t = toc(t0);
    if ~isgraphics(fig)
        break;
    end

    % Retain only samples in the trailing 0.5-second window.
    times(end+1,1) = t;
    values(end+1,:) = v;
    keep = times > t-windowDuration;
    times = times(keep);
    values = values(keep,:);

    % Average each sensor and subtract the mounting-specific baseline.
    if t >= windowDuration && size(values,1) >= 2
        dV = mean(values,1) - B;
        gesture = classifyFMG(dV);
        status.String = char(gesture);
        details.String = sprintf('dV1 = %+.3f | dV2 = %+.3f | dV3 = %+.3f V', dV);
        if gesture ~= lastGesture || t-lastPrint >= 1
            fprintf('%.2f s: %s | dV = [%.3f %.3f %.3f] V\n', ...
                t,char(gesture),dV);
            if gesture == "Unknown"
                fprintf('  Flexion checks: x>0.12: %d | y>0.22: %d | -0.70<=z<=0.45: %d\n', ...
                    dV(1)>0.12, dV(2)>0.22, dV(3)>=-0.70 && dV(3)<=0.45);
            end
            lastGesture = gesture;
            lastPrint = t;
        end
    end

    for i = 1:3
        addpoints(h(i),t,v(i));
    end
    xlim(ax,[max(0,t-plotDuration),max(plotDuration,t)]);
    drawnow limitrate;
end
clear a;
fprintf('Recognition stopped.\n');

%% Revised threshold classifier
function gesture = classifyFMG(dV)
    x = dV(1);
    y = dV(2);
    z = dV(3);
    if z < -0.90 && x > 0.15 && y > 0.30
        gesture = "Fist Clench";
    elseif z > 0.35 && x < 0.10
        gesture = "Wrist Extension";
    elseif z >= -0.70 && z <= 0.45 && x > 0.12 && y > 0.22
        gesture = "Wrist Flexion";
    elseif abs(x) <= 0.15 && abs(y) <= 0.40 && abs(z) <= 0.25
        gesture = "Neutral";
    else
        gesture = "Unknown";
    end
end
