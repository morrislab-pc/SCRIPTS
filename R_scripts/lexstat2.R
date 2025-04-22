#These are the analyses for the lexstat data

setwd("/Users/jmorris/Documents/RData/LEXSTAT/")

library(languageR)
library(car)
library(plotrix)
library(ez)

#read in your data
lexstat2 <- read.table("/Users/jmorris/Documents/RData/lexstat2.csv", header=TRUE, sep=",", na.strings="NA", dec=".", strip.white=TRUE) 

# get means for variables in data frame fmdata and exclude missing values
sapply(lexstat2, mean, na.rm=TRUE)

#create new dataset with missing value omitted
lexstat2.na <- na.omit(lexstat2) 


#what kind of object did I make?
class(lexstat)

#give overview of data
str(lexstat2) #display the internal *str*ucture of an R object
head(lexstat2)
tail(lexstat)

#get descriptive stat
summary(lexstat)


#look at row 1
lexstat[1,]

#look at all rows with S10
lexstat[lexstat$SUBJ == "S10",]

#look at rows 1 to 10
lexstat[1:10,]

#find out what kind of object VAR is
class(lexstat$COND)
class(lexstat$ITEM)
class(lexstat$LIST)

#change class of COND
lexstat$COND = as.factor(lexstat$COND)
lexstat$ITEM = as.factor(lexstat$ITEM)
lexstat$LIST = as.factor(lexstat$LIST)

#get list of all column names
colnames(lexstat)

#let me refer to variable without having to specify dataframe
attach(lexstat)

#get RTs for different primetypes; exclude rows with missing data
primetype.means = tapply(lexstat2$RT, lexstat2$TARGET_TYPE, mean, na.rm = TRUE)
primetypeXrelated.means<-tapply(lexstat2$RT, list(lexstat2$PRIMETYPE, lexstat2$RELATEDNESS), mean, na.rm=TRUE)
primetypeXlexicality.means<-tapply(lexstat2$RT, list(lexstat2$PRIMETYPE, lexstat2$LEXICALITY), mean, na.rm=TRUE)
primetypeXrelatedXlexicality.means<-tapply(lexstat2$RT, list(lexstat2$PRIMETYPE, lexstat2$RELATEDNESS, lexstat2$LEXICALITY), mean, na.rm = TRUE)

# aggregate function, gives  the mean of RT per condition,
aggregate(lexstat2.na$RT, by=list(lexstat2.na$RELTD,lexstat2.na$CMPLX,fmdat.na$OVRLP), FUN=mean, na.rm=TRUE)

#plot means
barplot(primetype.means)
barplot(primetypeXrelated.means, beside = TRUE, ylim = c(550,600),xpd = FALSE)

#another way to plot
barp(primetypeXrelated.means, ylim = c(550,600),col = c("blue", "red", "green"), 
     xlab = "Relatedness", ylab = "RT", names = c("Related", "Unrelated"), legend.lab = c("Opaque", "Ortho", "Trans"))

#get error bars
primetypeXrelated.se = tapply(RT, list(PRIMETYPE, Relatedness), std.error, na.rm = TRUE)

plotCI(barp(primetypeXrelated.means, ylim = c(550,600),col = c("blue", "red", "green"), xlab = "Relatedness", 
            ylab = "RT", names = c("Related", "Unrelated"), legend.lab = c("Opaque", "Ortho", "Trans")), primetypeXrelated.means, primetypeXrelated.se, add = TRUE)

#create external file with output; it is like a toggle; can append to add data
sink("output.txt")
sink("output.txt", append = TRUE)

#start sending output back to the console; close the sink
sink()


#create new column
lexstat$Rat_freq_len = lexstat$FREQ/lexstat$LEN

#reattach dataframe
attach(lexstat)

#get means of new columns
tapply(Rat_freq_len, PRIMETYPE, mean)

primetypeXrelatednessXlexicality.means = tapply(RT, list(PRIMETYPE, Relatedness, Lexicality), mean, na.rm = TRUE)



#the anova
#collapse over items
lexstat.sub = aggregate(RT, list(SUBJ, PRIMETYPE, Relatedness, Lexicality), mean , na.rm = TRUE)

#to aggregate two columns
foo = aggregate(cbind(RT, FREQ), list(SUBJ, PRIMETYPE, Relatedness, Lexicality), mean , na.rm = TRUE)

#how big is the dataframe
nrow(lexstat.sub)

#put in column names
colnames(lexstat.sub) = c("SUBJ", "PRIMETYPE", "Relatedness", "Lexicality", "RT")

#do anova
lexstat.sub.aov = ezANOVA(lexstat.sub, dv = .(RT), sid = .(SUBJ), within = .(PRIMETYPE, Relatedness, Lexicality))

#items analysis
#collapse over subjects
lexstat.item = aggregate(RT, list(ITEM, PRIMETYPE, Relatedness, Lexicality), mean , na.rm = TRUE)

#put in column names
colnames(lexstat.item) = c("ITEM", "PRIMETYPE", "Relatedness", "Lexicality", "RT")

#do anova
lexstat.item.aov = ezANOVA(lexstat.item, dv = .(RT), sid = .(ITEM), within = .(Relatedness, Lexicality), between = .(PRIMETYPE))

#find problem item
lexstat[lexstat$ITEM == 5,]

#replace problem case

lexstat.item[245,5] = mean(lexstat.item[,5], na.rm = TRUE)

#lmer
lexstat.lmer = lmer(RT ~ PRIMETYPE*Lexicality*Relatedness + (1|SUBJ) + (1|ITEM), data = lexstat)
summary(lexstat.lmer)
