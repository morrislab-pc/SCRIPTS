# How to Do Stuff in R

## Define Standard error of the Mean Function
sem = function(x)
{
  sqrt(var(x)/length(x))
}


# Read file
mem_data <- read.csv("mem_data.csv")

# Write file
# Write data.frame to csv file
write.table(mem_data, file = "mem_data_cat.csv", append = FALSE,  sep = ",",col.names = TRUE)

#Split An Independent Continuous Variable "Depression" into 2 categories—"High" and "Low" at the median (Median Split)
# Dependent variable = Total.Specific

# get max, med and min values
depression_breaks = c(min(mem_data$Depression),median(mem_data$Depression), max(mem_data$Depression)) 
# create new column split at the median
mem_data$depression_cat <-cut(mem_data$Depression,my_breaks,include.lowest=TRUE,labels = c("low", "high"))

# delete column in data frame
mem_data$depression_cat <- NULL

# extract single columns and combine in data frame
shs <-mem_data[,which(colnames(mem_data)=="SHS")]
cat <-mem_data[,which(colnames(mem_data)=="SHS_cat")]
cat2 <- data.frame(shs, cat)

#Selection using the Subset Function
#The subset( ) function is the easiest way to select variables and observations. In the following example, we select all rows that have a value of age greater than or equal to 20 or age less then 10. We keep the ID and Weight columns.

newdata <- subset(mydata, age >= 20 | age < 10, 
                  select=c(ID, Weight))



# Draw Barplot of condition means with Error Bars (with M14c RT Data)
par(mfrow=c(1, 1), mar=c(3, 4, 2, 4))
mp <- barplot(m14_rt_means,   # plots means & gets coords for midpoint of each bar
              ylim = c(min(m14_rt_means)-30,(max(m14_rt_means) + 60)),  #set scale of y-axis
              xpd = FALSE,    # plotting is clipped, or restricted, to the plotting region
              cex.axis = .6,  # changes size of axis tick labels
              cex.main = .6,  # changes size of x-y axis labels
              cex.lab = .6,   # changes size of main title
              cex.names = .6, # changes size of x-axis category names
              main="Mean RT by Stemtype and Affixtype",  # sets main title
              ylab="Mean RT in milliseconds",            # sets y-axis label
              col=c("cadetblue","darkred"),              # sets colors
              space=c(.1,1),                             # sets space between columns
              beside=TRUE)    # plot columns next to each other, not stacked
# This command draws the legend
legend("topleft",            
       row.names(m14_rt_means), 
       cex=0.6, 
       bty="n", 
       fill=c("cadetblue","darkred"))

# Each segment command draws a part of error bar—the bar itself, the top cap and the bottom cap
segments(mp, m14_rt_means - m14_rt_SEs, # x,y coords error bar line start
         mp, m14_rt_means + m14_rt_SEs, # x,y coords error bar line end
         lwd=2)                         # sets line width
segments(mp - 0.1, m14_rt_means - m14_rt_SEs,  # x,y coords bottom cap line start
         mp + 0.1,  m14_rt_means - m14_rt_SEs, # x,y coords bottom cap line end
         lwd=2)
segments(mp - 0.1, m14_rt_means + m14_rt_SEs,  # x,y coords top cap line start
         mp + 0.1, m14_rt_means + m14_rt_SEs,  # x,y coords top cap line end
         lwd=2)
