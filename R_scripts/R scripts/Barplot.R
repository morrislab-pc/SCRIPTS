# STANDARD ERROR FUNCTION
sem = function(x)
{
  sqrt(var(x)/length(x))
}


# This script plots means in a 2 x 2 factorial experiment----
# The data are inut in the form of a 2 x 2 matrix of mean values 
# and a 2 x 2 matrix of standard error values.


means_table = m15.words.means_b
ses_table = m15.words.ses_b
min_value = min(means_table) - 0.05 * (min(means_table))
max_value = max(means_table)  + 0.05 * (max(means_table))
min_value_rnd = round(min_value/5) * 5
max_value_rnd = round(max_value/5) * 5
ylimits = c(min_value_rnd, max_value_rnd)
main_title = "Mean RT in milliseconds by Productivity and Relatedness"
ylabel = "Mean RT in milliseconds"
plot_colours = c("cadetblue", "darkred")

# Plot and graph and saves the midpoints of the bars saved to variable mp

par(mfrow=c(1, 1), mar=c(3, 4,2, 4))

mp<-barplot(means_table, 
            ylim = ylimits, 
            xpd = FALSE,
            cex.axis = .8, 
            cex.names = .8,
            cex.main = .8,
            main=main_title,
            ylab=ylabel, 
            col=plot_colours, 
            space=c(.1,1), 
            beside=TRUE)
# Draws the legend at the top
legend("topleft", 
       row.names(means_table), 
       cex=0.8, 
       bty="n", 
       fill=plot_colours)
#Draws the error bars without the end caps
segments(mp, 
         means_table -ses_table, 
         mp, 
         means_table +ses_table, 
         lwd=2)
# Draws the lower end cap
segments(mp - 0.1, 
         means_table -ses_table, 
         mp + 0.1, 
         means_table -ses_table, 
         lwd=2)
# Draws the upper end cap
segments(mp - 0.1, 
         means_table +ses_table, 
         mp + 0.1, 
         means_table +ses_table, 
         lwd=2)

# This does the same thing but as a function-----
plot.graph.2x2 <- function(means_table, se_table, main_label, sub_label, ylabel) {
  mp<-barplot(means_table, 
              ylim = c((min(means_table)-5),
                       (max(means_table) +2)), 
              cex.axis = .8, 
              cex.names = .8,
              cex.main = .8,
              main=main_label, 
              sub=sub_label,
              ylab=ylabel, 
              col=c("cadetblue","darkred"), 
              space=c(.1,1), 
              beside=TRUE)
  legend("topleft", 
         row.names(means_table), 
         cex=0.8, 
         bty="n", # value of 'n' supresses the box around the plot
         fill=c("cadetblue","darkred"))
  segments(mp, means_table - se_table, mp, means_table + se_table, lwd=2)  # draws error bar
  segments(mp - 0.1, means_table - se_table, mp + 0.1, means_table - se_table, lwd=2)  # draws lower endcap
  segments(mp - 0.1, means_table + se_table, mp + 0.1, means_table + se_table, lwd=2)  # draws upper endcap 
  return(plot)
}