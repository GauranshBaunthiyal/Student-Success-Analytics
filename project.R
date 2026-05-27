# ================================
# MASTER SCRIPT (RUN ONLY THIS)
# ================================

cat("Step 1: Loading data...\n")
source("data_loading.R")

cat("Step 2: Preprocessing...\n")
source("data_preprocessing.R")

cat("Step 3: Training models...\n")
source("train_test_split.R")

cat("Step 4: Saving models...\n")
save(model_xgb, model_rf, model_lgb, stack_model, file = "models.RData")

cat("✅ All done! Models saved.\n")
