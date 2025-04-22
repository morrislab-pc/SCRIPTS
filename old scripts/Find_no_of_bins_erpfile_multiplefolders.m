  % Clear memory and the command window
   % clear;
    %clc;

 
    % Initialize the ALLERP structure and CURRENTERP
  ALLERP     = buildERPstruct([]);
  CURRENTERP = 0;

 
    % This defines the set of subjects
    subject_list = importdata('Z:\PROJECTS\MPH_H\MORPH15\dat\erp\2017\m15_filenames_2017.txt');
    nsubj        = length(subject_list); % number of subjects

 

    % Path to the parent folder, which contains the data folders for all subjects
    home_path  = 'Z:\PROJECTS\MPH_H\MORPH15\dat\erp\2017\';

    
    % Loop through all subjects
    for s=1:nsubj

        fprintf('\n******\nProcessing subject %s\n******\n\n', subject_list{s});

        % Path to the folder containing the current subject's data
        data_path  = [home_path subject_list{s} '\'];

        % Check to make sure the dataset file exists
        % Initial filename = path plus Subject# plus _EEG.set
        sname      = [data_path subject_list{s} '.erp'];

        if exist(sname, 'file')<=0
                fprintf('\n *** WARNING: %s does not exist *** \n', sname);
                fprintf('\n *** Skip all processing for this subject *** \n\n');
        else 
 
            %% Load Data
            % Load original dataset
            %
            fprintf('\n\n\n**** %s: Loading dataset ****\n\n\n', subject_list{s});
            EEG = pop_loaderp('filename', [subject_list{s} '.erp'], 'filepath', data_path);
            B(s) = ERP;
        end 
    end

    % synchronize with GUI
    erplab redraw;

% command for getting the number of bins
% arrayfun(func,A) applies the function func to the elements of A, 
% one element at a time. arrayfun then concatenates the outputs from func 
% into the output array B, so that for the ith element of A, 
% B(i) = func(A(i))
C = arrayfun(@(s) getfield(s,'nbin'),B);

% convert array C from double to cell array
C = num2cell(C);

% then horizontally concatenate cell arrays A and C
 D = horzcat(subject_list, C);

% convert the combined cell array D to a table 

T = cell2table(D,'VariableNames',{'Filename','nbin'});

% write the combined cell array D to a .csv file using 'writetable'
 writetable(T,'tabledata.csv');
 