Attribute VB_Name = "DashboardModule"
Option Explicit

Public Sub CreateProfessionalDashboard()
    Dim ws As Worksheet
    Dim i As Long
    Dim data As Variant
    Dim oldCalcMode As XlCalculation

    Set ws = ThisWorkbook.Sheets(1)

    oldCalcMode = Application.Calculation
    Application.ScreenUpdating = False
    Application.EnableEvents = False
    Application.Calculation = xlCalculationManual

    On Error GoTo CleanFail

    ' Use a stable, user-friendly worksheet name.
    On Error Resume Next
    ws.Name = "Daily Monitoring Dashboard"
    On Error GoTo CleanFail

    ws.Cells.Clear
    ws.Cells.Font.Name = "Segoe UI"
    ws.Cells.Font.Size = 10
    ws.Rows.RowHeight = 25

    On Error Resume Next
    ActiveWindow.DisplayGridlines = False
    On Error GoTo CleanFail

    ' Header Section
    With ws.Range("A1:E2")
        .Merge
        .Value = "Canara Parivaar - Daily Health Checklist"
        .Font.Size = 18
        .Font.Bold = True
        .Font.Color = vbWhite
        .Interior.Color = RGB(16, 44, 87)
        .VerticalAlignment = xlCenter
        .HorizontalAlignment = xlCenter
    End With

    ' Info Section
    ws.Range("A4").Value = "Date:"
    ws.Range("B4").Value = Date
    ws.Range("B4").NumberFormat = "dd-mmm-yyyy"
    ws.Range("D4").Value = "Environment:"
    ws.Range("E4").Value = "PROD"
    ws.Range("A4,D4").Font.Bold = True

    ' Summary Cards
    ws.Range("A6").Value = "Total Checks"
    ws.Range("A7").Formula = "=ROWS(E11:E20)"
    ws.Range("B6").Value = "Passed"
    ws.Range("B7").Formula = "=COUNTIF(E11:E20,""Yes"")"
    ws.Range("C6").Value = "Failed"
    ws.Range("C7").Formula = "=COUNTIF(E11:E20,""No"")"
    ws.Range("D6").Value = "Completion %"
    ws.Range("D7").Formula = "=IF(A7=0,0,B7/A7)"
    ws.Range("D7").NumberFormat = "0%"

    With ws.Range("A6:D7")
        .Interior.Color = RGB(255, 255, 255)
        .HorizontalAlignment = xlCenter
        .VerticalAlignment = xlCenter
        .Borders.LineStyle = xlContinuous
        .Borders.Color = RGB(220, 220, 220)
    End With
    ws.Range("A6:D6").Font.Bold = True
    ws.Range("A6:D6").Interior.Color = RGB(245, 245, 245)

    ' Table Headers
    ws.Range("A10").Value = "Checklist"
    ws.Range("B10").Value = "Step / Command"
    ws.Range("C10").Value = "Expected Output / Response"
    ws.Range("D10").Value = "Remarks"
    ws.Range("E10").Value = "Status"

    With ws.Range("A10:E10")
        .Font.Bold = True
        .Interior.Color = RGB(230, 230, 230)
        .HorizontalAlignment = xlCenter
        .VerticalAlignment = xlCenter
    End With

    ' Checklist Data
    data = Array( _
        Array("DNS Resolution", "nslookup hrms.canarabank.in", "Resolves to correct IP"), _
        Array("URL Access", "Open https://hrms.canarabank.in:444", "URL loads successfully"), _
        Array("Port Connectivity", "telnet hrms.canarabank.in 444", "Connection successful"), _
        Array("Docker Status", "docker ps", "All containers running"), _
        Array("Docker Logs", "Verify logs cleared at 1 AM", "No log accumulation"), _
        Array("App Logs Retention", "find <path> -mtime +14", "No files older than 14 days"), _
        Array("Disk Usage", "df -h", "Usage < 80%"), _
        Array("Memory Usage", "free -h", "Normal usage"), _
        Array("API Health", "Test login API", "Successful response"), _
        Array("SSL Validation", "openssl s_client -connect...", "Valid certificate"))

    For i = 0 To 9
        ws.Range("A" & (i + 11) & ":C" & (i + 11)).Value = data(i)
    Next i

    ' Reset old formatting and validation before applying new rules.
    ws.Range("E11:E20").FormatConditions.Delete
    ws.Range("E11:E20").Validation.Delete

    ' Dropdown and conditional formatting
    With ws.Range("E11:E20").Validation
        .Add Type:=xlValidateList, AlertStyle:=xlValidAlertStop, Formula1:="Yes,No"
        .IgnoreBlank = True
        .InCellDropdown = True
        .InputTitle = "Status"
        .InputMessage = "Select Yes or No."
    End With

    With ws.Range("E11:E20").FormatConditions.Add(Type:=xlCellValue, Operator:=xlEqual, Formula1:="=""Yes""")
        .Interior.Color = RGB(198, 239, 206)
        .Font.Color = RGB(0, 97, 0)
    End With

    With ws.Range("E11:E20").FormatConditions.Add(Type:=xlCellValue, Operator:=xlEqual, Formula1:="=""No""")
        .Interior.Color = RGB(255, 199, 206)
        .Font.Color = RGB(156, 0, 6)
    End With

    ' Final Touches
    ws.Columns("A:E").AutoFit
    ws.Columns("B:C").ColumnWidth = 40
    ws.Columns("D").ColumnWidth = 24
    ws.Columns("E").ColumnWidth = 14
    ws.Range("E11:E20").HorizontalAlignment = xlCenter

    With ws.Range("A11:E20")
        .Borders(xlEdgeBottom).LineStyle = xlContinuous
        .Borders(xlInsideHorizontal).LineStyle = xlContinuous
        .Borders(xlInsideHorizontal).Color = RGB(240, 240, 240)
    End With

CleanExit:
    Application.Calculation = oldCalcMode
    Application.EnableEvents = True
    Application.ScreenUpdating = True
    MsgBox "Dashboard created successfully.", vbInformation
    Exit Sub

CleanFail:
    Application.Calculation = oldCalcMode
    Application.EnableEvents = True
    Application.ScreenUpdating = True
    MsgBox "Dashboard creation failed: " & Err.Description, vbExclamation
End Sub
