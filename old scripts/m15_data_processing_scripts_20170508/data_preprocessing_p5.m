%compute averaged ERPS

participant = ''
study_name = ''
path = ''
interpolated = FALSE %change to true if the participant requried channel interpolation

if interpolated
	filename = strcat(study_name, participant, '_filt_rs_reref_elist_interpolated_binned_epoched_AR')
else
	filename = strcat(study_name, participant, '_filt_rs_reref_elist_binned_epoched_AR')

EEG = pop_loadset('filename',strcat(filename, '.set'),'filepath',path)
ERP = pop_averager( EEG , 'Criterion', 'good', 'ExcludeBoundary', 'on', 'SEM', 'on' );
ERP = pop_savemyerp(ERP,strcat(study_name, participant,'.erp')),...
	 'filepath', path, 'Warning', 'on');

