   %% Clear memory and the command window
    clear;
    clc;
    
     %% Load eeglab
    [ALLEEG, EEG, CURRENTSET, ALLCOM] = eeglab;

 
    %% Initialize the ALLERP structure and CURRENTERP
    ALLERP     = buildERPstruct([]);
    CURRENTERP = 0;


	% If filenames and foldernames are not the same, you will need to have two
	% separate lists, one for filenames and another for folder names
	% and will have to modify the script accordingly
 
    %% This defines the set of subjects, the bdf file, the rereference file and the 
    %  Path to the parent folder, which contains the data folders for all subjects
    subject_list = importdata('/Users/jmorris6/OneDrive - Providence College/PC_HPLAB/PROJECTS/MORPH15/dat/erp/erp_files/erpfiles_202108_afxfrq/m15_erpfiles.txt');
    nsubj        = length(subject_list); % number of subjects
    home_path    = '/Users/jmorris6/OneDrive - Providence College/PC_HPLAB/PROJECTS/MORPH15/dat/erp/erp_files/erpfiles_202108_afxfrq/m15_erpfiles.txt'
    
    filename_foldername_different = 0

    if (file_folder_different)
    	subject_list2 = importdata('put path and filename for folderlist here');
    end

    %% Loop through all subjects
    for s=1:nsubj

        fprintf('\n******\nProcessing subject %s\n******\n\n', subject_list{s});
        
        %% Initial filename 
        
        sname                 = subject_list{s};
        data_path            = [home_path sname '\'];  %% Path to the folder containing the current subject's data
        fname_with_path      = [data_path sname '.erp'];

        
        
         %% Check to make sure the dataset file exists
        if exist(fname_with_path, 'file')<=0;
                fprintf('\n *** WARNING: %s does not exist *** \n', sname);
                fprintf('\n *** Skip all processing for this subject *** \n\n');
        else 
 

            %% Load Data
            % Load erp file
            
            ERP = pop_loaderp( 'filename', [sname '.erp'], 'filepath', data_path );
             CURRENTERP         = CURRENTERP + 1;
             ALLERP(CURRENTERP) = ERP;
             eeglab redraw;
		end
	end

    %% Grand Average
    % Make a grand average. The final ERP from each subject was saved in
    % ALLERP, and we have nsubj subjects, so the indices of the ERPs to be averaged
    % together are 1:nsubj
    % We'll also create a filtered version and save it

    ERP = pop_gaverager( ALLERP         , ...
                        'Erpsets'       , [ 1:nsubj], ...
                        'ExcludeNullBin', 'on', ...
                        'SEM'           , 'on' ); %'Criterion', 100 is left over from a previous version

    ERP.erpname        = ga_file;  % name for erpset menu
    ERP                = pop_savemyerp(ERP, 'filename', [ERP.erpname '.erp'], 'filepath', home_path, 'warning', 'off');

    CURRENTERP         = CURRENTERP + 1;
    ALLERP(CURRENTERP) = ERP;
    eeglab redraw;
    
%% Filter at 15 Hz

    ERP                = pop_filterp( ERP, 1:33 , ...
                                     'Cutoff' , 15       , ...
                                     'Design' , 'butter' , ...
                                     'Filter' , 'lowpass', ...
                                     'Order'  , 2        );
    ERP.erpname        = [ERP.erpname '_15Hz'];  % name for erpset menu
    ERP                = pop_savemyerp(ERP, 'filename', [ERP.erpname '.erp'], 'filepath', home_path, 'warning', 'off');
    CURRENTERP         = CURRENTERP + 1;
    ALLERP(CURRENTERP) = ERP;
    eeglab redraw;

    fprintf('\n\n\n**** FINISHED ****\n\n\n');  