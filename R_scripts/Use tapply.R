#Get  "Depression By Gender" Interaction Means and Standard Errors.  Plot Interaction


# Get 'Depression by Gender' Means
Dep_by_Gend_means <- tapply(mem_data$Total.Specific, 
                            list(mem_data$Depression_cat, mem_data$Gender), 
                            mean)
Dep_by_Gend_means

# Get 'Depression by Gender' Standard Errors
Dep_by_Gend_SEs <- tapply(mem_data$Total.Specific, 
                          list(mem_data$Depression_cat, mem_data$Gender), 
                          sem)
Dep_by_Gend_SEs

