Attribute VB_Name = "BuildPizzaDashboard"
' =====================================================================
' Pizza Sales - Excel Dashboard builder
' Rebuilds the full dashboard on sheet "Dashboard" from table pizza_sales:
'   - 3 pivot sheets: Trends for Total Order / Percentage of Sales / Best & Worst Sellers
'   - KPI pivot + insight formulas on sheet KPI (columns H:I)
'   - 5 KPI cards, 8 pivot charts, 2 slicers, dynamic Key Insights panel
' Requirements: sheet "Dashboard" with the background image (dashboard_background.png)
'               placed at A1 at 100% size (20in x 11.25in), table named pizza_sales.
' Usage: Alt+F11 > File > Import File... > run BuildPizzaDashboard
'        Safe to re-run: it removes everything it created (names start with PZ_) first.
' =====================================================================
Option Explicit

Dim gL As Double, gT As Double, gK As Double

Function PX(ByVal x As Double) As Double
    PX = gL + x * gK
End Function

Function PY(ByVal y As Double) As Double
    PY = gT + y * gK
End Function

Function HasKPIText(s As Shape) As Boolean
    Dim t As String, it As Shape
    On Error Resume Next
    If s.Type = msoGroup Then
        For Each it In s.GroupItems
            t = ""
            t = it.TextFrame2.TextRange.Text
            If InStr(t, "Total Revenue") > 0 Or InStr(t, "817860") > 0 Then HasKPIText = True
        Next it
    Else
        t = s.TextFrame2.TextRange.Text
        If InStr(t, "Total Revenue") > 0 Or InStr(t, "817860") > 0 Then HasKPIText = True
    End If
End Function

Function MakePT(pc As PivotCache, ws As Worksheet, col As Long, nm As String, rowF As String, dataF As String, cap As String, fmt As String) As PivotTable
    Dim pt As PivotTable
    Set pt = pc.CreatePivotTable(TableDestination:=ws.Cells(3, col), TableName:=nm)
    pt.ColumnGrand = False
    pt.RowGrand = False
    If rowF <> "" Then pt.PivotFields(rowF).Orientation = xlRowField
    With pt.AddDataField(pt.PivotFields(dataF), cap, xlSum)
        .NumberFormat = fmt
    End With
    Set MakePT = pt
End Function

Function AddTB(ws As Worksheet, nm As String, txt As String, L As Double, T As Double, W As Double, H As Double) As Shape
    Dim s As Shape
    Set s = ws.Shapes.AddTextbox(msoTextOrientationHorizontal, L, T, W, H)
    s.Name = nm
    s.Fill.Visible = msoFalse
    s.Line.Visible = msoFalse
    With s.TextFrame2
        .MarginLeft = 0: .MarginRight = 0: .MarginTop = 0: .MarginBottom = 0
        .WordWrap = msoTrue
        .AutoSize = msoAutoSizeNone
        .VerticalAnchor = msoAnchorMiddle
        If txt <> "" Then .TextRange.Text = txt
    End With
    Set AddTB = s
End Function

Sub StyleTB(s As Shape, sz As Double, isBold As Boolean, clr As Long, align As Long)
    With s.TextFrame2.TextRange
        .Font.Name = "Segoe UI"
        .Font.Size = sz
        .Font.Bold = IIf(isBold, msoTrue, msoFalse)
        .Font.Fill.ForeColor.RGB = clr
        .ParagraphFormat.Alignment = align
    End With
End Sub

Function MakeChart(ws As Worksheet, pt As PivotTable, ct As Long, ttl As String, x As Double, y As Double, w As Double, h As Double, nm As String) As Chart
    Const pad As Double = 10
    Dim s As Shape, ch As Chart
    Set s = ws.Shapes.AddChart2(-1, ct, PX(x + pad), PY(y + pad), (w - 2 * pad) * gK, (h - 2 * pad) * gK)
    s.Name = nm
    Set ch = s.Chart
    ch.SetSourceData pt.TableRange1
    ch.ChartType = ct
    On Error Resume Next
    ch.ShowAllFieldButtons = False
    ch.HasLegend = False
    ch.ChartArea.Format.Fill.Visible = msoFalse
    ch.ChartArea.Format.Line.Visible = msoFalse
    ch.PlotArea.Format.Fill.Visible = msoFalse
    ch.ChartArea.Font.Name = "Segoe UI"
    ch.ChartArea.Font.Size = 9
    ch.ChartArea.Font.Color = RGB(60, 75, 105)
    ch.HasTitle = True
    ch.ChartTitle.Text = ttl
    ch.ChartTitle.Font.Size = 11
    ch.ChartTitle.Font.Bold = True
    ch.ChartTitle.Font.Color = RGB(20, 40, 85)
    ch.ChartTitle.Left = 4
    ch.Axes(xlValue).MajorGridlines.Format.Line.ForeColor.RGB = RGB(220, 228, 240)
    ch.Axes(xlCategory).Format.Line.ForeColor.RGB = RGB(200, 210, 228)
    On Error GoTo 0
    Set MakeChart = ch
End Function

Function NewSheet(wb As Workbook, nm As String) As Worksheet
    Dim ws As Worksheet
    Set ws = wb.Worksheets.Add(After:=wb.Worksheets(wb.Worksheets.Count))
    ws.Name = nm
    Set NewSheet = ws
End Function

Sub BuildPizzaDashboard()
    Dim stp As String
    On Error GoTo EH

    Dim wb As Workbook: Set wb = ThisWorkbook
    Dim wsD As Worksheet: Set wsD = wb.Worksheets("Dashboard")
    Dim wsK As Worksheet: Set wsK = wb.Worksheets("KPI")
    Dim lo As ListObject: Set lo = wb.Worksheets("pizza_sales").ListObjects("pizza_sales")
    Dim h(1 To 14) As String, i As Long
    For i = 1 To 14: h(i) = lo.HeaderRowRange.Cells(1, i).Value: Next i
    ' 3 total_orders, 5 quantity, 6 order_date, 7 order_day, 8 order_time, 10 total_price, 11 size, 12 category, 14 pizza_name

    Application.ScreenUpdating = False
    Application.DisplayAlerts = False

    stp = "cleanup"
    For i = wb.SlicerCaches.Count To 1 Step -1
        If Left(wb.SlicerCaches(i).Name, 3) = "PZ_" Then wb.SlicerCaches(i).Delete
    Next i
    Dim v As Variant
    On Error Resume Next
    For Each v In Array("Trends for Total Order", "Percentage of Sales", "Best & Worst Sellers")
        wb.Worksheets(CStr(v)).Delete
    Next v
    wsK.PivotTables("PZ_KPI").TableRange2.Clear
    On Error GoTo EH
    wsK.Range("H1:J40").Clear
    Dim s As Shape, pic As Shape
    For Each s In wsD.Shapes
        If s.Type = msoPicture Then
            If pic Is Nothing Then
                Set pic = s
            ElseIf s.Width > pic.Width Then
                Set pic = s
            End If
        End If
    Next s
    For i = wsD.Shapes.Count To 1 Step -1
        Set s = wsD.Shapes(i)
        If Not pic Is Nothing Then
            If s.Name = pic.Name Then GoTo NextShape
        End If
        If s.Type = msoPicture Or Left(s.Name, 3) = "PZ_" Or s.HasChart Or HasKPIText(s) Then s.Delete
NextShape:
    Next i
    If pic Is Nothing Then Err.Raise 1000, , "Khong tim thay anh nen tren sheet Dashboard"
    pic.ZOrder msoSendToBack
    gL = pic.Left: gT = pic.Top: gK = pic.Width / 1920

    stp = "pivots"
    Dim wsT As Worksheet, wsP As Worksheet, wsB As Worksheet
    Set wsT = NewSheet(wb, "Trends for Total Order")
    Set wsP = NewSheet(wb, "Percentage of Sales")
    Set wsB = NewSheet(wb, "Best & Worst Sellers")
    Dim pc As PivotCache
    Set pc = wb.PivotCaches.Create(SourceType:=xlDatabase, SourceData:="pizza_sales")

    Dim ptK As PivotTable, ptDay As PivotTable, ptMon As PivotTable, ptHr As PivotTable
    Dim ptCat As PivotTable, ptSize As PivotTable, ptCatQ As PivotTable, ptTop As PivotTable, ptBot As PivotTable

    stp = "pivot KPI"
    Set ptK = pc.CreatePivotTable(TableDestination:=wsK.Range("H3"), TableName:="PZ_KPI")
    ptK.ColumnGrand = False: ptK.RowGrand = False
    ptK.AddDataField ptK.PivotFields(h(10)), "Revenue", xlSum
    ptK.AddDataField ptK.PivotFields(h(3)), "Orders", xlSum
    ptK.AddDataField ptK.PivotFields(h(5)), "Pizzas Sold", xlSum

    stp = "pivot day"
    wsT.Range("A1").Value = "Daily Trend for Total Orders"
    Set ptDay = MakePT(pc, wsT, 1, "PZ_Day", h(7), h(3), "Total Orders", "#,##0")
    Dim d As Variant, k As Long
    k = 1
    On Error Resume Next
    For Each d In Array("Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday")
        ptDay.PivotFields(h(7)).PivotItems(d).Position = k
        k = k + 1
    Next d
    On Error GoTo EH

    stp = "pivot hour"
    wsT.Range("E1").Value = "Hourly Trend for Total Orders"
    Set ptHr = MakePT(pc, wsT, 5, "PZ_Hour", h(8), h(3), "Total Orders", "#,##0")
    On Error Resume Next
    ptHr.PivotFields(h(8)).DataRange.Cells(1).Ungroup
    On Error GoTo EH
    ptHr.PivotFields(h(8)).DataRange.Cells(1).Group Start:=True, End:=True, _
        Periods:=Array(False, False, True, False, False, False, False)

    stp = "pivot month"
    wsT.Range("I1").Value = "Monthly Trend for Total Orders"
    Set ptMon = MakePT(pc, wsT, 9, "PZ_Month", h(6), h(3), "Total Orders", "#,##0")
    On Error Resume Next
    ptMon.PivotFields(h(6)).DataRange.Cells(1).Ungroup
    On Error GoTo EH
    ptMon.PivotFields(h(6)).DataRange.Cells(1).Group Start:=True, End:=True, _
        Periods:=Array(False, False, False, False, True, False, False)

    stp = "pivot category/size"
    wsP.Range("A1").Value = "% of Sales by Pizza Category"
    Set ptCat = MakePT(pc, wsP, 1, "PZ_Cat", h(12), h(10), "Total Sales", "$#,##0")
    ptCat.PivotFields(h(12)).AutoSort xlDescending, "Total Sales"
    wsP.Range("E1").Value = "% of Sales by Pizza Size"
    Set ptSize = MakePT(pc, wsP, 5, "PZ_Size", h(11), h(10), "Total Sales", "$#,##0")
    ptSize.PivotFields(h(11)).AutoSort xlDescending, "Total Sales"

    stp = "pivot best/worst"
    wsB.Range("A1").Value = "Total Pizzas Sold by Pizza Category"
    Set ptCatQ = MakePT(pc, wsB, 1, "PZ_CatQty", h(12), h(5), "Pizzas Sold", "#,##0")
    ptCatQ.PivotFields(h(12)).AutoSort xlDescending, "Pizzas Sold"
    wsB.Range("E1").Value = "Top 5 Best Sellers by Total Pizzas Sold"
    Set ptTop = MakePT(pc, wsB, 5, "PZ_Top5", h(14), h(5), "Pizzas Sold", "#,##0")
    ptTop.PivotFields(h(14)).AutoSort xlDescending, "Pizzas Sold"
    ptTop.PivotFields(h(14)).PivotFilters.Add2 Type:=xlTopCount, DataField:=ptTop.DataFields(1), Value1:=5
    wsB.Range("I1").Value = "Bottom 5 Worst Sellers by Total Pizzas Sold"
    Set ptBot = MakePT(pc, wsB, 9, "PZ_Bot5", h(14), h(5), "Pizzas Sold", "#,##0")
    ptBot.PivotFields(h(14)).AutoSort xlAscending, "Pizzas Sold"
    ptBot.PivotFields(h(14)).PivotFilters.Add2 Type:=xlBottomCount, DataField:=ptBot.DataFields(1), Value1:=5

    Dim ws As Variant
    For Each ws In Array(wsT, wsP, wsB)
        ws.Range("A1,E1,I1").Font.Bold = True
        ws.Columns("A:L").AutoFit
    Next ws

    stp = "kpi + insight cells"
    Const T As String = "'Trends for Total Order'!"
    Const B As String = "'Best & Worst Sellers'!"
    With wsK
        .Range("H1").Value = "Dashboard KPI (connected to slicers)": .Range("H1").Font.Bold = True
        .Range("H10").Value = "Total Revenue": .Range("I10").Formula = "=IFERROR(GETPIVOTDATA(""Revenue"",$H$3),0)"
        .Range("H11").Value = "Avg Order Value": .Range("I11").Formula = "=IFERROR(I10/I13,0)"
        .Range("H12").Value = "Total Pizzas Sold": .Range("I12").Formula = "=IFERROR(GETPIVOTDATA(""Pizzas Sold"",$H$3),0)"
        .Range("H13").Value = "Total Orders": .Range("I13").Formula = "=IFERROR(GETPIVOTDATA(""Orders"",$H$3),0)"
        .Range("H14").Value = "Avg Pizzas Per Order": .Range("I14").Formula = "=IFERROR(I12/I13,0)"
        .Range("I10").NumberFormat = "$#,##0"
        .Range("I11").NumberFormat = "$#,##0.00"
        .Range("I12:I13").NumberFormat = "#,##0"
        .Range("I14").NumberFormat = "0.00"

        .Range("H20").Value = "Top day": .Range("I20").Formula = "=IFERROR(INDEX(" & T & "$A$4:$A$40,MATCH(LARGE(" & T & "$B$4:$B$40,1)," & T & "$B$4:$B$40,0)),""-"")"
        .Range("H21").Value = "2nd day": .Range("I21").Formula = "=IFERROR(INDEX(" & T & "$A$4:$A$40,MATCH(LARGE(" & T & "$B$4:$B$40,2)," & T & "$B$4:$B$40,0)),""-"")"
        .Range("H22").Value = "Top hour": .Range("I22").Formula = "=IFERROR(INDEX(" & T & "$E$4:$E$40,MATCH(LARGE(" & T & "$F$4:$F$40,1)," & T & "$F$4:$F$40,0)),""-"")"
        .Range("H23").Value = "2nd hour": .Range("I23").Formula = "=IFERROR(INDEX(" & T & "$E$4:$E$40,MATCH(LARGE(" & T & "$F$4:$F$40,2)," & T & "$F$4:$F$40,0)),""-"")"
        .Range("H24").Value = "Best month": .Range("I24").Formula = "=IFERROR(INDEX(" & T & "$I$4:$I$40,MATCH(MAX(" & T & "$J$4:$J$40)," & T & "$J$4:$J$40,0)),""-"")"
        .Range("H25").Value = "Lowest month": .Range("I25").Formula = "=IFERROR(INDEX(" & T & "$I$4:$I$40,MATCH(MIN(" & T & "$J$4:$J$40)," & T & "$J$4:$J$40,0)),""-"")"
        .Range("H26").Value = "Best seller": .Range("I26").Formula = "=IFERROR(INDEX(" & B & "$E$4:$E$40,MATCH(MAX(" & B & "$F$4:$F$40)," & B & "$F$4:$F$40,0)),""-"")"
        .Range("H27").Value = "Worst seller": .Range("I27").Formula = "=IFERROR(INDEX(" & B & "$I$4:$I$40,MATCH(MIN(" & B & "$J$4:$J$40)," & B & "$J$4:$J$40,0)),""-"")"
        .Range("H30").Value = "Insight 1"
        .Range("I30").Formula = "=""Orders peak on ""&I20&"" and ""&I21&"".""&CHAR(10)&""Busiest hours: ""&I22&"" and ""&I23&""."""
        .Range("H31").Value = "Insight 2"
        .Range("I31").Formula = "=""Best month: ""&I24&CHAR(10)&""Lowest month: ""&I25&CHAR(10)&""Best seller: ""&I26&CHAR(10)&""Worst seller: ""&I27"
        .Columns("H:I").AutoFit
    End With

    stp = "kpi cards"
    Dim navy As Long, blue As Long, white As Long
    navy = RGB(20, 40, 85): blue = RGB(40, 110, 220): white = RGB(255, 255, 255)
    Dim lbls As Variant, kc As Variant, cw As Double, cx As Double, tb As Shape
    lbls = Array("Total Revenue", "Avg Order Value", "Total Pizzas Sold", "Total Orders", "Avg Pizzas Per Order")
    kc = Array("$I$10", "$I$11", "$I$12", "$I$13", "$I$14")
    cw = 1552 / 5
    For i = 0 To 4
        cx = 344 + i * cw + 14
        Set tb = AddTB(wsD, "PZ_KPIlbl" & i, UCase(CStr(lbls(i))), PX(cx), PY(24 + 26), (cw - 28) * gK, 22 * gK)
        StyleTB tb, 9.5, True, RGB(95, 120, 165), msoAlignCenter
        tb.TextFrame2.TextRange.Font.Spacing = 1
        Set tb = AddTB(wsD, "PZ_KPIval" & i, "", PX(cx), PY(24 + 50), (cw - 28) * gK, 56 * gK)
        tb.DrawingObject.Formula = "=KPI!" & kc(i)
        StyleTB tb, 24, True, navy, msoAlignCenter
        If i > 0 Then
            Set tb = wsD.Shapes.AddLine(PX(344 + i * cw), PY(24 + 30), PX(344 + i * cw), PY(24 + 100))
            tb.Name = "PZ_KPIdiv" & i
            tb.Line.ForeColor.RGB = RGB(205, 220, 240)
            tb.Line.Weight = 1
        End If
    Next i

    stp = "sidebar text"
    Set tb = AddTB(wsD, "PZ_Title", "PIZZA SALES", PX(44), PY(40), 260 * gK, 46 * gK)
    StyleTB tb, 22, True, white, msoAlignLeft
    Set tb = AddTB(wsD, "PZ_Sub", "Sales Analysis Dashboard | 2015", PX(44), PY(86), 260 * gK, 22 * gK)
    StyleTB tb, 9, False, RGB(205, 225, 255), msoAlignLeft
    Set tb = AddTB(wsD, "PZ_Filters", "FILTERS", PX(44), PY(130), 260 * gK, 22 * gK)
    StyleTB tb, 9.5, True, RGB(205, 225, 255), msoAlignLeft
    tb.TextFrame2.TextRange.Font.Spacing = 1.5

    Set tb = wsD.Shapes.AddShape(msoShapeRoundedRectangle, PX(40), PY(470), 268 * gK, 566 * gK)
    tb.Name = "PZ_InsPanel"
    tb.Adjustments.Item(1) = 0.04
    tb.Fill.ForeColor.RGB = RGB(255, 255, 255)
    tb.Fill.Transparency = 0.88
    tb.Line.Visible = msoFalse
    Set tb = AddTB(wsD, "PZ_InsTitle", "KEY INSIGHTS", PX(56), PY(486), 236 * gK, 24 * gK)
    StyleTB tb, 9.5, True, RGB(205, 225, 255), msoAlignLeft
    tb.TextFrame2.TextRange.Font.Spacing = 1.5
    Set tb = AddTB(wsD, "PZ_H1", "BUSIEST DAYS & TIMES", PX(56), PY(522), 236 * gK, 24 * gK)
    StyleTB tb, 11, True, RGB(255, 214, 102), msoAlignLeft
    Set tb = AddTB(wsD, "PZ_Ins1", "", PX(56), PY(550), 236 * gK, 120 * gK)
    tb.DrawingObject.Formula = "=KPI!$I$30"
    tb.TextFrame2.VerticalAnchor = msoAnchorTop
    StyleTB tb, 11, False, white, msoAlignLeft
    tb.TextFrame2.TextRange.ParagraphFormat.SpaceAfter = 4
    Set tb = AddTB(wsD, "PZ_H2", "MONTHS & BEST SELLERS", PX(56), PY(690), 236 * gK, 24 * gK)
    StyleTB tb, 11, True, RGB(255, 214, 102), msoAlignLeft
    Set tb = AddTB(wsD, "PZ_Ins2", "", PX(56), PY(718), 236 * gK, 300 * gK)
    tb.DrawingObject.Formula = "=KPI!$I$31"
    tb.TextFrame2.VerticalAnchor = msoAnchorTop
    StyleTB tb, 11, False, white, msoAlignLeft
    tb.TextFrame2.TextRange.ParagraphFormat.SpaceAfter = 4

    stp = "charts"
    Dim ch As Chart, p As Long, pal As Variant, vals As Variant, mx As Double, mi As Long, tot As Double
    pal = Array(RGB(22, 64, 140), RGB(46, 111, 214), RGB(100, 160, 240), RGB(165, 200, 248), RGB(205, 225, 252))

    ' Row 2
    Set ch = MakeChart(wsD, ptDay, xlColumnClustered, "Daily Trend for Total Orders", 344, 174, 766, 280.67, "PZ_chDay")
    GoSub ColFmt
    Set ch = MakeChart(wsD, ptHr, xlLineMarkers, "Hourly Trend for Total Orders", 1130, 174, 766, 280.67, "PZ_chHour")
    GoSub LineFmt

    ' Row 3
    Set ch = MakeChart(wsD, ptCat, xlDoughnut, "% of Sales by Pizza Category", 344, 474.67, 504, 280.67, "PZ_chCat")
    GoSub PieFmt
    Set ch = MakeChart(wsD, ptSize, xlDoughnut, "% of Sales by Pizza Size", 868, 474.67, 504, 280.67, "PZ_chSize")
    GoSub PieFmt
    Set ch = MakeChart(wsD, ptCatQ, xlColumnClustered, "Total Pizzas Sold by Pizza Category", 1392, 474.67, 504, 280.67, "PZ_chCatQty")
    GoSub ColFmt

    ' Row 4
    Set ch = MakeChart(wsD, ptTop, xlBarClustered, "Top 5 Best Sellers by Total Pizzas Sold", 344, 775.33, 504, 280.67, "PZ_chTop")
    GoSub BarFmt
    Set ch = MakeChart(wsD, ptBot, xlBarClustered, "Bottom 5 Worst Sellers by Total Pizzas Sold", 868, 775.33, 504, 280.67, "PZ_chBot")
    GoSub BarFmt
    On Error Resume Next
    ch.FullSeriesCollection(1).Format.Fill.ForeColor.RGB = RGB(120, 150, 200)
    On Error GoTo EH
    Set ch = MakeChart(wsD, ptMon, xlLineMarkers, "Monthly Trend for Total Orders", 1392, 775.33, 504, 280.67, "PZ_chMonth")
    GoSub LineFmt

    stp = "slicers"
    Dim sc As SlicerCache, sl As Slicer, pt As PivotTable
    Set sc = wb.SlicerCaches.Add2(ptCat, h(12), "PZ_Category")
    Set sl = sc.Slicers.Add(wsD, , "PZ_slCategory", "Pizza Category", PY(156), PX(44), 260 * gK, 120 * gK)
    sl.NumberOfColumns = 2
    On Error Resume Next
    sl.Style = "SlicerStyleLight1"
    On Error GoTo EH
    GoSub ConnectAll
    Set sc = wb.SlicerCaches.Add2(ptSize, h(11), "PZ_Size")
    Set sl = sc.Slicers.Add(wsD, , "PZ_slSize", "Pizza Size", PY(290), PX(44), 260 * gK, 156 * gK)
    sl.NumberOfColumns = 2
    On Error Resume Next
    sl.Style = "SlicerStyleLight1"
    On Error GoTo EH
    GoSub ConnectAll

    Application.DisplayAlerts = True
    Application.ScreenUpdating = True
    wsD.Activate
    wsD.Range("A1").Select
    Exit Sub

ColFmt:
    On Error Resume Next
    ch.FullSeriesCollection(1).Format.Fill.ForeColor.RGB = RGB(100, 160, 240)
    vals = ch.FullSeriesCollection(1).Values
    mx = -1: mi = 0
    For p = LBound(vals) To UBound(vals)
        If vals(p) > mx Then mx = vals(p): mi = p - LBound(vals) + 1
    Next p
    If mi > 0 Then ch.FullSeriesCollection(1).Points(mi).Format.Fill.ForeColor.RGB = RGB(22, 64, 140)
    ch.ChartGroups(1).GapWidth = 50
    ch.FullSeriesCollection(1).HasDataLabels = True
    ch.FullSeriesCollection(1).DataLabels.NumberFormatLinked = False
    ch.FullSeriesCollection(1).DataLabels.NumberFormat = "0"
    ch.FullSeriesCollection(1).DataLabels.Font.Size = 9
    ch.FullSeriesCollection(1).DataLabels.Font.Bold = True
    ch.Axes(xlValue).HasMajorGridlines = False
    ch.HasAxis(xlValue) = False
    On Error GoTo EH
    Return

LineFmt:
    On Error Resume Next
    With ch.FullSeriesCollection(1)
        .Format.Line.ForeColor.RGB = RGB(46, 111, 214)
        .Format.Line.Weight = 2.5
        .MarkerStyle = xlMarkerStyleCircle
        .MarkerSize = 6
        .MarkerBackgroundColor = RGB(46, 111, 214)
        .MarkerForegroundColor = RGB(255, 255, 255)
        .HasDataLabels = True
        .DataLabels.Position = xlLabelPositionAbove
        .DataLabels.NumberFormatLinked = False
        .DataLabels.NumberFormat = "0"
        .DataLabels.Font.Size = 8
        .DataLabels.Font.Color = RGB(60, 75, 105)
    End With
    ch.ChartGroups(1).HasDropLines = True
    ch.ChartGroups(1).DropLines.Format.Line.ForeColor.RGB = RGB(200, 212, 232)
    ch.Axes(xlValue).HasMajorGridlines = False
    ch.HasAxis(xlValue) = False
    On Error GoTo EH
    Return

PieFmt:
    On Error Resume Next
    ch.HasLegend = True
    ch.Legend.Position = xlLegendPositionRight
    ch.Legend.Font.Size = 9
    ch.ChartGroups(1).DoughnutHoleSize = 55
    vals = ch.FullSeriesCollection(1).Values
    tot = 0
    For p = LBound(vals) To UBound(vals): tot = tot + vals(p): Next p
    With ch.FullSeriesCollection(1)
        .HasDataLabels = True
        .DataLabels.ShowValue = False
        .DataLabels.ShowPercentage = True
        .DataLabels.NumberFormatLinked = False
        .DataLabels.NumberFormat = "0%"
        .DataLabels.Font.Size = 9
        .DataLabels.Font.Bold = True
        For p = 1 To .Points.Count
            .Points(p).Format.Fill.ForeColor.RGB = pal((p - 1) Mod 5)
            .Points(p).Format.Line.ForeColor.RGB = RGB(255, 255, 255)
            .Points(p).Format.Line.Weight = 1.5
            .Points(p).DataLabel.Format.TextFrame2.TextRange.Font.Fill.ForeColor.RGB = IIf(p <= 3, RGB(255, 255, 255), RGB(20, 40, 85))
            If tot > 0 Then
                If vals(LBound(vals) + p - 1) / tot < 0.04 Then .Points(p).HasDataLabel = False
            End If
        Next p
    End With
    On Error GoTo EH
    Return

BarFmt:
    On Error Resume Next
    ch.FullSeriesCollection(1).Format.Fill.ForeColor.RGB = RGB(46, 111, 214)
    ch.ChartGroups(1).GapWidth = 45
    ch.Axes(xlCategory).ReversePlotOrder = True
    ch.FullSeriesCollection(1).HasDataLabels = True
    ch.FullSeriesCollection(1).DataLabels.NumberFormatLinked = False
    ch.FullSeriesCollection(1).DataLabels.NumberFormat = "0"
    ch.FullSeriesCollection(1).DataLabels.Font.Size = 9
    ch.FullSeriesCollection(1).DataLabels.Font.Bold = True
    ch.Axes(xlValue).HasMajorGridlines = False
    ch.HasAxis(xlValue) = False
    On Error GoTo EH
    Return

ConnectAll:
    On Error Resume Next
    For Each pt In wsT.PivotTables: sc.PivotTables.AddPivotTable pt: Next pt
    For Each pt In wsP.PivotTables: sc.PivotTables.AddPivotTable pt: Next pt
    For Each pt In wsB.PivotTables: sc.PivotTables.AddPivotTable pt: Next pt
    sc.PivotTables.AddPivotTable ptK
    On Error GoTo EH
    Return

EH:
    Application.DisplayAlerts = True
    Application.ScreenUpdating = True
    MsgBox "Loi o buoc: " & stp & vbCrLf & Err.Number & " - " & Err.Description
End Sub
