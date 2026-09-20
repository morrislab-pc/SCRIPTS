%% =========================================================================
%  M21_create_ROI.m
%  Creates a new .erp file with a single ROI channel derived from the
%  mean of specified channels.  Output file has '_ROI' appended to the
%  input filename stem.
%
%  Channel operation expression is read from a plain text file,
%  one expression per line.  Blank lines and lines beginning with %
%  are ignored.
%
%  Usage: run from the directory containing the source .erp file
%         and the channel operations file.
% =========================================================================

clear; clc;
[~, ~, ~, ~] = eeglab;
ALLERP     = buildERPstruct([]);
CURRENTERP = 0;

prompt = { ...
    'Source .erp file (full filename):', ...
    'Channel operations file (plain text, one expression per line):'};
dlgtitle = 'Create ROI channel';
dims     = [1 80];
definput = { ...
    'M21_VSL2_GA1_insensitive.erp', ...
    'M21_ROI_operations.txt'};
my_input = inputdlg(prompt, dlgtitle, dims, definput);
if isempty(my_input), error('Cancelled by user.'); end

DIR         = pwd;
src_fname   = strtrim(my_input{1});
ops_fname   = strtrim(my_input{2});

%% Read and parse the channel operations file
ops_fpath = fullfile(DIR, ops_fname);
if ~isfile(ops_fpath)
    error('Channel operations file not found:\n  %s', ops_fpath);
end

fid = fopen(ops_fpath, 'r');
if fid == -1, error('Cannot open operations file:\n  %s', ops_fpath); end
raw_lines = {};
line = fgetl(fid);
while ischar(line)
    raw_lines{end+1} = strtrim(line); %#ok<AGROW>
    line = fgetl(fid);
end
fclose(fid);

% Strip blank lines and comments
chan_ops = raw_lines( ...
    ~cellfun(@isempty, raw_lines) & ...
    ~cellfun(@(x) strncmp(x, '%', 1), raw_lines) );

if isempty(chan_ops)
    error('No valid expressions found in:\n  %s', ops_fpath);
end

fprintf('Channel operations loaded from:  %s\n', ops_fpath);
for k = 1:numel(chan_ops)
    fprintf('  [%d]  %s\n', k, chan_ops{k});
end

%% Build file paths
src_fpath = fullfile(DIR, src_fname);
if ~isfile(src_fpath)
    error('Source file not found:\n  %s', src_fpath);
end

[~, stem, ext] = fileparts(src_fname);
out_fname = [stem '_ROI' ext];
out_fpath = fullfile(DIR, out_fname);

%% Load, operate, save
fprintf('\nLoading:  %s\n', src_fpath);
ERP = pop_loaderp('filename', src_fname, 'filepath', DIR);

fprintf('Applying %d channel operation(s)...\n', numel(chan_ops));
ERP = pop_erpchanoperator(ERP, chan_ops, ...
    'ErrorMsg',      'popup', ...
    'KeepLocations', 1, ...
    'Saveas',        'off');

fprintf('Saving:   %s\n', out_fpath);
ERP = pop_savemyerp(ERP, ...
    'erpname', out_fname, ...
    'filename', out_fname, ...
    'filepath', DIR, ...
    'warning',  'off');

fprintf('\nDone.  ROI file saved to:\n  %s\n', out_fpath);