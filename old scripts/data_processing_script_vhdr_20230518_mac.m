   %% Clear memory and the command window
    clear;
    clc;
    
     %% Load eeglab
    [ALLEEG, EEG, CURRENTSET, ALLCOM] = eeglab;



    %% This defines the set of subjects, the bdf file, the rereference file and the 
    %  path to the parent folder, which contains the data folders for all subjects
    subject_list = importdata('/Volumes/GoogleDrive/My\ Drive/MANUSCRIPTS/Metph1/Data/stm_filenames.txt', '\n');
    nsubj        = length(subject_list); % number of subjects
    bdf_file     = '/Volumes/GoogleDrive/My\ Drive/MANUSCRIPTS/Metph1/Data/storm_bdf_lmer.txt';
    home_path    = '/Volumes/GoogleDrive/My\ Drive/MANUSCRIPTS/Metph1/Data/';
    reref_file   = '/Volumes/GoogleDrive/My\ Drive/MANUSCRIPTS/Metph1/Data/reref_eq_brainvision.txt';


    %% Set the make_diff_wave variable to 1 to make an erp file with difference waves
    % Set to 0 to save only the initial and final dataset and ERPset for each subject
    make_diff_wave  = 0;
    if (make_diff_wave) 
        diffeq_file  = 'm15_diffeq.txt';
    end
    
    %% Loop through all subjects
    for s=1:nsubj

        fprintf('\n******\nProcessing subject %s\n******\n\n', subject_list{s});
        %% subject name
        sname = subject_list{s}
        
        %% Path to the folder containing the current subject's data
        data_path  = [home_path sname '/'];

       
        %% Initial filename = path plus Subject# plus _EEG.set
        fname1      = [data_path sname '.vhdr'];
        fname2      = [data_path sname '.vmrk'];
        fname3      = [data_path sname '.eeg'];
        
        
         %% Check to make sure the dataset file exists
        if (exist(fname1, 'file')<=0|| exist(fname2, 'file')<=0 || exist(fname3,'file') <=0);
                fprintf('\n *** WARNING: %s does not exist *** \n', sname);
                fprintf('\n *** Skip all processing for this subject *** \n\n');
        else 
 

            %% Load Data
            % Load cnt file
            %
            fprintf('\n\n\n**** %s: Loading vhdr file ****\n\n\n', subject_list{s});
            EEG = pop_loadbv(data_path, [sname '.vhdr']);
            EEG.setname = sname;
            [ALLEEG, EEG, CURRENTSET] = pop_newset(ALLEEG, EEG, CURRENTSET,...
                                                 'setname',EEG.setname,...
                                                 'save', [data_path EEG.setname '.set'],...
                                                 'gui','off');
            eeglab redraw;
            
            
            %% Band-pass filter data
           
           % GUI: 02-Jul-2
             EEG  = pop_basicfilter( EEG,  1:32 ,...
                                    'Boundary', 'boundary', ...
                                    'Cutoff', [ 0.1 30],...
                                    'Design', 'butter',...
                                    'Filter', 'bandpass',...
                                    'Order',  4,...
                                    'RemoveDC', 'on' ); 
            EEG.setname = [sname '_flt'];
             [ALLEEG, EEG, CURRENTSET] = pop_newset(ALLEEG, EEG, CURRENTSET,...
                                                 'setname',EEG.setname,...
                                                 'save', [data_path EEG.setname '.set'],...
                                                 'gui','off');
            eeglab redraw;
            
            %% Downsample the data
            EEG = pop_resample( EEG, 200);
            EEG.setname = [EEG.setname '_rs'];
             [ALLEEG, EEG, CURRENTSET] = pop_newset(ALLEEG, EEG, CURRENTSET,...
                                                 'setname',EEG.setname,...
                                                 'save', [data_path EEG.setname '.set'],...
                                                 'gui','off');
            eeglab redraw;




            %% Eventlist
            % Create EVENTLIST and save (pop_editeventlist adds _elist suffix)
            %
            fprintf('\n\n\n**** %s: Creating eventlist ****\n\n\n', subject_list{s});
            EEG = pop_creabasiceventlist( EEG , ...
                                         'AlphanumericCleaning', 'on'           , ...
                                         'BoundaryNumeric'     , { -99 }        , ...
                                         'BoundaryString'      , { 'boundary' } ,...
                                         'Eventlist', [data_path subject_list{s} '_el.txt']);
            EEG.setname = [EEG.setname '_el']; % name for the dataset menu

            [ALLEEG, EEG, CURRENTSET] = pop_newset(ALLEEG, EEG, CURRENTSET,...
                                                 'setname',EEG.setname,...
                                                 'save', [data_path EEG.setname '.set'],...
                                                 'gui','off');
            eeglab redraw;




            %% Re-reference
            % Use Channel operations to insert a bipolar EOG channel
            % and re-reference to the average of the earlobes
            % Equations are stored in 'reref_eq_brainvision.txt', which
            % is located in the 'SCRIPTS' directory on patterson
            % Save output with _ref suffix.
            %

            EEG         = pop_eegchanoperator(EEG, reref_file);
            EEG.setname = [EEG.setname '_ref'];
            
           [ALLEEG, EEG, CURRENTSET] = pop_newset(ALLEEG, EEG, CURRENTSET,...
                                                 'setname',EEG.setname,...
                                                 'save', [data_path EEG.setname '.set'],...
                                                 'gui','off');
            eeglab redraw;
            
            
            %% Channel Locations
            % Add the channel locations
            % We're assuming the file 'standard-10-5-cap385.elp' is somewhere
            % in the path.  This can be copied from
            % plugins/dipfit2.2/standard_BESA/ inside the eeglab
            % folder.
            %
            fprintf('\n\n\n**** %s: Adding channel location info ****\n\n\n', subject_list{s});
            EEG = pop_chanedit(EEG, 'lookup','standard-10-5-cap385.elp');
            EEG.setname = [EEG.setname '_chn']; % name for the dataset menu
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
            fprintf('\n\n\n**** %s: Running BinLister ****\n\n\n', subject_list{s});       

            EEG         = pop_binlister( EEG , ...
                                       'BDF'    , [home_path bdf_file], ...
                                       'ExportEL',[data_path sname '_el_2.txt'],...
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
            fprintf('\n\n\n**** %s: Bin-based epoching ****\n\n\n', subject_list{s});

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
            fprintf('\n\n\n**** %s: Artifact detection (moving window peak-to-peak and step function) ****\n\n\n', subject_list{s});              

            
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
                               'Channel'   ,  1:27        , ... 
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
            
            EEG  = pop_summary_AR_eeg_detection(EEG, [data_path subject_list{s} '_AR_summary.txt']); 
            eeglab redraw;
            
             %% Report percentage of rejected trials (collapsed across all bins)
            artifact_proportion = getardetection(EEG);
            fprintf('%s: Percentage of rejected trials was %1.2f\n', subject_list{s}, artifact_proportion);
            
             %% Average
            % Only good trials.  Include standard deviation.  Save to disk.
            %
            fprintf('\n\n\n**** %s: Averaging ****\n\n\n', subject_list{s});              

            ERP         = pop_averager( EEG, ...
                                       'Criterion'      , 'good', ...
                                       'ExcludeBoundary', 'on', ...
                                       'SEM'            , 'on');
            ERP.erpname = sname;  % name for erpset menu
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
