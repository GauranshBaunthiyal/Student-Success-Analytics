# 🎓 Student Success Analytics System

A machine learning based analytics dashboard built using **R** and **Shiny** to predict student academic performance and visualize engagement insights.

---

## 📌 Project Overview

The Student Success Analytics System predicts whether a student is likely to **PASS** or **FAIL** based on:

* Student engagement
* Assessment scores
* Previous attempts
* Credits studied
* Interaction data

The project combines:

* Data preprocessing
* Machine learning models
* Ensemble stacking
* Interactive dashboards
* Data visualization

---

## 🚀 Features

* 📊 Interactive Shiny Dashboard
* 🤖 Multiple ML Models:

  * XGBoost
  * Random Forest
  * LightGBM
  * Stacking Ensemble
* 📈 Student Performance Prediction
* 📉 Data Visualizations
* 🎨 Modern Enhanced UI
* 📋 Model Comparison Table
* 🔍 Confidence Score Display

---

## 🛠️ Technologies Used

* **R Programming**
* **Shiny**
* **shinydashboard**
* **ggplot2**
* **plotly**
* **randomForest**
* **XGBoost**
* **LightGBM**
* **DT**

---

## 📂 Project Structure

```bash
Student_Project_Clean/
│
├── app.R                     # Basic Shiny dashboard
├── enhanced_app.R            # Enhanced UI dashboard
├── project.R                 # Master script
├── data_loading.R            # Data loading script
├── data_preprocessing.R      # Data preprocessing
├── train_test_split.R        # Model training and split
├── Visualizations.R          # Data visualizations
├── Front-end_UI.R            # Front-end UI components
├── models.RData              # Saved trained models
│
├── studentInfo.csv           # Student information dataset
├── studentAssessment.csv     # Assessment dataset
├── studentVle.csv            # Virtual learning environment dataset
│
└── README.md
```

---

## ⚙️ Installation & Setup

### 1️⃣ Clone the Repository

```bash
git clone https://github.com/your-username/student-success-analytics.git
cd student-success-analytics
```

### 2️⃣ Install Required Packages

Run the following in R:

```r
install.packages(c(
  "shiny",
  "shinydashboard",
  "bslib",
  "ggplot2",
  "plotly",
  "corrplot",
  "DT",
  "randomForest"
))
```

Install ML packages if not already installed:

```r
install.packages("xgboost")
```

---

## ▶️ Running the Project

### Run Complete Pipeline

```r
source("project.R")
```

### Launch Basic Dashboard

```r
shiny::runApp("app.R")
```

### Launch Enhanced Dashboard

```r
shiny::runApp("enhanced_app.R")
```

---

## 📊 Machine Learning Workflow

1. Load student datasets
2. Preprocess and clean data
3. Feature engineering
4. Train ML models
5. Generate predictions
6. Combine predictions using stacking
7. Display results in Shiny dashboard

---

## 📷 Dashboard Preview

Add screenshots of your dashboard here.

Example:

```md
![Dashboard Screenshot](images/dashboard.png)
```

---

## 🎯 Prediction Inputs

The dashboard uses:

* Total Clicks
* Average Score
* Previous Attempts
* Studied Credits
* Gender
* Engagement Score

---

## 📈 Output

The system provides:

* PASS / FAIL prediction
* Confidence percentage
* Model-wise predictions
* Performance analytics

---

## 🔮 Future Improvements

* Deployment on Shiny Server
* Real-time analytics
* Student recommendation system
* Attendance integration
* Deep learning models
* Mobile responsive UI

---

## 👨‍💻 Author

**Gauransh Baunthiyal**

---

## 📄 License

This project is for educational and academic purposes.

## Dataset Note

Due to GitHub file size limitations, the `studentVle.csv` dataset file is not included in this repository.
