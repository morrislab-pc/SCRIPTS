#load packages
require(reshape2)

#read the dataset in wide format into an R variable using the read.csv(file) function
#reshape data from wide to long and write data frame to csv file

widetolong <- function(input_file, output_file) {
  temp_wide <- read.csv(input_file)
  temp_long <- melt(temp_wide, id.vars=c("SUBJ"))
  write.table(temp_long, file = output_file, append = FALSE, sep = ",", col.names = TRUE, row.names = FALSE )
  return(temp_long)
}

#reshape dataframe from back from long to wide

longtowide <- function(input_dataframe) {
  output_dataframe <- dcast(input_dataframe, SUBJ ~ variable)
  return(output_dataframe)
}

# change column names

change.name <- function(dataset, oldname, newname) {
  colnames(dataset)[colnames(dataset) == oldname] <- newname
  return(dataset)
}

