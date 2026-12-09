library(dplyr)

set.seed(123)

clustering_data <- customer_metrics_p1 %>%
  inner_join(
    model_data %>%
      select(`Customer ID`, log_Frequency),
    by = "Customer ID"
  ) %>%
  select(
    `Customer ID`,
    log_Frequency,
    Diversity_Adjusted,
    Evenness
  ) %>%
  filter(
    !is.na(`Customer ID`),
    is.finite(log_Frequency),
    is.finite(Diversity_Adjusted),
    is.finite(Evenness)
  ) %>%
  distinct(`Customer ID`, .keep_all = TRUE)

clustering_matrix <- clustering_data %>%
  select(
    log_Frequency,
    Diversity_Adjusted,
    Evenness
  ) %>%
  as.matrix()

clustering_scaled <- scale(clustering_matrix)

kmeans_fit <- kmeans(
  x = clustering_scaled,
  centers = 4,
  nstart = 50,
  iter.max = 100
)

clustering_data <- clustering_data %>%
  mutate(
    Cluster = factor(
      kmeans_fit$cluster,
      levels = 1:4
    )
  )

cluster_order <- clustering_data %>%
  group_by(Cluster) %>%
  summarise(
    Mean_Log_Frequency = mean(log_Frequency),
    .groups = "drop"
  ) %>%
  arrange(desc(Mean_Log_Frequency)) %>%
  mutate(
    New_Cluster = paste0("Phân khúc ", row_number())
  )

clustering_data <- clustering_data %>%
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

cluster_fde_summary <- clustering_data %>%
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
  ) %>%
  transmute(
    Cluster = as.character(Cluster),
    `Số lượng khách hàng` = format(
      N,
      big.mark = ",",
      scientific = FALSE,
      trim = TRUE
    ),
    `Tần suất mua hàng sau khi biến đổi logarit` = sprintf(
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

cat("\nBảng 11. Quy mô và đặc điểm hành vi của các phân khúc khách hàng trong giai đoạn P1\n")

print(
  as.data.frame(cluster_fde_summary),
  row.names = FALSE
)

write.csv(
  cluster_fde_summary,
  "results/bang_11_dac_diem_phan_khuc_khach_hang.csv",
  row.names = FALSE,
  fileEncoding = "UTF-8"
)
