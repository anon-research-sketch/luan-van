library(dplyr)

library(tibble)

behavioral_indicators <- customer_metrics %>%
  select(Frequency, Diversity, Entropy)

pearson_correlation_matrix <- cor(
  behavioral_indicators,
  method = "pearson",
  use = "complete.obs"
)

spearman_correlation_matrix <- cor(
  behavioral_indicators,
  method = "spearman",
  use = "complete.obs"
)

behavioral_indicator_correlations <- tibble(
  `Cặp chỉ báo` = c(
    "Tần suất mua hàng – Entropy hành vi",
    "Tần suất mua hàng – Độ đa dạng danh mục sản phẩm",
    "Độ đa dạng danh mục sản phẩm – Entropy hành vi"
  ),

  `Pearson (r)` = c(
    pearson_correlation_matrix["Frequency", "Entropy"],
    pearson_correlation_matrix["Frequency", "Diversity"],
    pearson_correlation_matrix["Diversity", "Entropy"]
  ),

  `Spearman (ρ)` = c(
    spearman_correlation_matrix["Frequency", "Entropy"],
    spearman_correlation_matrix["Frequency", "Diversity"],
    spearman_correlation_matrix["Diversity", "Entropy"]
  )
) %>%
  mutate(
    across(
      c(`Pearson (r)`, `Spearman (ρ)`),
      ~ round(.x, 3)
    )
  )

cat("\nBảng 3.5 Hệ số tương quan Pearson và Spearman giữa các thước đo hành vi\n")

print(behavioral_indicator_correlations, n = Inf)

write.csv(
  behavioral_indicator_correlations,
  here("ket_qua", "bang_3.5_he_so_tuong_quan_cac_thuoc_do_hanh_vi.csv"),
  row.names = FALSE
)

