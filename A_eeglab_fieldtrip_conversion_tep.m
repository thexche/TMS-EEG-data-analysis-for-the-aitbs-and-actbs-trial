clear;

% This script converts eeglab files in to field trip files.

% ##### SETTINGS #####


workDir = '/Volumes/Seagate4T/HUANGMANLI/EEGDATA/HC_rightbrain/step4/';
saveDir = '/Volumes/Seagate4T/HUANGMANLI/EEGDATA/HC_rightbrain/EEG2FT/';

cd(workDir)
dirList = dir('*step4.set' );
files = {dirList.name};

time = -1000:1:999;
fs = 1000;


%% ft_defaults;

for kk=1:numel(files)
   
 eeglab   
%LOAD DATA 
EEG = pop_loadset('filename', files{kk}, 'filepath',workDir);


name = files{kk};
name(strfind(files{kk}, 'step4.set'):end) = [];
filename = [name '_ft'];
%convert to fieldtrip
    ftData = eeglab2fieldtrip(EEG, 'timelockanalysis');
    ftData.dimord = 'chan_time';
    
    %save
    save([saveDir,filename],'ftData');
    
    fprintf('%s''s data converted from eeglab to fieldtrip\n', name)
    
    clear ftData

end


