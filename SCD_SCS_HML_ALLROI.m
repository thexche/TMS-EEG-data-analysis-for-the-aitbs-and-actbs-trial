
%% define parameters
clear, clc, close all

inpath='/Volumes/Seagate4T/HUANGMANLI/EEGDATA/HC_clean/step4/';
outpath='/Volumes/Seagate4T/HUANGMANLI/EEGDATA/SCS_HC/';


% list the files
cd(inpath)
dirList = dir('*_step4.set*' );
files = {dirList.name};
%% run the loop
% this loop computes binary matrix

for aa=1:numel(files)
% aa=1:numel(files)

cd(inpath)

        % load data from eeglab to fieldtrip
        filename=files{aa};
        cfg                 = [];
        cfg.dataset         = filename; 
        cfg.baselinewindow  = [];
        data = ft_preprocessing(cfg);
        data_clean=data;
filename(strfind(files{aa}, '_step4.set'):end) = [];
name=filename;

        %% define data and calculate covariance

        % define the post-stimulus data and calculate covariance
        cfg=[];
        cfg.toilim = [0.001 0.50];
        post = ft_redefinetrial(cfg, data_clean); 
        cfg=[];
        cfg.covariance = 'yes';
        cfg.covariancewindow = [0.001 0.50];
        cfg.keeptrials = 'no';
        AvgPostElec =ft_timelockanalysis(cfg,post);

       % define the full-range data and calculate covariance
        cfg=[];
        cfg.toilim = [-0.50 0.50];
        full = ft_redefinetrial(cfg, data_clean);

        cfg=[];
        cfg.covariance = 'yes';
        cfg.keeptrials = 'no';  % without trial info
        cfg.covariancewindow = [-0.50 0.50];
        AvgFullElec =ft_timelockanalysis(cfg, full); % timelock

        cfg.keeptrials = 'yes'; % with trial info
        AllFullElec =ft_timelockanalysis(cfg, full);

        %%  source analysis

        load('Files4source.mat'); % this file was generated, it relies on the number of chans of this study

        cfg               = [];
        cfg.method        = 'lcmv';
        cfg.elec          = elec;
        cfg.grid          = leadfield; % forward model
        cfg.headmodel     = vol;
        cfg.rawtrial      = 'no';
        cfg.lcmv.lambda        = '5%';%'0.00005%';
        cfg.lcmv.weightnorm    = 'nai';
        cfg.lcmv.projectnoise  = 'yes';
        cfg.lcmv.keepfilter    = 'yes';
        cfg.lcmv.fixedori      = 'yes';
        AvgFullSource          = ft_sourceanalysis(cfg,AvgFullElec); % compute sptial filter  
       
        commonfilter = cell2mat(AvgFullSource.avg.filter);
      
        cfg.lcmv.filter = AvgFullSource.avg.filter; %commonfilter;% important!!!
        
        AvgPostSource     = ft_sourceanalysis(cfg,AvgPostElec); % average post-tms
        AvgPostSource.cfg = rmfield(AvgPostSource.cfg, {'headmodel' 'callinfo'}); % this is removed because it takes up a lot of memory
        
                
        alldata=[];
        for i = 1:size(AllFullElec.trial,1)
            alldata(:,:,i) = commonfilter * squeeze(AllFullElec.trial(i,:,:));% voxel * time * trials
        end
        avgdata = mean(alldata,3); % remove the trial info
        
       
        
        clear AvgPostElec AvgFullSource     


       %% compute binary matrix
        
        pre_origin = avgdata(:,1:500);
        post_origin = avgdata(:,502:1001);

        % normalization for original dataset
        origin_mean = mean(pre_origin,2);
        origin_var = std(pre_origin,0,2);
        pre_norm = (pre_origin - origin_mean)./origin_var; % voxcel * time
        post_norm = (post_origin - origin_mean)./origin_var; % voxcel * time
        
        mergedata = [pre_origin,post_origin]; % put the data together
        c = size(mergedata,2); % number of time points

        max_p =[];thresh=[];
        % permutation
        for nt = 1:1000
            disp(['running perm set no.: ', num2str(nt)]);
            d=randperm(c);
            pre_perm = mergedata(:,d(1:c/2));
            post_perm = mergedata(:,d(c/2+1:c));
            perm_mean = mean(pre_perm,2);
            perm_var = std(pre_perm,0,2);
            perm_norm = (post_perm-perm_mean)./perm_var; % normalization for perm dataset
            max_p(nt,:)=max(abs(perm_norm),[],1);
        end
        
        Mask = zeros(size(post_origin,1),size(post_origin,2)); % voxcel * time
        for t = 1:size(post_origin,2) % time points
            temp = sort(max_p(:,t));
            thresh(t) = temp(950); % alpha = 0.05
            Mask(find(abs(post_norm(:,t)) > thresh(t)),t)=1;
        end

        close all;
        figure;plot(1:500,max(post_norm,[],1),1:500,max(pre_norm,[],1),1:500,thresh);
        cd(outpath)
        save([name '_PostSource'  '.mat'],'AvgPostSource','Mask','post_origin')

        clear filename

end

return














%% parameter setting for SCS/SCD
%% define parameters
clear, clc, close all
inpath='/Volumes/Seagate4T/HUANGMANLI/EEGDATA/HC_rightbrain/Postsource/';
outpath='/Volumes/Seagate4T/HUANGMANLI/EEGDATA/HC_rightbrain/SCDSCS/ALLROI';

cd(inpath)
dirList = dir('*PostSource.mat' );
files = {dirList.name};


aal   = ft_read_atlas('/Users/Xianwei/Documents/matlab_toolbox/AAL3/ROI_MNI_V7.nii');

aal.coordsys = 'mni';

load('/Users/Xianwei/Documents/matlab_toolbox/AAL3/ROI_MNI_V7_List.mat');% label name

aal = rmfield(aal,{'brick0label'});
for i=1:length(ROI)
    %aal.tissuelabel{ROI(i).ID} = ROI(i).Nom_L;
     aal.brick0label{i,1} = ROI(i).Nom_L;
end


%% GET distance FILE

for aa= 1:numel(files)

cd(inpath)

        % run the loop to get the PostSource data
        
load(files{aa})
name = files{aa};
name(strfind(files{aa}, 'PostSource.mat'):end) = [];


for roi_id=1:size(aal.brick0label,1)

cfg=[];
cfg.atlas = aal;
cfg.inputcoord = 'mni';
cfg.roi = aal.brick0label{roi_id,1};
roi_mask = ft_volumelookup(cfg,AvgPostSource);
roi_mask =logical(reshape(roi_mask,[18*23*18,1])); % be aware of the dimensions
roi_loc = AvgPostSource.pos(roi_mask,:);


target_loc = repmat([44,40,29],size(roi_loc,1),1); % you need to define the location for your stim site


distance = sqrt(sum((roi_loc-target_loc).^2,2));


cd(outpath)
save ([name cfg.roi '_distance_444029'],'distance','roi_mask')
clear distance roi_mask
end

end
%% calulate the outcomes
clear, clc, close all

inpath='/Volumes/Seagate4T/HUANGMANLI/EEGDATA/HC_rightbrain/SCDSCS/ALLROI';
outpath='/Volumes/Seagate4T/HUANGMANLI/EEGDATA/HC_rightbrain/SCDSCS/ALLROI';

% list the files
cd(inpath)
dirList = dir('*distance*' );
files = {dirList.name};

ROI_SCD=[];ROI_SCS=[];
k = 1;




% run the loop
      for ns = 1:length(files)

 
    load(files{ns}) % this is distance file
    name = files{ns};
    name(14:end) = [];


    load([name '_PostSource.mat' ]); % this is postsource dataset
  

        TimeCourse = abs(post_origin).* Mask;  % voxcel * time
        for t = 1:length(AvgPostSource.time)
            [ns, t]

            AvgPostSource.avg.pow(AvgPostSource.inside) = TimeCourse(:,t);            
            ROI_SCD(k,t) = nansum(AvgPostSource.avg.pow(roi_mask));
           

            AvgPostSource.avg.pow(AvgPostSource.inside) = Mask(:,t);
            ROI_SCS(k,t) = nansum(AvgPostSource.avg.pow(roi_mask).* distance);


        end
        k=k+1;
      end

      
      return
   cd(outpath)

save ALLROI_444029 ROI_SCD ROI_SCS

return

