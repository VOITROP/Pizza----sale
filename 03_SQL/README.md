# 🗄️ SQL Server — Kiểm tra và phân tích dữ liệu

Toàn bộ số liệu của dự án bắt nguồn từ các truy vấn T-SQL trên bảng `dbo.pizza_sales` (48.620 dòng, năm 2015). Dashboard Power BI và Excel đều được đối chiếu lại với kết quả ở đây.

## Các script

| File | Mục đích |
| --- | --- |
| [`01_data_quality.sql`](01_data_quality.sql) | Kiểm tra chất lượng: giá trị rỗng, số lượng ≤ 0, giá âm, `pizza_id` trùng, đơn có nhiều ngày, sai lệch `total_price` so với `unit_price × quantity` |
| [`02_data_cleaning.sql`](02_data_cleaning.sql) | Đề xuất chuẩn hóa chỉ đọc (không ghi đè dữ liệu nguồn), ánh xạ giá trị chính xác |
| [`03_business_analysis.sql`](03_business_analysis.sql) | 17 truy vấn phân tích (A–L) cho KPI, xu hướng, tỷ trọng và xếp hạng sản phẩm |
| `SQL_Original.docx` | Tài liệu SQL gốc, lưu nguyên trạng |

## Truy vấn phân tích

| Nhóm | Câu hỏi | Kỹ thuật |
| --- | --- | --- |
| A1–A5 | 5 KPI: doanh thu, AOV, số pizza, số đơn, pizza/đơn | `SUM`, `COUNT(DISTINCT)`, `CAST` |
| B | Số đơn theo thứ trong tuần | `DATENAME(DW, …)`, `GROUP BY` |
| C | Số đơn theo tháng | `DATENAME(MONTH, …)` |
| D, E | Tỷ trọng doanh thu theo danh mục, theo size | Subquery cho mẫu số |
| F | Số pizza theo danh mục (tháng 2) | `WHERE MONTH(…) = 2` |
| G–L | Top/Bottom 5 pizza theo doanh thu, số lượng, số đơn | `TOP 5`, `ORDER BY` |

Ví dụ — tỷ trọng doanh thu theo danh mục:

```sql
SELECT pizza_category,
       CAST(SUM(total_price) AS DECIMAL(10,2)) AS Total_Revenue,
       CAST(SUM(total_price) * 100 / (SELECT SUM(total_price) FROM pizza_sales)
            AS DECIMAL(10,2)) AS Revenue_Percent
FROM pizza_sales
GROUP BY pizza_category;
```

## Kết quả chính

| KPI | Kết quả |
| --- | --- |
| Total Revenue | 817.860,05 |
| Avg Order Value | 38,31 |
| Total Pizzas Sold | 49.574 |
| Total Orders | 21.350 |
| Avg Pizzas Per Order | 2,32 |

Toàn bộ 17 câu SELECT đã chạy thành công: [Current_SQL_Results.txt](../06_UAT/Test_Evidence/Current_SQL_Results.txt).

## Cách chạy

1. Chọn database chứa bảng `pizza_sales` trong SQL Server.
2. Chạy `01_data_quality.sql` để kiểm tra dữ liệu trước khi phân tích.
3. Mở `03_business_analysis.sql`, bôi đen câu SELECT cần chạy rồi nhấn Execute.

## Ghi chú kỹ thuật

- Tên cột đã thống nhất: `Avg_Order_Value`, `Total_Pizzas_Sold`, `Total_Orders`, `Total_Revenue`, `Avg_Pizzas_Per_Order`, `Revenue_Percent`.
- F chỉ lấy tháng 2. B/C chưa sắp theo thời gian; C nhóm theo tên tháng, chưa tách năm. Top/Bottom chưa có tiêu chí phụ khi đồng hạng.
- Nếu thêm `WHERE` vào tỷ trọng D/E, phải lọc cả tử số và mẫu số. Không dùng ví dụ Classic cuối file để thay thế test lọc kết hợp ngày/danh mục.
- `01_data_quality.sql` và `02_data_cleaning.sql` là script hỗ trợ, không thay thế truy vấn A–L. `Beginner_SQL_Results.txt` trong thư mục UAT là lịch sử của file SQL cũ, không phải kết quả hiện tại.
