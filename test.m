%% =========================================================
%  STUDENT STRESS PREDICTION
%  TASK 4: TESTING WITH 4 STUDENT CASES (StudentStress_T2)
%
%  Universitat Rovira i Virgili
%  Planning and Approximate Reasoning
%% =========================================================

clear;
clc;
close all;

%% 1. LOAD FIS AND ENSURE VALID MF INDICES
fis = readfis('StudentStress_T2.fis');

% Seguridad: si alguna regla indica un indice de MF superior a NumMFs
% (por ejemplo MF=3 en PhysicalActivity que tiene 2 MFs), se ajusta al maximo valido
for r = 1:numel(fis.Rules)
    for i = 1:numel(fis.Inputs)
        idx = fis.Rules(r).Antecedent(i);
        maxMF = numel(fis.Inputs(i).MembershipFunctions);
        if idx > maxMF
            fis.Rules(r).Antecedent(i) = maxMF;
        end
    end
end

%% 2. DEFINE THE 4 TEST CASES
% Columns: [SleepHours, ScreenTime, PhysicalActivity, StudyHours, AcademicPressure]
testCases = [
    8.0,  8.0, 1.0, 2.0, 3.0;  % Case 1
    7.0,  6.0, 0.0, 5.0, 3.0;  % Case 2
    5.0, 10.0, 0.5, 6.0, 4.0;  % Case 3
    7.5,  5.0, 0.0, 5.0, 5.0;  % Case 4
    ];

%% 3. EVALUATE EACH STUDENT & INSPECT FIRED RULES
fprintf('=== TASK 4: EVALUATION RESULTS (StressLevel in [0, 100]) ===\n');
for k = 1:size(testCases, 1)
    x = testCases(k, :);
    [yOut, ~, ~, ~, ruleFiring] = evalfis(fis, x);
    activeIdx = find(ruleFiring > 0);

    fprintf('\nCase %d: [%g, %g, %g, %g, %g]\n', k, x(1), x(2), x(3), x(4), x(5));
    fprintf('  Predicted StressLevel = %.2f\n', yOut);
    fprintf('  Firing rules (%d): ', numel(activeIdx));
    for idx = activeIdx'
        fprintf('R%d (%.3f)  ', idx, ruleFiring(idx));
    end
    fprintf('\n');
end

%% 4. OPEN RULE VIEWER FOR REPORT SCREENSHOTS
% En la ventana de ruleview puedes introducir cada vector de entrada
% para capturar la activacion de premisas, implicacion, agregacion y centroide.
ruleview(fis);