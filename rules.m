%% ========================================================================
%  STUDENT STRESS PREDICTION - TASK 2
%  Definition of Expert Rule Base with Varying Lengths and Weights
%  Universitat Rovira i Virgili - Planning and Approximate Reasoning
% ========================================================================

clear; clc; close all;

%% 1. CARGAR EL SISTEMA DE LA TASK 1
if isfile('Task1.mat')
    load('Task1.mat', 'fis');
    fprintf('Cargado sistema difuso desde Task1.mat exitosamente.\n');
elseif isfile('StudentStress_T1.fis')
    fis = readfis('StudentStress_T1.fis');
    fprintf('Cargado sistema difuso desde StudentStress_T1.fis exitosamente.\n');
else
    error('No se encuentra Task1.mat ni StudentStress_T1.fis. Ejecuta primero task1_variables.m');
end

% Limpiar reglas previas si existieran
if ~isempty(fis.Rules)
    fis.Rules = [];
end

%% 2. DEFINICIÓN DE LA MATRIZ DE REGLAS
% Índices de variables y etiquetas:
% 1. SleepHours:       1=Low, 2=Medium, 3=High
% 2. ScreenTime:       1=Low, 2=Medium, 3=High
% 3. PhysicalActivity: 1=Inactive, 2=Active
% 4. StudyHours:       1=Low, 2=Medium, 3=High
% 5. AcademicPressure: 1=Low, 2=Medium, 3=High
% Salida:
%    StressLevel:      1=Low, 2=Medium, 3=High
%
% Formato en MATLAB: [In1 In2 In3 In4 In5  Out  Weight  Connection(1=AND)]
% El '0' indica que esa variable NO participa en la regla (regla más corta).

ruleMatrix = [
    % --- BLOQUE 1: REGLAS DOMINANTES / CRÍTICAS (Longitud corta) ---
    0 0 0 0 3   3  0.95  1;  % R1: If Pressure is High -> Stress is High
    1 0 0 0 0   3  1.00  1;  % R2: If Sleep is Low -> Stress is High
    3 0 0 0 1   1  1.00  1;  % R3: If Sleep is High AND Pressure is Low -> Stress is Low
    3 0 2 0 0   1  1.00  1;  % R4: If Sleep is High AND PhysAct is Active -> Stress is Low

    % --- BLOQUE 2: INTERACCIÓN ESTUDIO vs PRESIÓN ACADÉMICA ---
    0 0 0 3 3   3  1.00  1;  % R5: If Study is High AND Pressure is High -> Stress is High (Burnout)
    0 0 0 1 1   1  0.80  1;  % R6: If Study is Low AND Pressure is Low -> Stress is Low (Relajado)
    0 0 0 3 1   2  0.85  1;  % R7: If Study is High AND Pressure is Low -> Stress is Medium (Productivo)
    0 0 0 1 3   3  1.00  1;  % R8: If Study is Low AND Pressure is High -> Stress is High (Procrastinación)

    % --- BLOQUE 3: MODERACIÓN DE CHANDLER ET AL. (2024) (Pantalla vs Deporte/Sueño) ---
    1 3 1 0 0   3  1.00  1;  % R9:  If Sleep is Low AND Screen is High AND PhysAct is Inactive -> Stress is High
    3 3 2 0 0   1  0.85  1;  % R10: If Sleep is High AND Screen is High AND PhysAct is Active -> Stress is Low (Buffer total)
    2 3 2 0 0   2  0.80  1;  % R11: If Sleep is Med AND Screen is High AND PhysAct is Active -> Stress is Medium (Buffer parcial)
    0 3 1 0 0   3  0.80  1;  % R12: If Screen is High AND PhysAct is Inactive -> Stress is High
    0 1 2 0 0   1  0.85  1;  % R13: If Screen is Low AND PhysAct is Active -> Stress is Low
    3 2 0 0 0   1  0.90  1;  % R14: If Sleep is High AND Screen is Med -> Stress is Low
    2 3 0 0 0   2  0.80  1;  % R15: If Sleep is Med AND Screen is High -> Stress is Medium

    % --- BLOQUE 4: PERFILES GLOBALES Y REGLAS DE COBERTURA ---
    2 2 2 2 2   2  1.00  1;  % R16: Todos Medios / Normales -> Stress is Medium
    1 3 1 3 3   3  1.00  1;  % R17: Peor caso absoluto -> Stress is High
    3 1 2 2 1   1  1.00  1;  % R18: Caso ideal absoluto -> Stress is Low
    1 0 2 0 3   3  0.90  1;  % R19: Sleep Low + Active + Pressure High -> Stress is High (Falta de sueño domina)
    2 1 2 0 0   1  0.85  1;  % R20: Sleep Med + Screen Low + Active -> Stress is Low
    2 3 0 3 2   2  0.80  1;  % R21: Sleep Med + Screen High + Study High + Pressure Med -> Stress is Medium
    3 0 0 3 2   2  0.80  1;  % R22: Sleep High + Study High + Pressure Med -> Stress is Medium
    0 0 1 0 3   3  0.95  1;  % R23: PhysAct Inactive + Pressure High -> Stress is High
    3 2 0 0 1   1  0.85  1;  % R24: Sleep High + Screen Med + Pressure Low -> Stress is Low
    1 2 1 0 0   3  0.90  1;  % R25: Sleep Low + Screen Med + PhysAct Inactive -> Stress is High
    2 0 2 0 1   1  0.85  1;  % R26: Sleep Med + PhysAct Active + Pressure Low -> Stress is Low
];

%% 3. AÑADIR LAS REGLAS AL FIS
fis = addRule(fis, ruleMatrix);

fprintf('Se han añadido exitosamente %d reglas al sistema difuso.\n', length(fis.Rules));

%% 4. MOSTRAR LAS REGLAS EN LENGUAJE NATURAL
fprintf('\n==========================================================================\n');
fprintf('RESUMEN DE REGLAS (Task 2)\n');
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

%% 5. GUARDAR ESTADO MODULAR
save('Task2.mat', 'fis');
writeFIS(fis, 'StudentStress_T2.fis');

fprintf('Archivos de Task 2 guardados correctamente:\n');
fprintf('  - Task2.mat\n');
fprintf('  - StudentStress_T2.fis (Listo para Task 3)\n');