%% =========================================================
%  STUDENT STRESS PREDICTION
%  TASK 3: MAMDANI INFERENCE IMPLEMENTATION & 3D VALIDATION
%
%  Universitat Rovira i Virgili
%  Planning and Approximate Reasoning
%% =========================================================

clear;
clc;
close all;

%% 1. LOAD THE FIS DEFINED IN TASK 1 & TASK 2
fis = readfis('StudentStress_T2.fis');

% Verificar operadores Mamdani
fprintf('System Name: %s\n', fis.Name);
fprintf('Type: %s | And: %s | Or: %s | Imp: %s | Agg: %s | Defuzz: %s\n', ...
    fis.Type, fis.AndMethod, fis.OrMethod, ...
    fis.ImplicationMethod, fis.AggregationMethod, fis.DefuzzificationMethod);
fprintf('Inputs: %d | Output: %d | Rules: %d\n', ...
    numel(fis.Inputs), numel(fis.Outputs), numel(fis.Rules));

%% 2. PLOT SYSTEM ARCHITECTURE (CAPTURE FOR REPORT)
figure('Name', 'Task 3 - Mamdani FIS Structure');
plotfis(fis);

%% 3. GENERATE 3D CONTROL SURFACES FOR VALIDATION
% Nota: gensurf fija las 3 entradas restantes en su punto medio por defecto
% (Sleep=6.5, Screen=7.0, Activity=0.5, Study=5.0, Pressure=3.0)

% Superficie 1: SleepHours (Input 1) vs ScreenTime (Input 2)
figure('Name', 'Task 3 - Surface 1: SleepHours vs ScreenTime');
gensurf(fis, [1 2], 1);
title('StressLevel vs SleepHours & ScreenTime');
xlabel('SleepHours (hours/day)');
ylabel('ScreenTime (hours/day)');
zlabel('StressLevel (0-100)');
view([-35 30]);
colorbar;

% Superficie 2: SleepHours (Input 1) vs AcademicPressure (Input 5)
figure('Name', 'Task 3 - Surface 2: SleepHours vs AcademicPressure');
gensurf(fis, [1 5], 1);
title('StressLevel vs SleepHours & AcademicPressure');
xlabel('SleepHours (hours/day)');
ylabel('AcademicPressure (1-5)');
zlabel('StressLevel (0-100)');
view([-35 30]);
colorbar;

% Superficie 3: StudyHours (Input 4) vs AcademicPressure (Input 5)
figure('Name', 'Task 3 - Surface 3: StudyHours vs AcademicPressure');
gensurf(fis, [4 5], 1);
title('StressLevel vs StudyHours & AcademicPressure');
xlabel('StudyHours (hours/day)');
ylabel('AcademicPressure (1-5)');
zlabel('StressLevel (0-100)');
view([-35 30]);
colorbar;

% Superficie 4: ScreenTime (Input 2) vs PhysicalActivity (Input 3)
figure('Name', 'Task 3 - Surface 4: ScreenTime vs PhysicalActivity');
gensurf(fis, [2 3], 1);
title('StressLevel vs ScreenTime & PhysicalActivity');
xlabel('ScreenTime (hours/day)');
ylabel('PhysicalActivity (0=Inactive, 1=Active)');
zlabel('StressLevel (0-100)');
view([-35 30]);
colorbar;

% Guardar en .mat para usarlo directamente en Task 4
save('StudentStress_T3.mat', 'fis');