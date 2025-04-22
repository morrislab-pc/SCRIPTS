participant = ''
study_name = ''
path = ''
interpolated = FALSE %change to true if the participant requried channel interpolation

if interpolated
	filename = strcat(study_name, participant, '_filt_rs_reref_elist_interpolated_binned_epoched')
else
	filename = strcat(study_name, participant, '_filt_rs_reref_elist_binned_epoched')

EEG = pop_loadset('filename',strcat(filename, '.set'),'filepath',path)

%moving window peak to peak
EEG  = pop_artmwppth( EEG , 'Channel', [28], 'Flag',  1, 'Threshold',  60, 'Twindow', [ -200 800], 'Windowsize',  200, 'Windowstep',  100 ); 

%simple voltage treshold
EEG  = pop_artextval( EEG , 'Channel',  1:30, 'Flag',  1, 'Threshold', [ -75 75], 'Twindow', [ -200 800] );

pop_eegplot( EEG, 1, 1, 1);

EEG = pop_summary_AR_eeg_detection(EEG, strcat(path, '/', 'ARsummary_', study_name, participant, '.txt')));

new_filename =  strcat(filename, '_AR')
EEG = pop_editset(EEG, 'setname', new_filename);
EEG = pop_saveset( EEG, 'filename',new_filename,'filepath',path)