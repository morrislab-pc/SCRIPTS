  
% This file will give the number of bins in a list of '.erp' files.  
% You should first get a list of the erp files that you want to query and put those in a list.
% DO NOT INCLUDE the pathname for each file.


%% Clear memory and the command window
clear;
clc;
    
%% Load eeglab
[ALLEEG, EEG, CURRENTSET, ALLCOM] = eeglab;


%% This defines the set of subjects, the bdf file, the rereference file and the 
    %  Path to the parent folder, which contains the data folders for all subjects
    home_path    = '/Volumes/hiplab/PROJECTS/MPH_H/MORPH15/dat/erp/2018/';
    subject_list = 'erp_names2.txt';
    
	

%% Put the list of files (excluding pathnames) into a cell array
A = importdata([home_path subject_list]);


% command for loading the datasets
% arrayfun(func,A) applies the function func to the elements of A, 
% one element at a time. arrayfun then concatenates the outputs from func 
% into the output array B, so that for the ith element of A, 
% B(i) = func(A(i))
B = arrayfun(@(s) pop_loaderp('filename', s, 'filepath',[ home_path 'erp_files/']), A);

% synchronize with GUI
% erplab redraw;

% command for getting the number of bins
C = arrayfun(@(s) getfield(s,'nbin'),B);

% convert array C from double to cell array
C = num2cell(C);

% then horizontally concatenate cell arrays A and C
 D = horzcat(A, C);

% convert the combined cell array D to a table 

T = cell2table(D,'VariableNames',{'Filename','nbin'});

% write the combined cell array D to a .csv file using 'writetable'
 writetable(T,[home_path 'tabledata.csv']);
 
