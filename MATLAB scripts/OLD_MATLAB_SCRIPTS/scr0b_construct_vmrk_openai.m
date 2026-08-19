%% Reconstruct BrainVision markers from OpenSesame logs
% Assumptions:
% 1. Each subject has:
%       - a BrainVision .vmrk file
%       - an OpenSesame .csv file
% 2. Mk2 in the .vmrk corresponds to a known event from the first trial.
% 3. The matching OpenSesame time for that event is in the first row of the CSV.
% 4. Sampling rate is the same for all subjects.
%
% Joanna: adjust paths / filenames / options in the USER SETTINGS section.

clear; clc;

%% =========================
% USER SETTINGS
% ==========================
sampling_rate = 500;   % Hz

% Folder containing all subject subfolders or files
base_dir = '/path/to/data';

% Subject list file: one subject ID per line, e.g. 1003, 1004, 1005
subject_list_file = fullfile(base_dir, 'subject_list.txt');

% Output folder for reconstructed marker files
output_dir = fullfile(base_dir, 'reconstructed_vmrk');
if ~exist(output_dir, 'dir')
    mkdir(output_dir);
end

% Which OpenSesame timestamp(s) should be converted into EEG markers?
% Options:
%   'word'  -> use word_trig with time_word_trigger
%   'cond'  -> use cond_trig with time_cond_trigger
%   'both'  -> include both
mode = 'word';

% If true, preserve the original Mk1 and Mk2, then append reconstructed markers.
% If false, only Mk1 is preserved and everything else is rebuilt.
keep_original_mk2 = true;

% Optional: ignore empty or NaN trigger values
drop_missing_triggers = true;

%% =========================
% READ SUBJECT LIST
% ==========================
subj_ids = read_subject_list(subject_list_file);

summary = table('Size',[0 5], ...
    'VariableTypes', {'string','double','double','double','string'}, ...
    'VariableNames', {'subject','known_eeg_sample','known_os_ms','offset_ms','status'});

for s = 1:numel(subj_ids)
    subj = subj_ids{s};
    fprintf('\nProcessing subject %s\n', subj);

    try
        % -------------------------
        % Locate files
        % -------------------------
        [vmrk_file, csv_file] = find_subject_files(base_dir, subj);

        % -------------------------
        % Read vmrk and extract Mk2
        % -------------------------
        vmrk_lines = read_text_lines(vmrk_file);
        [mk2_desc, mk2_pos] = extract_mk2_info(vmrk_lines);

        % -------------------------
        % Read OpenSesame CSV
        % -------------------------
        T = readtable(csv_file, 'FileType', 'text');

        if isempty(T)
            error('CSV file is empty.');
        end

        % -------------------------
        % Determine known OpenSesame time for first-trial anchor
        % -------------------------
        % Here I assume Mk2 corresponds to the word trigger on the first row.
        % If instead Mk2 is the condition trigger, switch to time_cond_trigger.
        known_os_ms = T.time_word_trigger(1);

        if ismissing_scalar(known_os_ms) || isnan(known_os_ms)
            error('First-row time_word_trigger is missing.');
        end

        % -------------------------
        % Compute offset
        % -------------------------
        known_eeg_sample = mk2_pos;
        offset_ms = known_os_ms - (known_eeg_sample / sampling_rate * 1000);

        fprintf('  Mk2 desc: %s\n', mk2_desc);
        fprintf('  Known EEG sample: %d\n', known_eeg_sample);
        fprintf('  Known OpenSesame ms: %.3f\n', known_os_ms);
        fprintf('  Offset ms: %.3f\n', offset_ms);

        % -------------------------
        % Build reconstructed markers
        % -------------------------
        new_markers = build_reconstructed_markers(T, mode, offset_ms, sampling_rate, drop_missing_triggers);

        % Sort by sample position
        [~, ord] = sort([new_markers.pos]);
        new_markers = new_markers(ord);

        % -------------------------
        % Write new vmrk
        % -------------------------
        out_name = sprintf('S%s_reconstructed.vmrk', subj);
        out_file = fullfile(output_dir, out_name);

        write_reconstructed_vmrk(vmrk_lines, new_markers, out_file, keep_original_mk2);

        % -------------------------
        % Add to summary
        % -------------------------
        summary = [summary; {string(subj), known_eeg_sample, known_os_ms, offset_ms, "ok"}];

    catch ME
        warning('Subject %s failed: %s', subj, ME.message);
        summary = [summary; {string(subj), NaN, NaN, NaN, "failed: " + string(ME.message)}];
    end
end

% Save summary
summary_file = fullfile(output_dir, 'reconstruction_summary.csv');
writetable(summary, summary_file);

fprintf('\nDone.\nSummary written to:\n%s\n', summary_file);

%% =========================
% FUNCTIONS
% ==========================

function subj_ids = read_subject_list(fname)
    txt = fileread(fname);
    lines = regexp(txt, '\r\n|\r|\n', 'split');
    lines = strtrim(lines);
    lines = lines(~cellfun(@isempty, lines));
    subj_ids = lines;
end

function [vmrk_file, csv_file] = find_subject_files(base_dir, subj)
    % Adjust patterns if your naming differs
    vmrk_pattern1 = sprintf('*%s*.vmrk', subj);
    csv_pattern1  = sprintf('*%s*.csv', subj);

    vmrk_matches = dir(fullfile(base_dir, '**', vmrk_pattern1));
    csv_matches  = dir(fullfile(base_dir, '**', csv_pattern1));

    if isempty(vmrk_matches)
        error('No .vmrk file found for subject %s', subj);
    end
    if isempty(csv_matches)
        error('No .csv file found for subject %s', subj);
    end

    vmrk_file = fullfile(vmrk_matches(1).folder, vmrk_matches(1).name);
    csv_file  = fullfile(csv_matches(1).folder, csv_matches(1).name);
end

function lines = read_text_lines(fname)
    txt = fileread(fname);
    lines = regexp(txt, '\r\n|\r|\n', 'split')';
end

function [desc, pos] = extract_mk2_info(vmrk_lines)
    mk2_line = '';
    for i = 1:numel(vmrk_lines)
        line = strtrim(vmrk_lines{i});
        if startsWith(line, 'Mk2=')
            mk2_line = line;
            break;
        end
    end

    if isempty(mk2_line)
        error('Mk2 not found in vmrk file.');
    end

    % Example:
    % Mk2=Stimulus,S 18,18802,1,0
    tokens = regexp(mk2_line, '^Mk2=([^,]*),([^,]*),([^,]*),([^,]*),([^,]*)(,.*)?$', 'tokens', 'once');
    if isempty(tokens)
        error('Could not parse Mk2 line: %s', mk2_line);
    end

    desc = strtrim(tokens{2});
    pos  = str2double(tokens{3});

    if isnan(pos)
        error('Mk2 position is not numeric.');
    end
end

function tf = ismissing_scalar(x)
    try
        tf = ismissing(x);
    catch
        tf = false;
    end
end

function markers = build_reconstructed_markers(T, mode, offset_ms, sampling_rate, drop_missing_triggers)
    markers = struct('type', {}, 'desc', {}, 'pos', {}, 'size', {}, 'chan', {});

    switch lower(mode)
        case 'word'
            markers = append_marker_set(markers, T, 'word_trig', 'time_word_trigger', offset_ms, sampling_rate, drop_missing_triggers);

        case 'cond'
            markers = append_marker_set(markers, T, 'cond_trig', 'time_cond_trigger', offset_ms, sampling_rate, drop_missing_triggers);

        case 'both'
            markers = append_marker_set(markers, T, 'cond_trig', 'time_cond_trigger', offset_ms, sampling_rate, drop_missing_triggers);
            markers = append_marker_set(markers, T, 'word_trig', 'time_word_trigger', offset_ms, sampling_rate, drop_missing_triggers);

        otherwise
            error('Unknown mode: %s', mode);
    end
end

function markers = append_marker_set(markers, T, trig_col, time_col, offset_ms, sampling_rate, drop_missing_triggers)
    if ~ismember(trig_col, T.Properties.VariableNames)
        error('Column %s not found in CSV.', trig_col);
    end
    if ~ismember(time_col, T.Properties.VariableNames)
        error('Column %s not found in CSV.', time_col);
    end

    trig_vals = T.(trig_col);
    time_vals = T.(time_col);

    for i = 1:height(T)
        trig = trig_vals(i);
        t_ms = time_vals(i);

        if drop_missing_triggers
            if ismissing_scalar(trig) || ismissing_scalar(t_ms) || isnan(double(t_ms))
                continue;
            end
            if isnumeric(trig) && isnan(trig)
                continue;
            end
        end

        trig_num = double(trig);
        t_ms_num = double(t_ms);

        if isnan(trig_num) || isnan(t_ms_num)
            continue;
        end

        eeg_sample = round(((t_ms_num - offset_ms) / 1000) * sampling_rate);

        % BrainVision marker positions should not be < 1
        if eeg_sample < 1
            continue;
        end

        desc = format_brainvision_trigger(trig_num);

        m.type = 'Stimulus';
        m.desc = desc;
        m.pos  = eeg_sample;
        m.size = 1;
        m.chan = 0;

        markers(end+1) = m; %#ok<AGROW>
    end
end

function desc = format_brainvision_trigger(trig_num)
    % Match BrainVision style:
    % triggers < 100 often appear like "S 18"
    % triggers >= 100 often appear like "S221"
    if trig_num < 100
        desc = sprintf('S %2d', trig_num);
    else
        desc = sprintf('S%d', trig_num);
    end
end

function write_reconstructed_vmrk(original_lines, new_markers, out_file, keep_original_mk2)
    % Preserve header through [Marker Infos] comments.
    % Then rebuild marker list.

    % Find [Marker Infos]
    marker_info_idx = find(strcmp(strtrim(original_lines), '[Marker Infos]'), 1);
    if isempty(marker_info_idx)
        error('[Marker Infos] section not found.');
    end

    % Keep everything up to and including comment lines immediately after [Marker Infos]
    header_lines = original_lines(1:marker_info_idx);
    i = marker_info_idx + 1;
    while i <= numel(original_lines)
        line = original_lines{i};
        if startsWith(strtrim(line), ';') || isempty(strtrim(line))
            header_lines{end+1,1} = line; %#ok<AGROW>
            i = i + 1;
        else
            break;
        end
    end

    % Extract original Mk1 and optionally Mk2
    mk1_line = '';
    mk2_line = '';
    for j = 1:numel(original_lines)
        line = strtrim(original_lines{j});
        if startsWith(line, 'Mk1=')
            mk1_line = line;
        elseif startsWith(line, 'Mk2=')
            mk2_line = line;
        end
    end

    if isempty(mk1_line)
        error('Original Mk1 not found.');
    end
    if keep_original_mk2 && isempty(mk2_line)
        error('keep_original_mk2=true, but original Mk2 not found.');
    end

    out_lines = header_lines;
    out_lines{end+1,1} = mk1_line;

    next_mk = 2;
    if keep_original_mk2
        out_lines{end+1,1} = mk2_line;
        next_mk = 3;
    end

    for k = 1:numel(new_markers)
        m = new_markers(k);
        out_lines{end+1,1} = sprintf('Mk%d=%s,%s,%d,%d,%d', ...
            next_mk, m.type, m.desc, m.pos, m.size, m.chan);
        next_mk = next_mk + 1;
    end

    fid = fopen(out_file, 'w');
    if fid == -1
        error('Could not open output file for writing: %s', out_file);
    end

    cleaner = onCleanup(@() fclose(fid));

    for i = 1:numel(out_lines)
        fprintf(fid, '%s\n', out_lines{i});
    end
end