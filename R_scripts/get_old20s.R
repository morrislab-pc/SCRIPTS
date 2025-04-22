#load visual word recognition library

library(vwr)

#load database of English words used to compute OLD20
data(english.words) 

#read in list of word in comma separated value format
temp <- read.csv("~/Documents/Research/RData/stim.csv", header = FALSE)

#examine file you just read in
str(temp)
temp

#convert dataframe to characters for use in vwr
temp.char <- as.character(temp$V1)

#examine object you just created to make sure it did the right thing
str(temp.char)
temp.char

#get OLDe20 values
temp.old20 <- old20(temp.char,english.words, method="levenshtein")

#examine object you just created to make sure it did the right thing
str(temp.old20)
temp.old20

write.table(temp.old20,"stim.txt", quote = FALSE)


