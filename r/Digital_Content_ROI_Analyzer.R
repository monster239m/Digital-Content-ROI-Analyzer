# Digital Content ROI Analyzer
# Beginner-friendly, reproducible script that builds analysis outputs
# and exports assets for a static web dashboard.

# -----------------------------
# 0) Libraries and reproducibility
# -----------------------------
required_packages <- c(
  "dplyr", "tidyr", "ggplot2", "plotly", "corrplot",
  "htmlwidgets", "jsonlite", "readr", "scales"
)

# Use a writable user library on Windows (no admin required).
user_lib <- Sys.getenv("R_LIBS_USER")
if (user_lib == "") {
  user_lib <- file.path(Sys.getenv("USERPROFILE"), "Documents", "R", "win-library", paste0(R.version$major, ".", strsplit(R.version$minor, "\\.")[[1]][1]))
}
if (!dir.exists(user_lib)) {
  dir.create(user_lib, recursive = TRUE, showWarnings = FALSE)
}
.libPaths(c(user_lib, .libPaths()))

missing_packages <- required_packages[!sapply(required_packages, requireNamespace, quietly = TRUE)]
if (length(missing_packages) > 0) {
  install.packages(missing_packages, repos = "https://cloud.r-project.org", lib = user_lib)
}

suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(ggplot2)
  library(plotly)
  library(corrplot)
  library(htmlwidgets)
  library(jsonlite)
  library(readr)
  library(scales)
})

set.seed(2025)

# -----------------------------
# 0.1) Project folders
# -----------------------------
project_root <- normalizePath(file.path(getwd(), ".."), winslash = "/", mustWork = FALSE)
if (!dir.exists(file.path(project_root, "r"))) {
  project_root <- normalizePath(getwd(), winslash = "/", mustWork = FALSE)
}

r_dir <- file.path(project_root, "r")
web_dir <- file.path(project_root, "web")
assets_dir <- file.path(web_dir, "assets")
plots_dir <- file.path(assets_dir, "plots")
tables_dir <- file.path(assets_dir, "tables")
interactive_dir <- file.path(assets_dir, "interactive")

dir.create(r_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(web_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(assets_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(plots_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(tables_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(interactive_dir, recursive = TRUE, showWarnings = FALSE)

# -----------------------------
# 1) Data creation
# Unit 1: Data creation and preparation
# -----------------------------
n_posts <- 500

topic_probs <- c(0.34, 0.33, 0.33)
type_probs <- c(0.38, 0.32, 0.30)

content_data <- tibble(
  post_id = 1:n_posts,
  content_topic = sample(c("Tech", "Health", "Finance"), size = n_posts, replace = TRUE, prob = topic_probs),
  content_type = sample(c("How-to", "News", "Opinion"), size = n_posts, replace = TRUE, prob = type_probs),
  publish_day = sample(c("Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"),
    size = n_posts, replace = TRUE
  ),
  has_image = sample(c(TRUE, FALSE), size = n_posts, replace = TRUE, prob = c(0.62, 0.38)),
  word_count = sample(300:3000, size = n_posts, replace = TRUE),
  publish_hour = sample(0:23, size = n_posts, replace = TRUE)
) %>%
  mutate(
    base_views = round(rlnorm(n_posts, meanlog = 9, sdlog = 0.75)),
    views = pmin(pmax(base_views + if_else(has_image, 1500, 0) + if_else(content_type == "How-to", 1200, 0), 100), 50000),
    shares = pmin(
      pmax(round(views * runif(n_posts, 0.03, 0.12) + rnorm(n_posts, 0, 80)), 0),
      5000
    ),
    comments = pmin(
      pmax(round(shares * runif(n_posts, 0.08, 0.35) + rnorm(n_posts, 0, 20)), 0),
      800
    )
  ) %>%
  select(-base_views)

# Intentionally inject 5% missing values in shares
missing_count <- round(0.05 * n_posts)
missing_rows <- sample(content_data$post_id, size = missing_count, replace = FALSE)
content_data$shares[content_data$post_id %in% missing_rows] <- NA_integer_

# Intentionally inject two extreme outliers in views
outlier_rows <- sample(setdiff(content_data$post_id, missing_rows), size = 2, replace = FALSE)
content_data$views[content_data$post_id == outlier_rows[1]] <- 500000L
content_data$views[content_data$post_id == outlier_rows[2]] <- 600000L

# -----------------------------
# 2) Data manipulation
# Unit 1: Data manipulation with dplyr/tidyr
# -----------------------------
clean_data <- content_data %>%
  group_by(content_topic) %>%
  mutate(shares = if_else(is.na(shares), as.integer(median(shares, na.rm = TRUE)), shares)) %>%
  ungroup() %>%
  mutate(
    engagement_score = (shares * 2) + comments,
    roi_category = cut(
      engagement_score,
      breaks = quantile(engagement_score, probs = seq(0, 1, 0.25), na.rm = TRUE),
      include.lowest = TRUE,
      labels = c("Low", "Medium", "High", "Top")
    )
  )

topic_type_summary <- clean_data %>%
  group_by(content_topic, content_type) %>%
  summarise(
    mean_views = mean(views),
    mean_engagement_score = mean(engagement_score),
    total_posts = n(),
    .groups = "drop"
  ) %>%
  arrange(content_topic, content_type)

write_csv(clean_data, file.path(tables_dir, "clean_data.csv"))
write_csv(topic_type_summary, file.path(tables_dir, "topic_type_summary.csv"))

# -----------------------------
# 3) Descriptive stats and hypothesis tests
# Unit 2: Hypothesis testing and modeling
# -----------------------------
t_data <- clean_data %>%
  filter(content_type %in% c("How-to", "News")) %>%
  mutate(content_type = droplevels(factor(content_type)))

t_test_result <- t.test(engagement_score ~ content_type, data = t_data, var.equal = FALSE)
anova_model <- aov(views ~ content_topic, data = clean_data)
anova_table <- summary(anova_model)[[1]]

lm_model <- lm(views ~ word_count + has_image + publish_hour + engagement_score, data = clean_data)
lm_summary <- summary(lm_model)

t_reject <- t_test_result$p.value < 0.05
anova_reject <- anova_table[["Pr(>F)"]][1] < 0.05

t_interpretation <- if (t_reject) {
  "Reject H0: mean engagement differs between How-to and News posts."
} else {
  "Fail to reject H0: no statistically significant engagement difference between How-to and News posts."
}

anova_interpretation <- if (anova_reject) {
  "Reject H0: at least one content topic has a different mean view count."
} else {
  "Fail to reject H0: mean views are not significantly different across topics."
}

lm_r2 <- unname(lm_summary$r.squared)
lm_adj_r2 <- unname(lm_summary$adj.r.squared)

# -----------------------------
# 4) Outlier analysis and transformations
# Unit 3: Outlier detection and transformation
# -----------------------------
q1 <- quantile(clean_data$views, 0.25)
q3 <- quantile(clean_data$views, 0.75)
iqr_value <- q3 - q1
lower_bound <- q1 - 1.5 * iqr_value
upper_bound <- q3 + 1.5 * iqr_value

iqr_outliers <- clean_data %>%
  filter(views < lower_bound | views > upper_bound)

top_1pct_threshold <- quantile(clean_data$views, 0.99)
data_without_top_1pct <- clean_data %>%
  filter(views <= top_1pct_threshold)

avg_with_outliers <- clean_data %>%
  group_by(content_topic) %>%
  summarise(avg_views = mean(views), .groups = "drop") %>%
  mutate(dataset = "With outliers")

avg_without_outliers <- data_without_top_1pct %>%
  group_by(content_topic) %>%
  summarise(avg_views = mean(views), .groups = "drop") %>%
  mutate(dataset = "Without top 1%")

outlier_comparison <- bind_rows(avg_with_outliers, avg_without_outliers) %>%
  select(dataset, content_topic, avg_views) %>%
  arrange(content_topic, dataset)

write_csv(outlier_comparison, file.path(tables_dir, "outlier_comparison.csv"))

clean_data <- clean_data %>%
  mutate(log10_views = log10(views))

# -----------------------------
# 5) Visualizations
# Unit 4: Data visualization with ggplot2 + plotly
# -----------------------------
theme_set(theme_minimal(base_size = 12))

# Scatter with regression line
plot_scatter <- ggplot(clean_data, aes(x = engagement_score, y = views, color = content_type)) +
  geom_point(alpha = 0.65, size = 2) +
  geom_smooth(method = "lm", se = FALSE, linewidth = 0.8) +
  scale_y_continuous(labels = comma) +
  labs(
    title = "Engagement Score vs Views by Content Type",
    x = "Engagement Score",
    y = "Views",
    color = "Content Type"
  )

ggsave(file.path(plots_dir, "scatter_engagement_vs_views.png"), plot_scatter, width = 9, height = 5.5, dpi = 120)

# Interactive bonus plot
plot_scatter_interactive <- ggplotly(plot_scatter)
saveWidget(
  plot_scatter_interactive,
  file = file.path(interactive_dir, "scatter_interactive.html"),
  selfcontained = FALSE
)

# Mean views with SE error bars
summary_bar <- clean_data %>%
  group_by(content_topic) %>%
  summarise(
    mean_views = mean(views),
    se_views = sd(views) / sqrt(n()),
    .groups = "drop"
  )

plot_bar <- ggplot(summary_bar, aes(x = content_topic, y = mean_views, fill = content_topic)) +
  geom_col(width = 0.65, show.legend = FALSE) +
  geom_errorbar(aes(ymin = mean_views - se_views, ymax = mean_views + se_views), width = 0.16) +
  scale_y_continuous(labels = comma) +
  labs(
    title = "Average Views by Content Topic (with Standard Error)",
    x = "Content Topic",
    y = "Mean Views"
  )

ggsave(file.path(plots_dir, "bar_mean_views_se.png"), plot_bar, width = 8.5, height = 5, dpi = 120)

# Boxplot engagement by has_image
plot_box_image <- ggplot(clean_data, aes(x = as.factor(has_image), y = engagement_score, fill = as.factor(has_image))) +
  geom_boxplot(alpha = 0.85, show.legend = FALSE) +
  labs(
    title = "Engagement Score by Image Usage",
    x = "Has Image",
    y = "Engagement Score"
  )

ggsave(file.path(plots_dir, "box_engagement_has_image.png"), plot_box_image, width = 8, height = 5, dpi = 120)

# Histogram before/after log10
plot_hist_before <- ggplot(clean_data, aes(x = views)) +
  geom_histogram(bins = 35, fill = "#1f77b4", color = "white") +
  scale_x_continuous(labels = comma) +
  labs(
    title = "Distribution of Raw Views (Right-Skewed)",
    x = "Views",
    y = "Frequency"
  )

plot_hist_after <- ggplot(clean_data, aes(x = log10_views)) +
  geom_histogram(bins = 35, fill = "#2ca02c", color = "white") +
  labs(
    title = "Distribution of log10(Views) (Reduced Skew)",
    x = "log10(Views)",
    y = "Frequency"
  )

ggsave(file.path(plots_dir, "hist_views_before.png"), plot_hist_before, width = 8.5, height = 4.8, dpi = 120)
ggsave(file.path(plots_dir, "hist_views_after.png"), plot_hist_after, width = 8.5, height = 4.8, dpi = 120)

# Density plot by content topic
plot_density <- ggplot(clean_data, aes(x = engagement_score, color = content_topic, fill = content_topic)) +
  geom_density(alpha = 0.2) +
  labs(
    title = "Engagement Score Density by Content Topic",
    x = "Engagement Score",
    y = "Density",
    color = "Content Topic",
    fill = "Content Topic"
  )

ggsave(file.path(plots_dir, "density_engagement_by_topic.png"), plot_density, width = 9, height = 5.5, dpi = 120)

# Correlation heatmap
corr_df <- clean_data %>%
  select(views, shares, comments, word_count, engagement_score)
corr_matrix <- cor(corr_df, use = "complete.obs")

png(file.path(plots_dir, "correlation_heatmap.png"), width = 900, height = 700, res = 120)
corrplot(corr_matrix, method = "color", type = "upper", addCoef.col = "black", tl.col = "black", number.cex = 0.7)
title("Correlation Heatmap: Key Numeric Variables")
dev.off()

# Boxplot for outlier detection
plot_box_views <- ggplot(clean_data, aes(y = views)) +
  geom_boxplot(fill = "#ff7f0e", alpha = 0.7) +
  scale_y_continuous(labels = comma) +
  labs(
    title = "Views Boxplot for Outlier Detection (IQR Method)",
    x = "",
    y = "Views"
  )

ggsave(file.path(plots_dir, "box_views_outliers.png"), plot_box_views, width = 6.5, height = 5, dpi = 120)

# -----------------------------
# 6) Business correspondence
# Unit 5: Business communication
# -----------------------------
today_date <- format(Sys.Date(), "%d %B %Y")

howto_mean <- mean(t_data$engagement_score[t_data$content_type == "How-to"])
news_mean <- mean(t_data$engagement_score[t_data$content_type == "News"])

image_t <- t.test(engagement_score ~ has_image, data = clean_data)
image_recommendation <- if (image_t$p.value < 0.05) {
  "Image-supported posts show a statistically significant engagement lift."
} else {
  "The image effect is not statistically significant in this sample."
}

memo_text <- paste0(
  "Date: ", today_date, "\n\n",
  "To: Digital Content Manager\n",
  "From: Data Analytics Team\n",
  "Subject: Digital Content ROI Analyzer Findings\n\n",
  "Dear Digital Content Manager,\n\n",
  "We analyzed 500 blog posts to evaluate engagement and return potential across topics and formats. ",
  "The How-to versus News t-test produced p-value = ", formatC(t_test_result$p.value, format = "f", digits = 4),
  ", with average engagement scores of ", round(howto_mean, 1), " and ", round(news_mean, 1),
  ", respectively. This means ", ifelse(t_reject, "How-to content performs significantly differently from News content", "there is no statistically significant difference between the two formats"),
  " at the 5% significance level.\n\n",
  "Our topic-level ANOVA for views reported p-value = ", formatC(anova_table[["Pr(>F)"]][1], format = "f", digits = 4),
  ", indicating ", ifelse(anova_reject, "meaningful variation in average views across content topics", "no strong evidence of topic-level view differences"),
  ". The image analysis (t-test on engagement by has_image) gave p-value = ", formatC(image_t$p.value, format = "f", digits = 4),
  ". ", image_recommendation, " We recommend maintaining or increasing image usage, especially in high-value posts.\n\n",
  "Outlier review identified extreme viral posts that inflate average view metrics. ",
  "For strategic planning, use both full-data and outlier-trimmed benchmarks; the trimmed view is more stable for routine forecasting, while viral-post tracking should remain a separate growth KPI.\n\n",
  "Sincerely,\n",
  "Mithun - Analyst\n"
)

writeLines(memo_text, con = file.path(tables_dir, "business_memo.txt"))

# -----------------------------
# 7) Interpretations and export for web
# -----------------------------
lm_coeff <- as.data.frame(lm_summary$coefficients)
lm_coeff$term <- rownames(lm_coeff)
rownames(lm_coeff) <- NULL
lm_coeff <- lm_coeff %>%
  rename(
    estimate = Estimate,
    std_error = `Std. Error`,
    t_value = `t value`,
    p_value = `Pr(>|t|)`
  ) %>%
  select(term, estimate, std_error, t_value, p_value)

write_csv(lm_coeff, file.path(tables_dir, "linear_model_coefficients.csv"))

key_metrics <- list(
  dataset_size = n_posts,
  missing_shares_count = sum(is.na(content_data$shares)),
  injected_outliers = as.list(outlier_rows),
  t_test = list(
    p_value = unname(t_test_result$p.value),
    reject_null = t_reject,
    mean_how_to = howto_mean,
    mean_news = news_mean,
    interpretation = t_interpretation
  ),
  anova = list(
    p_value = unname(anova_table[["Pr(>F)"]][1]),
    reject_null = anova_reject,
    interpretation = anova_interpretation
  ),
  regression = list(
    r_squared = lm_r2,
    adj_r_squared = lm_adj_r2,
    interpretation = paste0(
      "Model R-squared is ", round(lm_r2, 3),
      " (adjusted ", round(lm_adj_r2, 3),
      "), showing the proportion of variance in views explained by word_count, has_image, publish_hour, and engagement_score."
    )
  ),
  outliers = list(
    iqr_outlier_count = nrow(iqr_outliers),
    upper_bound = as.numeric(upper_bound),
    top_1pct_threshold = as.numeric(top_1pct_threshold),
    interpretation = "Top 1% view outliers were removed for a stability check; this supports practical planning without being overly influenced by rare viral posts."
  ),
  image_test = list(
    p_value = unname(image_t$p.value),
    interpretation = image_recommendation
  ),
  memo_path = file.path("assets", "tables", "business_memo.txt")
)

write_json(key_metrics, path = file.path(assets_dir, "summary.json"), pretty = TRUE, auto_unbox = TRUE)

# Export a local JS data bundle so index.html works even via file:// protocol.
dashboard_payload <- list(
  summary = key_metrics,
  topic_type_summary = topic_type_summary,
  outlier_comparison = outlier_comparison,
  memo_text = memo_text
)
dashboard_json <- toJSON(dashboard_payload, dataframe = "rows", auto_unbox = TRUE, pretty = TRUE)
dashboard_js <- paste0("window.dashboardData = ", dashboard_json, ";")
writeLines(dashboard_js, con = file.path(assets_dir, "data.js"), useBytes = TRUE)

cat("\nDigital Content ROI Analyzer finished successfully.\n")
cat("Open web/index.html in your browser after running this script.\n")
