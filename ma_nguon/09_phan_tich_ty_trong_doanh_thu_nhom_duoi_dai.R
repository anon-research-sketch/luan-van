```r
library(dplyr)

category_popularity_p1 <- p1 %>%
  filter(!is.na(Product_Category)) %>%
  count(Product_Category, name = "N_Lines") %>%
  arrange(desc(N_Lines)) %>%
  mutate(
    Rank = row_number(),
    CumShare_Before = (cumsum(N_Lines) - N_Lines) / sum(N_Lines),
    Category_Type = if_else(
      CumShare_Before < 0.80,
      "Popular",
      "Long-tail"
    )
  )

p2_category_tagged <- p2 %>%
  left_join(
    category_popularity_p1 %>%
      select(Product_Category, Category_Type),
    by = "Product_Category"
  ) %>%
  mutate(
    Category_Type = case_when(
      is.na(Product_Category) ~ NA_character_,
      is.na(Category_Type) ~ "Long-tail",
      TRUE ~ Category_Type
    ),
    Line_Revenue = Quantity * Price
  )

p1_composition <- category_popularity_p1 %>%
  filter(Category_Type == "Long-tail") %>%
  summarise(
    Number_of_Categories = n_distinct(Product_Category),
    Total_Lines = sum(N_Lines),
    Share_of_Lines = Total_Lines / sum(category_popularity_p1$N_Lines)
  )

p2_composition <- p2_category_tagged %>%
  filter(Category_Type == "Long-tail") %>%
  summarise(
    Number_of_Categories = n_distinct(Product_Category),
    Total_Revenue = sum(Line_Revenue, na.rm = TRUE),
    Share_of_Revenue = Total_Revenue /
      sum(p2_category_tagged$Line_Revenue, na.rm = TRUE)
  )

p2_customer_lt <- p2_category_tagged %>%
  group_by(`Customer ID`) %>%
  summarise(
    P2_Total_Revenue = sum(Line_Revenue, na.rm = TRUE),
    P2_LongTail_Revenue = sum(
      if_else(
        Category_Type == "Long-tail",
        Line_Revenue,
        0
      ),
      na.rm = TRUE
    ),
    LTRevenueShare_P2 = if_else(
      P2_Total_Revenue > 0,
      P2_LongTail_Revenue / P2_Total_Revenue,
      NA_real_
    ),
    .groups = "drop"
  )

analysis_data <- clustering_data %>%
  select(
    `Customer ID`,
    Cluster,
    log_Frequency,
    Diversity_Adjusted,
    Evenness
  ) %>%
  rename(
    Frequency_Log = log_Frequency
  ) %>%
  inner_join(
    p2_customer_lt,
    by = "Customer ID"
  ) %>%
  filter(
    is.finite(LTRevenueShare_P2),
    is.finite(Frequency_Log),
    is.finite(Diversity_Adjusted),
    is.finite(Evenness)
  )

kw_test <- kruskal.test(
  LTRevenueShare_P2 ~ Cluster,
  data = analysis_data
)

kw_eta_squared <- (
  unname(kw_test$statistic) -
    length(unique(analysis_data$Cluster)) + 1
) / (
  nrow(analysis_data) -
    length(unique(analysis_data$Cluster))
)

dunn_result <- FSA::dunnTest(
  LTRevenueShare_P2 ~ Cluster,
  data = analysis_data,
  method = "holm"
)$res

table12 <- tibble(
  Statistic = c(
    "Phân loại danh mục sản phẩm thuộc nhóm đuôi dài",
    "Số danh mục thuộc nhóm đuôi dài / Tổng số danh mục",
    "Kiểm định Kruskal–Wallis",
    "Số lượng quan sát (N)",
    "Thống kê Kruskal–Wallis (χ²)",
    "Bậc tự do (df)",
    "Giá trị p",
    "Eta bình phương (η_H^2)",
    "Kiểm định hậu nghiệm Dunn (hiệu chỉnh Holm)"
  ),
  Result = c(
    "",
    paste0(
      format(p1_composition$Number_of_Categories, big.mark = ","),
      "/",
      format(nrow(category_popularity_p1), big.mark = ",")
    ),
    "",
    format(nrow(analysis_data), big.mark = ","),
    sprintf("%.2f", unname(kw_test$statistic)),
    as.character(unname(kw_test$parameter)),
    format.pval(kw_test$p.value, digits = 3, eps = 0.001),
    sprintf("%.3f", kw_eta_squared),
    ""
  )
)

dunn_table <- dunn_result %>%
  transmute(
    Statistic = paste0("Cụm", Comparison),
    Result = paste0(
      sprintf("%.3f", Z),
      "; ",
      format.pval(P.adj, digits = 3, eps = 0.001)
    )
  )

table12 <- bind_rows(
  table12,
  dunn_table
) %>%
  mutate(
    across(everything(), as.character)
  )

cat("\nBẢNG 3.10 Số lượng danh mục sản phẩm thuộc nhóm đuôi dài và sự khác biệt về tỷ trọng doanh thu từ nhóm này giữa các cụm khách hàng trong giai đoạn giai đoạn 2\n\n")

table12_print <- as.data.frame(table12)

table12_print[] <- lapply(
  table12_print,
  function(x) format(x, justify = "left", trim = TRUE)
)

names(table12_print) <- c(
  "Chỉ tiêu",
  "Kết quả"
)

print(
  table12_print,
  row.names = FALSE,
  right = FALSE
)

correlation_test <- function(data, x_variable, y_variable) {
  x <- data[[x_variable]]
  y <- data[[y_variable]]

  valid <- is.finite(x) & is.finite(y)

  x <- x[valid]
  y <- y[valid]

  test <- cor.test(
    x,
    y,
    method = "spearman",
    exact = FALSE
  )

  tibble(
    Variable = x_variable,
    N = length(x),
    Spearman_Rho = unname(test$estimate),
    P_value = test$p.value
  )
}

correlation_results <- bind_rows(
  correlation_test(
    analysis_data,
    "Frequency_Log",
    "LTRevenueShare_P2"
  ),
  correlation_test(
    analysis_data,
    "Diversity_Adjusted",
    "LTRevenueShare_P2"
  ),
  correlation_test(
    analysis_data,
    "Evenness",
    "LTRevenueShare_P2"
  )
) %>%
  mutate(
    P_Adjusted_Holm = p.adjust(
      P_value,
      method = "holm"
    )
  )

table13 <- correlation_results %>%
  transmute(
    Statistic = case_when(
      Variable == "Frequency_Log" ~
        "Tần suất mua hàng sau khi biến đổi logarit (ρ; giá trị p hiệu chỉnh)",
      Variable == "Diversity_Adjusted" ~
        "Độ đa dạng danh mục sản phẩm điều chỉnh theo tần suất mua hàng",
      Variable == "Evenness" ~
        "Chỉ số đồng đều Pielou"
    ),
    Result = paste0(
      sprintf("%.3f", Spearman_Rho),
      "; ",
      format.pval(
        P_Adjusted_Holm,
        digits = 3,
        eps = 0.001
      )
    )
  ) %>%
  mutate(
    across(everything(), as.character)
  )

cat("\nBẢNG 3.11  Hệ số tương quan Spearman giữa các chỉ số hành vi của các cụm khách hàng trong giai đoạn 1 và tỷ trọng doanh thu từ các danh mục sản phẩm thuộc nhóm đuôi dài trong giai đoạn 2\n\n")

table13_print <- as.data.frame(table13)

table13_print[] <- lapply(
  table13_print,
  function(x) format(x, justify = "left", trim = TRUE)
)

names(table13_print) <- c(
  "Chỉ tiêu",
  "Kết quả"
)

print(
  table13_print,
  row.names = FALSE,
  right = FALSE
)

write.csv(
  table12,
  here("ket_qua", "bang_3.10_ty_trong_doanh_thu_nhom_duoi_dai.csv"),
  row.names = FALSE
)

write.csv(
  table13,
  here("ket_qua", "bang_3.11_ket_qua_tuong_quan_spearman.csv"),
  row.names = FALSE
)
```
