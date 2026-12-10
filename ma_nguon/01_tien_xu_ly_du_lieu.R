library(readxl)
library(dplyr)
library(tibble)
library(here)

retail <- bind_rows(
  read_excel(
    here("du_lieu", "online_retail_II.xlsx"),
    sheet = "Year 2009-2010"
  ),
  read_excel(
    here("du_lieu", "online_retail_II.xlsx"),
    sheet = "Year 2010-2011"
  )
)

dim(retail)
View(retail)

data_clean <- retail %>%
  filter(
    !is.na(`Customer ID`),
    Quantity > 0
  )

non_merch_codes <- c(
  "POST", "M", "BANK CHARGES", "ADJUST",
  "DOT", "TEST001", "D", "ADJUST2",
  "TEST002", "PADS", "C2", "S",
  "AMAZONFEE", "CRUK", "B", "23444",
  "23574", "23702"
)

data_clean <- data_clean %>%
  filter(!StockCode %in% non_merch_codes)

non_merch_summary <- retail %>%
  filter(
    StockCode %in% non_merch_codes,
    !is.na(StockCode)
  ) %>%
  group_by(StockCode) %>%
  summarise(
    Description = first(na.omit(Description)),
    .groups = "drop"
  ) %>%
  arrange(match(StockCode, non_merch_codes))

print(non_merch_summary, n = Inf)

variable_descriptions <- c(
  Invoice = "Mã hóa đơn giao dịch",
  StockCode = "Mã định danh sản phẩm",
  Description = "Mô tả sản phẩm",
  Quantity = "Số lượng sản phẩm được ghi nhận trong mỗi dòng giao dịch",
  InvoiceDate = "Ngày và thời gian giao dịch",
  Price = "Đơn giá bán, tính bằng bảng Anh (GBP)",
  `Customer ID` = "Mã định danh khách hàng",
  Country = "Quốc gia của khách hàng"
)

variable_table <- tibble(
  Biến = names(retail),
  Mô_tả = unname(variable_descriptions[names(retail)])
)

cat("\nBảng 2.1. Mô tả các biến trong bộ dữ liệu Online Retail II\n")
print(variable_table, n = Inf, width = Inf)

get_duplicate_groups <- function(data) {
  data %>%
    group_by(across(everything())) %>%
    summarise(
      Kích_thước_nhóm = n(),
      .groups = "drop"
    ) %>%
    filter(Kích_thước_nhóm > 1) %>%
    arrange(desc(Kích_thước_nhóm))
}

duplicate_raw_groups <- get_duplicate_groups(retail)
duplicate_clean_groups <- get_duplicate_groups(data_clean)

transaction_data <- data_clean %>%
  mutate(Transaction_Value = Quantity * Price)

get_stats <- function(x) {
  x <- x[!is.na(x) & is.finite(x)]

  c(
    Tứ_phân_vị_1 = unname(quantile(x, 0.25)),
    Trung_vị = median(x),
    Tứ_phân_vị_3 = unname(quantile(x, 0.75)),
    `Phân vị 99%` = unname(quantile(x, 0.99)),
    Giá_trị_lớn_nhất = max(x)
  )
}

quantity_stats <- get_stats(transaction_data$Quantity)
value_stats <- get_stats(transaction_data$Transaction_Value)

descriptive_statistics <- tibble(
  Biến = c(
    "Số lượng sản phẩm",
    "Giá trị giao dịch"
  ),
  `Tứ phân vị 1` = c(
    quantity_stats["Tứ_phân_vị_1"],
    value_stats["Tứ_phân_vị_1"]
  ),
  `Trung vị` = c(
    quantity_stats["Trung_vị"],
    value_stats["Trung_vị"]
  ),
  `Tứ phân vị 3` = c(
    quantity_stats["Tứ_phân_vị_3"],
    value_stats["Tứ_phân_vị_3"]
  ),
  `Phân vị 99%` = c(
    quantity_stats["Phân vị 99%"],
    value_stats["Phân vị 99%"]
  ),
  `Giá trị lớn nhất` = c(
    quantity_stats["Giá_trị_lớn_nhất"],
    value_stats["Giá_trị_lớn_nhất"]
  )
) %>%
  mutate(across(-Biến, ~ round(as.numeric(.x), 2)))

data_cleaning_summary <- tibble(
  Chỉ_tiêu = c(
    "Số dòng giao dịch ban đầu",
    "Số dòng giao dịch sau làm sạch",
    "Số hóa đơn không trùng lặp",
    "Số khách hàng không trùng lặp",
    "Số sản phẩm không trùng lặp",
    "Số mã khách hàng bị thiếu còn lại",
    "Số dòng có số lượng không dương còn lại",
    "Số dòng hóa đơn hủy còn lại",
    "Số dòng có đơn giá không dương còn lại",
    "Số dòng mã hàng không phải hàng hóa còn lại",
    "Số dòng trùng lặp hoàn toàn còn lại",
    "Số nhóm dòng trùng lặp hoàn toàn còn lại",
    "Số dòng thuộc các nhóm trùng lặp còn lại",
    "Số lượng sản phẩm lớn nhất trong dữ liệu sạch"
  ),
  Giá_trị = c(
    nrow(retail),
    nrow(data_clean),
    n_distinct(data_clean$Invoice),
    n_distinct(data_clean$`Customer ID`),
    n_distinct(data_clean$StockCode),
    sum(is.na(data_clean$`Customer ID`)),
    sum(data_clean$Quantity <= 0, na.rm = TRUE),
    sum(grepl("^C", data_clean$Invoice), na.rm = TRUE),
    sum(data_clean$Price <= 0, na.rm = TRUE),
    sum(data_clean$StockCode %in% non_merch_codes, na.rm = TRUE),
    sum(duplicated(data_clean)),
    nrow(duplicate_clean_groups),
    sum(duplicate_clean_groups$Kích_thước_nhóm),
    max(transaction_data$Quantity, na.rm = TRUE)
  )
)

dataset_overview <- tibble(
  Chỉ_tiêu = c(
    "Số dòng giao dịch",
    "Số hóa đơn không trùng lặp",
    "Số khách hàng không trùng lặp",
    "Số sản phẩm không trùng lặp"
  ),
  Giá_trị = c(
    nrow(data_clean),
    n_distinct(data_clean$Invoice),
    n_distinct(data_clean$`Customer ID`),
    n_distinct(data_clean$StockCode)
  )
)

cat("\nBảng tổng hợp quá trình làm sạch dữ liệu\n")
print(data_cleaning_summary, n = Inf)

cat("\nBảng 3.1. Thống kê mô tả số lượng sản phẩm và giá trị giao dịch trên mỗi dòng giao dịch\n")
print(descriptive_statistics, n = Inf)

cat("\nBảng 3.2. Tổng quan bộ dữ liệu sau tiền xử lý\n")
print(dataset_overview, n = Inf)

cancellation_invoices <- retail %>%
  mutate(Invoice = as.character(Invoice)) %>%
  filter(grepl("^C", Invoice)) %>%
  distinct(Invoice) %>%
  mutate(Original_Invoice = sub("^C", "", Invoice))

original_invoices <- retail %>%
  mutate(Invoice = as.character(Invoice)) %>%
  filter(!grepl("^C", Invoice)) %>%
  distinct(Invoice) %>%
  rename(Original_Invoice = Invoice)

cancellation_matching <- cancellation_invoices %>%
  left_join(
    original_invoices %>%
      mutate(Match = TRUE),
    by = "Original_Invoice"
  ) %>%
  mutate(
    Result = ifelse(
      is.na(Match),
      "Không tìm thấy hóa đơn gốc tương ứng",
      "Tìm thấy hóa đơn gốc tương ứng"
    ),
    Purchase_Invoice = ifelse(
      is.na(Match),
      NA_character_,
      Original_Invoice
    )
  ) %>%
  select(
    Hóa_đơn_mua_hàng = Purchase_Invoice,
    Hóa_đơn_hủy = Invoice,
    Kết_quả = Result
  )

cat("\nKết quả đối chiếu hóa đơn hủy và hóa đơn gốc\n")

if (any(cancellation_matching$Kết_quả == "Tìm thấy hóa đơn gốc tương ứng")) {
  cat("Đã tìm thấy các cặp hóa đơn mua hàng gốc và hóa đơn hủy tương ứng.\n")
  cat(
    "Số cặp hóa đơn khớp:",
    sum(cancellation_matching$Kết_quả == "Tìm thấy hóa đơn gốc tương ứng"),
    "\n"
  )
} else {
  cat("Không tìm thấy cặp hóa đơn mua hàng gốc và hóa đơn hủy tương ứng.\n")
}

write.csv(
  variable_table,
  here("ket_qua", "bang_2.1_mo_ta_cac_bien.csv"),
  row.names = FALSE
)

write.csv(
  non_merch_summary,
  here("ket_qua", "tong_hop_ma_hang_khong_phai_hang_hoa.csv"),
  row.names = FALSE
)

write.csv(
  descriptive_statistics,
  here("ket_qua", "bang_3.1_thong_ke_mo_ta.csv"),
  row.names = FALSE
)

write.csv(
  data_cleaning_summary,
  here("ket_qua", "bang_tong_hop_lam_sach_du_lieu.csv"),
  row.names = FALSE
)

write.csv(
  dataset_overview,
  here("ket_qua", "bang_3.2_tong_quan_bo_du_lieu.csv"),
  row.names = FALSE
)

write.csv(
  cancellation_matching,
  here("ket_qua", "doi_chieu_hoa_don_huy.csv"),
  row.names = FALSE
)
