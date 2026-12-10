library(dplyr)
library(tidyr)

clustering_data <- fde_cluster_data

clustering_matrix <- clustering_data %>%
  select(
    log_Frequency,
    Diversity_Adjusted,
    Evenness
  ) %>%
  as.matrix()

run_clustering <- function(scaling_method) {

  if (scaling_method == "Z-score") {

    clustering_scaled <- scale(clustering_matrix)

  } else if (scaling_method == "Robust scaling") {

    variable_medians <- apply(
      clustering_matrix,
      2,
      median
    )

    variable_iqrs <- apply(
      clustering_matrix,
      2,
      IQR
    )

    if (any(variable_iqrs == 0)) {
      stop("Ít nhất một biến có khoảng tứ phân vị (IQR) bằng không.")
    }

    clustering_scaled <- sweep(
      sweep(
        clustering_matrix,
        2,
        variable_medians,
        "-"
      ),
      2,
      variable_iqrs,
      "/"
    )

  } else {

    stop("Phương pháp chuẩn hóa không xác định.")

  }

  set.seed(123)

  kmeans_fit <- kmeans(
    x = clustering_scaled,
    centers = 4,
    nstart = 50,
    iter.max = 100
  )

  model_membership <- clustering_data %>%
    mutate(
      Cluster = factor(
        kmeans_fit$cluster,
        levels = 1:4
      )
    )

  cluster_order <- model_membership %>%
    group_by(Cluster) %>%
    summarise(
      Mean_Log_Frequency = mean(log_Frequency),
      .groups = "drop"
    ) %>%
    arrange(desc(Mean_Log_Frequency)) %>%
    mutate(
      New_Cluster = paste0("Phân khúc ", row_number())
    )

  model_membership <- model_membership %>%
    left_join(
      cluster_order %>%
        select(Cluster, New_Cluster),
      by = "Cluster"
    ) %>%
    mutate(
      Cluster = factor(
        New_Cluster,
        levels = paste0("Phân khúc ", 1:4)
      )
    ) %>%
    select(-New_Cluster)

  model_summary <- model_membership %>%
    group_by(Cluster) %>%
    summarise(
      N = n(),
      Mean_Log_Frequency = mean(log_Frequency),
      SD_Log_Frequency = sd(log_Frequency),
      Mean_Diversity_Adjusted = mean(Diversity_Adjusted),
      SD_Diversity_Adjusted = sd(Diversity_Adjusted),
      Mean_Evenness = mean(Evenness),
      SD_Evenness = sd(Evenness),
      .groups = "drop"
    )

  list(
    membership = model_membership %>%
      transmute(
        `Customer ID`,
        Cluster = as.character(Cluster)
      ),
    summary = model_summary
  )
}

zscore_result <- run_clustering("Z-score")
robust_result <- run_clustering("Robust scaling")

zscore_membership <- zscore_result$membership
robust_membership <- robust_result$membership

zscore_summary <- zscore_result$summary
robust_summary <- robust_result$summary

total_n <- nrow(clustering_data)

format_cluster_summary <- function(data, scaling_method) {

  data %>%
    transmute(
      `Phương pháp chuẩn hóa` = scaling_method,
      `Phân khúc` = as.character(Cluster),
      `Số lượng khách hàng (n%)` = sprintf(
        "%s (%.1f%%)",
        format(
          N,
          big.mark = ",",
          scientific = FALSE,
          trim = TRUE
        ),
        N / total_n * 100
      ),
      `Tần suất mua hàng sau biến đổi logarit` = sprintf(
        "%.3f ± %.3f",
        Mean_Log_Frequency,
        SD_Log_Frequency
      ),
      `Độ đa dạng danh mục sản phẩm điều chỉnh theo tần suất mua hàng` = sprintf(
        "%.3f ± %.3f",
        Mean_Diversity_Adjusted,
        SD_Diversity_Adjusted
      ),
      `Chỉ số đồng đều Pielou` = sprintf(
        "%.3f ± %.3f",
        Mean_Evenness,
        SD_Evenness
      )
    )
}

table_s4 <- bind_rows(
  format_cluster_summary(
    zscore_summary,
    "Z-score"
  ),
  format_cluster_summary(
    robust_summary,
    "Chuẩn hóa bền vững"
  )
)

cat("\nBảng PL2.1. So sánh đặc điểm các phân khúc giữa phương pháp Z-score và chuẩn hóa bền vững\n")

print(
  as.data.frame(table_s4),
  row.names = FALSE
)

calculate_ari <- function(cluster_1, cluster_2) {

  contingency_table <- table(
    cluster_1,
    cluster_2
  )

  choose_2 <- function(x) {
    x * (x - 1) / 2
  }

  n <- sum(contingency_table)

  if (n < 2) {
    return(NA_real_)
  }

  sum_cells <- sum(
    choose_2(contingency_table)
  )

  sum_rows <- sum(
    choose_2(rowSums(contingency_table))
  )

  sum_columns <- sum(
    choose_2(colSums(contingency_table))
  )

  total_pairs <- choose_2(n)

  expected_index <- sum_rows * sum_columns / total_pairs
  maximum_index <- 0.5 * (sum_rows + sum_columns)

  denominator <- maximum_index - expected_index

  if (denominator == 0) {
    return(NA_real_)
  }

  (sum_cells - expected_index) / denominator
}

calculate_jaccard <- function(cluster_1, cluster_2) {

  intersection <- sum(
    cluster_1 & cluster_2
  )

  union <- sum(
    cluster_1 | cluster_2
  )

  if (union == 0) {
    return(NA_real_)
  }

  intersection / union
}

membership_comparison <- zscore_membership %>%
  inner_join(
    robust_membership,
    by = "Customer ID",
    suffix = c("_Zscore", "_Robust")
  )

cluster_labels <- paste0(
  "Phân khúc ",
  1:4
)

jaccard_matrix <- matrix(
  NA_real_,
  nrow = 4,
  ncol = 4,
  dimnames = list(
    cluster_labels,
    cluster_labels
  )
)

for (i in 1:4) {
  for (j in 1:4) {

    jaccard_matrix[i, j] <- calculate_jaccard(
      membership_comparison$Cluster_Zscore == cluster_labels[i],
      membership_comparison$Cluster_Robust == cluster_labels[j]
    )

  }
}

cat("\nMa trận độ tương đồng Jaccard:\n")

print(
  round(jaccard_matrix, 3)
)

permutations <- expand.grid(
  rep(list(1:4), 4)
)

permutations <- permutations[
  apply(
    permutations,
    1,
    function(x) length(unique(x)) == 4
  ),
  ,
  drop = FALSE
]

matching_scores <- apply(
  permutations,
  1,
  function(matching) {
    sum(
      jaccard_matrix[
        cbind(
          1:4,
          as.integer(matching)
        )
      ]
    )
  }
)

best_matching <- as.integer(
  permutations[
    which.max(matching_scores),
  ]
)

matched_jaccard <- jaccard_matrix[
  cbind(
    1:4,
    best_matching
  )
]

optimal_matching <- data.frame(
  `Phân khúc theo Z-score` = cluster_labels,
  `Phân khúc tương ứng theo chuẩn hóa bền vững` = cluster_labels[best_matching],
  check.names = FALSE
)

cat("\nKết quả ghép cặp phân khúc tối ưu theo nguyên tắc một-một:\n")

print(
  optimal_matching,
  row.names = FALSE
)

table_s5 <- data.frame(
  `Phương pháp so sánh` = "Z-score và chuẩn hóa bền vững",
  `Chỉ số Rand hiệu chỉnh (ARI)` = calculate_ari(
    membership_comparison$Cluster_Zscore,
    membership_comparison$Cluster_Robust
  ),
  `Cặp phân khúc tương ứng 1` = matched_jaccard[1],
  `Cặp phân khúc tương ứng 2` = matched_jaccard[2],
  `Cặp phân khúc tương ứng 3` = matched_jaccard[3],
  `Cặp phân khúc tương ứng 4` = matched_jaccard[4],
  check.names = FALSE
) %>%
  mutate(
    across(
      -`Phương pháp so sánh`,
      ~ round(.x, 3)
    )
  )

cat("\nBảng PL2.2 Mức độ tương đồng trong phân bổ khách hàng vào các phân khúc giữa phương pháp Z-score và chuẩn hóa bền vững\n")

print(
  as.data.frame(table_s5),
  row.names = FALSE
)

write.csv(
  table_s4,
  here("ket_qua", "bang_pl2.1_so_sanh_dac_diem_phan_khuc_theo_phuong_phap_chuan_hoa.csv"),
  row.names = FALSE
)

write.csv(
  optimal_matching,
  here("ket_qua", "ghep_cap_phan_khuc_toi_uu_ Z-score_chuan_hoa_ben_vung.csv"),
  row.names = FALSE
)

write.csv(
  table_s5,
  here("ket_qua", "bang_pl2.2_do_tuong_dong_phan_khuc_theo_phuong_phap_chuan_hoa.csv"),
  row.names = FALSE
)

write.csv(
  as.data.frame(jaccard_matrix),
  here("ket_qua", "ma_tran_do_tuong_dong_jaccard_giua_cac_phuong_phap_chuan_hoa.csv"),
  row.names = TRUE
)
