# Pizza Order Analytics — Phân tích doanh thu và kiểm thử báo cáo bán hàng

**Dự án cá nhân · SQL Server · Power BI · Excel**

Phân tích 48.620 dòng bán hàng (21.350 đơn, năm 2015) để trả lời ba câu hỏi: nhu cầu thay đổi theo thời gian ra sao, danh mục nào tạo doanh thu, và sản phẩm nào là chủ lực. Điểm khác của dự án: mọi con số trên dashboard đều được truy vết từ yêu cầu nghiệp vụ đến câu SQL và test case UAT.

## Kết quả chính

| KPI | Giá trị |
| --- | --- |
| Doanh thu | 817.860,05 |
| Số đơn | 21.350 |
| Số pizza bán | 49.574 |
| Giá trị đơn trung bình (AOV) | 38,31 |
| Pizza trung bình mỗi đơn | 2,32 |

Đơn vị tiền giữ theo dữ liệu nguồn.

**1. Nhu cầu có hai đỉnh trong ngày.** Khung 17h–19h chiếm 31,59% số đơn, khung trưa 12h–13h chiếm 23,3%. Đây là cơ sở để xếp ca nhân sự và chuẩn bị nguyên liệu theo giờ.

**2. Tháng 7 cao nhất, tháng 10 thấp nhất.** Tháng 7 có 1.935 đơn, nhiều hơn tháng 10 (1.646 đơn) 17,56%. Một năm dữ liệu chưa đủ để khẳng định mùa vụ lặp lại.

**3. Doanh thu phân tán đều giữa các danh mục.** Classic dẫn đầu với 26,91%, Supreme 25,46%, Chicken 23,96%, Veggie 23,68%. Không có danh mục nào áp đảo, nên ưu tiên nguồn lực cần thêm dữ liệu lợi nhuận.

**4. Bán chạy nhất chưa chắc mang lại doanh thu cao nhất.** The Classic Deluxe Pizza bán nhiều nhất (2.453 pizza), nhưng The Thai Chicken Pizza có doanh thu cao nhất (43.434,25). Cần theo dõi riêng hai chỉ số khi chọn sản phẩm chủ lực.

## Dashboard

### Tổng quan bán hàng

![Dashboard tổng quan bán hàng](06_Images/dashboard_overview.png)

### Hiệu suất sản phẩm

![Dashboard hiệu suất sản phẩm](06_Images/dashboard_products.png)

Ảnh ở phạm vi toàn năm 2015, tất cả danh mục.

### Phiên bản Excel

![Excel dashboard](06_Images/excel_dashboard.png)

Dashboard một trang trên Excel (PivotTable, PivotChart, Slicer): 5 KPI, 8 biểu đồ, bộ lọc danh mục và size, khung Key Insights tự cập nhật theo bộ lọc. Chi tiết và macro dựng lại: [07_Excel_Dashboard](07_Excel_Dashboard).

## Quy trình

**Yêu cầu nghiệp vụ → định nghĩa KPI → SQL → Power BI → đối chiếu và UAT → nhận xét kinh doanh**

1. Viết 6 user story, 8 yêu cầu chức năng, 9 quy tắc nghiệp vụ kèm tiêu chí chấp nhận.
2. Chuẩn hóa định nghĩa 5 KPI, phạm vi bộ lọc và cách xử lý dữ liệu rỗng.
3. Kiểm tra chất lượng dữ liệu, chuẩn hóa và tổng hợp bằng SQL Server.
4. Dựng báo cáo Power BI 2 trang: xu hướng theo thời gian, cơ cấu doanh thu, xếp hạng sản phẩm.
   Dựng thêm dashboard Excel một trang bằng PivotTable, PivotChart và Slicer.
5. Đối chiếu số liệu giữa SQL, Excel và Power BI; thiết kế 20 test case UAT.

Ví dụ truy vết: câu hỏi "Tháng nào nhiều đơn nhất?" → số đơn được định nghĩa bằng mã đơn duy nhất (FR03) → tổng hợp SQL theo tháng (truy vấn C) → đối chiếu từng điểm trên biểu đồ (TC07).

## Kiểm thử và đối chiếu

| Hạng mục | Kết quả |
| --- | --- |
| 5 KPI: SQL so với Excel | Khớp 5/5 |
| 17 câu truy vấn SQL | Chạy thành công 17/17 |
| UAT trên Power BI | Đã thiết kế 20 test case, đang retest theo SQL phiên bản mới |

Chi tiết: [tổng hợp kiểm thử](04_UAT/Test_Summary.md), [kịch bản UAT](04_UAT/UAT_Test_Cases.md), [kết quả SQL](04_UAT/Test_Evidence/Current_SQL_Results.txt), [số liệu cho nhận xét](04_UAT/Test_Evidence/Business_Insights_Evidence.md), [ghi chú rà soát dashboard](05_PowerBI/Review_Notes.md).

Truy vấn cho nhận xét 1 (số đơn theo giờ):

```sql
SELECT DATEPART(HOUR, order_time) AS Order_Hour,
       COUNT(DISTINCT order_id)   AS Orders
FROM dbo.pizza_sales
GROUP BY DATEPART(HOUR, order_time)
ORDER BY Order_Hour;
```

## Giới hạn

- Dữ liệu chỉ có một năm và không có chi phí, nên chưa đánh giá được lợi nhuận hay tính mùa vụ.
- Phạm vi là phân tích bán hàng; không gồm vận hành gian hàng, quảng cáo hay xử lý đơn thực tế.

## Cấu trúc thư mục

| Thư mục | Nội dung |
| --- | --- |
| [01_Documents](01_Documents) | [Yêu cầu nghiệp vụ](01_Documents/Business_Requirements.md), [định nghĩa KPI](01_Documents/KPI_Definitions.md) |
| [02_Data](02_Data) | [Dữ liệu Excel](02_Data/pizza_sales_excel_file.xlsx), [dữ liệu mẫu](02_Data/sample_data.csv), [từ điển dữ liệu](02_Data/Data_Dictionary.md) |
| [03_SQL](03_SQL) | [Kiểm tra dữ liệu](03_SQL/01_data_quality.sql), [chuẩn hóa](03_SQL/02_data_cleaning.sql), [phân tích](03_SQL/03_business_analysis.sql), [thứ tự chạy](03_SQL/README.md) |
| [04_UAT](04_UAT) | Test case, bằng chứng kiểm thử, tài liệu UAT gốc |
| [05_PowerBI](05_PowerBI) | [File dashboard .pbix](05_PowerBI/Pizza_Order_Dashboard.pbix), ghi chú rà soát |
| [06_Images](06_Images) | Ảnh dashboard |
| [07_Excel_Dashboard](07_Excel_Dashboard) | [File dashboard Excel](07_Excel_Dashboard/Pizza_Excel_Dashboard.xlsx), [macro dựng lại](07_Excel_Dashboard/BuildPizzaDashboard.bas), ảnh nền bố cục |
