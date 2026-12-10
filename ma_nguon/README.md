# Mã nguồn

Thư mục này chứa các mã R được sử dụng để tái thực hiện các phân tích thực nghiệm về hành vi xây dựng danh mục sản phẩm của khách hàng bán buôn.

## Quy trình thực hiện

Quy trình phân tích cần được thực hiện tuần tự:

1. `01_tien_xu_ly_du_lieu.R`
   Gộp dữ liệu giao dịch từ hai giai đoạn và loại bỏ các bản ghi mua hàng không hợp lệ.
2. `02_phan_chia_danh_muc_san_pham.R`
   Phân loại sản phẩm thành các danh mục sản phẩm và chuẩn bị dữ liệu giao dịch đã được phân loại.
3. `03_thuoc_do_hanh_vi_khach_hang.R`
   Xây dựng các thước đo hành vi ở cấp độ khách hàng (tần suất mua hàng, độ đa dạng danh mục sản phẩm và entropy hành vi), đồng thời tạo thống kê mô tả và biểu đồ phân phối.
4. `04_tuong_quan_cac_thuoc_do_hanh_vi.R`
   Phân tích mối tương quan giữa các thước đo hành vi khách hàng.
5. `05_tan_suat_do_da_dang_phan_tich.R`
   Phân tích mối quan hệ giữa tần suất mua hàng và độ đa dạng danh mục sản phẩm bằng các mô hình hồi quy.
6. `06_do_da_dang_entropy_phan_tich.R`
   Phân tích mối quan hệ giữa độ đa dạng danh mục sản phẩm và entropy hành vi, bao gồm sự biến thiên entropy trong các nhóm có cùng độ đa dạng và chỉ số đồng đều Pielou.
7. `07_danh_gia_phan_cum_kmeans.R`
   Đánh giá các phương án phân cụm K-means với số lượng phân cụm khác nhau và đánh giá độ ổn định của phân cụm.
8. `08_dac_diem_phan_khuc_kmeans.R`
   Thực hiện phân cụm K-means với bốn phân khúc và tổng hợp quy mô cùng đặc điểm hành vi của các phân khúc khách hàng.
9. `09_phan_tich_ty_trong_doanh_thu_nhom_duoi_dai.R`
   Phân tích tỷ trọng doanh thu từ nhóm đuôi dài giữa các phân khúc khách hàng và xem xét mối liên hệ với các thước đo hành vi khách hàng.
10. `10_phan_tich_do_nhay_theo_phuong_phap_chuan_hoa.R`
    Đánh giá độ nhạy của kết quả phân cụm đối với các phương pháp chuẩn hóa dữ liệu khác nhau.
11. `11_phan_tich_do_nhay_kmeans_pam.R`
    So sánh kết quả phân cụm K-means và phương pháp phân cụm quanh các đại diện (PAM) nhằm đánh giá tính ổn định của việc phân khúc khách hàng.

## Khả năng tái thực hiện

Để chạy toàn bộ quy trình phân tích, thực hiện lệnh:

```r
source("ma_nguon/chay_toan_bo.R")
```

## Chạy từng mã R riêng lẻ

Mỗi mã R cũng có thể được thực thi riêng khi cần kiểm tra các bước phân tích cụ thể.

Thực hiện các mã R theo thứ tự tuần tự để đảm bảo những đối tượng được tạo ra ở các bước trước đã sẵn sàng cho các bước tiếp theo.

Ví dụ:

```r
source("ma_nguon/01_tien_xu_ly_du_lieu.R")
source("ma_nguon/02_phan_chia_danh_muc_san_pham.R")
source("ma_nguon/08_dac_diem_phan_khuc_kmeans.R")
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
