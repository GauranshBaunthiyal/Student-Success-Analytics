library(caTools)
library(xgboost)
library(randomForest)
library(lightgbm)

set.seed(123)

feature_cols <- c(
  "total_clicks","avg_score","num_of_prev_attempts",
  "studied_credits","gender","engagement_score"
)

split <- sample.split(data_final$final_result_binary, SplitRatio=0.7)

train <- data_final[split==TRUE,]
test  <- data_final[split==FALSE,]

train_matrix <- data.matrix(train[,feature_cols])
test_matrix  <- data.matrix(test[,feature_cols])

train_label <- train$final_result_binary
test_label  <- test$final_result_binary

# XGBoost
dtrain <- xgb.DMatrix(data=train_matrix,label=train_label)
model_xgb <- xgb.train(data=dtrain,nrounds=100,
                       params=list(objective="binary:logistic"),
                       verbose=0)

pred_xgb <- predict(model_xgb,test_matrix)

# Random Forest
model_rf <- randomForest(
  as.factor(final_result_binary)~.,
  data=train[,c(feature_cols,"final_result_binary")]
)

pred_rf <- predict(model_rf,test,type="prob")[,2]

# LightGBM
dtrain_lgb <- lgb.Dataset(train_matrix,label=train_label)
model_lgb <- lgb.train(params=list(objective="binary"),
                       data=dtrain_lgb,nrounds=100,verbose=-1)

pred_lgb <- predict(model_lgb,test_matrix)

# Stacking
stack_train <- data.frame(
  xgb=predict(model_xgb,train_matrix),
  rf=predict(model_rf,train,type="prob")[,2],
  lgb=predict(model_lgb,train_matrix),
  y=train_label
)

stack_model <- glm(y~.,data=stack_train,family="binomial")

stack_test <- data.frame(xgb=pred_xgb,rf=pred_rf,lgb=pred_lgb)

pred_stack <- predict(stack_model,stack_test,type="response")

acc <- mean(ifelse(pred_stack>0.5,1,0)==test_label)

cat("Final Accuracy:",acc,"\n")

save(model_xgb, model_rf, model_lgb, stack_model, file = "models.RData")