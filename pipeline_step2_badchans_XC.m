%%  Manually check bad channels and epochs


% check bad channels
EEG = pop_select(EEG,'nochannel',{'p3'}); % list the bad channels
eeglab redraw




% <<<<<<<<<<<<<<<< then manually check bad epochs >>>>>>>>>>>>>>>>>>>>>>>>



% when you finish these two steps, save the data, step2. 