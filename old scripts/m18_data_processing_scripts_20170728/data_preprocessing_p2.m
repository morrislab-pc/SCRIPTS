%This part interpolates the channels for every file

participant = ''
study_name = ''
path = ''
filename = strcat(study_name, participant, '_filt_rs_reref_elist.set')

EEG = pop_loadset('filename',file,'filepath',path)

pop_eegplot( EEG, 1, 1, 1);

%Uncomment this next section only if channel interpolation is required. And
%then run the file again

%{
replace_chans     = [];   %channel numbers that need to be interpolated                     
ignored_chans     = [31 32 33];   %so these channels are not included in the interpolation
EEG = erplab_selective_eeg_interp(EEG, replace_chans, ignored_chans);

pop_eegplot( EEG, 1, 1, 1);

new_filename =  strcat(study_name, participant, '_filt_rs_reref_elist_interpolated')
EEG = pop_editset(EEG, 'setname', new_filename);
EEG = pop_saveset( EEG, 'filename',new_filename,'filepath',path)

%}




