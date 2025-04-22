  
%% Clear memory and the command window
% This script skips all data processing steps up until the step of assigning bins 
% This is needed for for m15 subjects 08-19 because some Ss lack eventlists
% which had to be imported (these are subjects with impel in the .set file name)
    clear;
    clc;
    
     %% Load eeglab
    [ALLEEG, EEG, CURRENTSET, ALLCOM] = eeglab;



    %% This defines the set of subjects, the bdf file, the rereference file and the 
    %  Path to the parent folder, which contains the data folders for all subjects
    snames  = importdata('Z:\PROJECTS\MPH_H\MORPH15\dat\erp\2018\FileList2.txt');
    fnames = importdata('Z:\PROJECTS\MPH_H\MORPH15\dat\erp\2018\FileList.txt');
    nsubj         = length(snames); % number of subjects
	bdf_file      = 'm15_bdf_lmer.txt';
    home_path     = 'Z:\PROJECTS\MPH_H\MORPH15\dat\erp\2018\';
    reref_file    = 'Z:\SCRIPTS\reref_eq_neuroscan.txt';
    
    %% Set the make_diff_wave variable to 1 to make and erp file with difference waves
    % Set to 0 to save only the initial and final dataset and ERPset for each subject
    make_diff_wave  = 1;
    if (make_diff_wave) 
    	diffeq_file  = 'm15_diffeq.txt';
    end
    
    
    %% Loop through all subjects
    for s=1:nsubj

        fprintf('\n******\nProcessing subject %s\n******\n\n', snames{s});
      
         %% Filename = path plus Subject# plus _EEG.set
         filename            = snames{s}
         foldername          = fnames{s}
         data_path           = [home_path fnames{s} '\'];
         filename_and_path   = [data_path snames{s} '.set'];
       
        
         %% Check to make sure the dataset file exists
        if exist(filename_and_path, 'file')<=0;
                fprintf('\n *** WARNING: %s does not exist *** \n', sname{s});
                fprintf('\n *** Skip all processing for this subject *** \n\n');
        else 
 

            %% Load Data
            % Load set file
            %
            fprintf('\n\n\n**** %s: Loading sets ****\n\n\n', snames{s});
            EEG = pop_loadset('filename',[ filename '.set'], 'filepath',data_path );
            EEG.setname = fnames{s};
            [ALLEEG, EEG, CURRENTSET] = pop_newset(ALLEEG, EEG, CURRENTSET,...
                                                 'setname',EEG.setname,...
                                                 'save', [data_path EEG.setname '.set'],...
                                                 'gui','off');
            eeglab redraw;
            
           

           
            %% Bin
            % Use Binlister to sort the bins and save with _bins suffix
            % We are assuming that 'binlister_demo_1.txt' is present in the
            % home folder.
            %
            fprintf('\n\n\n**** %s: Running BinLister ****\n\n\n', snames{s});       

            EEG         = pop_binlister( EEG , ...
                                       'BDF'    , [home_path bdf_file], ...
                                       'ExportEL',[data_path snames{s} '_el_2.txt'],...
                                       'IndexEL', 1     , ...
                                       'SendEL2', 'EEG&Text' , ...
                                       'UpdateEEG', 'on',...
                                       'Voutput', 'EEG' );

            EEG.setname = [EEG.setname '_bns'];
             [ALLEEG, EEG, CURRENTSET] = pop_newset(ALLEEG, EEG, CURRENTSET,...
                                                 'setname',EEG.setname,...
                                                 'save', [data_path EEG.setname '.set'],...
                                                 'gui','off');
            eeglab redraw;

            %% Epoch
            % Extracts bin-based epochs (200 ms pre-stim, 800 ms post-stim.
            % Baseline correction by pre-stim window)
            % Then save with _be suffix
            %
            fprintf('\n\n\n**** %s: Bin-based epoching ****\n\n\n', snames{s});

            EEG         = pop_epochbin( EEG , [-200.0  1000.0],  'pre');

            EEG.setname = [EEG.setname '_epc'];
            [ALLEEG, EEG, CURRENTSET] = pop_newset(ALLEEG, EEG, CURRENTSET,...
                                                 'setname',EEG.setname,...
                                                 'save', [data_path EEG.setname '.set'],...
                                                 'gui','off'); 
           % EEG = pop_saveset( EEG, 'filename',[EEG.setname '.set'],'filepath', data_path);
            eeglab redraw;

            %% Artifact detection
            % Then export eventlist just for review
            % Save the processed EEG to disk because the next step will be averaging
            fprintf('\n\n\n**** %s: Artifact detection (moving window peak-to-peak and step function) ****\n\n\n', snames{s});              

            
          %% Artifact detection - Rd. 1
            % Artifact Detection with Moving window peak to peak threshold
            % Step-like artifacts in the VEOG channel           
            % Mark flags 1 and 4 (you must always mark flag 1
            EEG  = pop_artmwppth( EEG ,...
                                 'Channel',  32, ...
                                 'Flag',  [1 3], ...
                                 'Threshold',  70,...
                                 'Twindow', [ 200 798],...
                                 'Windowsize',  200, ...
                                 'Windowstep', 50 );
                             
                             
      %% Artifact detection - Rd. 2
            % Drift-like artifacts in the  scalp channels
            % Threshold = 30 uV; Window width = 400 ms;
            % Window step = 10 ms; Flags to be activated = 1 & 3
            EEG = pop_artstep( EEG , ...
                               'Channel'   ,  1:30        , ... 
                               'Flag'      , [ 1 4]     , ...
                               'Threshold' ,  70        , ...
                               'Twindow'   , [ -200 798], ...
                               'Windowsize',  400       , ...
                               'Windowstep',  10        );

            EEG.setname = [EEG.setname '_ar'];
            [ALLEEG, EEG, CURRENTSET] = pop_newset(ALLEEG, EEG, CURRENTSET,...
                                                 'setname',EEG.setname,...
                                                 'save', [data_path EEG.setname '.set'],...
                                                 'gui','off'); 
            
            EEG  = pop_summary_AR_eeg_detection(EEG, [data_path snames{s} '_AR_summary.txt']); 
            eeglab redraw;
            
             %% Report percentage of rejected trials (collapsed across all bins)
            artifact_proportion = getardetection(EEG);
            fprintf('%s: Percentage of rejected trials was %1.2f\n', snames{s}, artifact_proportion);
            
             %% Average
            % Only good trials.  Include standard deviation.  Save to disk.
            %
            fprintf('\n\n\n**** %s: Averaging ****\n\n\n', snames{s});              

            ERP         = pop_averager( EEG, ...
                                       'Criterion'      , 'good', ...
                                       'ExcludeBoundary', 'on', ...
                                       'SEM'            , 'on');
            ERP.erpname = [snames{s}];  % name for erpset menu
            pop_savemyerp(ERP, 'erpname', ERP.erpname, 'filename', [ERP.erpname '.erp'], 'filepath', data_path, 'warning', 'off');

           %% Difference Wave
            % Now make the difference wave, directly specifying the
            % equation that modifies the existing ERPset

            if (make_diff_wave) 
            	ERP         = pop_binoperator( ERP, [home_path diffeq_file]);

            	ERP.erpname = [ERP.erpname '_diff'];  % name for erpset menu
           		pop_savemyerp(ERP, 'erpname', ERP.erpname, 'filename', [ERP.erpname '.erp'], 'filepath', data_path, 'warning', 'off');

            end


       

            % Save this final ERP in the ALLERP structure.  This is not
            % necessary unless you want to see the ERPs in the GUI or if you
            % want to access them with another function (e.g., pop_gaverager)


   
         end % end of the "if/else" statement that makes sure the file exists

    end % end of looping through all subjects
