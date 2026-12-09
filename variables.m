% Tasj 1

clear; clc; close all;

datasetFile = 'student_stress_sleep_screen.csv';


fprintf('Loading dataset: %s ...\n', datasetFile);
data = readtable(datasetFile);

%% Map category columns to numbers

academicPressureNum = zeros(height(data), 1);
academicPressureNum(strcmpi(string(data.academic_pressure), 'Low')) = 1;
academicPressureNum(strcmpi(string(data.academic_pressure), 'Medium')) = 3;
academicPressureNum(strcmpi(string(data.academic_pressure), 'High')) = 5;

% Physical Activity ('No','Yes') -> 0, 1
physicalActivityNum = zeros(height(data), 1);
physicalActivityNum(strcmpi(string(data.physical_activity), 'Yes')) = 1;

% Stress Level ('Low','Medium','High') -> from 0 to 100
stressLevelNum = zeros(height(data), 1);
stressLevelNum(strcmpi(string(data.stress_level), 'Low')) = 25;
stressLevelNum(strcmpi(string(data.stress_level), 'Medium')) = 50;
stressLevelNum(strcmpi(string(data.stress_level), 'High')) = 75;

%% 2. Statistical analysis
fprintf('\n==========================================================================\n');
fprintf('STATISTICAL SUMMARY & VARIABLE SPECIFICATIONS\n');
fprintf('==========================================================================\n');
fprintf('%-20s %-14s %-8s %-8s %-8s %-8s %-8s\n', ...
    'Variable', 'Unit/Scale', 'Min', 'P25', 'P50(Med)', 'P75', 'Max');
fprintf('--------------------------------------------------------------------------\n');

% Sleep
qSleep = prctile(double(data.sleep_hours), [0 25 50 75 100]);
fprintf('%-20s %-14s %-8.1f %-8.1f %-8.1f %-8.1f %-8.1f\n', ...
    'SleepHours', 'hours/day', qSleep(1), qSleep(2), qSleep(3), qSleep(4), qSleep(5));

% Screen
qScreen = prctile(double(data.screen_time_hours), [0 25 50 75 100]);
fprintf('%-20s %-14s %-8.1f %-8.1f %-8.1f %-8.1f %-8.1f\n', ...
    'ScreenTime', 'hours/day', qScreen(1), qScreen(2), qScreen(3), qScreen(4), qScreen(5));

% 3. Sport
fprintf('%-20s %-14s %-8.1f %-8.1f %-8.1f %-8.1f %-8.1f\n', ...
    'PhysicalActivity', 'Binary [0,1]', 0.0, 0.0, 1.0, 1.0, 1.0);

% 4. Study
qStudy = prctile(double(data.study_hours), [0 25 50 75 100]);
fprintf('%-20s %-14s %-8.1f %-8.1f %-8.1f %-8.1f %-8.1f\n', ...
    'StudyHours', 'hours/day', qStudy(1), qStudy(2), qStudy(3), qStudy(4), qStudy(5));

% 5. Academic pressure
fprintf('%-20s %-14s %-8.1f %-8.1f %-8.1f %-8.1f %-8.1f\n', ...
    'AcademicPressure', 'Likert [1,5]', 1.0, 1.0, 3.0, 5.0, 5.0);

% Stress level
fprintf('%-20s %-14s %-8.1f %-8.1f %-8.1f %-8.1f %-8.1f\n', ...
    'StressLevel', 'Score [0,100]', 0.0, 25.0, 50.0, 75.0, 100.0);
fprintf('==========================================================================\n\n');

%% Madani system
fis = mamfis('Name', 'StudentStressSystem');


% 1. SLEEP HOURS: [4, 9] (P25=5.3, P50=6.5, P75=7.8)
fis = addInput(fis, [4 9], 'Name', 'SleepHours');
fis = addMF(fis, 'SleepHours', 'trapmf', [4.0 4.0 5.3 6.5], 'Name', 'Low');
fis = addMF(fis, 'SleepHours', 'trimf',   [5.3 6.5 7.8],     'Name', 'Medium');
fis = addMF(fis, 'SleepHours', 'trapmf', [6.5 7.8 9.0 9.0], 'Name', 'High');

% 2. SCREEN TIME: [2, 12] (P25=4.5, P50=7.3, P75=9.5)
fis = addInput(fis, [2 12], 'Name', 'ScreenTime');
fis = addMF(fis, 'ScreenTime', 'trapmf', [2.0 2.0 4.5 7.3],   'Name', 'Low');
fis = addMF(fis, 'ScreenTime', 'trimf',   [4.5 7.3 9.5],       'Name', 'Medium');
fis = addMF(fis, 'ScreenTime', 'trapmf', [7.3 9.5 12.0 12.0], 'Name', 'High');

% 3. PHYSICAL ACTIVITY: [0, 1] (Inactive y Active)
fis = addInput(fis, [0 1], 'Name', 'PhysicalActivity');
fis = addMF(fis, 'PhysicalActivity', 'trapmf', [0.0 0.0 0.25 0.75], 'Name', 'Inactive');
fis = addMF(fis, 'PhysicalActivity', 'trapmf', [0.25 0.75 1.0 1.0], 'Name', 'Active');

% 4. STUDY HOURS: [2, 8] (P25=3.5, P50=5.0, P75=6.6)
fis = addInput(fis, [2 8], 'Name', 'StudyHours');
fis = addMF(fis, 'StudyHours', 'trapmf', [2.0 2.0 3.5 5.0], 'Name', 'Low');
fis = addMF(fis, 'StudyHours', 'trimf',   [3.5 5.0 6.6],     'Name', 'Medium');
fis = addMF(fis, 'StudyHours', 'trapmf', [5.0 6.6 8.0 8.0], 'Name', 'High');

% 5. ACADEMIC PRESSURE: [1, 5] 
fis = addInput(fis, [1 5], 'Name', 'AcademicPressure');
fis = addMF(fis, 'AcademicPressure', 'trapmf', [1.0 1.0 2.0 3.0], 'Name', 'Low');
fis = addMF(fis, 'AcademicPressure', 'trimf',   [2.0 3.0 4.0],     'Name', 'Medium');
fis = addMF(fis, 'AcademicPressure', 'trapmf', [3.0 4.0 5.0 5.0], 'Name', 'High');

% SALIDA: STRESS LEVEL [0, 100]
fis = addOutput(fis, [0 100], 'Name', 'StressLevel');
fis = addMF(fis, 'StressLevel', 'trapmf', [0.0 0.0 25.0 50.0],    'Name', 'Low');
fis = addMF(fis, 'StressLevel', 'trimf',   [25.0 50.0 75.0],       'Name', 'Medium');
fis = addMF(fis, 'StressLevel', 'trapmf', [50.0 75.0 100.0 100.0],'Name', 'High');

fprintf('VERIFICATION OF FUZZY PARTITIONS (Sum of membership = 1.0):\n');
fprintf('----------------------------------------------------------\n');

allPassed = true;
for i = 1:5
    mfs = fis.Inputs(i).MembershipFunctions;
    r   = fis.Inputs(i).Range;
    xTest = linspace(r(1), r(2), 1000);
    
    sumMu = zeros(size(xTest));
    for m = 1:length(mfs)
        sumMu = sumMu + evalmf(mfs(m), xTest);
    end
    maxErr = max(abs(sumMu - 1.0));
    
    if maxErr < 1e-5
        fprintf('  [OK] Input %d: %-18s -> Max error: %.2e (Valid partition)\n', ...
            i, fis.Inputs(i).Name, maxErr);
    else
        fprintf('  [ERROR] Input %d: %-18s -> Max error: %.2e (Failed)\n', ...
            i, fis.Inputs(i).Name, maxErr);
        allPassed = false;
    end
end

outMfs = fis.Outputs(1).MembershipFunctions;
xTest = linspace(0, 100, 1000);
sumMu = zeros(size(xTest));
for m = 1:length(outMfs)
    sumMu = sumMu + evalmf(outMfs(m), xTest);
end
maxErr = max(abs(sumMu - 1.0));
if maxErr < 1e-5
    fprintf('  [OK] Output:  %-18s -> Max error: %.2e (Valid partition)\n', ...
        fis.Outputs(1).Name, maxErr);
else
    fprintf('  [ERROR] Output: %-18s -> Max error: %.2e (Failed)\n', ...
        fis.Outputs(1).Name, maxErr);
    allPassed = false;
end

if allPassed
    fprintf('\n--> All variables strictly satisfy the Fuzzy Partition property! <--\n\n');
end

%% Plots
figure('Name', 'Task 1: Membership Functions', 'Color', 'w', 'Position', [100 100 950 650]);

units = {'hours/day', 'hours/day', 'scale [0,1]', 'hours/day', 'scale [1,5]', 'score [0,100]'};
for i = 1:5
    subplot(2, 3, i);
    plotmf(fis, 'input', i);
    title(sprintf('%s (%s)', fis.Inputs(i).Name, units{i}), 'FontSize', 10, 'FontWeight', 'bold');
    xlabel(units{i}); ylabel('\mu (Membership)');
    grid on;
end

subplot(2, 3, 6);
plotmf(fis, 'output', 1);
title('StressLevel (score [0,100])', 'FontSize', 10, 'FontWeight', 'bold');
xlabel(units{6}); ylabel('\mu (Membership)');
grid on;

save('Task1.mat', 'fis');
writeFIS(fis, 'StudentStress_T1.fis');

fprintf('Files saved successfully:\n');
fprintf('  - Task1.mat (Workspace data)\n');
fprintf('  - StudentStress_T1.fis (Ready for Task 2)\n');