% Workspace:
fs = 10000;      % Frequência de amostragem de 10 kHz
Ts = 1/fs;       % Tempo de amostragem

fuzzy = readfis('fuzzy_sugeno.fis');


% --- Parâmetros Físicos do Veículo ---
r_pneu = 0.286;                     % Raio do pneu do Dolphin Mini (metros)
G_reducao = 10;                     % Relação de engrenagem do diferencial (aprox 10:1)
K_kmh = (r_pneu / G_reducao) * 3.6;  % Fator de conversão final para km/h

% Parâmetros do motor 
Rs = 0.04;                          % Resistência do estator (Ohms) - Muito baixa em EVs para não gerar calor
Ld = 0.00035;                       % Indutância de eixo direto (H) - 0.35 mH
Lq = 0.00045;                       % Indutância em quadratura (H) - 0.45 mH (Lq > Ld indica um motor IPMSM)
lambda = 0.085;                     % Fluxo magnético do ímã (Wb)
p = 4;                              % Número de pares de polos (Padrão automotivo de alta rotação)
J = 1.026; %0.045;                  % Inércia do rotor do motor (kg*m^2)
B = 0.002;                          % Atrito viscoso mecânico interno do motor


% =======================================================
% GANHOS DOS CONTROLADORES FUZZY NORMALIZADOS
% Parâmetros para BYD Dolphin Mini (Motor TZ180XSH)
% =======================================================

% --- Limites Físicos do Sistema ---
RPM_max = 12000;                     % Rotação máxima esperada
w_max = RPM_max * (2*pi/60);         % Rotação máxima em rad/s (aprox. 628 rad/s)
I_max = 260;                         % Corrente de pico máxima permitida (Amperes)
Vdc = 350;                           % Tensão do Barramento DC (Volts)
V_max = Vdc / 2;                     % Tensão de pico máxima do inversor (175 Volts)
V_min = -V_max;

% =======================================================
% 1. GANHOS DA MALHA DE VELOCIDADE (Speed)
% =======================================================
Ke_spd = 1 / w_max;                  % Ganho do Erro (Normaliza a RPM para 1)
Kde_spd = 0;                    % Ganho do Delta Erro (Ajustável para amortecimento)
Ku_spd = I_max;                        % Ganho de Saída (Fuzzy [-1,1] vira Corrente Iq*)

% =======================================================
% 2. GANHOS DA MALHA DE CORRENTE Q (Torque)
% =======================================================
Ke_iq = 1 / I_max;                   % Ganho do Erro (Normaliza os Amperes para 1)
Kde_iq = 0; %1 / 1000;               % Ganho do Delta Erro (Ajustável, dinâmica rápida)
Ku_iq = V_max;                       % Ganho de Saída (Fuzzy [-1,1] vira Tensão Vq*)

% =======================================================
% 3. GANHOS DA MALHA DE CORRENTE D (Fluxo)
% =======================================================
Ke_id = 1 / I_max;                   % Ganho do Erro (Idêntico ao eixo Q)
Kde_id = 0; %1 / 1000;               % Ganho do Delta Erro (Idêntico ao eixo Q)
Ku_id = V_max;                       % Ganho de Saída (Fuzzy [-1,1] vira Tensão Vd*)

disp('Ganhos do Controlador Fuzzy carregados com sucesso no Workspace!');
