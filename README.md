# PHÂN KHÚC KHÁCH HÀNG BÁN BUÔN THEO HÀNH VI XÂY DỰNG DANH MỤC MUA HÀNG VÀ PHÂN TÍCH MỐI LIÊN HỆ VỚI TỶ TRỌNG DOANH THU ĐUÔI DÀI

## Giới thiệu

Repository này được xây dựng phục vụ luận văn tốt nghiệp đại học của sinh viên **Phạm Thị Cẩm Hường**, mã số sinh viên **B2302161**, ngành **Marketing**, Trường Kinh tế, Đại học Cần Thơ.

**Tên luận văn:**

> PHÂN KHÚC KHÁCH HÀNG BÁN BUÔN THEO HÀNH VI XÂY DỰNG DANH MỤC MUA HÀNG VÀ PHÂN TÍCH MỐI LIÊN HỆ VỚI TỶ TRỌNG DOANH THU ĐUÔI DÀI

Nghiên cứu trước tiên xem xét ba thước đo hành vi khách hàng có tính bổ sung thông qua thống kê mô tả và phân tích mối quan hệ:

- **Tần suất mua hàng**
- **Độ đa dạng danh mục sản phẩm**
- **Entropy hành vi**

Dựa trên các phân tích này, nghiên cứu thực hiện phân khúc khách hàng theo ba khía cạnh hành vi có tính bổ sung:

- **Tần suất mua hàng được biến đổi logarit**
- **Độ đa dạng danh mục sản phẩm được điều chỉnh theo tần suất mua hàng**
- **Chỉ số đồng đều Pielou**

Sử dụng bộ dữ liệu **Online Retail II**, phân tích thực nghiệm tập trung vào:

- phân tích mô tả các thước đo hành vi khách hàng
- phân tích tương quan giữa các thước đo hành vi
- phân khúc khách hàng bằng phương pháp phân cụm K-means
- phân tích sự khác biệt về tỷ trọng doanh thu nhóm đuôi dài giữa các phân khúc khách hàng bằng kiểm định Kruskal–Wallis và kiểm định hậu nghiệm Dunn với hiệu chỉnh Holm
- phân tích mối liên hệ giữa tỷ trọng doanh thu nhóm đuôi dài và các thước đo hành vi bằng tương quan Spearman

Phương án phân cụm K-means gồm bốn phân khúc được đánh giá thông qua:

- tổng bình phương sai lệch trong cụm
- độ rộng hình bóng trung bình
- chỉ số Calinski–Harabasz
- chỉ số Davies–Bouldin
- đánh giá độ ổn định phân cụm dựa trên 500 lần lấy mẫu bootstrap và độ tương đồng Jaccard trung bình

Phân tích mô tả và phân tích tương quan giữa các thước đo hành vi được thực hiện trước tiên trên toàn bộ tập dữ liệu khách hàng nhằm xem xét phân phối của các biến hành vi và mối quan hệ giữa chúng. Tiếp theo, nghiên cứu phân chia dữ liệu thành hai giai đoạn theo thời gian. **Giai đoạn 1** kéo dài từ ngày 01/12/2009 đến ngày 30/11/2010, được sử dụng để xây dựng các chỉ số hành vi và phân cụm khách hàng. **Giai đoạn 2** kéo dài từ ngày 01/12/2010 đến ngày 09/12/2011, được sử dụng để xem xét tỷ trọng doanh thu nhóm đuôi dài ở giai đoạn tiếp theo giữa các cụm khách hàng được hình thành. Việc tách biệt hai giai đoạn theo thời gian cho phép nghiên cứu xem xét mối liên hệ giữa các kiểu xây dựng danh mục sản phẩm của khách hàng trong giai đoạn 1 và đóng góp doanh thu tiếp theo từ các danh mục sản phẩm thuộc nhóm đuôi dài trong giai đoạn 2.

## Các phân tích độ nhạy bổ sung

Để đánh giá tính vững của phương án phân cụm K-means gồm bốn phân khúc đã lựa chọn, nghiên cứu thực hiện hai phân tích độ nhạy bổ sung:

1. **Phương pháp chuẩn hóa:** Áp dụng phương pháp chuẩn hóa robust thay thế cho chuẩn hóa Z-score nhằm đánh giá mức độ nhạy của kết quả phân cụm đối với phương pháp chuẩn hóa dữ liệu.
2. **Thuật toán phân cụm:** Áp dụng phương pháp phân cụm quanh các đại diện (Partitioning Around Medoids – PAM) thay thế cho K-means nhằm đánh giá liệu cấu trúc phân khúc được xác định có phụ thuộc vào thuật toán phân cụm hay không.

Các mã R tương ứng với những phân tích độ nhạy được cung cấp trong thư mục `ma_nguon/`.

## Đóng góp của nghiên cứu

Nghiên cứu có hai đóng góp chính. Thứ nhất, nghiên cứu cung cấp góc nhìn hành vi về các kiểu xây dựng danh mục sản phẩm của khách hàng bán buôn thông qua việc xem xét tần suất mua hàng, độ đa dạng danh mục sản phẩm được điều chỉnh theo tần suất mua hàng và mức độ đồng đều trong phân bổ hoạt động mua hàng như ba khía cạnh riêng biệt nhưng có tính bổ sung. Cụ thể, việc phân biệt độ đa dạng danh mục sản phẩm với mức độ đồng đều trong phân bổ hoạt động mua hàng cho phép phân tích đặc điểm khác biệt cả về phạm vi danh mục sản phẩm được lựa chọn lẫn cách thức hoạt động mua hàng được phân bổ giữa các danh mục đó.

Thứ hai, nghiên cứu cung cấp bằng chứng thực nghiệm về mối liên hệ giữa các hành vi mua hàng trước đó và tỷ trọng doanh thu nhóm đuôi dài ở giai đoạn tiếp theo. Bằng cách tách biệt các thước đo hành vi trong giai đoạn 1 khỏi kết quả doanh thu trong giai đoạn 2, nghiên cứu xem xét cách thức những khác biệt trong hành vi xây dựng danh mục sản phẩm của khách hàng có liên hệ với đóng góp doanh thu tiếp theo từ các danh mục sản phẩm ít phổ biến hơn. Những kết quả này mở rộng hiểu biết về hành vi mua hàng của khách hàng bán buôn vượt ra ngoài tần suất giao dịch và giá trị kinh tế, thông qua việc xem xét thành phần danh mục sản phẩm và mối liên hệ của thành phần này với đóng góp doanh thu nhóm đuôi dài ở giai đoạn tiếp theo.

## Cấu trúc repository

```text
luan-van/
├── README.md
├── du_lieu/
│   └── README.md
├── ma_nguon/
│   ├── 01_tien_xu_ly_du_lieu.R
│   ├── 02_phan_chia_danh_muc_san_pham.R
│   ├── 03_thuoc_do_hanh_vi_khach_hang.R
│   ├── 04_tuong_quan_cac_thuoc_do_hanh_vi.R
│   ├── 05_tan_suat_do_da_dang_phan_tich.R
│   ├── 06_do_da_dang_entropy_phan_tich.R
│   ├── 07_danh_gia_phan_cum_kmeans.R
│   ├── 08_dac_diem_phan_khuc_kmeans.R
│   ├── 09_phan_tich_ty_trong_doanh_thu_nhom_duoi_dai.R
│   ├── 10_phan_tich_do_nhay_theo_phuong_phap_chuan_hoa.R
│   ├── 11_phan_tich_do_nhay_kmeans_pam.R
│   └── chay_toan_bo.R
├── hinh_ve/
├── ket_qua/
├── .gitignore
└── README.md
```

- **`du_lieu/`** — Chứa dữ liệu nghiên cứu và hướng dẫn tải xuống, chuẩn bị dữ liệu.
- **`ma_nguon/`** — Chứa các mã R được sử dụng để tái thực hiện các phân tích thực nghiệm.
- **`hinh_ve/`** — Chứa các biểu đồ được tạo ra từ quy trình phân tích.
- **`ket_qua/`** — Chứa các bảng và kết quả số liệu được tạo ra từ quy trình phân tích.

## Dữ liệu

Nghiên cứu sử dụng bộ dữ liệu **Online Retail II** từ UCI Machine Learning Repository.

Bộ dữ liệu được cung cấp công khai tại:

[UCI Machine Learning Repository — Online Retail II](https://archive.ics.uci.edu/dataset/502/online+retail+ii)

Để biết hướng dẫn tải xuống bộ dữ liệu và đặt tệp dữ liệu cần thiết vào repository, xem [`du_lieu/README.md`](https://github.com/CamHuongPham/wholesale-customer-portfolio-behavior/blob/main/du_lieu/README.md).

## Các yêu cầu

Phân tích được thực hiện bằng **R** và yêu cầu các gói sau:

```r
install.packages(c(
  "readxl",
  "dplyr",
  "tibble",
  "ggplot2",
  "tidyr",
  "svglite",
  "here"
))
```

Các mã R riêng lẻ sẽ tải những gói cần thiết thông qua hàm `library()`.

## Khả năng tái thực hiện

### 1. Tải repository

Tải repository này về máy tính và giải nén nếu cần thiết.

### 2. Chuẩn bị dữ liệu

Thực hiện theo hướng dẫn trong [`du_lieu/README.md`](https://github.com/CamHuongPham/wholesale-customer-portfolio-behavior/blob/main/du_lieu/README.md) để tải bộ dữ liệu **Online Retail II** và đặt tệp Excel cần thiết vào thư mục `du_lieu/`.

### 3. Mở project trong RStudio

Trong RStudio, chọn:

**File → New Project → Existing Directory → Browse**

Sau đó, chọn thư mục repository `luan-van` đã được giải nén và nhấn **Create Project**.

Việc mở repository dưới dạng một R Project giúp hàm `here()` xác định đúng thư mục gốc của project, đảm bảo các đường dẫn tương đối trong mã nguồn được xử lý chính xác.

### 4. Thực hiện phân tích

Để tái thực hiện toàn bộ phân tích thực nghiệm, chạy:

```r
source("ma_nguon/chay_toan_bo.R")
```

Các mã R được thực thi tuần tự theo quy trình được mô tả trong [`ma_nguon/README.md`](https://github.com/CamHuongPham/wholesale-customer-portfolio-behavior/blob/main/ma_nguon/README.md).

Các mã R riêng lẻ cũng có thể được thực thi độc lập khi cần kiểm tra những bước phân tích cụ thể.

## Kết quả đầu ra

Việc chạy toàn bộ quy trình phân tích sẽ tự động tạo ra các kết quả sau:

- **Hình và biểu đồ** được lưu trong thư mục `hinh_ve/`.
- **Các bảng và kết quả số liệu** được lưu trong thư mục `ket_qua/`.

Các kết quả đầu ra này được tạo tự động bởi những mã R tương ứng trong quy trình phân tích.
