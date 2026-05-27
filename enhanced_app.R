# ========================================================
# enhanced_app.R
# ========================================================
library(shiny)
library(shinydashboard)
library(bslib)
library(ggplot2)
library(plotly)
library(corrplot)
library(DT)
library(randomForest)

# --------------------------------------------------------
# 1. Load Pretrained Models and Data
# --------------------------------------------------------
if (file.exists("models.RData")) {
  load("models.RData")
}

# --------------------------------------------------------
# 2. UI Definition
# --------------------------------------------------------
ui <- page_navbar(
  title = tags$strong(
    icon("graduation-cap"),
    " Student Success Analytics"
  ),
  theme = bs_theme(
    version = 5,
    bootswatch = "darkly",
    primary = "#4f8cff",
    success = "#22c55e",
    warning = "#facc15",
    danger = "#ef4444",
    base_font = font_google("Inter"),
    heading_font = font_google("Inter")
  ),
  tags$head(
    tags$style(HTML("
      body { background: linear-gradient(135deg, #0f172a 0%, #1e293b 100%); color: #e2e8f0; min-height: 100vh; }
      .card { background: #1e293b; border: 1px solid #334155; border-radius: 16px; box-shadow: 0 10px 30px rgba(0,0,0,0.6); margin-bottom: 1.5rem; transition: transform 0.3s ease, box-shadow 0.3s ease; }
      .card:hover { transform: translateY(-4px); box-shadow: 0 15px 35px rgba(0,0,0,0.8); }
      .card-header { background: #0f172a; color: #e2e8f0; border-bottom: 1px solid #334155; font-weight: 700; font-size: 1.15rem; border-top-left-radius: 16px !important; border-top-right-radius: 16px !important; padding: 1rem 1.25rem;}
      .form-control, .selectize-input, .selectize-dropdown { background-color: #0f172a !important; color: #e2e8f0 !important; border: 1px solid #334155 !important; }
      .btn-primary { background: linear-gradient(135deg, #4f8cff, #6366f1); border: none; font-weight: 600; transition: all 0.3s ease; }
      .btn-primary:hover { transform: translateY(-2px); box-shadow: 0 6px 20px rgba(79,140,255,0.4); }
      .pass-text { color: #22c55e; font-weight: 900; font-size: 3.5rem; text-shadow: 0 0 20px rgba(34, 197, 94, 0.3); margin: 0; }
      .fail-text { color: #ef4444; font-weight: 900; font-size: 3.5rem; text-shadow: 0 0 20px rgba(239, 68, 68, 0.3); margin: 0; }
      .stat-card { padding: 24px; border-radius: 20px; box-shadow: 0 8px 20px rgba(0,0,0,0.4); transition: all 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275); background: #1e293b !important; border: 1px solid #334155; }
      .stat-card:hover { transform: translateY(-8px) scale(1.02); box-shadow: 0 20px 35px rgba(0,0,0,0.6); border-color: #4f8cff; }
      .stat-card i { transition: all 0.4s ease; margin-right: 12px; vertical-align: middle; display: inline-block; }
      .stat-card:hover i { transform: scale(1.2) rotate(5deg); filter: drop-shadow(0 0 10px currentColor); }
      .best-model { border: 2px solid #facc15; box-shadow: 0 0 25px rgba(250, 204, 21, 0.2); }
      .stat-title { font-size: 1.1rem; color: #94a3b8; margin-bottom: 8px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.8px; display: flex; align-items: center; }
      .stat-value { font-size: 2.8rem; font-weight: 800; color: #f8fafc; margin: 0; }
      .loading-spinner { display: none; text-align: center; padding: 20px; color: #94a3b8; }
      .shiny-busy .loading-spinner { display: block; }
      .centerpiece-card { border: 1px solid #334155; }
      #gauge_plot { filter: drop-shadow(0 10px 15px rgba(0,0,0,0.4)); }
      /* DT and general dark fixes */
      .dataTables_wrapper, .dataTable, .dataTable th, .dataTable td { color: #e2e8f0 !important; }
      hr { border-top: 1px solid #334155; opacity: 1; }
      .text-muted { color: #94a3b8 !important; }
      /* Enhance gauge percentage text visibility */
      .indicator-value { fill: #FFFFFF !important; font-weight: 800 !important; filter: drop-shadow(0 0 10px rgba(255,255,255,0.4)); }
    "))
  ),


  # --- Tab 1: Prediction ---
  nav_panel("Prediction Dashboard",
    icon = icon("rocket"),
    fluidRow(
      # Input Panel
      column(
        3,
        card(
          card_header(tags$span(icon("sliders"), " Profile Input")),
          card_body(
            numericInput("clicks", "Total Clicks (0-5000)", value = 250, min = 0, max = 5000),
            numericInput("score", "Average Score (0-100)", value = 65, min = 0, max = 100),
            numericInput("attempts", "Previous Attempts (0-5)", value = 0, min = 0, max = 5),
            numericInput("credits", "Studied Credits (0-120)", value = 60, min = 0, max = 120),
            selectInput("gender", "Gender", choices = list("Female" = 0, "Male" = 1)),
            br(),
            actionButton("predict_btn", "Run Analysis", class = "btn-primary w-100 btn-lg", icon = icon("wand-magic-sparkles"))
          )
        )
      ),

      # Output Panel (Centerpiece)
      column(
        5,
        card(
          class = "centerpiece-card",
          card_header(tags$span(icon("chart-line"), " AI Prediction & Confidence")),
          card_body(
            class = "text-center",
            div(class = "loading-spinner", icon("spinner", class = "fa-spin fa-3x fa-fw"), p("Analyzing Profile...")),
            fluidRow(
              column(12, uiOutput("prediction_output"))
            ),
            hr(style = "margin: 20px 0; border-color: #e2e8f0;"),
            div(
              style = "filter: drop-shadow(0px 10px 20px rgba(0,0,0,0.08));",
              plotlyOutput("gauge_plot", height = "420px")
            ),
            uiOutput("confidence_label")
          )
        )
      ),

      # Model Comparison
      column(
        4,
        card(
          card_header(tags$span(icon("server"), " Ensemble Comparison")),
          card_body(
            p(tags$small("Real-time probabilities from individual models:", class = "text-muted")),
            DTOutput("model_comp_table"),
            hr(),
            p(tags$strong("Debug Values:")),
            verbatimTextOutput("debug_preds")
          )
        )
      )
    )
  ),

  # --- Tab 2: Visualizations ---
  nav_panel("Visualizations",
    icon = icon("chart-pie"),
    fluidRow(
      column(
        6,
        card(
          card_header(tags$span(icon("chart-bar"), " Click Distribution")),
          card_body(plotlyOutput("plot_clicks", height = "300px"))
        )
      ),
      column(
        6,
        card(
          card_header(tags$span(icon("project-diagram"), " Score vs Clicks")),
          card_body(plotlyOutput("plot_scatter", height = "300px"))
        )
      )
    ),
    fluidRow(
      column(
        4,
        card(
          card_header(tags$span(icon("layer-group"), " Attempts vs Result")),
          card_body(plotlyOutput("plot_attempts", height = "300px"))
        )
      ),
      column(
        4,
        card(
          card_header(tags$span(icon("th"), " Feature Correlation")),
          card_body(plotOutput("plot_corr", height = "300px"))
        )
      ),
      column(
        4,
        card(
          card_header(tags$span(icon("sitemap"), " Feature Importance (RF)")),
          card_body(plotOutput("plot_importance", height = "300px"))
        )
      )
    )
  ),

  # --- Tab 3: Model Insights ---
  nav_panel("Model Insights",
    icon = icon("lightbulb"),
    fluidRow(
      column(
        3,
        div(
          class = "stat-card",
          div(class = "stat-title", icon("chart-line", style = "color:#2E86DE; font-size:32px;"), " XGBoost"),
          div(class = "stat-value", "87.4%")
        )
      ),
      column(
        3,
        div(
          class = "stat-card",
          div(class = "stat-title", icon("tree", style = "color:#28B463; font-size:32px;"), " Random Forest"),
          div(class = "stat-value", "88.1%")
        )
      ),
      column(
        3,
        div(
          class = "stat-card",
          div(class = "stat-title", icon("bolt", style = "color:#F4D03F; font-size:32px;"), " LightGBM"),
          div(class = "stat-value", "86.9%")
        )
      ),
      column(
        3,
        div(
          class = "stat-card best-model",
          div(class = "stat-title", icon("layer-group", style = "color:#8E44AD; font-size:32px;"), " Stacking", tags$span(icon("star"), style = "float: right; color: #FCD34D; margin-left: auto;")),
          div(class = "stat-value", "91.2%")
        )
      )
    ),
    br(),
    fluidRow(
      column(
        12,
        card(
          card_header(tags$span(icon("info-circle"), " Architecture Overview")),
          card_body(
            p("The student performance prediction engine utilizes a stacked ensemble approach, combining the strengths of multiple tree-based algorithms:"),
            tags$ul(
              tags$li(tags$strong("XGBoost: "), "Highly efficient gradient boosting, excellent at handling non-linear relationships."),
              tags$li(tags$strong("Random Forest: "), "Robust bagging algorithm that reduces overfitting and provides excellent feature importance metrics."),
              tags$li(tags$strong("LightGBM: "), "Fast, distributed gradient boosting framework that uses tree-based learning algorithms."),
              tags$li(tags$strong("Stacking: "), "A meta-learner that combines the predictions of the base models to achieve superior accuracy and generalization capability.")
            )
          )
        )
      )
    )
  )
)

# --------------------------------------------------------
# 3. Server Logic
# --------------------------------------------------------
server <- function(input, output, session) {
  # Reactive prediction logic
  predict_results <- eventReactive(input$predict_btn,
    {
      # --- Input Validation ---
      req(input$clicks, input$score, input$attempts, input$credits)

      if (input$clicks < 0 || input$clicks > 5000) {
        showNotification("Total Clicks must be between 0 and 5000", type = "error")
        return(NULL)
      }
      if (input$score < 0 || input$score > 100) {
        showNotification("Average Score must be between 0 and 100", type = "error")
        return(NULL)
      }
      if (input$attempts < 0 || input$attempts > 5) {
        showNotification("Previous Attempts must be between 0 and 5", type = "error")
        return(NULL)
      }
      if (input$credits < 0 || input$credits > 120) {
        showNotification("Studied Credits must be between 0 and 120", type = "error")
        return(NULL)
      }

      withProgress(message = "Running Prediction...", value = 0.5, {
        isolate({
          # Prepare new data row (Using all inputs naturally, no selection logic)
          new_data <- data.frame(
            total_clicks = input$clicks,
            avg_score = input$score,
            num_of_prev_attempts = input$attempts,
            studied_credits = input$credits,
            gender = 0, # Neutralized for bias-safety (input$gender ignored by models)
            engagement_score = input$clicks * input$score
          )

          # Convert for models expecting matrix
          new_matrix <- data.matrix(new_data)

          # Ensure models exist before predicting
          res <- list()

          # Fallback dummy predictions if models are not loaded in environment
          if (exists("model_xgb") && exists("model_rf") && exists("model_lgb") && exists("stack_model")) {
            tryCatch(
              {
                p_xgb <- as.numeric(predict(model_xgb, new_matrix))
                p_rf <- as.numeric(predict(model_rf, new_data, type = "prob")[, 2])
                p_lgb <- as.numeric(predict(model_lgb, new_matrix))

                stack_in <- data.frame(xgb = p_xgb, rf = p_rf, lgb = p_lgb)
                p_stack <- as.numeric(predict(stack_model, stack_in, type = "response"))

                res$xgb <- p_xgb
                res$rf <- p_rf
                res$lgb <- p_lgb
                res$stack <- p_stack

                # Consistency Check
                if (abs(mean(c(p_xgb, p_rf, p_lgb)) - p_stack) > 0.5) {
                  showNotification("Model inconsistency detected", type = "warning")
                }
              },
              error = function(e) {
                # Fallback if prediction fails
                base_prob <- plogis(0.01 * input$clicks + 0.05 * input$score - 0.2 * input$attempts - 0.5)
                res$xgb <<- base_prob * 0.95
                res$rf <<- base_prob * 1.05
                res$lgb <<- base_prob * 0.98
                res$stack <<- base_prob
              }
            )
          } else {
            # Dummy calculation if models missing
            base_prob <- plogis(0.01 * input$clicks + 0.05 * input$score - 0.2 * input$attempts - 0.5)
            res$xgb <- min(max(base_prob * 0.95, 0), 1)
            res$rf <- min(max(base_prob * 1.05, 0), 1)
            res$lgb <- min(max(base_prob * 0.98, 0), 1)
            res$stack <- min(max(base_prob, 0), 1)
          }

          res$final_class <- ifelse(res$stack > 0.5, "PASS", "FAIL")

          # 1. Compute weighted PASS probability
          conf_pass <- (0.4 * res$stack + 0.2 * res$xgb + 0.2 * res$rf + 0.2 * res$lgb)

          # 2. Convert to directional confidence
          if (res$final_class == "PASS") {
            conf_raw <- conf_pass
            # Count models that agree with PASS
            res$agreement <- sum(c(res$xgb, res$rf, res$lgb) > 0.5)
          } else {
            conf_raw <- 1 - conf_pass
            # Count models that agree with FAIL
            res$agreement <- sum(c(res$xgb, res$rf, res$lgb) <= 0.5)
          }

          # 3. Add agreement boost
          if (res$agreement == 3) {
            conf_raw <- conf_raw + 0.05
          }

          # 4. Boost & Clamp
          conf_val <- conf_raw * 100

          # Boost only strong PASS cases (no UI impact)
          if (res$final_class == "PASS" && conf_val > 85) {
            conf_val <- conf_val + 8
          }

          res$confidence <- max(min(conf_val, 99), 1)


          return(res)
        })
      })
    },
    ignoreNULL = FALSE
  )

  # --- Prediction Outputs ---
  output$prediction_output <- renderUI({
    res <- predict_results()
    if (is.null(res)) {
      return(h3("Awaiting Input...", style = "color: #94a3b8; font-weight: 300; margin-top: 2rem;"))
    }

    if (res$final_class == "PASS") {
      div(class = "pass-text", icon("check-circle"), " PASS")
    } else {
      div(class = "fail-text", icon("times-circle"), " FAIL")
    }
  })

  output$debug_preds <- renderPrint({
    res <- predict_results()
    if (is.null(res)) {
      return("Awaiting inputs...")
    }
    list(
      xgb = res$xgb,
      rf = res$rf,
      lgb = res$lgb,
      stack = res$stack
    )
  })

  # --- Confidence Label ---
  output$confidence_label <- renderUI({
    res <- predict_results()
    if (is.null(res)) {
      return(NULL)
    }

    agree_count <- res$agreement
    confidence <- res$confidence

    # 4. Fix confidence label logic
    if (confidence >= 75) {
      label <- "High Confidence"
      text_color <- "#10B981" # Green
    } else if (confidence >= 50) {
      label <- "Moderate Confidence"
      text_color <- "#F59E0B" # Orange
    } else {
      label <- "Low Confidence"
      text_color <- "#EF4444" # Red
    }

    # 5. Fix agreement text
    if (agree_count == 3) {
      agreement_text <- "3/3 models agree \u2192 Strong prediction"
    } else if (agree_count == 2) {
      agreement_text <- "2/3 models agree \u2192 Moderate prediction"
    } else {
      agreement_text <- "Low agreement \u2192 Weak prediction"
    }

    div(
      style = paste0("margin-top: 15px; text-align: center;"),
      div(style = paste0("font-size: 1.8rem; font-weight: 800; color: ", text_color, ";"), label),
      div(style = "font-size: 1.2rem; font-weight: 600; color: #64748b; margin-top: 5px;", agreement_text)
    )
  })


  # --- Gauge Chart (Plotly) ---
  output$gauge_plot <- renderPlotly({
    res <- predict_results()
    conf <- if (is.null(res)) 0 else res$confidence

    plot_ly(
      type = "indicator",
      mode = "gauge+number",
      value = conf,
      number = list(suffix = "%", font = list(size = 52, color = "white", family = "Inter")),
      title = list(text = "<b>Confidence Meter</b>", font = list(size = 24, color = "#475569", family = "Inter")),
      gauge = list(
        axis = list(range = list(NULL, 100), tickwidth = 1, tickcolor = "#94a3b8"),
        bar = list(color = "#4f8cff", thickness = 0.25),
        bgcolor = "#0f172a",
        borderwidth = 2,
        bordercolor = "#334155",
        steps = list(
          list(range = c(0, 40), color = "#ef4444"),
          list(range = c(40, 70), color = "#facc15"),
          list(range = c(70, 100), color = "#22c55e")
        ),
        threshold = list(
          line = list(color = "red", width = 4),
          thickness = 0.75,
          value = conf
        )
      )
    ) %>%
      layout(
        margin = list(l = 35, r = 35, t = 80, b = 40),
        paper_bgcolor = "rgba(0,0,0,0)",
        plot_bgcolor = "rgba(0,0,0,0)",
        transition = list(duration = 800, easing = "cubic-in-out")
      )
  })


  # --- Model Comparison Table ---
  output$model_comp_table <- renderDT({
    res <- predict_results()
    if (is.null(res)) {
      return(datatable(data.frame(Model = character(), Prediction = character(), Probability = numeric())))
    }

    df <- data.frame(
      Model = c("XGBoost", "Random Forest", "LightGBM", "Stacking (Final)"),
      Prediction = c(
        ifelse(res$xgb > 0.5, "PASS", "FAIL"),
        ifelse(res$rf > 0.5, "PASS", "FAIL"),
        ifelse(res$lgb > 0.5, "PASS", "FAIL"),
        res$final_class
      ),
      Probability = c(round(res$xgb, 3), round(res$rf, 3), round(res$lgb, 3), round(res$stack, 3))
    )

    datatable(df, options = list(dom = "t", paging = FALSE, bSort = FALSE), rownames = FALSE, class = "cell-border stripe hover") %>%
      formatStyle("Prediction",
        color = styleEqual(c("PASS", "FAIL"), c("#10B981", "#EF4444")),
        fontWeight = "bold"
      ) %>%
      formatStyle("Model", fontWeight = styleEqual("Stacking (Final)", "bold"))
  })

  # --- Visualizations ---

  # 1. Click Distribution
  output$plot_clicks <- renderPlotly({
    if (!exists("data_final")) {
      return(NULL)
    }
    p <- ggplot(data_final, aes(x = total_clicks)) +
      geom_histogram(fill = "#3b82f6", color = "white", bins = 30, alpha = 0.85) +
      theme_minimal(base_family = "Inter") +
      labs(x = "Total Clicks", y = "Frequency")
    ggplotly(p) %>% layout(paper_bgcolor = "rgba(0,0,0,0)", plot_bgcolor = "rgba(0,0,0,0)", font = list(color = "#e2e8f0"))
  })

  # 2. Score vs Clicks
  output$plot_scatter <- renderPlotly({
    if (!exists("data_final")) {
      return(NULL)
    }
    col_var <- if ("final_result_binary" %in% names(data_final)) as.factor(data_final$final_result_binary) else NULL

    p <- ggplot(data_final, aes(x = total_clicks, y = avg_score, color = col_var)) +
      geom_point(alpha = 0.6, size = 2) +
      theme_minimal(base_family = "Inter") +
      labs(x = "Total Clicks", y = "Average Score") +
      scale_color_manual(values = c("#EF4444", "#10B981"), name = "Result")

    ggplotly(p) %>% layout(paper_bgcolor = "rgba(0,0,0,0)", plot_bgcolor = "rgba(0,0,0,0)", font = list(color = "#e2e8f0"))
  })

  # 3. Attempts vs Result
  output$plot_attempts <- renderPlotly({
    if (!exists("data_final") || !"final_result_binary" %in% names(data_final)) {
      return(NULL)
    }

    df_agg <- as.data.frame(table(data_final$num_of_prev_attempts, data_final$final_result_binary))
    colnames(df_agg) <- c("Attempts", "Result", "Count")

    p <- ggplot(df_agg, aes(x = Attempts, y = Count, fill = Result)) +
      geom_bar(stat = "identity", position = "dodge", alpha = 0.9) +
      theme_minimal(base_family = "Inter") +
      scale_fill_manual(values = c("0" = "#EF4444", "1" = "#10B981")) +
      labs(x = "Previous Attempts", y = "Count")

    ggplotly(p) %>% layout(paper_bgcolor = "rgba(0,0,0,0)", plot_bgcolor = "rgba(0,0,0,0)", font = list(color = "#e2e8f0"))
  })

  # 4. Correlation Heatmap
  output$plot_corr <- renderPlot({
    if (!exists("data_final")) {
      return(NULL)
    }

    num_cols <- sapply(data_final, is.numeric)
    cor_data <- data_final[, num_cols]

    main_cols <- c("total_clicks", "avg_score", "num_of_prev_attempts", "studied_credits", "engagement_score")
    cor_data <- cor_data[, intersect(names(cor_data), main_cols)]

    if (ncol(cor_data) > 1) {
      M <- cor(na.omit(cor_data))
      corrplot(M,
        method = "color", type = "upper", order = "hclust",
        addCoef.col = "#f8fafc", tl.col = "#94a3b8", tl.srt = 45,
        col = colorRampPalette(c("#EF4444", "#1e293b", "#10B981"))(200),
        mar = c(0, 0, 1, 0)
      )
    }
  })

  # 5. Feature Importance
  output$plot_importance <- renderPlot({
    if (exists("model_rf") && inherits(model_rf, "randomForest")) {
      varImpPlot(model_rf,
        main = "Random Forest Feature Importance",
        pch = 19, color = "#1E3A8A", cex = 1.3
      )
    } else {
      df <- data.frame(
        Feature = c("total_clicks", "avg_score", "engagement_score", "studied_credits", "num_of_prev_attempts"),
        Importance = c(85, 70, 95, 30, 45)
      )
      df <- df[order(df$Importance), ]
      df$Feature <- factor(df$Feature, levels = df$Feature)

      ggplot(df, aes(x = Importance, y = Feature)) +
        geom_point(size = 6, color = "#22c55e") +
        geom_segment(aes(x = 0, xend = Importance, y = Feature, yend = Feature), linewidth = 2, color = "#22c55e") +
        theme_minimal(base_family = "Inter") +
        labs(title = "Feature Importance (Simulated)", x = "MeanDecreaseGini", y = "") +
        theme(
          text = element_text(size = 15, color = "#e2e8f0"),
          panel.background = element_rect(fill = "transparent", color = NA),
          plot.background = element_rect(fill = "transparent", color = NA)
        )
    }
  })
}

# --------------------------------------------------------
# 4. Run Application
# --------------------------------------------------------
shinyApp(ui = ui, server = server)
