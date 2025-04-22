%changes event list if need be, assigns bins and extracts bin based epochs

participant = ''
study_name = ''
path = ''
bdf_path = ''
interpolated = FALSE %change to true if the participant requried channel interpolation

if interpolated
	filename = strcat(study_name, participant, '_filt_rs_reref_elist_interpolated')
else
	filename = strcat(study_name, participant, '_filt_rs_reref_elist')

EEG = pop_loadset('filename',strcat(filename, '.set','filepath',path)

%uncomment next section only if event lists need to be replaced
%{
eventlist_path = ''
eventlist_file = ''
EEG = pop_importeegeventlist( EEG, fullfile(eventlist_path, eventlist_file) , 'ReplaceEventList', 'on' );
%}

%Assign bins
EEG  = pop_binlister( EEG , 'BDF', bdf_path,...
    'ExportEL', fullfile(path, strcat(filename, '_binned.txt')), ...
    'SendEL2', 'EEG',...
    'Voutput', 'EEG' );

%Epoch
EEG = pop_epochbin( EEG , [-200.0  1000.0],  'pre');  %change parameters if you want to change the epoch window or the baseline correct

%save
new_filename =  strcat(filename, '_binned_epoched')
EEG = pop_editset(EEG, 'setname', new_filename);
EEG = pop_saveset( EEG, 'filename',new_filename,'filepath',path)





