% This script conducts ICA for all participants in the "subjlist.txt" file

%% Clear memory and the command window
clear;
clc;

%% Load eeglab
[ALLEEG, EEG, CURRENTSET, ALLCOM] = eeglab;

%% Set up variables holding key values 
prompt   = {'Enter StudyID:',...
            'Enter TaskID (leave blank if none):',...
            'Enter name of subject list file:',...
            'Enter the part of the file name that comes after the subject and task IDs, including the underscores (leave blank if none). :'};
dlgtitle =  'Input';
dims     = [1 70];
definput = {'MSC','','msc_subjlist.txt','_FLT_RSP_REF_ELS_BIN_CLN'};
my_input   = inputdlg(prompt,dlgtitle,dims,definput);

DIR            = pwd;
studyID        = my_input{1};
taskID         = my_input{2};
subj_list      = importdata(my_input{3});
f_string       = my_input{4};
nsubj          = length(subj_list);

%% Open log file for writing component removal summary
log_fname = fullfile(DIR, [studyID '_ICA_components_removed.txt']);
log_fid   = fopen(log_fname, 'w');
fprintf(log_fid, 'ICA Component Removal Log\n');
fprintf(log_fid, 'Study: %s\n', studyID);
fprintf(log_fid, 'Date: %s\n\n', datestr(now));
fprintf(log_fid, '%-20s %-15s %-15s %-15s\n', 'SubjectID', 'TotalComps', 'RemovedComps', 'RemainingComps');
fprintf(log_fid, '%s\n', repmat('-', 1, 70));

%% Loop through subjects
for subject = 1:nsubj
    subjID = subj_list{subject};
    fprintf('\n******\nProcessing subject %s\n******\n\n', subjID);
    
    subject_DIR = [DIR filesep subjID];
    
    if isempty(taskID)
        fname = [subjID f_string];
    else
        fname = [subjID '_' taskID f_string];
    end
    
    fname_set = [fname '.set'];
    fname_fdt = [fname '.fdt'];

    if (exist([subject_DIR filesep fname_set], 'file') <= 0 || ...
            exist([subject_DIR filesep fname_fdt], 'file') <= 0)
        fprintf('\n *** WARNING: %s does not exist *** \n', fname);
        fprintf('\n *** Skip all processing for this subject *** \n\n');
        fprintf(log_fid, '%-20s *** FILE NOT FOUND - SKIPPED ***\n', subjID);
    else
        %% Load .set file
        fprintf('\n\n\n**** %s: Loading set file ****\n\n\n', fname_set);
        EEG = pop_loadset(fname_set, subject_DIR);
        EEG.setname = fname;
        EEG.datfile = fname_fdt;
        [ALLEEG, EEG, CURRENTSET] = pop_newset(ALLEEG, EEG, CURRENTSET, ...
                                                'setname', EEG.setname, ...
                                                'save', [subject_DIR filesep EEG.setname '.set'], ...
                                                'gui', 'off');
        eeglab redraw;

        %% Run ICA
        fprintf('\n\n\n**** %s: Running ICA ****\n\n\n', fname_set);
        EEG = pop_runica(EEG, 'icatype', 'runica', 'extended', 1, 'rndreset', 'yes', 'interrupt', 'on');
        EEG = pop_iclabel(EEG, 'default');
        EEG = pop_icflag(EEG, [NaN NaN; 0.9 1; 0.9 1; NaN NaN; 0.9 1; NaN NaN; NaN NaN]);

        %% Count components before removal and log
        total_comps   = size(EEG.icaweights, 1);
        removed_comps = sum(EEG.reject.gcompreject);
        remaining_comps = total_comps - removed_comps;

        fprintf('\n**** %s: Removing %d of %d ICA components ****\n', subjID, removed_comps, total_comps);
        fprintf(log_fid, '%-20s %-15d %-15d %-15d\n', subjID, total_comps, removed_comps, remaining_comps);

        %% Remove flagged components and save
        EEG = pop_subcomp(EEG, [], 0);
        EEG.setname = [fname '_ICA'];
        [ALLEEG, EEG, CURRENTSET] = pop_newset(ALLEEG, EEG, CURRENTSET, ...
                                                'setname', EEG.setname, ...
                                                'save', [subject_DIR filesep EEG.setname '.set'], ...
                                                'gui', 'off');
        eeglab redraw;
    end
end

%% Close log file
fprintf(log_fid, '%s\n', repmat('-', 1, 70));
fprintf(log_fid, '\nProcessing complete.\n');
fclose(log_fid);
fprintf('\n\n**** Component removal log saved to: %s ****\n\n', log_fname);

%% Close non-EEGLAB figures
figHandles = findall(0, 'Type', 'figure');
for i = 1:length(figHandles)
    figName = get(figHandles(i), 'Name');
    if ~contains(figName, 'EEGLAB')
        close(figHandles(i));
    end
end