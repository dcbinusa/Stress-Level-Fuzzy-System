
clear; clc; close all;

if isfile('Task1.mat')
    load('Task1.mat', 'fis');
    fprintf('Task1.mat loaded .\n');
else
    error('There is no Task1.mat file. Please, start executing variables.m');
end

if ~isempty(fis.Rules)
    fis.Rules = [];
end


% All rules. We use this order[Sleep, Screen, PhysAct, Study, Pressure,   Stress, Weight, 1(AND)]
ruleMatrix = [
    % Rules with Sleep = Low 
    1 0 0 0 3   3  1.00  1;  % R1  (len 2): Sleep Low + Pressure High -> High
    1 0 1 0 2   3  0.95  1;  % R2  (len 3): Sleep Low + No PhysicalActivity + Pressure Med -> High
    1 3 2 0 2   3  0.90  1;  % R3  (len 4): Sleep Low + Screen High + Active + Pressure Med -> High
    1 1 2 0 2   2  0.80  1;  % R4  (len 4): Sleep Low + Screen Low + Active + Pressure Med -> Med
    1 2 2 0 2   2  0.75  1;  % R5  (len 4): Sleep Low + Screen Med + Active + Pressure Med -> Med
    1 3 1 0 1   3  0.90  1;  % R6  (len 4): Sleep Low + Screen High + Inactive + Pressure Low -> High (sin buffer)
    1 0 2 0 1   2  0.80  1;  % R7  (len 3): Sleep Low + Active + Pressure Low -> Med
    1 1 1 0 1   2  0.80  1;  % R8  (len 4): Sleep Low + Screen Low + Inactive + Pressure Low -> Med
    1 2 1 0 1   2  0.75  1;  % R9  (len 4): Sleep Low + Screen Med + Inactive + Pressure Low -> Med

    % Sleep = Medium
    2 0 0 0 3   3  0.95  1;  % R10 (len 2): Sleep Med + Pressure High -> High
    2 3 1 0 2   3  0.90  1;  % R11 (len 4): Sleep Med + Screen High + Inactive + Pressure Med -> High
    2 3 2 0 2   2  0.85  1;  % R12 (len 4): Sleep Med + Screen High + Active + Pressure Med -> Med (Chandler buffer)
    2 2 0 0 2   2  0.85  1;  % R13 (len 3): Sleep Med + Screen Med + Pressure Med -> Med
    2 1 1 0 2   2  0.80  1;  % R14 (len 4): Sleep Med + Screen Low + Inactive + Pressure Med -> Med
    2 1 2 3 2   2  0.80  1;  % R15 (len 5): Sleep Med + Screen Low + Active + Study High + Pressure Med -> Med
    2 1 2 1 2   1  0.90  1;  % R16 (len 5): Sleep Med + Screen Low + Active + Study Low + Pressure Med -> Low
    2 1 2 2 2   1  0.85  1;  % R17 (len 5): Sleep Med + Screen Low + Active + Study Med + Pressure Med -> Low
    2 3 0 0 1   2  0.80  1;  % R18 (len 3): Sleep Med + Screen High + Pressure Low -> Med (Study no afecta)
    2 1 0 0 1   1  0.95  1;  % R19 (len 3): Sleep Med + Screen Low + Pressure Low -> Low
    2 2 0 0 1   1  0.90  1;  % R20 (len 3): Sleep Med + Screen Med + Pressure Low -> Low

    % Sleep = High
    3 0 1 0 3   3  0.90  1;  % R21 (len 3): Sleep High + Inactive + Pressure High -> High
    3 0 2 3 3   3  0.95  1;  % R22 (len 4): Sleep High + Active + Study High + Pressure High -> High (Burnout)
    3 0 2 1 3   2  0.80  1;  % R23 (len 4): Sleep High + Active + Study Low + Pressure High -> Med (Buffer)
    3 0 2 2 3   2  0.80  1;  % R24 (len 4): Sleep High + Active + Study Med + Pressure High -> Med (Buffer)
    3 0 1 0 2   2  0.85  1;  % R25 (len 3): Sleep High + Inactive + Pressure Med -> Med
    3 0 2 3 2   2  0.85  1;  % R26 (len 4): Sleep High + Active + Study High + Pressure Med -> Med
    3 0 2 1 2   1  0.95  1;  % R27 (len 4): Sleep High + Active + Study Low + Pressure Med -> Low
    3 0 2 2 2   1  0.90  1;  % R28 (len 4): Sleep High + Active + Study Med + Pressure Med -> Low
    3 0 0 0 1   1  1.00  1;  % R29 (len 2): Sleep High + Pressure Low -> Low
    ];

fis = addRule(fis, ruleMatrix);

fprintf('It have been added %d rules to the fuzzy logic system.\n', length(fis.Rules));

fprintf('\n==========================================================================\n');
fprintf('Summary of all rules\n');
fprintf('==========================================================================\n');

for k = 1:length(fis.Rules)
    r = fis.Rules(k);
    antecedents = {};
    for inIdx = 1:5
        val = r.Antecedent(inIdx);
        if val > 0
            mfName = fis.Inputs(inIdx).MembershipFunctions(val).Name;
            varName = fis.Inputs(inIdx).Name;
            antecedents{end+1} = sprintf('%s is %s', varName, mfName);
        end
    end
    antStr = strjoin(antecedents, ' AND ');
    conseqVal = r.Consequent(1);
    conseqName = fis.Outputs(1).MembershipFunctions(conseqVal).Name;
    
    fprintf('R%-2d: IF %-70s THEN Stress is %-6s (Weight: %.2f)\n', ...
        k, antStr, conseqName, r.Weight);
end
fprintf('==========================================================================\n\n');

save('Task2.mat', 'fis');
writeFIS(fis, 'StudentStress_T2.fis');

fprintf('Rules saved correctly:\n');
fprintf('  - Task2.mat\n');
fprintf('  - StudentStress_T2.fis\n');