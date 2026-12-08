# server.R
# Takes the input list from ui.R, filters the data, and builds the output list.

function(input, output, session) {

  # ---- Reactives: recomputed only when their inputs change ---------------
  filtered <- reactive({
    req(input$sites, input$dates)
    speed |>
      filter(site %in% input$sites,
             date >= input$dates[1],
             date <= input$dates[2])
  })

  # Readable name of the chosen metric, e.g. "Average speed (km/h)"
  metric_label <- reactive(names(metric_choices)[metric_choices == input$metric])

  # Speed metrics are in km/h, the others are percentages
  is_speed <- reactive(input$metric %in% c("AvgSpeed", "Pct85th"))
  unit     <- reactive(if (is_speed()) " km/h" else " percentage points")

  no_data_msg <- "No data for these choices. Pick at least one location and widen the date range."

  # ======================================================================
  # Tab 1: The story
  # ======================================================================
  phase_summary <- reactive({
    filtered() |>
      group_by(label, phase) |>
      summarise(value = mean(.data[[input$metric]], na.rm = TRUE),
                months = n(), .groups = "drop")
  })

  overall_summary <- reactive({
    phase_summary() |>
      group_by(phase) |>
      summarise(value = mean(value), .groups = "drop")
  })

  output$story_plot <- renderPlot({
    d <- phase_summary()
    validate(need(nrow(d) > 0, no_data_msg))
    overall <- overall_summary()

    p <- ggplot(d, aes(x = phase, y = value, group = label, colour = label)) +
      geom_line(alpha = 0.5) +
      geom_point(size = 3, alpha = 0.7) +
      geom_line(data = overall, aes(x = phase, y = value, group = 1),
                inherit.aes = FALSE, colour = "black", linewidth = 1.5) +
      geom_point(data = overall, aes(x = phase, y = value),
                 inherit.aes = FALSE, colour = "black", size = 5) +
      labs(title = paste(metric_label(), "before, during and after the speed cameras"),
           x = NULL, y = metric_label(), colour = "Camera location",
           caption = data_source) +
      theme_minimal(base_size = 14) +
      theme(legend.position = "bottom")

    if (is_speed()) {
      p <- p + geom_hline(yintercept = input$limit, colour = "red", linetype = "dotted") +
        annotate("text", x = 0.6, y = input$limit, label = paste(input$limit, "km/h"),
                 colour = "red", vjust = -0.5, hjust = 0)
    }
    p
  })

  output$story_text <- renderUI({
    o <- overall_summary()
    req(nrow(o) > 0)
    get <- function(ph) {
      v <- o$value[o$phase == ph]
      if (length(v) == 0) NA else v
    }
    before <- get("Before cameras"); during <- get("Cameras active"); after <- get("Cameras removed")
    f <- function(x) if (is.na(x)) "not in the selected dates" else paste0(round(x, 1), if (is_speed()) " km/h" else "%")

    change <- function(a, b, word) {
      if (is.na(a) || is.na(b)) return("")
      diff <- round(b - a, 1)
      paste0(" That is a ", ifelse(diff < 0, "drop", "rise"), " of ", abs(diff), unit(), " ", word, ".")
    }

    tagList(
      h4("What the numbers say"),
      tags$ul(
        tags$li(strong("Before cameras: "), f(before)),
        tags$li(strong("Cameras active: "), f(during), change(before, during, "once the cameras were switched on")),
        tags$li(strong("Cameras removed: "), f(after), change(during, after, "after the cameras were switched off"))
      )
    )
  })

  # ======================================================================
  # Tab 2: Over time
  # ======================================================================
  output$time_plot <- renderPlot({
    d <- filtered()
    validate(need(nrow(d) > 0, no_data_msg))

    p <- ggplot(d, aes(x = date, y = .data[[input$metric]], colour = label)) +
      geom_line(alpha = if (input$smooth) 0.25 else 0.8) +
      geom_point(size = 1, alpha = if (input$smooth) 0.25 else 0.8) +
      geom_vline(xintercept = c(install_date, removal_date), linetype = "dashed") +
      annotate("text", x = install_date, y = Inf, label = "Cameras on",
               vjust = 1.5, hjust = -0.05) +
      annotate("text", x = removal_date, y = Inf, label = "Cameras off",
               vjust = 1.5, hjust = 1.05) +
      labs(title = paste(metric_label(), "by month at each camera location"),
           x = "Month of data collection", y = metric_label(),
           colour = "Camera location", caption = data_source) +
      theme_minimal(base_size = 14) +
      theme(legend.position = "bottom")

    if (input$smooth) {
      p <- p + geom_smooth(method = "loess", formula = y ~ x, span = input$span,
                           se = FALSE, linewidth = 1.2)
    }
    if (is_speed()) {
      p <- p + geom_hline(yintercept = input$limit, colour = "red", linetype = "dotted")
    }
    p
  })

  # ======================================================================
  # Tab 3: Camera on vs off
  # ======================================================================
  cam_data <- reactive(filter(filtered(), !is.na(camera)))

  output$camera_plot <- renderPlot({
    d <- cam_data()
    validate(need(nrow(d) > 0, no_data_msg))

    if (input$plot_type == "box") {
      p <- ggplot(d, aes(x = camera, y = .data[[input$metric]], fill = camera)) +
        geom_boxplot(alpha = 0.6, outlier.shape = NA) +
        geom_jitter(width = 0.15, alpha = 0.3, size = 1) +
        labs(x = NULL, y = metric_label())
      if (is_speed()) p <- p + geom_hline(yintercept = input$limit, colour = "red", linetype = "dotted")
    } else {
      p <- ggplot(d, aes(x = .data[[input$metric]], fill = camera)) +
        geom_histogram(bins = input$bins, alpha = 0.6, position = "identity", colour = "white") +
        labs(x = metric_label(), y = "Number of months")
      if (is_speed()) p <- p + geom_vline(xintercept = input$limit, colour = "red", linetype = "dotted")
    }

    p +
      scale_fill_manual(values = c("Camera off" = "#d95f02", "Camera on" = "#1b9e77")) +
      labs(title = paste(metric_label(), "with the camera on vs off"),
           fill = "Camera status", caption = data_source) +
      theme_minimal(base_size = 14)
  })

  ttest_result <- reactive({
    d <- cam_data()
    counts <- table(d$camera)
    validate(need(all(counts >= 2),
                  "The t-test needs at least 2 months with the camera ON and 2 with it OFF. Widen the date range."))
    t.test(as.formula(paste(input$metric, "~ camera")), data = d)
  })

  output$ttest <- renderPrint(ttest_result())

  output$ttest_text <- renderUI({
    req(all(table(cam_data()$camera) >= 2))   # stay blank (the message above already explains)
    tt   <- ttest_result()
    diff <- unname(tt$estimate[1] - tt$estimate[2])     # mean(off) - mean(on)
    ci   <- round(tt$conf.int, 2)
    sig  <- tt$p.value < 0.05

    tagList(
      h4("In plain English"),
      p(HTML(paste0(
        "Measured as <b>", tolower(metric_label()), "</b>: the mean was <b>",
        round(tt$estimate[1], 1), "</b> with the camera off and <b>",
        round(tt$estimate[2], 1), "</b> with the camera on. The difference (off minus on) is <b>",
        round(diff, 2), unit(), "</b>, with a 95% confidence interval of ",
        ci[1], " to ", ci[2], "."))),
      p(if (sig) {
        paste0("The p-value is ", signif(tt$p.value, 3),
               ", which is below 0.05, so we reject H0. The data gives strong evidence that the mean is different when the camera is on. ",
               "The confidence interval does not include 0, which says the same thing.")
      } else {
        paste0("The p-value is ", signif(tt$p.value, 3),
               ", which is above 0.05, so we do not reject H0. With these choices there isn't enough evidence of a difference. ",
               "The confidence interval includes 0.")
      }),
      p(em("Caveat: the t-test assumes the months are independent. Here they aren't fully independent, because ",
           "they come from the same eight roads over time and the 'off' group mixes 2018-19 with 2025-26. ",
           "Treat the p-value as a rough guide, not as proof that the cameras caused the change."))
    )
  })

  # ======================================================================
  # Tab 4: Data
  # ======================================================================
  output$table <- renderDT({
    filtered() |>
      arrange(site, date) |>
      select(Site = site, Road = road, Period = phase, Camera = camera,
             Month = date, `Avg speed` = AvgSpeed, `85th pct speed` = Pct85th,
             `% complying` = PctCompliance, `% high-end speeders` = PctHighEndSpeeders)
  }, options = list(pageLength = 10), rownames = FALSE)
}
