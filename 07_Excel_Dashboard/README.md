# Excel Dashboard — Pizza Sales 2015

Dashboard một trang dựng hoàn toàn trên Excel (PivotTable, PivotChart, Slicer), dùng cùng bộ dữ liệu `pizza_sales` với phần SQL và Power BI. Mọi KPI và biểu đồ lọc theo slicer, khung **Key Insights** tự cập nhật theo lựa chọn.

![Excel dashboard](../06_Images/excel_dashboard.png)

## Nội dung thư mục

| File | Mô tả |
| --- | --- |
| `Pizza_Excel_Dashboard.xlsx` | File dashboard hoàn chỉnh |
| `BuildPizzaDashboard.bas` | Macro VBA dựng lại toàn bộ dashboard từ bảng `pizza_sales` (chạy lại được nhiều lần) |
| `dashboard_background.png` | Ảnh nền bố cục 1920×1080 đặt ở ô A1 của sheet Dashboard |

## Cấu trúc workbook

| Sheet | Vai trò |
| --- | --- |
| `Dashboard` | Trang trình bày: 5 KPI, 8 biểu đồ, 2 slicer, khung Key Insights |
| `KPI` | PivotTable KPI (cột H) và các công thức tính insight (cột H:I) |
| `Trends for Total Order` | Pivot số đơn theo thứ trong tuần, theo giờ, theo tháng |
| `Percentage of Sales` | Pivot doanh thu theo danh mục và theo size |
| `Best & Worst Sellers` | Pivot số pizza theo danh mục, Top 5 và Bottom 5 sản phẩm |
| `pizza_sales` | Bảng dữ liệu nguồn (Excel Table `pizza_sales`) |

Tất cả pivot dùng chung một PivotCache, nên hai slicer **Pizza Category** và **Pizza Size** lọc đồng thời mọi biểu đồ và KPI.

## KPI

| KPI | Cách tính | Giá trị (toàn năm) |
| --- | --- | --- |
| Total Revenue | Tổng `total_price` | 817.860 |
| Avg Order Value | Total Revenue ÷ Total Orders | 38,31 |
| Total Pizzas Sold | Tổng `quantity` | 49.574 |
| Total Orders | Tổng cột phụ `total_orders` (= 1 ÷ số dòng của mỗi đơn, nên tổng bằng số `order_id` duy nhất) | 21.350 |
| Avg Pizzas Per Order | Total Pizzas Sold ÷ Total Orders | 2,32 |

Các con số khớp với kết quả SQL và Power BI ở [04_UAT](../04_UAT/Test_Summary.md).

## Biểu đồ và câu hỏi trả lời

| Biểu đồ | Câu hỏi |
| --- | --- |
| Daily Trend for Total Orders | Ngày nào trong tuần đông đơn nhất? (Friday, cột đậm) |
| Hourly Trend for Total Orders | Giờ cao điểm? (12 PM, 1 PM và khung 5–7 PM) |
| % of Sales by Pizza Category | Danh mục nào đóng góp doanh thu? (Classic 27%) |
| % of Sales by Pizza Size | Size nào bán chạy? (Large 46%) |
| Total Pizzas Sold by Pizza Category | Danh mục nào bán nhiều pizza nhất? (Classic 14.888) |
| Top 5 / Bottom 5 Sellers | Sản phẩm chủ lực và sản phẩm cần xem lại |
| Monthly Trend for Total Orders | Tháng cao nhất / thấp nhất? (Jul / Oct) |

## Key Insights tự động

Khung insight bên trái liên kết tới ô công thức trên sheet `KPI` (INDEX/MATCH trên kết quả pivot), nên khi chọn slicer khác, nội dung đổi theo. Ví dụ với toàn bộ dữ liệu:

- Orders peak on Friday and Thursday. Busiest hours: 12 PM and 1 PM.
- Best month: Jul · Lowest month: Oct
- Best seller: The Classic Deluxe Pizza · Worst seller: The Brie Carre Pizza

## Dựng lại dashboard bằng macro

1. Mở workbook có bảng `pizza_sales`, sheet `KPI` và sheet `Dashboard`.
2. Chèn `dashboard_background.png` vào sheet `Dashboard` tại ô A1, giữ kích thước gốc (20″ × 11,25″).
3. `Alt+F11` → **File → Import File…** → chọn `BuildPizzaDashboard.bas` → đặt con trỏ trong `BuildPizzaDashboard` và nhấn `F5`.
4. Lưu lại dạng `.xlsx` và chọn **Save and erase features** để bỏ macro khỏi file.

Macro xóa mọi đối tượng nó tạo (tên bắt đầu bằng `PZ_`) trước khi dựng lại, nên có thể chạy nhiều lần.

## Ghi chú thiết kế

- Bảng màu một tông xanh, cột cao nhất tô đậm để nhấn mạnh giá trị lớn nhất.
- Bỏ trục giá trị và lưới, hiển thị nhãn số trực tiếp để giảm nhiễu.
- Nhãn phần trăm dưới 4% trên biểu đồ vòng được ẩn để tránh chồng chữ.
