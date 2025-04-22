"
grouped.barplots uses ggplot2 to plot barplots with standard error bars for perfectly factorial designs

What the function does:
  - Takes in subsets of your data_frame with all data, divided by condition. So for example if you wanted to look at how expectedness is affected by specificity
    you will input two subsets of your data: generic and specific. Note, if your data has just one factor, then you can input your entire data
    You input the all these subsets as a list of dataframes (dataframe.list argument)
  
  - Uses tapply to create tables of mean and se over values in the column (the variable you specify in colname.value) across the variables you specified in
    colname.variables.list. So in the above example, it would create a table with mean of generic for expected and unexpected. It would create another table 
    for specific. And two more tables for se of generic and specific. 
        *The number of rows in each table will depend on the levels of the first factor in colname.variables.list
        *The number of columns in each table will depend in the levels of the second factor in colname.variables.list
    Note, the number of rows and columns will be exactly the same in each table

  - It combines the mean tables together by pasting them one below the other (in the order specified in the dataframe.list). Does the same for se tables

  - Then adds a column with the names of each condition (from the condition list). Each name should be unique. 
      * The number of conditions will be the number of subsets * number of levels in the first factor of the colnames.variable.list
      * This is because, it will group the graphs using the second factor visually, but doesn't use it in the legend.
      * The order of the conditions should be subset1_factor1, subset1_facotr2 ... , subset1_facotrn, subset2_facotr1, subset2_factor2 ... susbet2_factorn

  - Converts teh mean and se tables to long format. Takes the values for se and adds it to the mean

  - Uses this in the ggplot function. The colour.palette argument will determine the colours chose for each condition.

  - Note there is a default argument: colnames.final.frame. This will not need to be changed as long as there are not more than two elements in
    colnames.variable.list (in other words you aren't trying to plot interaction of more than three factors at one point). If you are, then you will need to
    change that. 
"


# STANDARD ERROR FUNCTION
sem = function(x)
{
  sqrt(var(x)/length(x))
}

# GRAPHING FUNCTION
grouped.barplots <- function (dataframe.list, conditions.list, colname.value, colname.variables.list, colour.palette, colnames.final.frame = c("condition", "group", "mean", "se")) {
  mean.list = list()
  se.list = list()
  pos = 0
  
  for (dataframe in dataframe.list) { #iterate through data frame list to create a table of mean and se for each data frame
    pos = pos+1
    cols = lapply(colname.variables.list, function(x) dataframe[,x])

    curr.mean = tapply(dataframe[,colname.value], cols, mean)
    curr.se = tapply(dataframe[,colname.value], cols, sem)
    
    mean.list[[pos]] = curr.mean
    se.list[[pos]] = curr.se
  }
  
  combined.data.mean = mean.list[[1]]
  combined.data.se = se.list[[1]]
  
  #Gets all dataframes into one using rbind. Applicable if there was more than one subset
  if (length(mean.list) > 1) {
    for (i in c(2:length(mean.list))) {
      combined.data.mean = rbind(combined.data.mean, mean.list[[i]])
      combined.data.se = rbind(combined.data.se, se.list[[i]])
    }
  }

  #Converts it to a dataframe
  combined.dataframe.mean = as.data.frame(combined.data.mean)
  combined.dataframe.se = as.data.frame(combined.data.se)
  
  #Adds the condition column
  combined.dataframe.mean$cond = conditions.list
  combined.dataframe.se$cond = conditions.list
  View(combined.dataframe.mean)
  
  #converts to long format
  mean.dat.reshaped = melt(combined.dataframe.mean)
  se.dat.reshaped = melt(combined.dataframe.se)
  
  #gets the values of the se and adds it to mean
  alldat.reshaped = cbind(mean.dat.reshaped, se.dat.reshaped[,colname.value])
  colnames(alldat.reshaped) = colnames.final.frame
  alldat.reshaped$condition = factor(alldat.reshaped$condition, levels =conditions.list)
  
  print(is.factor(alldat.reshaped$condition))
  View(alldat.reshaped)
  plot <- ggplot(data = alldat.reshaped,aes(x=condition, y = mean, fill = condition)) +  #specifies the data frame and x and y values
    geom_bar(position = position_dodge(), stat = "identity") +  #creates bar plot 
    facet_grid(.~group) +  #organizes it into grids based on the variable group
    geom_errorbar(aes(ymin=mean-se, ymax=mean+se),  # adds the standard error bars
                  width=.2,
                  position=position_dodge(.9)) +
    scale_fill_brewer(palette="Paired")
  
  return(plot)
    
}



#calling the function:

df.list = list(gender_ambiguous)
cond.list = c("Himself", "Herself")
var.list = c("expected_unexpected", "group")

p = grouped.barplots(df.list, cond.list, "value", var.list, "Paired")
p+labs(x = "Himself and Herself across groups", y = "Mean amplitude (microvolts)")
#p = grouped.barplots(list(gender_unambiguous_generic,gender_unambiguous_specific), c('Generic_expected', 'Generic_unexpected', 'Specific_expected', 'Specific_unexpected'), "value", c("expected_unexpected", "group"), "Paired")

print(p)
