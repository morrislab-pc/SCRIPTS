function reconstruct_vmrk()
% RECONSTRUCT_VMRK  Rebuild BrainVision .vmrk marker files from OpenSesame logs.
%
% OVERVIEW
% --------
% Uses TWO anchor points to apply a linear clock-drift correction between
% the OpenSesame PC clock and the BrainVision hardware clock:
%
%   Anchor 1 (start) – Mk2 in the existing .vmrk file (first trial word
%                       trigger), matched to time_word_trigger row 1 in CSV.
%
%   Anchor 2 (end)   – last marker in the existing .vmrk file, matched to
%                       time_response_trigger of the last trial in the CSV.
%
% A linear mapping   eeg_sample = A * os_time_ms + B   is fitted through
% both anchors and applied to every event timestamp, eliminating the ~40 ms
% cumulative drift that builds up over a ~30-minute session.
%
% MARKERS WRITTEN PER TRIAL (in chronological order)
%   1. Condition trigger  – "cond_trig"       at "time_cond_trigger"
%   2. Word trigger       – "word_trig"        at "time_word_trigger"
%   3. Response trigger   –  220 (correct)     at "time_response_trigger"
%                         or 221 (incorrect / no response)
%
% FILE NAMING
%   Subject dirs : <working_dir>/S<XXXX>/
%   CSV log      : S<XXXX>/subject-<XXXX>.csv
%   VMRK file    : S<XXXX>/<prefix>_S<XXXX>.vmrk
%
% BACKUP
%   The live .vmrk is backed up to <basename>_ORIGINAL.vmrk on the first
%   run only.  Both anchors are read from the live file BEFORE it is
%   overwritten, so re-running the script is always safe.
%
% REQUIREMENTS: MATLAB R2016b or later.

    % ------------------------------------------------------------------ %
    %  CONFIGURATION                                                       %
    % ------------------------------------------------------------------ %
    SAMPLING_INTERVAL_MS = 2;   % 500 Hz → 1 sample = 2000 µs = 2 ms

    % ------------------------------------------------------------------ %
    %  DISCOVER SUBJECT DIRECTORIES  (regex works on macOS + Windows)     %
    % ------------------------------------------------------------------ %
    raw       = dir('S*');
    subj_dirs = raw( [raw.isdir] & ...
                     ~cellfun('isempty', regexp({raw.name}, '^S\d{4}$', 'once')) );

    if isempty(subj_dirs)
        error(['No subject directories matching S#### found in the ' ...
               'current folder. Run from the parent directory that ' ...
               'contains S1003/, S1004/ etc.']);
    end

    fprintf('Found %d subject director%s.\n\n', ...
            numel(subj_dirs), ternary(numel(subj_dirs)==1,'y','ies'));

    % ------------------------------------------------------------------ %
    %  PROCESS EACH SUBJECT                                                %
    % ------------------------------------------------------------------ %
    for d = 1 : numel(subj_dirs)

        dir_name = subj_dirs(d).name;      % e.g. 'S1003'
        subj_num = dir_name(2:end);        % e.g. '1003'

        fprintf('=== Subject %s ===\n', subj_num);

        % ---- locate files ------------------------------------------- %
        csv_path  = fullfile(dir_name, sprintf('subject-%s.csv', subj_num));
        vmrk_glob = dir(fullfile(dir_name, sprintf('*S%s.vmrk', subj_num)));

        if ~isfile(csv_path)
            fprintf('  [SKIP] CSV not found: %s\n\n', csv_path);
            continue
        end
        if isempty(vmrk_glob)
            fprintf('  [SKIP] .vmrk not found in %s/\n\n', dir_name);
            continue
        end

        vmrk_path = fullfile(dir_name, vmrk_glob(1).name);
        [vmrk_dir, vmrk_base, ~] = fileparts(vmrk_path);

        % ---- decide which file to read anchors from ----------------- %
        %
        % CRITICAL: anchors must always come from the original hardware
        % file, never from a previously reconstructed one.
        %
        % If _ORIGINAL.vmrk exists, the live .vmrk has already been
        % reconstructed at least once – read BOTH anchors from the backup.
        % On a truly first run the backup does not yet exist, so read from
        % the live file (which still contains real hardware triggers).
        %
        backup_path  = fullfile(vmrk_dir, [vmrk_base '_ORIGINAL.vmrk']);
        anchor_source = vmrk_path;          % default: live file (first run)
        if isfile(backup_path)
            anchor_source = backup_path;    % use hardware original thereafter
            fprintf('  Reading anchors from ORIGINAL backup.\n');
        else
            fprintf('  No backup yet – reading anchors from live file (first run).\n');
        end

        [mk1_line, anchor1_sample, anchor1_val, anchor2_sample, data_file_field] = ...
            parse_vmrk(anchor_source);

        % mk1_line and data_file_field must come from the live file
        % (in case the basename changed), so re-read those fields only.
        if isfile(backup_path)
            [mk1_line, ~, ~, ~, data_file_field] = parse_vmrk(vmrk_path);
        end

        % Warn if the backup's DataFile field doesn't match this subject
        expected_tag = sprintf('S%s', subj_num);
        if ~contains(data_file_field, expected_tag) && isfile(backup_path)
            fprintf('  [WARNING] ORIGINAL backup DataFile="%s" does not mention %s.\n', ...
                    data_file_field, expected_tag);
            fprintf('            The backup may belong to a different subject.\n');
            fprintf('            Replace %s with the correct original file and rerun.\n', ...
                    [vmrk_base '_ORIGINAL.vmrk']);
        end

        if isnan(anchor1_sample)
            fprintf('  [SKIP] No word trigger found in %s\n\n', anchor_source);
            continue
        end
        fprintf('  Anchor 1 (first word trigger, value=%d) = sample %d\n', ...
                anchor1_val, anchor1_sample);
        if ~isnan(anchor2_sample)
            fprintf('  Anchor 2 (last marker)                 = sample %d\n', anchor2_sample);
        else
            fprintf('  Anchor 2 not found – will use single-anchor fallback.\n');
        end

        % ---- read & filter CSV --------------------------------------- %
        try
            T = readtable(csv_path,                   ...
                'Delimiter',          ',',            ...
                'TextType',           'string',       ...
                'TreatAsEmpty',       {'NA','None'},  ...
                'VariableNamingRule', 'preserve');
        catch ME
            fprintf('  [SKIP] Cannot read CSV: %s\n\n', ME.message);
            continue
        end

        % Keep only actual trial rows (time_word_trigger must be a number)
        T        = T(~isnan(T.time_word_trigger), :);
        n_trials = height(T);
        fprintf('  Trials = %d\n', n_trials);

        if n_trials == 0
            fprintf('  [SKIP] No valid trial rows after filtering.\n\n');
            continue
        end

        % ---- validate required columns ------------------------------ %
        required = {'cond_trig','time_cond_trigger', ...
                    'word_trig','time_word_trigger',  ...
                    'time_response_trigger',           ...
                    'response','cresp'};
        missing_cols = required(~ismember(required, T.Properties.VariableNames));
        if ~isempty(missing_cols)
            fprintf('  [SKIP] Missing CSV column(s): %s\n\n', ...
                    strjoin(missing_cols, ', '));
            continue
        end

        % ---- fit linear clock mapping: eeg_sample = A*os_ms + B ----- %
        %
        %  Anchor 1: Mk2 sample ↔ time_word_trigger of trial 1
        %  Anchor 2: last vmrk marker ↔ time_response_trigger of last trial
        %
        % ---- validate anchor1 against CSV ----------------------------- %
        % The first word trigger in the vmrk should match word_trig(1)
        % in the CSV. A mismatch means the wrong file was used as anchor.
        csv_word1 = double(T.word_trig(1));
        if ~isnan(anchor1_val) && anchor1_val ~= csv_word1
            fprintf(['  [WARNING] Anchor 1 trigger value (%d) does not match\n' ...
                     '            word_trig(1) in CSV (%d).\n' ...
                     '            The anchor source file may be wrong for this subject.\n' ...
                     '            Check the _ORIGINAL.vmrk backup and replace if needed.\n'], ...
                    anchor1_val, csv_word1);
        end

        anchor1_ms = double(T.time_word_trigger(1));
        anchor2_ms = double(T.time_response_trigger(end));

        if ~isnan(anchor2_sample) && ~isnan(anchor2_ms)
            % Two-point linear fit
            A = (anchor2_sample - anchor1_sample) / (anchor2_ms - anchor1_ms);
            B = anchor1_sample - A * anchor1_ms;

            % Report the corrected total drift for transparency
            naive_end = round(anchor2_ms / SAMPLING_INTERVAL_MS) + ...
                        (anchor1_sample - round(anchor1_ms / SAMPLING_INTERVAL_MS));
            drift_samples = double(anchor2_sample) - naive_end;
            fprintf('  Linear drift correction: %.1f ms over %.0f s session\n', ...
                    abs(drift_samples) * SAMPLING_INTERVAL_MS, ...
                    (anchor2_ms - anchor1_ms) / 1000);
        else
            % Single-anchor fallback: constant offset, no drift correction
            A = 1 / SAMPLING_INTERVAL_MS;
            B = anchor1_sample - A * anchor1_ms;
            fprintf('  Single-anchor fallback: offset = %+.0f samples\n', B);
        end

        % Verify anchor 1 maps exactly (should always be true)
        if round(A * anchor1_ms + B) ~= anchor1_sample
            fprintf('  [WARNING] Anchor 1 check failed.\n');
        end

        % ---- build marker list -------------------------------------- %
        n_mk    = n_trials * 3;
        mk_pos  = zeros(n_mk, 1, 'int64');
        mk_desc = cell(n_mk, 1);

        idx = 0;
        for t = 1 : n_trials

            % -- condition trigger ------------------------------------ %
            idx = idx + 1;
            mk_desc{idx} = format_trig(T.cond_trig(t));
            mk_pos(idx)  = linear_sample(T.time_cond_trigger(t),  A, B);

            % -- word trigger ---------------------------------------- %
            idx = idx + 1;
            mk_desc{idx} = format_trig(T.word_trig(t));
            mk_pos(idx)  = linear_sample(T.time_word_trigger(t),  A, B);

            % -- response trigger: 220 = correct, 221 = incorrect/none %
            idx = idx + 1;
            if strcmp(strtrim(T.response(t)), strtrim(T.cresp(t)))
                mk_desc{idx} = 'S220';
            else
                mk_desc{idx} = 'S221';
            end
            mk_pos(idx) = linear_sample(T.time_response_trigger(t), A, B);

        end

        % ---- sort by sample position -------------------------------- %
        [mk_pos_sorted, order] = sort(mk_pos);
        mk_desc_sorted = mk_desc(order);

        % ---- back up original .vmrk (first run only) ---------------- %
        if ~isfile(backup_path)
            copyfile(vmrk_path, backup_path);
            fprintf('  Backup  → %s\n', [vmrk_base '_ORIGINAL.vmrk']);
        else
            fprintf('  Backup already exists – not overwriting.\n');
        end

        % ---- write new .vmrk ---------------------------------------- %
        fid = fopen(vmrk_path, 'w');
        if fid == -1
            fprintf('  [ERROR] Cannot open %s for writing.\n\n', vmrk_path);
            continue
        end

        fprintf(fid, 'BrainVision Data Exchange Marker File Version 1.0\r\n');
        fprintf(fid, '\r\n');
        fprintf(fid, '[Common Infos]\r\n');
        fprintf(fid, 'Codepage=UTF-8\r\n');
        fprintf(fid, 'DataFile=%s\r\n', data_file_field);
        fprintf(fid, '\r\n');
        fprintf(fid, '[Marker Infos]\r\n');
        fprintf(fid, '; Each entry: Mk<Marker number>=<Type>,<Description>,<Position in data points>,\r\n');
        fprintf(fid, '; <Size in data points>, <Channel number (0 = marker is related to all channels)>\r\n');
        fprintf(fid, '; Fields are delimited by commas, some fields might be omitted (empty).\r\n');
        fprintf(fid, '; Commas in type or description text are coded as "\\1".\r\n');

        fprintf(fid, '%s\r\n', mk1_line);   % Mk1 New Segment – preserved verbatim

        for m = 1 : n_mk
            fprintf(fid, 'Mk%d=Stimulus,%s,%d,1,0\r\n', ...
                    m + 1, mk_desc_sorted{m}, mk_pos_sorted(m));
        end

        fclose(fid);
        fprintf('  Written %d markers  →  %s\n\n', n_mk, [vmrk_base '.vmrk']);

    end % subject loop

    fprintf('Done.\n');
end


% ======================================================================= %
%  LOCAL HELPERS                                                           %
% ======================================================================= %

function s = linear_sample(os_time_ms, A, B)
% Convert an OpenSesame timestamp (ms) to an EEG sample via linear mapping.
    s = int64(round(A * double(os_time_ms) + B));
end


function desc = format_trig(trig_num)
% Format a trigger number as a BrainVision description string.
% Examples:  18 → 'S 18'   6 → 'S  6'   221 → 'S221'
    desc = sprintf('S%3d', trig_num);
end


function [mk1_line, first_word_pos, first_word_val, last_pos, data_file] = ...
        parse_vmrk(vmrk_path)
% Parse a .vmrk file and return anchor information.
%
%   mk1_line       – text of the LAST New Segment line (preserved verbatim)
%   first_word_pos – sample position of the first non-response Stimulus marker
%                    (i.e. trigger value is not 220 or 221)
%   first_word_val – numeric trigger value of that marker (for CSV verification)
%   last_pos       – sample position of the last Stimulus marker of any kind
%   data_file      – DataFile= value from [Common Infos]
%
% This function deliberately does NOT rely on a fixed marker number (Mk2).
% It scans all markers so it handles:
%   - Files with multiple New Segment markers (first trigger is Mk3+)
%   - Files where Mk2 is a spurious S220/S221 before the first word trigger
%
% Returns NaN for positions that cannot be found.

    mk1_line       = 'Mk1=New Segment,,1,1,0';
    first_word_pos = NaN;
    first_word_val = NaN;
    last_pos       = NaN;
    data_file      = '';

    fid = fopen(vmrk_path, 'r');
    if fid == -1; return; end

    while ~feof(fid)
        raw = fgetl(fid);
        if ~ischar(raw); break; end
        line = strtrim(raw);

        if startsWith(line, 'DataFile=')
            data_file = strtrim(line(length('DataFile=')+1 : end));

        elseif contains(line, 'New Segment')
            % Capture every New Segment line so mk1_line ends up being
            % the LAST one (relevant when recording was restarted)
            mk1_line = line;
            % Re-number it as Mk1 so the output file is always valid
            eq = strfind(mk1_line, '=');
            if ~isempty(eq)
                mk1_line = ['Mk1' mk1_line(eq(1):end)];
            end

        elseif startsWith(line, 'Mk') && contains(line, 'Stimulus')
            [pos, trig_val] = extract_stimulus(line);
            if isnan(pos); continue; end

            % Track last Stimulus marker regardless of type
            last_pos = pos;

            % First non-response marker is the first word trigger
            if isnan(first_word_pos) && trig_val ~= 220 && trig_val ~= 221
                first_word_pos = pos;
                first_word_val = trig_val;
            end
        end
    end

    fclose(fid);
end


function [pos, trig_val] = extract_stimulus(mk_line)
% Extract position and numeric trigger value from a Stimulus Mk line.
% mk_line format: Mk<N>=Stimulus,S<val>,<pos>,1,0
    pos      = NaN;
    trig_val = NaN;
    eq = strfind(mk_line, '=');
    if isempty(eq); return; end
    parts = strsplit(mk_line(eq(1)+1 : end), ',');
    if numel(parts) < 3; return; end
    % parts{1} = 'Stimulus',  parts{2} = 'S 18' etc.,  parts{3} = position
    pos = str2double(strtrim(parts{3}));
    desc = strtrim(parts{2});           % e.g. 'S 18', 'S221', 'S  6'
    if numel(desc) >= 2 && upper(desc(1)) == 'S'
        trig_val = str2double(strtrim(desc(2:end)));
    end
end


function out = ternary(cond, a, b)
    if cond; out = a; else; out = b; end
end
