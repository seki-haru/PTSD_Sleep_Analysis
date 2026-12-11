clear all

% Run on the folder storing sleep stage files
[T,N]=load_patient_data_raw_withName('Healthy');% Load all raw data. 'Healthy' or 'PTSD'
% one patient data in each cell
% one cell data > row: bin(30s), column: each night
% 0==Wake, 1==N1, 2==N2, 3==N3, 4==R, 5==NotScored
T_SL = exclude_SL(T); % Exclude sleep latency
% T_SL: sleep stage data starting with sleep stages

RF = REM_fragmentation(T_SL);% Calculate REM fragmentation idex
% RF: average REM fragmentation index for each subject

NRF = NREM_fragmentation(T_SL);% Calculate REM fragmentation idex
% RF: average REM fragmentation index for each subject

function RF = REM_fragmentation(data)
% Purpose: Calculate REM sleep fragmentation index
% REM sleep fragmentation: frequency of transition from REM to Wake during REM sleep
% data: sleep stage data starting and ending with sleep stage
% RF: average REM fragmentation index of each subject

% Initiate an empty array to store average REM fragmentation index of each subject
RF = [];

% Loop through each subject data
for i = 1:size(data,1)
     M = data{i,1};% Extract one subject data
     % Initiate an empty array to store REM sleep fragmentation index for each subject
     rf = [];

     % Loop through each night data
     for k = 1:size(M,2)
         N = M(:,k);% Extract one night data
         N(isnan(N)) = [];

         REM = sum(N == 4)*0.5;% Get total REM sleep time
         REM = REM/60; % Convert min to hour
         if REM == 0
             rf{k,1} = NaN;
         else
             r = count_occurrence_rf(N);% Count of REM interruption by Wake
             rf{k,1} = r/REM;% Calculate frequency
         end
     end
     RF{i,1} = mean(cell2mat(rf),1,'omitmissing');
end
end




function r = count_occurrence_rf(N)

prestage = NaN; % sleep stage of the previous epoch
r = 0; % to-Wake transition

% Count transition from REM to Wake
for i = 1:size(N,1)
    stage = N(i,1);
    if stage == 0
        if prestage == 4
            r = r+1; 
        end
    end              
    prestage = stage;
end
end

function NRF = NREM_fragmentation(data)
% Purpose: Calculate NREM sleep fragmentation index
% NREM sleep fragmentation: frequency of transition from NREM to Wake during REM sleep
% data: sleep stage data starting and ending with sleep stage
% NRF: average NREM fragmentation index of each subject

% Initiate an empty array to store average NREM fragmentation index of each subject
NRF = [];

% Loop through each subject data
for i = 1:size(data,1)
     M = data{i,1};% Extract one subject data
     % Initiate an empty array to store NREM sleep fragmentation index for each subject
     nrf = [];

     % Loop through each night data
     for k = 1:size(M,2)
         N = M(:,k);% Extract one night data
         N(isnan(N)) = [];

         NREM = sum(ismember(N, [1 2 3]))*0.5;% Get total NREM sleep time
         NREM = NREM/60; % Convert min to hour
         if NREM == 0
             nrf{k,1} = NaN;
         else
             nr = count_occurrence_nrf(N);% Count of NREM interruption by Wake
             nrf{k,1} = nr/NREM;% Calculate frequency
         end
     end
     NRF{i,1} = mean(cell2mat(nrf),1,'omitmissing');
end
end




function nr = count_occurrence_nrf(N)

prestage = NaN; % sleep stage of the previous epoch
nr = 0; % to-Wake transition

% Count transition from NREM to Wake
for i = 1:size(N,1)
    stage = N(i,1);
    if stage == 0
        if ismember(prestage, [1 2 3])
            nr = nr+1; 
        end
    end              
    prestage = stage;
end
end