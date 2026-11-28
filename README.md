<p align="center">
  <img src="assets/banner.png" alt="Pizza Order Analytics" width="100%">
</p>

<p align="center">
  <img src="https://img.shields.io/badge/SQL%20Server-T--SQL-CC2927?logo=microsoftsqlserver&logoColor=white" alt="SQL Server">
  <img src="https://img.shields.io/badge/Power%20BI-Dashboard-F2C811?logo=powerbi&logoColor=black" alt="Power BI">
  <img src="https://img.shields.io/badge/Excel-PivotChart%20%7C%20VBA-217346?logo=microsoftexcel&logoColor=white" alt="Excel">
  <img src="https://img.shields.io/badge/UAT-20%20test%20cases-2563EB" alt="UAT">
</p>

<p align="center">
  <a href="#-dashboard">Dashboard</a> ·
  <a href="03_SQL">SQL</a> ·
  <a href="04_PowerBI">Power BI</a> ·
  <a href="05_Excel">Excel</a> ·
  <a href="06_UAT">Kiểm thử</a> ·
  <a href="#-tác-giả">Tác giả</a>
</p>

---

## ⚡ Tóm tắt 30 giây

| | |
| --- | --- |
| **Bài toán** | Một cửa hàng pizza cần biết khi nào khách đặt nhiều nhất, danh mục và sản phẩm nào tạo doanh thu, để xếp ca và tối ưu thực đơn. |
| **Dữ liệu** | 48.620 dòng bán hàng, 21.350 đơn, cả năm 2015. |
| **Tôi đã làm** | Viết yêu cầu nghiệp vụ → kiểm tra chất lượng và phân tích dữ liệu bằng **SQL Server** → dựng dashboard **Power BI** và **Excel** → đối chiếu số liệu giữa các công cụ và thiết kế **20 test case UAT**. |
| **Kết quả** | 5 KPI khớp 5/5 giữa SQL và Excel; 17/17 truy vấn SQL chạy thành công; 4 nhận xét kinh doanh kèm đề xuất hành động. |

## 🧠 Kỹ năng thể hiện trong dự án

| Kỹ năng | Bằng chứng |
| --- | --- |
| Phân tích yêu cầu nghiệp vụ | [6 user story, 8 yêu cầu chức năng, 9 quy tắc nghiệp vụ](01_Documents/Business_Requirements.md), [từ điển KPI](01_Documents/KPI_Definitions.md) |
| SQL (T-SQL) | [Kiểm tra chất lượng dữ liệu](03_SQL/01_data_quality.sql), [chuẩn hóa](03_SQL/02_data_cleaning.sql), [17 truy vấn phân tích](03_SQL/03_business_analysis.sql): aggregate, `COUNT(DISTINCT)`, subquery, `TOP N` |
| Power BI | [Báo cáo 2 trang](04_PowerBI): measure KPI, card, donut, funnel, area chart, slicer, điều hướng trang |
| Excel nâng cao | [Dashboard 1 trang](05_Excel): PivotTable, PivotChart, Slicer dùng chung PivotCache, công thức insight động, VBA tự động dựng dashboard |
| Kiểm thử và đối chiếu số liệu | [Đối chiếu KPI](06_UAT/Test_Evidence/KPI_Reconciliation_2026-09-28.md), [20 test case UAT](06_UAT/UAT_Test_Cases.md), truy vết yêu cầu → SQL → test |
| Trình bày insight | 4 nhận xét kinh doanh định lượng kèm đề xuất hành động (bên dưới) |

## 📌 Kết quả chính

<table>
  <tr>
    <td align="center"><b>817.860</b><br><sub>Doanh thu</sub></td>
    <td align="center"><b>21.350</b><br><sub>Đơn hàng</sub></td>
    <td align="center"><b>49.574</b><br><sub>Pizza bán ra</sub></td>
    <td align="center"><b>38,31</b><br><sub>Giá trị đơn TB (AOV)</sub></td>
    <td align="center"><b>2,32</b><br><sub>Pizza / đơn</sub></td>
  </tr>
</table>

<sub>Đơn vị tiền giữ theo dữ liệu nguồn.</sub>

| # | Nhận xét | Đề xuất |
| --- | --- | --- |
| 1 | **Hai đỉnh trong ngày:** khung 17h–19h chiếm 31,59% số đơn, khung 12h–13h chiếm 23,3%. Thứ Sáu đông nhất trong tuần. | Tăng nhân sự và chuẩn bị nguyên liệu trước hai khung giờ này, nhất là tối thứ Sáu. |
| 2 | **Tháng 7 cao nhất (1.935 đơn), tháng 10 thấp nhất (1.646 đơn)**, chênh 17,56%. | Cân nhắc khuyến mãi tháng 9–10; cần thêm dữ liệu nhiều năm để khẳng định mùa vụ. |
| 3 | **Doanh thu chia đều giữa 4 danh mục:** Classic 26,91%, Supreme 25,46%, Chicken 23,96%, Veggie 23,68%. Size Large chiếm khoảng 46% doanh thu. | Ưu tiên tồn kho và combo cho size Large; cần dữ liệu chi phí để biết danh mục nào lãi nhất. |
| 4 | **Bán chạy nhất chưa chắc doanh thu cao nhất:** The Classic Deluxe bán nhiều nhất (2.453 pizza), The Thai Chicken có doanh thu cao nhất (43.434,25). | Theo dõi riêng số lượng và doanh thu khi chọn sản phẩm chủ lực; xem lại các món trong Bottom 5. |

## 📊 Dashboard

### Power BI — Tổng quan bán hàng

![Power BI - Tổng quan](04_PowerBI/images/dashboard_overview.png)

### Power BI — Hiệu suất sản phẩm

![Power BI - Sản phẩm](04_PowerBI/images/dashboard_products.png)

### Excel — Dashboard một trang

![Excel dashboard](05_Excel/images/excel_dashboard.png)

<sub>Tất cả ảnh ở phạm vi toàn năm 2015, tất cả danh mục.</sub>

## 🧩 Ba phần của dự án

<table>
  <tr>
    <th width="33%">🗄️ SQL Server</th>
    <th width="33%">📈 Power BI</th>
    <th width="33%">📗 Excel</th>
  </tr>
  <tr valign="top">
    <td>
      Kiểm tra dữ liệu rỗng, trùng, sai số tiền; chuẩn hóa; 17 truy vấn cho 5 KPI, xu hướng theo ngày/tháng, tỷ trọng danh mục/size, Top/Bottom 5.
      <br><br><a href="03_SQL"><b>Xem phần SQL →</b></a>
    </td>
    <td>
      Báo cáo 2 trang <i>Home</i> và <i>Best/Worst Sellers</i>: 5 KPI card, 11 biểu đồ, slicer danh mục và ngày, điều hướng giữa các trang.
      <br><br><a href="04_PowerBI"><b>Xem phần Power BI →</b></a>
    </td>
    <td>
      Dashboard 1 trang: 5 KPI, 8 PivotChart, 2 slicer lọc toàn bộ, khung Key Insights tự cập nhật; macro VBA dựng lại dashboard trong 1 lần chạy.
      <br><br><a href="05_Excel"><b>Xem phần Excel →</b></a>
    </td>
  </tr>
</table>

## 🔄 Quy trình

```mermaid
flowchart LR
    A[Yêu cầu nghiệp vụ<br/>user story, KPI] --> B[SQL Server<br/>kiểm tra & phân tích]
    B --> C[Power BI<br/>báo cáo 2 trang]
    B --> D[Excel<br/>dashboard 1 trang]
    C --> E[Đối chiếu số liệu<br/>& UAT]
    D --> E
    E --> F[Nhận xét &<br/>đề xuất kinh doanh]
```

Ví dụ truy vết: câu hỏi *"Tháng nào nhiều đơn nhất?"* → số đơn định nghĩa bằng mã đơn duy nhất (FR03) → truy vấn SQL theo tháng (C) → đối chiếu từng điểm trên biểu đồ (TC07).

## ✅ Kiểm thử và đối chiếu

| Hạng mục | Kết quả |
| --- | --- |
| 5 KPI: SQL so với Excel | Khớp 5/5 |
| 17 truy vấn SQL | Chạy thành công 17/17 |
| Dashboard Excel so với SQL | KPI, số đơn theo ngày/tháng và tỷ trọng danh mục khớp kết quả SQL |
| UAT trên Power BI | 20 test case đã thiết kế, đang retest theo phiên bản SQL mới |

Chi tiết: [tổng hợp kiểm thử](06_UAT/Test_Summary.md) · [kịch bản UAT](06_UAT/UAT_Test_Cases.md) · [kết quả SQL](06_UAT/Test_Evidence/Current_SQL_Results.txt) · [số liệu cho nhận xét](06_UAT/Test_Evidence/Business_Insights_Evidence.md) · [ghi chú rà soát Power BI](04_PowerBI/Review_Notes.md)

## 📁 Cấu trúc thư mục

```text
Pizza----sale
├── 01_Documents   Yêu cầu nghiệp vụ, định nghĩa KPI
├── 02_Data        Dữ liệu nguồn (.xlsx, .csv mẫu), từ điển dữ liệu
├── 03_SQL         Script kiểm tra, chuẩn hóa, 17 truy vấn phân tích
├── 04_PowerBI     File .pbix, ảnh dashboard, ghi chú rà soát
├── 05_Excel       Dashboard Excel, macro VBA, ảnh dashboard
├── 06_UAT         Test case, bằng chứng kiểm thử, đối chiếu KPI
├── assets         Banner README
└── README.md
```

## ⚠️ Giới hạn và hướng phát triển

- Dữ liệu chỉ có một năm và không có chi phí, nên chưa đánh giá được lợi nhuận hay tính mùa vụ.
- Phạm vi là phân tích bán hàng; không gồm vận hành, quảng cáo hay xử lý đơn thực tế.
- Hướng tiếp theo: thêm dữ liệu nhiều năm và chi phí nguyên liệu để phân tích lợi nhuận theo sản phẩm; hoàn tất retest UAT trên Power BI.

## 👤 Tác giả

**Nguyễn Hoàng Long** — Cử nhân Hệ thống thông tin quản lý, Đại học Tài chính – Marketing (UFM), TP.HCM.
Định hướng: Data Analyst · Operations · IT Audit.

GitHub: [VOITROP](https://github.com/VOITROP)
