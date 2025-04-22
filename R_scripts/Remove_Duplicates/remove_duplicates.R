#This function will read in a file and remove duplicate items

#load packages
library(dplyr)

#read the dataset in wide format into an R variable using the read.csv(file) function
temp <- read.csv("morph_phonology.csv")

#remove empty variable
temp$X.1 <- NULL

#Remove rows where the 'Word' column is duplicated
temp_2 <- distinct(temp, Word)

#write data frame to csv file
write.table(temp_2, file = "morph_phonology_2.csv", append = FALSE,  sep = ",",col.names = TRUE)
