#load needed packages
library(languageR)
library(MASS)
library(Hmisc)

#read in data from csv file

fmdata <- read.table("fmdata.csv", header=TRUE, sep=",", na.strings="NA", dec=".", strip.white=TRUE)  

# read in data the EASY way
students<-read.table(file.choose(),header=T,sep=",") 



#create new dataset with missing value omitted
fm.na <- na.omit(fmdata) 

#edit data. fix invokes edit on x and then assigns the new (edited) version of x in the user's workspace.
fix(fmdata) ls()

#create coloured boxplot with headers and axis labels
par(las=2)  # make label text perpendicular to axis
boxplot(fmdata$RT ~ fmdata$CMPLX*fmdata$OVRLP*fmdata$RELTD,data=fmdata, main="Orthographic Overlap Data", xlab="Complexity, Overlap and Relatedness", ylab="Response Time in Milliseconds", col=(c("lightpink3","lightsteelblue")))  

# get means for variables in data frame fmdata and exclude missing values
sapply(fmdata, mean, na.rm=TRUE)

getOption("digits")  #See how many digits will print

options(digits=3)  #Change how many digits will print

#The Hmisc library contains many functions useful for data analysis, high-level graphics, utility operations, functions for computing sample size and power, importing datasets, imputing missing values, advanced table making, variable clustering, character string manipulation, conversion of S objects to LaTeX code, and recoding variables. Please submit bug reports to 'http://biostat.mc.vanderbilt.edu/trac/Hmisc'.  Needed to use 'describe' function.

library(Hmisc) 

# get descriptive stats (needs library Hmisc)
describe(fmdata.nowords)
 
#direct output to a file
sink("fmdata_description", append=TRUE, split=TRUE) 

#running previous command then 'describe(fmdata.nonwords)' will save descriptive stats to file

sink() #redict output back to output window

# exclude 8th and 9th variables,  and redirect to new dataframe
fmdata.2 <- fmdata[c(-8,-9)]

# another way of excluding columns
# delete variables v3 and v5
mydata$v3 <- mydata$v5 <- NULL

# The possibilities for creating errors when using attach are numerous. Avoid it.
#DON'T USE THE ATTACH FUNCTION!!!

#The attach() function in R can be used to make objects within dataframes accessible in R with fewer keystrokes. As an example  
attach(fmdata.nowords) 

# detach() the dataset to clean up after ourselves. 
detach(fmdata.nowords)

# AGAIN, DON'T USE ATTACH FUNCTION!!!

#search lists attached objects
search()

# the 'table' command takes is a vector of factors, and it calculates the frequency that each factor occurs
frqtable.items <- table(fmdat.na$ITEM2)
barplot(frqtable.items)

# xtabs function, gives  the sum of RT per condition, 
xtabs(fmdat.na$RT ~ RELTD+CMPLX+OVRLP, fmdat.na)

# aggregate function, gives  the mean of RT per condition,
aggregate(fmdat.na$RT, by=list(fmdat.na$RELTD,fmdat.na$CMPLX,fmdat.na$OVRLP), FUN=mean, na.rm=TRUE)

#get a xtab for the means rather than the sums of RT per condition
tapply(fmdata$RT, list(fmdata$CMPLX,fmdata$RELTD,fmdata$OVRLP), mean,na.rm=TRUE)

# get only COMPLETE or INCOMPLETE
fmdata.cmp <- subset(fmdata, fmdata$OVRLP == "COMPLETE")
fmdata.inc<- subset(fmdata, fmdata$OVRLP == "INCOMPLETE")

#put xtabs table for related or unrelate only into variable
fd.xtabs.cmp = tapply(fmdata.cmp$RT, list(fmdata.cmp$CMPLX,fmdata.cmp$RELTD), mean, na.rm=TRUE)
fd.xtabs.inc = tapply(fmdata.inc$RT, list(fmdata.inc$CMPLX,fmdata.inc$RELTD), mean, na.rm=TRUE)

# make label text perpendicular to axis
par(las=2)  

# arrange plots in 1 row and 2 columns
par(mfrow=(c(1,2)))


# plot xtabs  'beside' produces non-stacked plot, 'cex.names' if less than one reduces text size
barplot(fd.xtabs.cmp, beside=TRUE, cex.names=0.4,col=c("lightblue3","lightpink3")) 
barplot(fd.xtabs.inc, beside=TRUE, cex.names=0.4,col=c("lightblue3","lightpink3"))

# go back to one plot
par(mfrow=(c(1,1)))

# writes histogram plot to a jpeg file
jpeg("fmdata.jpg")
truehist(fmdata$RT, col="lightblue3")
dev.off()

# exercise from Baayen book
par(mfrow=(c(1,2)))
truehist(lexdec$RT, col="lightblue3")

# produces a density plot

h = hist(lexdec$RT, freq = FALSE, plot = FALSE, na.rm=TRUE)
d = density(lexdec$RT, na.rm=TRUE)
xlimit=range(h$breaks, d$x)
ylimit=range(0,h$density,d$y)
hist(lexdec$RT, freq=FALSE, xlim=xlimit, ylim=ylimit, main="", col="lightblue3", breaks=seq(5.8,7.6,by=0.1))
lines(d$x, d$y)

#do the same for my data

par(mfrow=(c(1,2)))
truehist(fmdata$RT, col="lightblue3")
h = hist(fmdata$RT, freq=FALSE, plot=FALSE, na.rm=TRUE)
d = density(fmdata$RT, na.rm=TRUE)
xlimit=range(h$breaks, d$x)
ylimit=range(0,h$density,d$y)
hist(fmdata$RT, freq=FALSE, xlim=xlimit, ylim=ylimit, main="", col="lightblue3", breaks=seq(300,1300,by=50))
lines(d$x, d$y)

#when plot only gets one vector of data assumes they are Y-values and generates a vector of X-vaues numbered from 1 to the number of elements in the input vector.
plot(sort(fmdata$RT), ylab="RT")
boxplot(fmdata$RT)

# conditional plots
bwplot(RT ~ RELTD  | CMPLX + OVRLP, data = fmdat.na)
barchart(RT ~ RELTD  | CMPLX + OVRLP, data = fmdat.na)

# simulation of freq of 'hare' in 500 random corpora
s = 500
n = 1000000
p = 0.0000082
rbinom(s,n,p) -> rbinom.v
x = xtabs(~rbinom.v)/s
plot(as.numeric(names(x)), x, type = "h", xlim = c(0, 30),xlab = "frequency", ylab = "sample probability of frequency")

# normal distribution
x = seq(-4,4,0.1)
y = dnorm(x)
plot(x,y, ylim = c(0, 0.8), type = "l", ylab = "density")

# the mtext function add text to a given margin of a plot.  the 'side' argument gives which side of the plot, the 'line' argument gives how far away from the plot, the 'at' argument gives which tick to put the labels
mtext("normal(0,1)", 3,1)

# for abline the intercept is the first argument and the slope is the second. 'lty' = 2 gives a dashed line.
abline(v = 0, lty = 2)  

# for line segments (or to overlay plots) use 'lines'. connects point specified by vector of first arguments and vector of second arguments. 
# 'rep(x,y)' repeats the value(s) in 'x', y times.

lines(c(-1,0),rep(dnorm(-1),2), lty=2)

# adjustment of range, mean and sd
x = seq(0, 8, 0.1)
y = dnorm(x, mean = 4, sd = 0.5)
plot(x,y, ylim = c(0, 0.8), type = "l", ylab = "density")
mtext("normal(4,1)", 3,1)
abline(v = 4, lty = 2) 


x = seq(-3, 3,0.1)
y = pnorm(x)
plot(x,y, type = "l")
abline(v = 0, lty = 2)
abline(v = -1, lty = 3)

# shade rejection region
xvals <- seq(-3,-1,length=50)
dvals <- pnorm(xvals)
polygon(c(xvals,rev(xvals)),c(rep(0,50),rev(dvals)),col="gray")

# shade rejection region 2
xvals <- seq(-1,-0,length=50)
dvals <- pnorm(xvals)
polygon(c(xvals,rev(xvals)),c(rep(0,50),rev(dvals)),col="lightgray")

par(mfrow=(c(2,2)))  #gives 4 plots

# plots t-distributions with 2 and 5 df as well as normal distribution
x = seq(-6, 6,0.1)
y = dt(x, 2)
plot(x,y, type = "l", ylim = c(0, 0.4))
y = dt(x,5)
lines(x,y, type = "l", lty = 2) 
y = dnorm(x)
lines(x,y, type = "l", lty = 3) 

# plots F-distributions with 5,5; 2,1; 5,1 and 10,10 df 
x = seq(0, 10,0.1)
y = df(x, 5,5)
plot(x,y, type = "l", ylim = c(0, 1))
y = df(x,2,1)
lines(x,y, type = "l", lty = 2, col = "gray") 
y = df(x, 5,1)
lines(x,y, type = "l", col = "gray") 
y = df(x, 10,10)
lines(x,y, type = "l", lty = 2) 


# create inverse of RT
fmdat.na$INVRS <- 1/fmdat.na$RT

#compare densities of RT and Inverse RT
#compare cumulative density functions and box plots

par(mfrow=(c(2,3)))
d<-(density(fmdat.na$RT))
h<-(density(fmdat.na$INVRS))
plot(d, main = "Kernal Density Plot RT")
plot(sort(fmdat.na$RT), ylab="RT", type = "l", main = "Cumulative Frequency RT")
boxplot(fmdat.na$RT, main = "Box-and-Whisker Plot RT", col = "lightblue3")
plot(h, main = "Kernal Density Plot Inverse RT")
plot(sort(fmdat.na$INVRS), ylab="RT", type = "l", main = "Cumulative Frequency Inverse RT")
boxplot(fmdat.na$INVRS, main = "Box-and-Whisker Plot Inverse RT", col = "lightblue3")

# one-sample t-test
t.test(fmdat.na$RT, mu = 0)

#plot density functions for complete and incomplete separately
par(mfrow=(c(2,2)))
rt.com = fmdat.na[fmdat.na$OVRLP == "COMPLETE",]$RT
rt.inc = fmdat.na[fmdat.na$OVRLP == "INCOMPLETE",]$RT
rt.com.d = density(rt.com)
rt.inc.d = density(rt.inc)
xlimit = range(rt.com.d$x, rt.inc.d$x)
ylimit = range(rt.com.d$y, rt.inc.d$y)
plot(rt.com.d, xlim = xlimit, ylim = ylimit, xlab = "RT")
lines(rt.inc.d, col="gray", lty = 2)

inv.com = fmdat.na[fmdat.na$OVRLP == "COMPLETE",]$INVRS
inv.inc = fmdat.na[fmdat.na$OVRLP == "INCOMPLETE",]$INVRS
inv.com.d = density(inv.com)
inv.inc.d = density(inv.inc)
xlimit = range(inv.com.d$x, inv.inc.d$x)
ylimit = range(inv.com.d$y, inv.inc.d$y)
plot(inv.com.d, xlim = xlimit, ylim = ylimit, xlab = "Inverse RT")
lines(inv.inc.d, col="gray", lty = 2)

# conditional barcharts
bwplot(INVRS ~ RELTD | CMPLX + OVRLP, data=fmdat.na)

# 2 sample t-test
fmdat.com.cmp.rel = fmdat.na[fmdat.na$OVRLP == "COMPLETE" & fmdat.na$CMPLX == "COMPLEX" & fmdat.na$RELTD == "RELATED",]
fmdat.com.cmp.unr = fmdat.na[fmdat.na$OVRLP == "COMPLETE" & fmdat.na$CMPLX == "COMPLEX" & fmdat.na$RELTD == "UNRELATED",]
fmdat.com.smp.rel = fmdat.na[fmdat.na$OVRLP == "COMPLETE" & fmdat.na$CMPLX == "SIMPLEX" & fmdat.na$RELTD == "RELATED",]
fmdat.com.smp.unr = fmdat.na[fmdat.na$OVRLP == "COMPLETE" & fmdat.na$CMPLX == "SIMPLEX" & fmdat.na$RELTD == "UNRELATED",]

fmdat.inc.cmp.rel = fmdat.na[fmdat.na$OVRLP == "INCOMPLETE" & fmdat.na$CMPLX == "COMPLEX" & fmdat.na$RELTD == "RELATED",]
fmdat.inc.cmp.unr = fmdat.na[fmdat.na$OVRLP == "INCOMPLETE" & fmdat.na$CMPLX == "COMPLEX" & fmdat.na$RELTD == "UNRELATED",]
fmdat.inc.smp.rel = fmdat.na[fmdat.na$OVRLP == "INCOMPLETE" & fmdat.na$CMPLX == "SIMPLEX" & fmdat.na$RELTD == "RELATED",]
fmdat.inc.smp.unr = fmdat.na[fmdat.na$OVRLP == "INCOMPLETE" & fmdat.na$CMPLX == "SIMPLEX" & fmdat.na$RELTD == "UNRELATED",]

# all related versus all unrelated
t.test(fmdat.na[fmdat.na$RELTD == "RELATED",]$RT, fmdat.na[fmdat.na$RELTD == "UNRELATED",]$RT)
t.test(fmdat.na[fmdat.na$RELTD == "RELATED",]$INVRS, fmdat.na[fmdat.na$RELTD =="UNRELATED",]$INVRS)

# related versus unrealted for each level of complexity and overlap
t.test(fmdat.na[fmdat.na$RELTD == "RELATED" & fmdat.na$CMPLX == "COMPLEX" & fmdat.na$OVRLP == "COMPLETE",]$RT, fmdat.na[fmdat.na$RELTD == "UNRELATED" & fmdat.na$CMPLX == "COMPLEX" & fmdat.na$OVRLP == "COMPLETE",]$RT)
t.test(fmdat.na[fmdat.na$RELTD == "RELATED" & fmdat.na$CMPLX == "COMPLEX" & fmdat.na$OVRLP == "COMPLETE",]$INVRS, fmdat.na[fmdat.na$RELTD =="UNRELATED" & fmdat.na$CMPLX == "COMPLEX" & fmdat.na$OVRLP == "COMPLETE",]$INVRS)

t.test(fmdat.na[fmdat.na$RELTD == "RELATED" & fmdat.na$CMPLX == "SIMPLEX" & fmdat.na$OVRLP == "COMPLETE",]$RT, fmdat.na[fmdat.na$RELTD == "UNRELATED" & fmdat.na$CMPLX == "SIMPLEX" & fmdat.na$OVRLP == "COMPLETE",]$RT)
t.test(fmdat.na[fmdat.na$RELTD == "RELATED" & fmdat.na$CMPLX == "SIMPLEX" & fmdat.na$OVRLP == "COMPLETE",]$INVRS, fmdat.na[fmdat.na$RELTD =="UNRELATED" & fmdat.na$CMPLX == "SIMPLEX" & fmdat.na$OVRLP == "COMPLETE",]$INVRS)

t.test(fmdat.na[fmdat.na$RELTD == "RELATED" & fmdat.na$CMPLX == "COMPLEX" & fmdat.na$OVRLP == "INCOMPLETE",]$RT, fmdat.na[fmdat.na$RELTD == "UNRELATED" & fmdat.na$CMPLX == "COMPLEX" & fmdat.na$OVRLP == "INCOMPLETE",]$RT)
t.test(fmdat.na[fmdat.na$RELTD == "RELATED" & fmdat.na$CMPLX == "COMPLEX" & fmdat.na$OVRLP == "INCOMPLETE",]$INVRS, fmdat.na[fmdat.na$RELTD =="UNRELATED" & fmdat.na$CMPLX == "COMPLEX" & fmdat.na$OVRLP == "INCOMPLETE",]$INVRS)

t.test(fmdat.na[fmdat.na$RELTD == "RELATED" & fmdat.na$CMPLX == "SIMPLEX" & fmdat.na$OVRLP == "INCOMPLETE",]$RT, fmdat.na[fmdat.na$RELTD == "UNRELATED" & fmdat.na$CMPLX == "SIMPLEX" & fmdat.na$OVRLP == "INCOMPLETE",]$RT)
t.test(fmdat.na[fmdat.na$RELTD == "RELATED" & fmdat.na$CMPLX == "SIMPLEX" & fmdat.na$OVRLP == "INCOMPLETE",]$INVRS, fmdat.na[fmdat.na$RELTD =="UNRELATED" & fmdat.na$CMPLX == "SIMPLEX" & fmdat.na$OVRLP == "INCOMPLETE",]$INVRS)

# t-test comparing related and unrealted

t.test(RT ~ RELTD, data= fmdat.na)

# t-test with only subjs with a 16.6 refresh rate
fm.16 = subset(fm.na, REFRESH > 16)
t.test(RT ~ RELTD, data= fm.16)
t.test(INV2 ~ RELTD, data=fm.16)

fm.16$INV2 = fm.16$INV * 100000
density(fm.16$INV2) ->d
plot(d)

# plot lines.The function abline() adds parametrically specified lines to a plot. It takes two arguments, first the intercept, and then the slope.  We estimate slope and intercept with the help of the function for linear modeling, lm(). This function needs to be told what variable is the dependent variable (the variable on the Y -axis) and what variable is the predictor (the variable on the X-axis).

plot(c(-4, 4), c(-4, 4), xlab = "x", ylab = "y", type = "n")
abline(2, -2, lty = 2) 
abline(-2, 1, lty = 3)
abline(h = 0)
abline(v = 0)
abline(h = -2, col = "grey") # and ancillary lines in grey
abline(h = 2, col = "grey")
abline(v = 1, col = "grey", lty = 2)
abline(v = 2, col = "grey", lty = 2)

plot(ratings$meanWeightRating, ratings$meanSizeRating,xlab = "mean weight rating", ylab = "mean size rating",col = "darkgrey")
abline(0.527, 0.926)

#The output of lm() is a LINEAR MODEL object that we name after its input and the function that created it
ratings.lm = lm(meanSizeRating ~ meanWeightRating, data = ratings)

#We can extract from the model object a vector with just the intercept and slope with the function coef(), which returns the model’s COEFFICIENTS.
coef(ratings.lm)

#add a regression line to scatterplot
abline(ratings.lm)

summary(ratings.lm)

#access the components of the summary with names:
names(summary(ratings.lm))
#cor function gives correlation coef
cor(ratings$meanSizeRating, ratings$meanWeightRating)

#tests corr coef for significance
cor.test(ratings$meanSizeRating, ratings$meanWeightRating)

#testing for outliers
plot(ratings$FreqSingular, ratings$FreqPlural, family = "mono", font = 2, pch = 20)
abline(lm(FreqPlural ~ FreqSingular, data = ratings), lty = 1)
abline(lm(FreqPlural ~ FreqSingular, data = ratings[ratings$FreqSingular < 500,]), lty = 2)

#lmsreg
library(MASS)
abline(lmsreg(FreqPlural ~ FreqSingular, data = ratings), lty = 3)

# plotting a function with both linear and quadratic components
xvals = seq(-4,4,0.1)
yvals1 = 0.5 + 0.25*xvals + 0.6*xvals^2
yvals2 = 2.5 + 0.25*xvals - 0.2*xvals^2
plot(xvals, yvals1, xlab = "x", ylab = "y", ylim = range(yvals1, yvals2), type = "l")
lines(xvals, yvals2, col = 'darkgrey')

#divide dataset into animals and plants
plants = ratings[ratings$Class == 'plant',]
animals = ratings[ratings$Class == 'animal',]

# get plant model
plants.lm = lm(meanSizeRating ~ meanFamiliarity + I(meanFamiliarity^2), data = plants)
summary(plants.lm)$coef
animals.lm = lm(meanSizeRating ~ meanFamiliarity + I(meanFamiliarity^2), data = animals)

#set up the axes and plot points
plot(ratings$meanFamiliarity, ratings$meanSizeRating, xlab = "Mean Familiarity", ylab = 'Mean Size Rating', type = "n", family = 'mono', font = 2)
points(plants$meanFamiliarity, plants$meanSizeRating, pch = 20, col = 'blue')
points(animals$meanFamiliarity, animals$meanSizeRating, pch =20, col = 'red')

#use the function predict() to obtain the size ratings predicted by the model.
plants$predict = predict(plants.lm)
animals$predict = predict(animals.lm)

#reorder by Familiarity and add regression line.
plants = plants[order(plants$meanFamiliarity), ]
lines(plants$meanFamiliarity, plants$predict, col = 'darkgrey')

animals = animals[order(animals$meanFamiliarity),]
lines(animals$meanFamiliarity, animals$predict, col = 'grey')

#ANOVA is regression with categorial variables
summary(lm(meanFamiliarity ~ Class, data = ratings))

#we can recode the dummy variables ourselves and rerun the analysis
dummy = ratings[,c("Word","meanFamiliarity", "Class")]
dummy$Classplant = 1
dummy[dummy$Class == "animal",]$Classplant = 0
summary(lm(meanFamiliarity ~ Classplant, data = dummy))

#check that the intercept is equal to the mean for animals
mean(ratings[ratings$Class == 'animal',]$meanFamiliarity)

#and that the t-value for plants is the same that we get when using the test function with equal variances
t.test(animals$meanFamiliarity, plants$meanFamiliarity, var.equal = TRUE)

# need anova function to compare more than one group--is 'Aux' a significant predictor?
auxiliaries.lm = lm(VerbalSynsets ~ Aux, data = auxiliaries)

anova(auxiliaries.lm)
summary(auxiliaries.lm)

#Chapter 4
warpbreaks.lm = lm(breaks ~ tension, data = warpbreaks)
anova(warpbreaks.lm)
summary(warpbreaks.lm)
warpbreaks.aov = aov(breaks ~ tension, data = warpbreaks)
summary(warpbreaks.aov)
TukeyHSD(warpbreaks.aov)
plot(TukeyHSD(warpbreaks.aov), family="mono", font = 2)

ratings.lm = lm(meanSizeRating ~ meanFamiliarity + I(meanFamiliarity^2) + Class, data = ratings)
summary(ratings.lm)

ratings.lm = lm(meanSizeRating ~ meanFamiliarity * Class + I(meanFamiliarity^2), data = ratings)
anova(ratings.lm)


ratings.lm1 = lm(meanSizeRating ~ meanFamiliarity, ratings)
ratings.lm2 = lm(meanSizeRating ~ meanFamiliarity + Class, ratings)
ratings.lm3 = lm(meanSizeRating ~ meanFamiliarity + Class + I(meanFamiliarity^2), ratings)
ratings.lm4 = lm(meanSizeRating ~ meanFamiliarity * Class + I(meanFamiliarity^2), ratings)

anova(ratings.lm1, ratings.lm2, ratings.lm3, ratings.lm4)

ratings.lm5 = lm(meanSizeRating ~ meanFamiliarity * Class + I(meanFamiliarity^2)*Class, ratings)
anova(ratings.lm5)
ratings.lm6 = lm(meanSizeRating ~ meanFamiliarity * Class + I(meanFamiliarity^2):Class, data = ratings)
anova(ratings.lm6)
summary(ratings.lm6)

#Chapter 6
xtabs (~english$AgeSubject + english$WordCategory)
english.dd = datadist(english)
options(datadist = "english.dd")
english.ols = ols(RTlexdec~WrittenFrequency+LengthInLetters, english)

# put observed log RTs, expected values and difference between observed and expected into dataframe.
x = data.frame(obs = english$RTlexdec, exp = fitted(english.ols), resid = resid(english.ols))
head(x, 10)

# calculate the value of R^2 and sigma
cor(x$obs, x$exp)^2  #r-squared
sd(x$resid)          #sigma

# inspect the residuals for normality
par(mfrow=c(1,2))
plot(density(x$resid), main = "")
qqnorm(x$resid, pch = 0 = "")