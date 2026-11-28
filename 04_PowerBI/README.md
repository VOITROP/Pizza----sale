# 📈 Power BI — Báo cáo bán hàng 2 trang

File: [`Pizza_Order_Dashboard.pbix`](Pizza_Order_Dashboard.pbix) · Nguồn: bảng `pizza_sales`

## Trang 1 — Home (tổng quan bán hàng)

![Power BI - Home](images/dashboard_overview.png)

| Visual | Nội dung |
| --- | --- |
| KPI card | Total Revenue, Avg Order Value, Total Pizzas Sold, Total Orders, Avg Pizzas Per Order |
| Column chart | Daily Trend for Total Orders: số đơn theo thứ trong tuần |
| Area chart | Monthly Trend for Total Orders: số đơn theo tháng |
| Donut chart | % of Sales by Pizza Category, % of Sales by Pizza Size |
| Funnel | Total Pizzas Sold by Pizza Category |
| Slicer | Pizza category, khoảng ngày |

## Trang 2 — Best/Worst Sellers (hiệu suất sản phẩm)

![Power BI - Best/Worst Sellers](images/dashboard_products.png)

| Visual | Nội dung |
| --- | --- |
| Bar chart × 6 | Top 5 và Bottom 5 pizza theo doanh thu, theo số lượng, theo số đơn |
| KPI card, slicer | Giống trang Home, lọc đồng bộ |
| Page navigator | Chuyển giữa hai trang |

## Measure KPI

Định nghĩa thống nhất với [từ điển KPI](../01_Documents/KPI_Definitions.md) và truy vấn A1–A5 trong [SQL](../03_SQL):

| Measure | Định nghĩa |
| --- | --- |
| Total Revenue | Tổng `total_price` |
| Total Orders | Số `order_id` duy nhất |
| Total Pizzas Sold | Tổng `quantity` |
| Avg Order Value | Total Revenue ÷ Total Orders |
| Avg Pizzas Per Order | Total Pizzas Sold ÷ Total Orders |

## Kiểm thử

Số liệu trên báo cáo được đối chiếu với kết quả SQL theo 20 test case trong [06_UAT](../06_UAT/UAT_Test_Cases.md). Các điểm cần chỉnh và kế hoạch retest: [Review_Notes.md](Review_Notes.md).
