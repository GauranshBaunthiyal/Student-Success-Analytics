library(shiny)

source("data_loading.R")
source("data_preprocessing.R")
source("train_test_split.R")

ui <- fluidPage(
  titlePanel("Student Performance Dashboard"),
  
  sidebarLayout(
    sidebarPanel(
      numericInput("clicks","Clicks",100),
      numericInput("score","Score",50),
      numericInput("attempts","Attempts",0),
      numericInput("credits","Credits",60),
      selectInput("gender","Gender",c("Male"=1,"Female"=0)),
      actionButton("go","Predict")
    ),
    
    mainPanel(
      textOutput("result"),
      textOutput("confidence"),
      tableOutput("model_table")
    )
  )
)

server <- function(input, output){

  observeEvent(input$go,{

    tryCatch({

      new <- data.frame(
        total_clicks = input$clicks,
        avg_score = input$score,
        num_of_prev_attempts = input$attempts,
        studied_credits = input$credits,
        gender = as.numeric(input$gender),
        engagement_score = input$clicks * input$score
      )

      new_matrix <- data.matrix(new)

      # FORCE NUMERIC SCALAR
      pred_xgb <- as.numeric(predict(model_xgb, new_matrix))[1]
      pred_rf  <- as.numeric(predict(model_rf, new, type="prob")[,2])[1]
      pred_lgb <- as.numeric(predict(model_lgb, new_matrix))[1]

      stack_input <- data.frame(
        xgb = pred_xgb,
        rf = pred_rf,
        lgb = pred_lgb
      )

      pred_stack <- as.numeric(predict(stack_model, stack_input, type="response"))[1]

      final_pred <- ifelse(pred_stack > 0.5, "PASS", "FAIL")

      confidence <- ifelse(pred_stack > 0.5,
                           round(pred_stack * 100, 2),
                           round((1 - pred_stack) * 100, 2))

      output$result <- renderText({
        paste("Prediction:", final_pred)
      })

      output$confidence <- renderText({
        paste("Confidence:", confidence, "%")
      })

      output$model_table <- renderTable({
        data.frame(
          Model = c("XGBoost", "Random Forest", "LightGBM", "Stacking"),
          Prediction = c(
            ifelse(pred_xgb > 0.5, "PASS", "FAIL"),
            ifelse(pred_rf > 0.5, "PASS", "FAIL"),
            ifelse(pred_lgb > 0.5, "PASS", "FAIL"),
            ifelse(pred_stack > 0.5, "PASS", "FAIL")
          ),
          Probability = round(c(pred_xgb, pred_rf, pred_lgb, pred_stack), 3)
        )
      })

    }, error = function(e){
      print(e)   
    })

  })
}

shinyApp(ui, server)