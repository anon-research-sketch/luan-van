# Mã nguồn

Thư mục này chứa các mã R được sử dụng để tái thực hiện các phân tích thực nghiệm về hành vi xây dựng danh mục sản phẩm của khách hàng bán buôn.

## Quy trình thực hiện

Quy trình phân tích cần được thực hiện tuần tự:

1. `01_tiền_xử_lý_dữ_liệu.R`  
   Gộp dữ liệu giao dịch từ hai giai đoạn và loại bỏ các bản ghi mua hàng không hợp lệ.

2. `02_phân_chia_danh_mục_sản_phẩm.R`  
   Phân loại sản phẩm thành các danh mục sản phẩm và chuẩn bị dữ liệu giao dịch đã được phân loại.

3. `03_thước_đo_hành_vi_khách_hàng.R`  
   Xây dựng các thước đo hành vi ở cấp độ khách hàng (tần suất mua hàng, độ đa dạng danh mục sản phẩm và entropy hành vi), đồng thời tạo thống kê mô tả và biểu đồ phân phối.

4. `04_tương_quan_các_thước_đo_hành_vi.R`  
   Đánh giá mức độ phù hợp của phân phối nhị thức âm (NBD) bị cắt cụt tại 0 đối với tần suất mua hàng của khách hàng.

5. `05_tần_suất_độ_đa_dạng_phân_tích.R`  
   Phân tích mối quan hệ giữa tần suất mua hàng và độ đa dạng danh mục sản phẩm bằng các mô hình hồi quy.

6. `06_độ_đa_dạng_entropy_phân_tích.R`  
   Phân tích mối quan hệ giữa độ đa dạng danh mục sản phẩm và entropy hành vi, bao gồm sự biến thiên entropy trong các nhóm có cùng độ đa dạng và chỉ số đồng đều Pielou.

7. `07_đánh_giá_phân_cụm_kmeans.R`  
   Đánh giá các phương án phân cụm K-means với số lượng phân cụm khác nhau và đánh giá độ ổn định của phân cụm.

8. `08_đặc_điểm_phân_khúc_kmeans.R`  
   Thực hiện phân cụm K-means với bốn phân khúc và tổng hợp quy mô cùng đặc điểm hành vi của các phân khúc khách hàng.

9. `09_phân_tích_tỷ_trọng_doanh_thu_nhóm_đuôi_dài.R`  
   Phân tích tỷ trọng doanh thu từ nhóm đuôi dài giữa các phân khúc khách hàng và xem xét mối liên hệ với các thước đo hành vi khách hàng.

10. `10_phân_tích_độ_nhạy_theo_phương_pháp_chuẩn_hóa.R`  
    Đánh giá độ nhạy của kết quả phân cụm đối với các phương pháp chuẩn hóa dữ liệu khác nhau.

11. `11_phân_tích_độ_nhạy_kmeans_pam.R`  
    So sánh kết quả phân cụm K-means và phương pháp phân cụm quanh các đại diện (PAM) nhằm đánh giá tính ổn định của việc phân khúc khách hàng.

## Khả năng tái thực hiện

Để chạy toàn bộ quy trình phân tích, thực hiện lệnh:

```r
source("code/chạy_toàn_bộ.R")
```

## Chạy từng mã R riêng lẻ

Mỗi mã R cũng có thể được thực thi riêng khi cần kiểm tra các bước phân tích cụ thể.

Thực hiện các mã R theo thứ tự tuần tự để đảm bảo những đối tượng được tạo ra ở các bước trước đã sẵn sàng cho các bước tiếp theo.

Ví dụ:

```r
source("code/01_tiền_xử_lý_dữ_liệu.R")
source("code/02_phân_chia_danh_mục_sản_phẩm.R")
source("code/08_đặc_điểm_phân_khúc_kmeans.R")
```

## Các gói R cần thiết

Cài đặt các gói R cần thiết trước khi thực hiện phân tích:

```r
install.packages(c(
  "readxl",
  "dplyr",
  "here",
  "ggplot2",
  "tibble",
  "tidyr",
  "svglite"
))
```
