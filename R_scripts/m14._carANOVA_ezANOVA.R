#clear the console, the code to send ctrl+L to the console and therefore clear the screen
cat("\014") 

#read the dataset in wide format into an R variable using the read.csv(file) function
m14_rt_data_wide <- read.csv("m14_anovadata_wide.csv")

#read the idata frame into an R variable
m14_rt_idata <- read.csv("m14_idata.csv")

#use the Anova() function from the 'car' package
#use cbind() to bind the columns in the original dataset; changes dataframe into matrix
m14_rt_bind <- cbind(m14_rt_data_wide$RS_RA.RT, m14_rt_data_wide$RS_NA.RT, 
                     m14_rt_data_wide$NS_RA.RT, m14_rt_data_wide$NS_NA.RT)

#use lm() to generate a linear model using the bound columns
m14_rt_model <- lm(m14_bind ~ 1)

#compose the Anova(mod, idata, idesign) function
m14_rt_analysis <- Anova(m14_rt_model, idata = m14_rt_idata, idesign = ~ stemtype * affixtype)

#visualize the results of the repeated measures ANOVA
m14_rt_analysis
summary(m14_rt_analysis)

#EZANOVA

#read the dataset in long format into an R variable using the read.csv(file) function
m14_rt_data_long <- read.csv("m14_anovadata_long.csv")

#reshape data from wide to long
m14_rt_data_long <- melt(m14_rt_data_wide, id.vars=c("SUBJ"))

#run ANOVA using ezANOVA from 'ez' package
m14_rt_anova = ezANOVA(data = m14_rt_data_long, dv = RT, wid = SUBJ, within = .(stemtype,affixtype), between = NULL)
m14_rt_anova

#get condition means (FLSD = Fisher's least significant difference)
m14_rt_descriptives = ezStats(data = m14_rt_data_long, dv = RT, wid = SUBJ, within = .(stemtype,affixtype))
m14_rt_descriptives

#plot condition means
m14_rt_plot = ezPlot(data = m14_rt_data_long, dv = RT, wid = SUBJ, within = .(stemtype, affixtype),  x = .(stemtype,affixtype), do_lines = FALSE, x_lab = "affixtype", y_lab = "RT")
m14_rt_plot

#get condition means in tabular form
m14_rt_means <- tapply(m14_rt_data_long$RT, (list(m14_rt_data_long$stemtype,  m14_rt_data_long$affixtype)), FUN=mean)
m14_rt_means

#get barplot of condition means
barplot(m14_rt_means, ylim= c(0,900), cex.axis = .8, cex.names = .8, main="RT by Stemtype and Affixtype",xlab="RT in milliseconds", col=c("cadetblue","darkred"), space=c(.1,1), beside=TRUE)
legend("topright", row.names(m14_rt_means), cex=0.8, bty="n", fill=c("cadetblue","darkred"))

#get boxplot of condition means
boxplot(RT ~ stemtype+affixtype, las=1, cex.axis = .5, data=m14_rt_data_long, las=1, col=c("darkred","cadetblue"), horizontal=FALSE)
legend("topright", row.names(m14_rt_means), cex=0.8, bty="n", fill=c("cadetblue","darkred"))

#get a clustered boxplot of condition means
bwplot(RT ~ stemtype  | affixtype, data=m14_rt_data_long, col=c("darkred","cadetblue")) 
