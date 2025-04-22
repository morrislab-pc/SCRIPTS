
 
# Data
data <- iris %>% select(Species, Sepal.Length)
 
# Calculates mean, sd, se and IC
my_sum <- data %>%
  group_by(Species) %>%
  summarise(count = n(), mean = mean(Sepal.Length), sd = sd(Sepal.Length)) %>%
  mutate( se = sd/sqrt(n))  %>%
  mutate( ci = se * qt((1-0.05)/2 + .5, n-1))
 

# Standard Error
my_sum %>% ggplot(aes(x = Species, y = mean), stat = "identity", fill = "forestgreen", alpha = 0.5)  )
  geom_bar( aes(x = Species, y = mean), stat = "identity", fill = "forestgreen", alpha = 0.5) +
  geom_errorbar( aes(x = Species, ymin = mean-se, ymax = mean+se), width = 0.4, colour = "orange", alpha = 0.9, size = 1.5) +
  ggtitle("using standard error")
 

my_sum %>% ggplot(aes(x = rank, y = mean, fill = sex)) +
  geom_col(position = "dodge" ) +
  geom_errorbar( aes( x = rank, ymin = mean-se, ymax = mean+se), width = 0.1, alpha = 0.9, position=position_dodge(.9)) +
  ggtitle("using standard error")