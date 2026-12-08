
%% =========================================================
%  STUDENT STRESS PREDICTION
%  TASK 1: DEFINITION OF FUZZY LINGUISTIC VARIABLES
%
%  Universitat Rovira i Virgili
%  Planning and Approximate Reasoning
%
%  Inputs:
%   1. Sleep Hours
%   2. Screen Time
%   3. Physical Activity
%   4. Study Hours
%   5. Academic Pressure
%
%  Output:
%   6. Stress Level
%
%  Membership functions:
%   LOW    -> Trapezoidal
%   MEDIUM -> Triangular
%   HIGH   -> Trapezoidal
%% =========================================================

clear;
clc;
close all;

%% 1. CREATE MAMDANI FUZZY SYSTEM

fis = mamfis('Name','StudentStressSystem');

%% 2. DEFINE VARIABLE RANGES
% IMPORTANT:
% These are provisional ranges.
% Adjust them according to the actual Kaggle dataset.

ranges.SleepHours       = [0 12];
ranges.ScreenTime       = [0 16];
ranges.PhysicalActivity = [0 10];
ranges.StudyHours       = [0 16];
ranges.AcademicPressure = [0 5];

% Provisional output range
ranges.StressLevel      = [0 10];


%% 3. DEFINE INPUT VARIABLES

% Input 1: Sleep Hours
fis = addInput(fis, ranges.SleepHours, ...
    'Name','SleepHours');

% Input 2: Screen Time
fis = addInput(fis, ranges.ScreenTime, ...
    'Name','ScreenTime');

% Input 3: Physical Activity
fis = addInput(fis, ranges.PhysicalActivity, ...
    'Name','PhysicalActivity');

% Input 4: Study Hours
fis = addInput(fis, ranges.StudyHours, ...
    'Name','StudyHours');

% Input 5: Academic Pressure
fis = addInput(fis, ranges.AcademicPressure, ...
    'Name','AcademicPressure');


%% 4. DEFINE OUTPUT VARIABLE

fis = addOutput(fis, ranges.StressLevel, ...
    'Name','StressLevel');


%% 5. DEFINE MEMBERSHIP FUNCTIONS

% Each variable contains three linguistic terms:
%
% LOW    -> Trapezoidal membership function
% MEDIUM -> Triangular membership function
% HIGH   -> Trapezoidal membership function

% Sleep Hours
fis = addThreeMFs(fis, 'SleepHours', ...
    ranges.SleepHours);

% Screen Time
fis = addThreeMFs(fis, 'ScreenTime', ...
    ranges.ScreenTime);

% Physical Activity
fis = addThreeMFs(fis, 'PhysicalActivity', ...
    ranges.PhysicalActivity);

% Study Hours
fis = addThreeMFs(fis, 'StudyHours', ...
    ranges.StudyHours);

% Academic Pressure
fis = addThreeMFs(fis, 'AcademicPressure', ...
    ranges.AcademicPressure);

% Stress Level (OUTPUT)
fis = addThreeMFs(fis, 'StressLevel', ...
    ranges.StressLevel);


%% 6. PLOT INPUT MEMBERSHIP FUNCTIONS

figure('Name','Input Membership Functions', ...
    'NumberTitle','off');

for i = 1:5

    subplot(3,2,i);

    plotmf(fis,'input',i);

    title(fis.Inputs(i).Name);
    xlabel('Input value');
    ylabel('Membership degree');

    grid on;

end


%% 7. PLOT OUTPUT MEMBERSHIP FUNCTIONS

figure('Name','Output Membership Function', ...
    'NumberTitle','off');

plotmf(fis,'output',1);

title('Stress Level Membership Functions');
xlabel('Stress level');
ylabel('Membership degree');

grid on;


%% 8. DISPLAY FUZZY SYSTEM INFORMATION

disp('======================================');
disp('FUZZY SYSTEM INFORMATION');
disp('======================================');

disp(fis);


%% 9. VERIFY FUZZY PARTITION

% Check that the membership degrees sum to 1
% throughout each variable's universe of discourse.

variableNames = {
    'SleepHours'
    'ScreenTime'
    'PhysicalActivity'
    'StudyHours'
    'AcademicPressure'
    'StressLevel'
};

allRanges = {
    ranges.SleepHours
    ranges.ScreenTime
    ranges.PhysicalActivity
    ranges.StudyHours
    ranges.AcademicPressure
    ranges.StressLevel
};

fprintf('\nFUZZY PARTITION VERIFICATION\n');

for i = 1:length(variableNames)

    currentRange = allRanges{i};

    x = linspace(currentRange(1), ...
                 currentRange(2), 1001);

    % Evaluate the three membership functions
    muLow = evalmf(x, ...
        fis.Inputs(min(i,5)).MembershipFunctions(1).Parameters, ...
        'trapmf');

    if i == 6
        mfs = fis.Outputs(1).MembershipFunctions;
    else
        mfs = fis.Inputs(i).MembershipFunctions;
    end

    muLow = evalmf(x,mfs(1).Parameters,'trapmf');

    muMedium = evalmf(x,mfs(2).Parameters,'trimf');

    muHigh = evalmf(x,mfs(3).Parameters,'trapmf');

    totalMembership = muLow + muMedium + muHigh;

    maxError = max(abs(totalMembership - 1));

    fprintf('%s: Maximum error = %.6f\n', ...
        variableNames{i}, maxError);

    if maxError < 1e-6
        fprintf('  Fuzzy partition: PASSED\n');
    else
        fprintf('  Fuzzy partition: FAILED\n');
    end

end


%% 10. SAVE MATLAB WORKSPACE (.MAT)

% Save the complete Fuzzy Inference System
% and the variable ranges.

save('StudentStress_Task1.mat', ...
    'fis','ranges');

disp('MAT file saved successfully!');


%% 11. SAVE FUZZY INFERENCE SYSTEM (.FIS)

% Export the Fuzzy Inference System.
% This file can be reused in Task 2 and Task 3.

writeFIS(fis,'StudentStress_Task1.fis');

disp('FIS file saved successfully!');


%% 12. VERIFY SAVED FILES

if isfile('StudentStress_Task1.mat') && ...
   isfile('StudentStress_Task1.fis')

    disp('======================================');
    disp('ALL FILES SAVED SUCCESSFULLY!');
    disp('======================================');

else

    warning('Some files could not be saved.');

end


%% 13. FINAL MESSAGE

disp(' ');
disp('TASK 1 COMPLETED!');
disp(' ');
disp('Created variables:');
disp('1. Sleep Hours');
disp('2. Screen Time');
disp('3. Physical Activity');
disp('4. Study Hours');
disp('5. Academic Pressure');
disp('6. Stress Level');
disp(' ');
disp('Membership functions:');
disp('LOW    = Trapezoidal');
disp('MEDIUM = Triangular');
disp('HIGH   = Trapezoidal');


%% =========================================================
%  LOCAL FUNCTION: ADD MEMBERSHIP FUNCTIONS
%% =========================================================

function fis = addThreeMFs(fis, variableName, variableRange)

    xmin = variableRange(1);
    xmax = variableRange(2);

    % Check valid range
    if xmax <= xmin

        error('Invalid range for %s', variableName);

    end

    R = xmax - xmin;

    %% LOW: TRAPEZOIDAL MEMBERSHIP FUNCTION

    lowParams = [
        xmin, ...
        xmin, ...
        xmin + 0.25*R, ...
        xmin + 0.50*R
    ];

    %% MEDIUM: TRIANGULAR MEMBERSHIP FUNCTION

    mediumParams = [
        xmin + 0.25*R, ...
        xmin + 0.50*R, ...
        xmin + 0.75*R
    ];

    %% HIGH: TRAPEZOIDAL MEMBERSHIP FUNCTION

    highParams = [
        xmin + 0.50*R, ...
        xmin + 0.75*R, ...
        xmax, ...
        xmax
    ];

    %% ADD MEMBERSHIP FUNCTIONS TO THE FIS

    fis = addMF(fis, variableName, ...
        'trapmf', lowParams, ...
        'Name','Low');

    fis = addMF(fis, variableName, ...
        'trimf', mediumParams, ...
        'Name','Medium');

    fis = addMF(fis, variableName, ...
        'trapmf', highParams, ...
        'Name','High');

end
