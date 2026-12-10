library(dplyr)

analysis_data <- customer_metrics %>%
  mutate(
    .original_row = row_number(),
    Frequency = as.numeric(Frequency),
    Diversity = as.numeric(Diversity)
  ) %>%
  filter(
    is.finite(Frequency),
    is.finite(Diversity),
    Frequency >= 0,
    Diversity >= 0
  ) %>%
  mutate(log_Frequency = log1p(Frequency))

if (nrow(analysis_data) < 10) {
  stop("Không đủ số quan sát hợp lệ để thực hiện hồi quy.")
}

model_linear <- lm(
  Diversity ~ log_Frequency,
  data = analysis_data
)

model_quadratic <- lm(
  Diversity ~ log_Frequency + I(log_Frequency^2),
  data = analysis_data
)

model_comparison <- anova(model_linear, model_quadratic)

p_nonlinearity <- model_comparison$`Pr(>F)`[2]

aic_linear <- AIC(model_linear)

aic_quadratic <- AIC(model_quadratic)

selected_model_name <- if (
  is.finite(p_nonlinearity) &&
  p_nonlinearity < 0.05 &&
  aic_quadratic < aic_linear
) "Quadratic" else "Linear"

selected_model <- if (selected_model_name == "Quadratic") {
  model_quadratic
} else {
  model_linear
}

model_summary <- summary(selected_model)

analysis_data <- analysis_data %>%
  mutate(
    Diversity_predicted = predict(selected_model),
    Diversity_residual = residuals(selected_model)
  )

customer_metrics$log_Frequency <- NA_real_

customer_metrics$Diversity_predicted <- NA_real_

customer_metrics$Diversity_residual <- NA_real_

idx <- analysis_data$.original_row

customer_metrics$log_Frequency[idx] <- analysis_data$log_Frequency

customer_metrics$Diversity_predicted[idx] <- analysis_data$Diversity_predicted

customer_metrics$Diversity_residual[idx] <- analysis_data$Diversity_residual

coefficients_table <- coef(model_summary)

beta_0 <- coefficients_table["(Intercept)", "Estimate"]

beta_1 <- coefficients_table["log_Frequency", "Estimate"]

beta_2 <- if (selected_model_name == "Quadratic") {
  coefficients_table["I(log_Frequency^2)", "Estimate"]
} else {
  NA_real_
}

model_r_squared <- model_summary$r.squared

residual_sd <- model_summary$sigma

model_comparison_results <- data.frame(
  Statistic = c(
    "AIC của mô hình tuyến tính",
    "AIC của mô hình bậc hai",
    "Kiểm định F giữa hai mô hình lồng nhau",
    "Mô hình được lựa chọn"
  ),
  Result = c(
    format(round(aic_linear), big.mark = ",", scientific = FALSE),
    format(round(aic_quadratic), big.mark = ",", scientific = FALSE),
    if (p_nonlinearity < 0.001) {
      "p < 0.001"
    } else {
      paste0("p = ", sprintf("%.3f", p_nonlinearity))
    },
    selected_model_name
  ),
  stringsAsFactors = FALSE
)

quadratic_model_estimation <- data.frame(
  Statistic = c(
    "Số lượng quan sát (N)",
    "Hệ số chặn (β₀)",
    "Hệ số của thành phần tuyến tính (β₁)",
    "Hệ số của thành phần bậc hai (β₂)",
    "Hệ số xác định R² của mô hình",
    "Độ lệch chuẩn phần dư"
  ),
  Result = c(
    format(nrow(analysis_data), big.mark = ",", scientific = FALSE),
    sprintf("%.3f", beta_0),
    sprintf("%.3f", beta_1),
    if (is.finite(beta_2)) sprintf("%.3f", beta_2) else "Không được đưa vào",
    sprintf("%.3f", model_r_squared),
    sprintf("%.3f", residual_sd)
  ),
  stringsAsFactors = FALSE
)

model_comparison_and_estimation <- bind_rows(
  data.frame(
    Statistic = "So sánh mô hình",
    Result = "",
    stringsAsFactors = FALSE
  ),
  model_comparison_results,
  data.frame(
    Statistic = "Kết quả ước lượng mô hình bậc hai",
    Result = "",
    stringsAsFactors = FALSE
  ),
  quadratic_model_estimation
)

cat("\nBảng 3.6 Kết quả so sánh mô hình và ước lượng mô hình hồi quy được lựa chọn\n\n")

print(model_comparison_and_estimation, row.names = FALSE, right = FALSE)

write.csv(
  model_comparison_and_estimation,
  here("ket_qua", "bang_3.6_phan_tich_tan_suat_do_da_dang.csv"),
  row.names = FALSE
)
