%% =========================================================================
%  scr9a_create_grand_average.m
%  Loads individual ERP files and computes a weighted grand average.
%
%  Output: <ga_name>.erp saved to the working directory.
% =========================================================================

clear; clc;
[ALLEEG, EEG, CURRENTSET, ALLCOM] = eeglab;
ALLERP     = buildERPstruct([]);
CURRENTERP = 0;

prompt = { ...
    'StudyID:', ...
    'TaskID (leave blank if none):', ...
    'Subject list file:', ...
    'ERP filename extension after subject/task IDs (leave blank if none):', ...
    'Grand average output name (no extension):'};
dlgtitle = 'Grand average parameters';
dims     = [1 72];
definput = {'M21', 'VSL2', 'm21_subjectlist1_all.txt', 'binop', 'M21_VSL2_GA1'};
my_input = inputdlg(prompt, dlgtitle, dims, definput);
if isempty(my_input), error('Cancelled by user.'); end

DIR      = pwd;
studyID  = strtrim(my_input{1});
taskID   = strtrim(my_input{2});
subj_list_fname = strtrim(my_input{3});
erp_ext  = strtrim(my_input{4});
ga_name  = strtrim(my_input{5});

%% Load subject list
if ~isfile(subj_list_fname)
    error('Subject list file "%s" not found.', subj_list_fname);
end
subj_list = strtrim(importdata(subj_list_fname));
if ischar(subj_list), subj_list = {subj_list}; end  % single-subject edge case
nsubj = numel(subj_list);
fprintf('Found %d subject(s) in list.\n', nsubj);

%% Build filename prefix/suffix fragments once
if ~isempty(taskID), task_pfx = ['_' taskID]; else, task_pfx = ''; end
if ~isempty(erp_ext), ext_sfx = ['_' erp_ext]; else, ext_sfx = ''; end

%% Load individual ERP files
missing = {};

for s = 1:nsubj
    subjID      = subj_list{s};
    subject_DIR = fullfile(DIR, 'DATA', subjID);
    fname       = [subjID task_pfx ext_sfx '.erp'];
    fpath       = fullfile(subject_DIR, fname);

    if ~isfile(fpath)
        fprintf(' *** WARNING: %s not found — skipping ***\n', fpath);
        missing{end+1} = subjID; %#ok<AGROW>
        continue
    end

    fprintf('Loading subject %s...\n', subjID);
    ERP            = pop_loaderp('filename', fname, 'filepath', subject_DIR);
    CURRENTERP     = CURRENTERP + 1;
    ALLERP(CURRENTERP) = ERP;
end

erplab redraw;

%% Report missing subjects
if ~isempty(missing)
    fprintf('\n*** Missing ERP files for %d subject(s): %s ***\n', ...
        numel(missing), strjoin(missing, ', '));
end

if CURRENTERP == 0
    error('No valid ERP files were loaded. Check file paths and naming.');
end

valid_erpsets = 1:CURRENTERP;
fprintf('\n%d of %d ERP file(s) loaded successfully.\n', CURRENTERP, nsubj);

%% Compute grand average
fprintf('\nComputing grand average...\n');
ERP = pop_gaverager(ALLERP, ...
    'Erpsets',  valid_erpsets, ...
    'Criterion', 100, ...
    'SEM',      'on', ...
    'Warning',  'on', ...
    'Weighted', 'on');

%% Save
ga_fname = [ga_name '.erp'];
ERP = pop_savemyerp(ERP, ...
    'erpname',  ga_name, ...
    'filename', ga_fname, ...
    'filepath', DIR, ...
    'Warning',  'on');

CURRENTERP         = CURRENTERP + 1;
ALLERP(CURRENTERP) = ERP;
erplab redraw;

fprintf('\nDone. Grand average saved to:\n  %s\n', fullfile(DIR, ga_fname));