% ##### PIPELINE STEP 1 #####

clear; close all; clc;

% File path where data is stored
pathIn ='/Volumes/Seagate4T/HUANGMANLI/EEGDATA/HC_rightbrain/RAW/';
pathOut = '/Volumes/Seagate4T/HUANGMANLI/EEGDATA/HC_rightbrain/RAW/step1/';

% caploc
caploc='/Users/chexianwei/Desktop/matlab_toolbox/eeglab2023.1/plugins/dipfit/standard_BESA/standard-10-5-cap385.elp';
% dlist
cd(pathIn)
dirList= dir('*RIGHT*cnt*');
files={dirList.name};
elec = 'Fz';
%% EEGLAB

for kk=1:numel(files)
    
    % open eeglab first
    eeglab
cd(pathIn)
    % load data, chose the right function to load your data
%EEG = pop_loadbv(pathIn,files{kk} );
% EEG = pop_fileio(files{kk});
 EEG = pop_loadcnt(pathIn,files{kk},'memmapfile', 'memmapfile_name.fdt');

[ALLEEG EEG CURRENTSET] = pop_newset(ALLEEG, EEG, 0,'gui','off'); 
%eeglab redraw
name = files{kk};
shortname=name(1:10); % this is to keep the first 2 letters of the name
shortname=['HCRB_'  shortname];
EEG = eeg_checkset( EEG );
EEG = pop_editset(EEG, 'setname', shortname);
[ALLEEG EEG] = eeg_store(ALLEEG, EEG, CURRENTSET);

% Load channel locations
EEG = pop_chanedit(EEG, 'lookup', caploc);
[ALLEEG EEG] = eeg_store(ALLEEG, EEG, CURRENTSET);
    
% Remove unused channels
    EEG = pop_select( EEG,'nochannel',{'M1','M2','EOG'});

% Save the original EEG locations for use in interpolation later
    EEG.allchan = EEG.chanlocs;




% find and remove the peak
 EEG = tesa_findpulsepeak( EEG, elec, 'dtrnd', 'poly', 'thrshtype','dynamic', 'wpeaks', 'gui', 'plots', 'off', 'tmsLabel', '1');

[EEG,nanspan] = tesa_artwidth(EEG,-5,25);% throw the peak noise , <40
[EEG,nanspan] = tesa_artcheck(EEG,nanspan,50);
[~,section]= tesa_artwindow(EEG,nanspan);

[EEG]= tesa_removeandinterpolate(EEG,nanspan,section,1,4,1, elec ,1); % should be plotting FZ (#6)
% close all

    % save data
    EEG = pop_saveset( EEG, 'filename',[shortname,'_step1.set'],'filepath',pathOut);

end
return
%%

eeglab redraw
%% epoch and Remove baseline
clear; close all; clc;

% File path where data is stored
pathIn ='/Volumes/Seagate4T/HUANGMANLI/EEGDATA/HC_rightbrain/step1/';
pathOut = '/Volumes/Seagate4T/HUANGMANLI/EEGDATA/HC_rightbrain/step1_ep/';
cd(pathIn)
dirList= dir('*set');
files={dirList.name};

% run the loop
for idx = 1:numel(files)
    
eeglab
cd(pathIn)
    % Load the data
    EEG = pop_loadset(files{idx});
    
    name = files{idx};
    name(strfind(files{idx},'.set'):end)=[];
    name = [name '_ep'];

% Epoch around TMS pulse
 EEG = pop_epoch( EEG, { '1' } , [-1  1], 'newname', 'ep', 'epochinfo', 'yes');  

    % Remove baseline
    EEG = pop_rmbase( EEG, [-500  -10]);

    % Save the data
    EEG = pop_saveset( EEG, 'filename',name,'filepath',pathOut);
    clear name 
end



%% filter-this is for a few noisy data, you can skip this
clear; close all; clc;

% File path where data is stored
pathIn ='/Volumes/Seagate4T/HUANGMANLI/EEGDATA/HC_rightbrain/step1_ep/';
pathOut = '/Volumes/Seagate4T/HUANGMANLI/EEGDATA/HC_rightbrain/step1_filter/';
cd(pathIn)
dirList= dir('*_ep.set');
files={dirList.name};

% run the loop
for idx = 1:numel(files)
    
eeglab
cd(pathIn)
    % Load the data
    EEG = pop_loadset(files{idx});
    
    name = files{idx};
    name(strfind(files{idx},'_ep.set'):end)=[];
    name = [name '_filter'];

EEG = tesa_filtbutter( EEG, 1, 100, 4, 'bandpass' );
EEG = tesa_filtbutter( EEG, 48, 52, 4, 'bandstop' );% 50 Hz
    
% Save the data
    EEG = pop_saveset( EEG, 'filename',name,'filepath',pathOut);
    clear name 

end

%% Remove, Interpolate, and Downsamples

clear; close all; clc;

% File path where data is stored
pathIn =  '/Volumes/Seagate4T/HUANGMANLI/EEGDATA/HC_rightbrain/step1_filter/';
pathOut = '/Volumes/Seagate4T/HUANGMANLI/EEGDATA/HC_rightbrain/step1_dsp/';
cd(pathIn)
dirList= dir('*_filter.set');
files={dirList.name};

% run the loop
for idx = 1:numel(files)
    
eeglab
cd(pathIn)
    % Load the data
    EEG = pop_loadset(files{idx});
    
    name = files{idx};
    name(strfind(files{idx},'_filter.set'):end)=[];
    name = [name '_dsp'];

        % Remove the pulse artifact
        EEG = pop_tesa_removedata( EEG, [-5 25] ); 

        % Interpolate the missing data
        EEG = pop_tesa_interpdata( EEG, 'cubic', [-5 25] );  

        % Downsample to 1000 Hz
        EEG = pop_resample( EEG, 1000);

% Save the data
    EEG = pop_saveset( EEG, 'filename',name,'filepath',pathOut);
    clear name 
end