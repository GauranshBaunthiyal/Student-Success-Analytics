library(dplyr)

# Total clicks
total_clicks <- studentVle %>%
  group_by(id_student) %>%
  summarise(total_clicks = sum(sum_click, na.rm = TRUE), .groups="drop")

# Avg score
studentAssessment$score <- as.numeric(studentAssessment$score)

avg_score <- studentAssessment %>%
  group_by(id_student) %>%
  summarise(avg_score = mean(score, na.rm = TRUE), .groups="drop")

# Merge
data_final <- studentInfo %>%
  left_join(total_clicks, by="id_student") %>%
  left_join(avg_score, by="id_student")

# Clean
data_final$total_clicks[is.na(data_final$total_clicks)] <- 0
data_final$avg_score[is.na(data_final$avg_score)] <- 0
data_final$gender <- ifelse(data_final$gender=="M",1,0)

# Target
data_final$final_result_binary <- ifelse(
  data_final$final_result %in% c("Pass","Distinction"),1,0
)

# Feature
data_final$engagement_score <- data_final$total_clicks * data_final$avg_score