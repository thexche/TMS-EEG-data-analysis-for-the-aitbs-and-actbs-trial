%% HC DATA

clear; close all;

%% define paremeters    

inPath = '/Volumes/Seagate4T/HUANGMANLI/EEGDATA/HC_rightbrain/EEG2FT/';
outPath = '/Volumes/Seagate4T/HUANGMANLI/EEGDATA/HC_rightbrain/EEG2FT/';

cd(inPath)
dirList = dir('*ft.mat' );
files = {dirList.name};


%% HC-right brain

for i=1:numel(files)
    
    % load data
    load(files{i}); %
    name=files{i};
    name(strfind(name, '.mat'):end) = [];
    id_HC{i,1} = ['id_' name];
    ALL_id_HC.(id_HC{i,1}) = ftData;
    clear name ftData

end

% Perform grand average
cfg=[];
cfg.keepindividual = 'yes';

%IMPOTANT! Check that number of data is equal to number of participants
grandAverage = ft_timelockgrandaverage(cfg,...
        ALL_id_HC.(id_HC{1,1}),...
        ALL_id_HC.(id_HC{2,1}),...
        ALL_id_HC.(id_HC{3,1}),...        
        ALL_id_HC.(id_HC{4,1}),...    
        ALL_id_HC.(id_HC{5,1}),...    
        ALL_id_HC.(id_HC{6,1}),...    
        ALL_id_HC.(id_HC{7,1}),...    
        ALL_id_HC.(id_HC{8,1}),...    
        ALL_id_HC.(id_HC{9,1}),...    
        ALL_id_HC.(id_HC{10,1}),...
        ALL_id_HC.(id_HC{11,1}),...
        ALL_id_HC.(id_HC{12,1}),...
        ALL_id_HC.(id_HC{13,1}),...        
        ALL_id_HC.(id_HC{14,1}),...    
        ALL_id_HC.(id_HC{15,1}),...    
        ALL_id_HC.(id_HC{16,1}),...    
        ALL_id_HC.(id_HC{17,1}),...    
        ALL_id_HC.(id_HC{18,1}),...    
        ALL_id_HC.(id_HC{19,1}),...  
        ALL_id_HC.(id_HC{20,1})); 
% Checks that the number of participants is correct
if numel(files) ~= size(grandAverage.individual,1)
    error('Number of participants in grandAverage does not match number of participants in ID. Data not saved');
end
    

% 
cd(outPath)
save('GA_HC_right', 'grandAverage'); %

%% extract data for stats
singlechandat_hc_right=squeeze(mean(GA_HC_right.individual(:,[put your channel numbers here],:),2)); 

hc_right_n100=mean(singlechandat_hc_right(:,1080:1140),2);

