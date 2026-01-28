library(ggplot2)
library(dplyr)
library(ggplot2)
library(lubridate)
library(gridExtra)


days_df1 <- read.csv("~/projects/oscar_utilization_viz/data/slurm_gpu_daily_counts_2021-2023.csv")

days_df2 <- read.csv("~/projects/oscar_utilization_viz/data/slurm_gpu_daily_counts_2023-2025.csv")

days_df <- rbind(days_df1, days_df2)


# Prepare the data
days_date_df <- days_df %>%
  mutate(job_date = as.Date(job_date)) %>%
  arrange(job_date)

days_date_df %>%
  mutate(year = year(job_date)) %>%
  group_by(year) %>%
  summarise(avg_gpu_jobs = median(gpu_jobs_count, na.rm = TRUE)) %>%
  ggplot(aes(x = year, y = avg_gpu_jobs)) +
  geom_line(color = "steelblue", size = 1) +
  geom_point(color = "steelblue", size = 2) +
  geom_smooth(method = "lm", formula = y ~ poly(x, 2), se = TRUE, alpha = 0.2, color = "purple") +
  labs(
    title = "Median Daily GPU Jobs Over Time",
    x = "Year",
    y = "Median Daily GPU Jobs",
    subtitle = "Yearly medians with polynomial regression"
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(hjust = 0.5),
    plot.subtitle = element_text(hjust = 0.5)
  )


# First, create your aggregated data
yearly_data <- days_date_df %>%
  mutate(year = year(job_date)) %>%
  group_by(year) %>%
  summarise(avg_gpu_jobs = median(gpu_jobs_count, na.rm = TRUE))

# Fit the quadratic regression model
poly_model <- lm(avg_gpu_jobs ~ poly(year, 2), data = yearly_data)

# Look at the model summary
summary(poly_model)

# Create data for predictions
future_years <- data.frame(year = c(2030, 2035))


# Make predictions
predictions <- predict(poly_model, newdata = future_years, interval = "prediction")

# Combine predictions with years
future_predictions <- data.frame(
  year = future_years$year,
  predicted_gpu_jobs = predictions[, "fit"],
  lower_ci = predictions[, "lwr"],
  upper_ci = predictions[, "upr"]
)

print(future_predictions)

1848 / 816 # 2.26 ratio of median GPU jobs per day / number of GPUs
7847 / 2.26 # 3472.124 GPUs need to maintain ratio
18716 / 2.26 # 8281.416


7847 / 3367

# Create extended data for smooth line
extended_years <- data.frame(year = seq(min(yearly_data$year), 2035, by = 1))
extended_predictions <- predict(poly_model, newdata = extended_years, interval = "confidence")

plot_data <- data.frame(
  year = extended_years$year,
  fit = extended_predictions[, "fit"],
  lower = pmax(extended_predictions[, "lwr"], 0),
  upper = extended_predictions[, "upr"]
)

# Split the prediction line data
plot_data_historical <- plot_data %>% filter(year <= 2025)
plot_data_future <- plot_data %>% filter(year >= 2025)

# Create the plot
ggplot() +
  # Then in your ggplot, replace the single geom_line for the regression with two:
  geom_line(data = plot_data_historical, aes(x = year, y = fit), color = "purple", size = 1) +
  geom_line(data = plot_data_future, aes(x = year, y = fit), color = "purple", size = 1, linetype = "dashed") +
  # Regression line (extended to future)
  # geom_line(data = plot_data, aes(x = year, y = fit), color = "purple", size = 1) +
  geom_ribbon(data = plot_data, aes(x = year, ymin = lower, ymax = upper), alpha = 0.2, fill = "grey") +

  # Future predictions
  geom_point(
    data = yearly_data, aes(x = year, y = avg_gpu_jobs),
    color = "purple", size = 5
  ) + # triangles for predictions

  # Future predictions
  geom_point(
    data = future_predictions, aes(x = year, y = predicted_gpu_jobs),
    color = "purple", size = 5, shape = 17
  ) + # triangles for predictions

  # Add vertical line to separate historical from predicted
  geom_vline(xintercept = max(yearly_data$year), linetype = "dashed", alpha = 0.5) +
  labs(
    title = "Median Daily GPU Jobs Over Time with Predictions",
    x = "Year",
    y = "Median Daily GPU Jobs",
    subtitle = "Historical data (circles) and predictions for 2030 & 2035 (triangles)"
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(hjust = 0.5, size = 24),
    plot.subtitle = element_text(hjust = 0.5, size = 16),
    axis.title = element_text(size = 14),
    axis.text = element_text(size = 12)
  )


storage_df <- data.frame(
  storage_pb = c(5200, 6060, 7040, 8410, 9190, 11780, 13460),
  year = seq(2020, 2026)
)


# Fit the quadratic regression model
poly_model <- lm(storage_pb ~ poly(year, 2), data = storage_df)

# Look at the model summary
summary(poly_model)

# Create data for predictions
future_years <- data.frame(year = c(2030, 2035))

# Make predictions
predictions <- predict(poly_model, newdata = future_years, interval = "prediction")

# Combine predictions with years
future_predictions <- data.frame(
  year = future_years$year,
  predicted_storage = predictions[, "fit"],
  lower_ci = predictions[, "lwr"],
  upper_ci = predictions[, "upr"]
)

print("Predictions for future years:")
print(future_predictions)

# Create extended data for smooth line
extended_years <- data.frame(year = seq(min(storage_df$year), 2035, by = 1))
extended_predictions <- predict(poly_model, newdata = extended_years, interval = "confidence")

plot_data <- data.frame(
  year = extended_years$year,
  fit = extended_predictions[, "fit"],
  lower = extended_predictions[, "lwr"],
  upper = extended_predictions[, "upr"]
)


# Split the prediction line data
plot_data_historical <- plot_data %>% filter(year <= 2025)
plot_data_future <- plot_data %>% filter(year >= 2025)

# Create the plot
ggplot() +
  # Historical data
  # geom_line(data = storage_df, aes(x = year, y = storage_pb), color = "steelblue", size = 1) +
  geom_point(data = storage_df, aes(x = year, y = storage_pb), color = "forestgreen", size = 5) +

  # Regression line (extended to future)
  geom_line(data = plot_data_historical, aes(x = year, y = fit), color = "forestgreen", size = 1) +
  geom_line(data = plot_data_future, aes(x = year, y = fit), color = "forestgreen", size = 1, linetype = "dashed") +
  geom_ribbon(data = plot_data, aes(x = year, ymin = lower, ymax = upper), alpha = 0.2, fill = "grey") +

  # Future predictions
  geom_point(
    data = future_predictions, aes(x = year, y = predicted_storage),
    color = "forestgreen", size = 5, shape = 17
  ) + # triangles for predictions

  # Add vertical line to separate historical from predicted
  geom_vline(xintercept = max(storage_df$year), linetype = "dashed", alpha = 0.5) +
  labs(
    title = "Storage Usage Over Time with Predictions",
    x = "Year",
    y = "Storage (TB)",
    subtitle = "Historical data (circles) and predictions for 2030 & 2035 (triangles)"
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(hjust = 0.5, size = 24),
    plot.subtitle = element_text(hjust = 0.5, size = 16),
    axis.title = element_text(size = 14),
    axis.text = element_text(size = 12)
  )


# Try different regression models
linear_model <- lm(storage_pb ~ year, data = storage_df)
cubic_model <- lm(storage_pb ~ poly(year, 3), data = storage_df)

# Compare model fit
cat("Model comparison (R-squared):\n")
cat("Linear:", summary(linear_model)$r.squared, "\n")
cat("Quadratic:", summary(poly_model)$r.squared, "\n")
cat("Cubic:", summary(cubic_model)$r.squared, "\n")

# Predictions from different models
cat("\n2030 Predictions:\n")
cat("Linear:", round(predict(linear_model, data.frame(year = 2030)), 1), "PB\n")
cat("Quadratic:", round(predict(poly_model, data.frame(year = 2030)), 1), "PB\n")
cat("Cubic:", round(predict(cubic_model, data.frame(year = 2030)), 1), "PB\n")



# Function to extract model metrics
get_model_metrics <- function(model, name) {
  data.frame(
    Model = name,
    R_squared = summary(model)$r.squared,
    Adj_R_squared = summary(model)$adj.r.squared,
    AIC = AIC(model),
    BIC = BIC(model),
    RMSE = sqrt(mean(residuals(model)^2))
  )
}

# Compare models
linear_metrics <- get_model_metrics(linear_model, "Linear")
poly_metrics <- get_model_metrics(poly_model, "Quadratic")

model_comparison <- rbind(linear_metrics, poly_metrics)
print(model_comparison)

# Lower AIC/BIC = better model
# Higher R-squared = better fit (but watch for overfitting)
# Create residual plots
p1 <- ggplot(
  data.frame(
    fitted = fitted(linear_model),
    residuals = residuals(linear_model)
  ),
  aes(x = fitted, y = residuals)
) +
  geom_point() +
  geom_hline(yintercept = 0, linetype = "dashed") +
  geom_smooth(se = FALSE, color = "red") +
  labs(title = "Linear Model Residuals", x = "Fitted Values", y = "Residuals") +
  theme_minimal()

p2 <- ggplot(
  data.frame(
    fitted = fitted(poly_model),
    residuals = residuals(poly_model)
  ),
  aes(x = fitted, y = residuals)
) +
  geom_point() +
  geom_hline(yintercept = 0, linetype = "dashed") +
  geom_smooth(se = FALSE, color = "red") +
  labs(title = "Polynomial Model Residuals", x = "Fitted Values", y = "Residuals") +
  theme_minimal()

grid.arrange(p1, p2, ncol = 2)

compare_models <- function(data, y_col, x_col) {
  # Fit models
  linear_formula <- as.formula(paste(y_col, "~", x_col))
  poly_formula <- as.formula(paste(y_col, "~ poly(", x_col, ", 2)"))

  linear_mod <- lm(linear_formula, data = data)
  poly_mod <- lm(poly_formula, data = data)

  # ANOVA test
  cat("=== ANOVA Test ===\n")
  anova_res <- anova(linear_mod, poly_mod)
  print(anova_res)

  if (anova_res$`Pr(>F)`[2] < 0.05) {
    cat("\n✓ Polynomial model is significantly better (p < 0.05)\n\n")
  } else {
    cat("\n✗ No significant improvement with polynomial (p >= 0.05)\n\n")
  }

  # Metrics comparison
  cat("=== Model Comparison ===\n")
  comparison <- rbind(
    get_model_metrics(linear_mod, "Linear"),
    get_model_metrics(poly_mod, "Quadratic")
  )
  print(comparison)

  # Recommendation
  cat("\n=== Recommendation ===\n")
  if (anova_res$`Pr(>F)`[2] < 0.05 && AIC(poly_mod) < AIC(linear_mod)) {
    cat("Use the POLYNOMIAL model\n")
    return(poly_mod)
  } else {
    cat("Use the LINEAR model (simpler and adequate)\n")
    return(linear_mod)
  }
}

# Use the function
best_model <- compare_models(storage_df, "storage_pb", "year")
