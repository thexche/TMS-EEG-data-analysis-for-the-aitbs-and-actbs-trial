% ##### PIPELINE STEP 4 #####

clear; close all; clc;


% Data path
pathIn ='/Volumes/Seagate4T/HUANGMANLI/EEGDATA/HC_rightbrain/step3/';
pathOut = '/Volumes/Seagate4T/HUANGMANLI/EEGDATA/HC_rightbrain/step4/';

%dlist
cd(pathIn)
dirList= dir('*step3*set');
files={dirList.name};

%% 
    for idx = 1:numel(files)
        
 eeglab
    
cd(pathIn)
    % Load the data
   EEG = pop_loadset('filename',files{idx},'filepath',pathIn);
    name = files{idx};
    name(strfind(files{idx},'step3.set'):end)=[];


        % Remove the pulse artifact
        EEG = pop_tesa_removedata( EEG, [-5 25] ); 

        % Interpolate the missing data
        EEG = pop_tesa_interpdata( EEG, 'cubic', [-5 25] );  

% filter

EEG = tesa_filtbutter( EEG, 1, 100, 4, 'bandpass' );
EEG = tesa_filtbutter( EEG, 48, 52, 4, 'bandstop' );% 50 Hz


        % Remove pulse data
        EEG = pop_tesa_removedata( EEG, [-5 25] );
        
        % Run FastICA
        EEG = pop_tesa_fastica( EEG, 'approach', 'symm', 'g', 'tanh', 'stabilization', 'off' );
        
        % Remove blinks, lateral eye movements and muscle activity based on
        % heuristics
        EEG = pop_tesa_compselect( EEG,'compCheck','off','remove','on','saveWeights','off','figSize','medium','plotTimeX',[-200 499],'plotFreqX',[1 100],'freqScale','log','tmsMuscle','off','tmsMuscleThresh',6,'tmsMuscleWin',[11 30],'tmsMuscleFeedback','off','blink','on','blinkThresh',2.5,'blinkElecs',{'Fp1','Fp2'},'blinkFeedback','off','move','on','moveThresh',2,'moveElecs',{'F7','F8'},'moveFeedback','off','muscle','on','muscleThresh',-0.31,'muscleFreqIn',[7 70],'muscleFreqEx',[48 52],'muscleFeedback','off','elecNoise','on','elecNoiseThresh',4,'elecNoiseFeedback','off' );
                
        
        
        % Interpolate the missing data
        EEG = pop_tesa_interpdata( EEG, 'cubic', [-5 25] );  

    % Interpolate missing electrodes
    EEG = pop_interp(EEG, EEG.allchan, 'spherical');

        % Rereference to average
    EEG = pop_reref( EEG, []);

    % Save the data
    EEG = pop_saveset( EEG, 'filename',[name,'step4.set'],'filepath',pathOut);

    end 


