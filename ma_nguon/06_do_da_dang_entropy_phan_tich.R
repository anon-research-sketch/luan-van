library(dplyr)

within_diversity_summary <- customer_metrics %>%
  filter(
    !is.na(Diversity),
    !is.na(Entropy),
    is.finite(Diversity),
    is.finite(Entropy)
  ) %>%
  group_by(Diversity) %>%
  summarise(
    n = n(),
    entropy_range = max(Entropy) - min(Entropy),
    .groups = "drop"
  )

repeated_diversity_levels <- within_diversity_summary %>%
  filter(n >= 2)

varying_entropy_levels <- repeated_diversity_levels %>%
  filter(entropy_range > 0)

n_repeated_diversity_levels <- nrow(repeated_diversity_levels)

n_varying_entropy_levels <- nrow(varying_entropy_levels)

valid_diversity_entropy <- customer_metrics %>%
  filter(
    !is.na(Diversity),
    !is.na(Entropy),
    is.finite(Diversity),
    is.finite(Entropy)
  )

n_valid_diversity_entropy <- nrow(valid_diversity_entropy)

customers_in_varying_levels <- valid_diversity_entropy %>%
  filter(Diversity %in% varying_entropy_levels$Diversity) %>%
  nrow()

pielou_valid <- customer_metrics %>%
  filter(
    !is.na(Diversity),
    !is.na(Entropy),
    is.finite(Diversity),
    is.finite(Entropy),
    Diversity > 1
  ) %>%
  mutate(
    Pielou_J = Entropy / log2(Diversity)
  ) %>%
  filter(is.finite(Pielou_J))

pielou_summary <- pielou_valid %>%
  summarise(
    N = n(),
    Median = median(Pielou_J),
    Mean = mean(Pielou_J)
  )

entropy_data <- customer_metrics %>%
  filter(
    !is.na(Diversity),
    !is.na(Entropy),
    is.finite(Diversity),
    is.finite(Entropy)
  ) %>%
  mutate(
    Diversity_factor = factor(Diversity)
  )

model_D <- lm(
  Entropy ~ Diversity_factor,
  data = entropy_data
)

R2_D <- summary(model_D)$r.squared

prop_between_D <- R2_D

prop_within_D <- 1 - R2_D

within_diversity_residual_SD <- sd(residuals(model_D))

fmt_num <- function(x, digits = 3) {
  if (length(x) == 0 || is.na(x) || !is.finite(x)) {
    return("NA")
  }

  sprintf(paste0("%.", digits, "f"), x)
}

fmt_pct <- function(x) {
  paste0(fmt_num(x, 2), "%")
}

diversity_entropy_variation <- data.frame(
  Statistic = c(
    "Các mức độ đa dạng có ≥ 2 khách hàng",
    "Các mức có entropy biến thiên, n (%)",
    "Số khách hàng thuộc các mức có entropy biến thiên, n (%)"
  ),
  Result = c(
    as.character(n_repeated_diversity_levels),
    paste0(
      n_varying_entropy_levels, " (",
      fmt_num(
        if (n_repeated_diversity_levels > 0) {
          100 * n_varying_entropy_levels / n_repeated_diversity_levels
        } else {
          NA_real_
        },
        2
      ),
      "%)"
    ),
    paste0(
      customers_in_varying_levels, " (",
      fmt_num(
        if (n_valid_diversity_entropy > 0) {
          100 * customers_in_varying_levels / n_valid_diversity_entropy
        } else {
          NA_real_
        },
        2
      ),
      "%)"
    )
  ),
  stringsAsFactors = FALSE
)

entropy_variance_decomposition <- data.frame(
  Statistic = c(
    "Số lượng khách hàng (N)",
    "Số mức độ đa dạng",
    "Phương sai giữa các mức độ đa dạng (%)",
    "Phương sai trong các mức độ đa dạng (%)",
    "Độ lệch chuẩn phần dư trong các mức độ đa dạng"
  ),
  Result = c(
    format(nrow(entropy_data), big.mark = ",", scientific = FALSE),
    as.character(
      nlevels(droplevels(entropy_data$Diversity_factor))
    ),
    fmt_pct(100 * prop_between_D),
    fmt_pct(100 * prop_within_D),
    fmt_num(within_diversity_residual_SD, 3)
  ),
  stringsAsFactors = FALSE
)

pielou_evenness_summary <- data.frame(
  Statistic = c(
    "Số lượng khách hàng (N)",
    "Trung vị",
    "Trung bình"
  ),
  Result = c(
    format(pielou_summary$N, big.mark = ",", scientific = FALSE),
    fmt_num(pielou_summary$Median),
    fmt_num(pielou_summary$Mean)
  ),
  stringsAsFactors = FALSE
)

supplementary_analysis_summary <- bind_rows(
  data.frame(
    Statistic = "Mức độ biến thiên entropy trong cùng mức độ đa dạng",
    Result = "",
    stringsAsFactors = FALSE
  ),
  diversity_entropy_variation,
  data.frame(
    Statistic = "Phân rã phương sai entropy",
    Result = "",
    stringsAsFactors = FALSE
  ),
  entropy_variance_decomposition,
  data.frame(
    Statistic = "Chỉ số đồng đều Pielou",
    Result = "",
    stringsAsFactors = FALSE
  ),
  pielou_evenness_summary
)

diversity_entropy_analysis <- supplementary_analysis_summary

cat("\nBảng 3.7 Tổng hợp các phân tích bổ sung về độ đa dạng danh mục sản phẩm, entropy hành vi và chỉ số đồng đều Pielou\n\n")

print(
  supplementary_analysis_summary,
  row.names = FALSE,
  right = FALSE
)

write.csv(
  diversity_entropy_analysis,
  here("ket_qua", "bang_3.7_phan_tich_do_da_dang_entropy.csv"),
  row.names = FALSE
)
