emg = readmatrix("04-11-26_NA_EMGSamples(Alex)2_V1.csv");
emg = emg(:);
emg = emg(~isnan(emg));


Fs = length(emg) / 40 ; % sampling frequency = NumOfSamples / time 

t = (0:length(emg)-1) / Fs;


% Remove DC offset before filtering or spectral analysis
emgCentered = emg - mean(emg);

windowSize = round(0.2 * Fs)

%Calculating RMS and MAV

emg_RMS = sqrt(movmean(emgCentered.^2, windowSize))
emg_MAV = movmean(abs(emgCentered), windowSize)


figure;

plot(t, emg_RMS, 'b', 'LineWidth', 1.2);
hold on;
plot(t, emg_MAV, 'r', 'LineWidth', 1.2);

xlabel('Time (s)');
ylabel('Amplitude (ADC counts)');
title('RAW EMG: RMS and MAV');
legend('RMS', 'MAV');
grid on;


interval = 2;

numIntervals = 20;
intervalRMS = zeros(numIntervals, 1);

for i = 1:numIntervals
    startIdx = round(((i-1)*interval)*Fs + 100) + 1;
    endIdx = round(i*interval*Fs);

    segment = emgCentered(startIdx:endIdx);

    intervalRMS(i) = sqrt(mean(segment.^2));
end

figure;
bar(1:numIntervals, intervalRMS);

xlabel('2-Second Interval Number');
ylabel('RMS Amplitude (ADC counts)');
title('Consecutive RMS Values');
xticks(1:20);
grid on;

relaxationRMS = intervalRMS(2:2:end);
contractionRMS = intervalRMS(1:2:end);

differences = contractionRMS - relaxationRMS;

fprintf('Mean relaxation RMS: %.4f\n', mean(relaxationRMS));
fprintf('Mean contraction RMS: %.4f\n', mean(contractionRMS));
fprintf('Mean difference: %.4f\n', mean(differences));

fprintf('Contractions with higher RMS: %d / 10\n', ...
    sum(differences > 0));

figure;
bar(1:10, differences);
yline(0, '--r');
xlabel('Contraction Number');
ylabel('Contraction - Relaxation RMS (ADC counts)');
title('RMS Difference for Each Contraction');
grid on;