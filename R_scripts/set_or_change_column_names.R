# Set and change column names

# following code can be used to set column names:
colnames(nw_afx_freq_data) <- c('idnum', 'word', 'freq', 'freq_mil', 'log_freq','length', 'complexity', 'string_loc', 'affix')

# following code can be used to change column names:
colnames(nw_afx_freq_data)[colnames(nw_afx_freq_data) == 'location'] <- 'string_loc'