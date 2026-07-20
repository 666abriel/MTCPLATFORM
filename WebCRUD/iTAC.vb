Imports System.Linq
Imports com.itac.mes.imsapi
Imports com.itac.mes.imsapi.client.dotnet
Imports com.itac.mes.imsapi.domain.container

Public Class iTAC

    Public imsapi As IMSApiDotNet = Nothing
    Private sessionContext As IMSApiSessionContextStruct = Nothing

    Public Station_Number As String = ""
    Public IsInitialized As Boolean = False
    Public IsLoggedIn As Boolean = False
    Public LastErrorCode As String = ""
    Public LastErrorMessage As String = ""

#Region "INIT / LOGIN / LOGOUT / SHUTDOWN"

    Public Function ITAC_Init() As Boolean
        Try
            IMSApiDotNet.setProperty("itac.appid", "FT2345")
            IMSApiDotNet.setProperty("itac.artes.clusternodes",
                "https://litacapprd32888.sccoe.schneider-electric.com:8181/mes,https://litacapprd32889.sccoe.schneider-electric.com:8181/mes")

            Dim appDir As String = System.Web.HttpRuntime.AppDomainAppPath
            Dim propsInBin As String = System.IO.Path.Combine(appDir, "bin", "ihas.properties")
            Dim propsInApp As String = System.IO.Path.Combine(appDir, "ihas.properties")
            If System.IO.File.Exists(propsInBin) Then
                IMSApiDotNet.setProperty("itac.artes.ihas.path", propsInBin)
            ElseIf System.IO.File.Exists(propsInApp) Then
                IMSApiDotNet.setProperty("itac.artes.ihas.path", propsInApp)
            End If

            imsapi = IMSApiDotNet.loadLibrary()

            Dim version As String = ""
            Dim result As Integer = imsapi.imsapiGetLibraryVersion(version)
            If result <> 0 Then
                LastErrorCode = result.ToString()
                LastErrorMessage = "imsapiGetLibraryVersion failed"
                Return False
            End If

            result = imsapi.imsapiInit()

            If result = -10302 OrElse result = -10303 Then
                Try : imsapi.imsapiShutdown() : Catch : End Try
                result = imsapi.imsapiInit()
            End If

            If result <> 0 Then
                LastErrorCode = result.ToString()
                LastErrorMessage = "imsapiInit failed. Pastikan ihas.properties ada di bin/ atau app root."
                Return False
            End If

            IsInitialized = True
            Return True

        Catch ex As Exception
            LastErrorMessage = ex.Message
            Return False
        End Try
    End Function

    Public Function ITAC_Station_Login() As Boolean
        Try
            Dim sessValData As New IMSApiSessionValidationStruct()
            Dim newSessionContext As IMSApiSessionContextStruct = Nothing

            sessValData.stationNumber = Station_Number
            sessValData.stationPassword = ""
            sessValData.user = ""
            sessValData.password = ""
            sessValData.client = "01"
            sessValData.registrationType = "S"
            sessValData.systemIdentifier = Station_Number & "_sys_identifier"

            Dim result As Integer = imsapi.regLogin(sessValData, newSessionContext)

            Select Case result
                Case 0
                    sessionContext = newSessionContext
                    IsLoggedIn = True
                    Return True
                Case -4
                    LastErrorCode = "-4" : LastErrorMessage = "Unknown UserID"
                Case -5
                    LastErrorCode = "-5" : LastErrorMessage = "Wrong password"
                Case -6
                    LastErrorCode = "-6" : LastErrorMessage = "User or Station is locked"
                Case -7
                    LastErrorCode = "-7" : LastErrorMessage = "Unknown Client"
                Case Else
                    LastErrorCode = result.ToString() : LastErrorMessage = "regLogin failed"
            End Select
            Return False

        Catch ex As Exception
            LastErrorMessage = ex.Message
            Return False
        End Try
    End Function

    Public Function ITAC_Logout() As Boolean
        Try
            If IsLoggedIn AndAlso sessionContext.sessionId > 0 Then
                imsapi.regLogout(sessionContext)
                IsLoggedIn = False
            End If
            Return True
        Catch ex As Exception
            LastErrorMessage = ex.Message
            Return False
        End Try
    End Function

    Public Function ITAC_Shutdown() As Boolean
        Try
            imsapi.imsapiShutdown()
            IsInitialized = False
            Return True
        Catch ex As Exception
            LastErrorMessage = ex.Message
            Return False
        End Try
    End Function

#End Region

#Region "STATION SETTING"

    Public Function GETSTATIONSETTING(ByVal StationNumber As String, ByRef StationDesc As String) As Boolean
        StationDesc = ""
        Try
            Dim statVal(4) As String
            statVal(0) = "PART_NUMBER"
            statVal(1) = "QUANTITY"
            statVal(2) = "PROCESS_LAYER"
            statVal(3) = "WORKORDER_NUMBER"
            statVal(4) = "STATION_DESC"
            Dim res(10) As String

            Dim result As Integer = imsapi.trGetStationSetting(sessionContext, StationNumber, statVal, res)

            StationDesc = res(4)
            If String.IsNullOrEmpty(StationDesc) Then StationDesc = res(0)
            Return Not String.IsNullOrEmpty(StationDesc)

        Catch ex As Exception
            LastErrorMessage = ex.Message
            Return False
        End Try
    End Function

#End Region

#Region "GET FPY"

    Public Function GET_FPY(ByVal dateFrom As DateTime,
                             ByVal dateTo As DateTime,
                             ByVal stationNumber As String,
                             ByRef fpyResult As String,
                             ByRef yieldResult As String,
                             ByRef chunkInfo As String) As Boolean
        fpyResult = "0"
        yieldResult = "0"
        chunkInfo = ""

        Try
            Const MAX_DAYS As Integer = 7
            Dim chunks As New List(Of Tuple(Of DateTime, DateTime))

            Dim cursor As DateTime = dateFrom
            While cursor < dateTo
                Dim chunkEnd As DateTime = cursor.AddDays(MAX_DAYS)
                If chunkEnd > dateTo Then chunkEnd = dateTo
                chunks.Add(Tuple.Create(cursor, chunkEnd))
                cursor = chunkEnd
            End While

            Dim fpySum As Double = 0
            Dim yieldSum As Double = 0
            Dim successCount As Integer = 0
            Dim failCount As Integer = 0

            For Each chunk In chunks
                Try
                    Dim msFrom As String = GetMillisecondPlain(chunk.Item1)
                    Dim msTo As String = GetMillisecondPlain(chunk.Item2)

                    Dim StatVal1(1) As String
                    StatVal1(0) = "FIRST_PASS_YIELD"
                    StatVal1(1) = "YIELD"
                    Dim Res1(10) As String
                    Dim StatVal2(0) As String : Dim Res2(1000) As String
                    Dim StatVal3(0) As String : Dim Res3(1000) As String
                    Dim StatVal4(0) As String : Dim Res4(1000) As String
                    Dim StatVal5(0) As String : Dim Res5(1000) As String
                    Dim StatVal6(0) As String : Dim Res6(1000) As String

                    Dim res As Integer = imsapi.mdcGetKeyPerformanceIndicators(
                        sessionContext, stationNumber, msFrom, msTo,
                        StatVal1, Res1, StatVal2, Res2, StatVal3, Res3,
                        StatVal4, Res4, StatVal5, Res5, StatVal6, Res6)

                    If res = 0 OrElse res = -116 Then
                        Dim fpy As Double = 0
                        Dim yld As Double = 0
                        Double.TryParse(Res1(0), System.Globalization.NumberStyles.Any,
                                        System.Globalization.CultureInfo.InvariantCulture, fpy)
                        Double.TryParse(Res1(1), System.Globalization.NumberStyles.Any,
                                        System.Globalization.CultureInfo.InvariantCulture, yld)
                        fpySum += fpy
                        yieldSum += yld
                        successCount += 1
                    Else
                        failCount += 1
                        LastErrorMessage = "mdcGetKeyPerformanceIndicators=" & res
                    End If
                Catch ex As Exception
                    failCount += 1
                    LastErrorMessage = ex.Message
                End Try
            Next

            If successCount = 0 Then
                LastErrorCode = "-1"
                LastErrorMessage = "Semua chunk gagal (" & failCount & " chunks) — last: " & LastErrorMessage
                Return False
            End If

            fpyResult = (fpySum / successCount).ToString("F2", System.Globalization.CultureInfo.InvariantCulture)
            yieldResult = (yieldSum / successCount).ToString("F2", System.Globalization.CultureInfo.InvariantCulture)
            chunkInfo = successCount & "/" & chunks.Count & " chunk berhasil" &
                        If(failCount > 0, " (" & failCount & " chunk dilewati)", "")
            Return True

        Catch ex As Exception
            LastErrorMessage = ex.Message
            Return False
        End Try
    End Function

    Private Const WIB_OFFSET_HOURS As Integer = 7

    ''' dt input diasumsikan WIB (waktu lokal user) — dikonversi ke UTC sebelum dihitung ke epoch ms
    Public Shared Function GetMillisecond(ByVal dtWib As DateTime) As String
        Dim dtUtc As DateTime = dtWib.AddHours(-WIB_OFFSET_HOURS)
        Dim formatted As String = dtUtc.ToString("yyyy-MM-dd HH:mm:ss")
        Dim ms As Double = CDate(formatted).Subtract(CDate("01-01-1970")).TotalMilliseconds
        Dim result As String = ms.ToString("N2", System.Globalization.CultureInfo.InvariantCulture)
        Return result.Replace(".00", "")
    End Function

    ''' Tanpa koma ribuan — untuk trGetTopFailures/trGetWorkOrderForStation yang expect plain integer
    Public Shared Function GetMillisecondPlain(ByVal dtWib As DateTime) As String
        Dim dtUtc As DateTime = dtWib.AddHours(-WIB_OFFSET_HOURS)
        Dim formatted As String = dtUtc.ToString("yyyy-MM-dd HH:mm:ss")
        Return CLng(CDate(formatted).Subtract(CDate("01-01-1970")).TotalMilliseconds).ToString()
    End Function

    ''' ms dari iTAC adalah epoch UTC — tambah 7 jam untuk tampil sebagai WIB
    Public Shared Function MsToDateTimeStr(ByVal ms As Long) As String
        If ms <= 0 Then Return ""
        Try
            Return CDate("01-01-1970").AddMilliseconds(ms).AddHours(WIB_OFFSET_HOURS).ToString("yyyy-MM-dd HH:mm:ss")
        Catch
            Return ""
        End Try
    End Function

#End Region

#Region "GET FPY DAILY (per hari untuk grafik)"

    Public Class DailyFPYData
        Public Property TanggalStr As String
        Public Property FPY As Double
        Public Property Yield As Double
        Public Property HasData As Boolean
    End Class

    Public Function GET_FPY_Daily(ByVal dateFrom As DateTime,
                                   ByVal dateTo As DateTime,
                                   ByVal stationNumber As String,
                                   ByRef dailyList As List(Of DailyFPYData),
                                   ByRef chunkInfo As String) As Boolean
        dailyList = New List(Of DailyFPYData)()
        chunkInfo = ""
        Try
            Dim cursor As DateTime = dateFrom.Date
            Dim endDate As DateTime = dateTo.Date
            Dim totalDays As Integer = 0
            Dim successDays As Integer = 0

            While cursor <= endDate
                totalDays += 1
                Dim dayStart As DateTime = cursor
                Dim dayEnd As DateTime = If(cursor.Date = endDate, dateTo, cursor.AddDays(1).AddSeconds(-1))
                Dim item As New DailyFPYData()
                item.TanggalStr = cursor.ToString("yyyy-MM-dd")

                Try
                    Dim StatVal1(1) As String
                    StatVal1(0) = "FIRST_PASS_YIELD"
                    StatVal1(1) = "YIELD"
                    Dim Res1(10) As String
                    Dim StatVal2(0) As String : Dim Res2(1000) As String
                    Dim StatVal3(0) As String : Dim Res3(1000) As String
                    Dim StatVal4(0) As String : Dim Res4(1000) As String
                    Dim StatVal5(0) As String : Dim Res5(1000) As String
                    Dim StatVal6(0) As String : Dim Res6(1000) As String

                    Dim res As Integer = imsapi.mdcGetKeyPerformanceIndicators(
                        sessionContext, stationNumber, GetMillisecondPlain(dayStart), GetMillisecondPlain(dayEnd),
                        StatVal1, Res1, StatVal2, Res2, StatVal3, Res3,
                        StatVal4, Res4, StatVal5, Res5, StatVal6, Res6)

                    If res = 0 OrElse res = -116 Then
                        Double.TryParse(Res1(0), Globalization.NumberStyles.Any, Globalization.CultureInfo.InvariantCulture, item.FPY)
                        Double.TryParse(Res1(1), Globalization.NumberStyles.Any, Globalization.CultureInfo.InvariantCulture, item.Yield)
                        item.HasData = True
                        successDays += 1
                    End If
                Catch
                    ' skip hari ini, lanjut
                End Try

                dailyList.Add(item)
                cursor = cursor.AddDays(1)
            End While

            chunkInfo = successDays & "/" & totalDays & " hari berhasil"
            Return True
        Catch ex As Exception
            LastErrorMessage = ex.Message
            Return False
        End Try
    End Function

#End Region

#Region "GET TOP FAILURES (Pareto)"

    Public Class TopFailureRecord
        Public Property FailureCount As Integer
        Public Property FailureTypeCode As String
        Public Property FailureTypeDesc As String
        Public Property ProductNumber As String
    End Class

    Public Function GET_TopFailures(ByVal stationNumber As String,
                                     ByVal dateFrom As DateTime,
                                     ByVal dateTo As DateTime,
                                     ByRef records As List(Of TopFailureRecord)) As Boolean
        records = New List(Of TopFailureRecord)()
        Try
            Dim msFrom As String = GetMillisecondPlain(dateFrom)
            Dim msTo As String = GetMillisecondPlain(dateTo)

            Dim filterArr(3) As KeyValue
            filterArr(0) = New KeyValue("DATE_FROM", msFrom)
            filterArr(1) = New KeyValue("DATE_TO", msTo)
            filterArr(2) = New KeyValue("MAX_ROWS", "200")
            filterArr(3) = New KeyValue("STATION_NUMBER", stationNumber)

            Dim resultKeys(5) As String
            resultKeys(0) = "FAILURE_COUNT"
            resultKeys(1) = "FAILURE_TYPE_CODE"
            resultKeys(2) = "FAILURE_TYPE_DESC"
            resultKeys(3) = "PART_NUMBER"
            resultKeys(4) = "PRODUCT_NUMBER"
            resultKeys(5) = "STATION_NUMBER"

            Dim resultValues(10000) As String
            Dim res As Integer = imsapi.trGetTopFailures(
                sessionContext, stationNumber, filterArr, resultKeys, resultValues)

            If res <> 0 AndAlso res <> -116 Then
                LastErrorCode = res.ToString()
                LastErrorMessage = "trGetTopFailures failed"
                Return False
            End If

            Dim colCount As Integer = resultKeys.Length
            Dim idx As Integer = 0
            While idx < resultValues.Length - (colCount - 1)
                If resultValues(idx) Is Nothing Then Exit While
                Dim r As New TopFailureRecord()
                Integer.TryParse(resultValues(idx), r.FailureCount)
                r.FailureTypeCode = resultValues(idx + 1)
                r.FailureTypeDesc = resultValues(idx + 2)
                r.ProductNumber = resultValues(idx + 4)
                records.Add(r)
                idx += colCount
            End While

            Return True
        Catch ex As Exception
            LastErrorMessage = ex.Message
            Return False
        End Try
    End Function

#End Region

#Region "UNIT LIST"

    Public Class BookingRow
        Public Property State As String
        Public Property StationDesc As String
        Public Property StationNo As String
        Public Property WO As String
        Public Property CycleTime As String
        Public Property PartNumber As String
        Public Property PartDesc As String
        Public Property CustomerPartNumber As String
        Public Property LastReportDate As String
        Public Property BookDateMs As Long
        Public Property Failures As New List(Of FailureRow)()
    End Class

    Public Class FailureRow
        Public Property FailureCode As String
        Public Property FailureDesc As String
        Public Property FailureInfo As String
        Public Property BookDateMs As Long
    End Class

    ''' Fetch QUANTITY (target) & WORKORDER_STATE for one specific WO number only.
    ''' All other WOs returned by the API and all other fields are ignored.
    Public Function GetWorkOrderInfo(stn As String, woNumber As String, dtFrom As DateTime,
                                      ByRef state As String, ByRef qty As Integer) As Boolean
        state = "" : qty = 0
        Try
            Dim msFrom As String = GetMillisecondPlain(dtFrom)
            Dim filterArr(1) As KeyValue
            filterArr(0) = New KeyValue("WORKORDER_START_DATE", msFrom)
            filterArr(1) = New KeyValue("MAX_ROWS", "500")
            Dim rKeys(2) As String
            rKeys(0) = "WORKORDER_NUMBER" : rKeys(1) = "QUANTITY" : rKeys(2) = "WORKORDER_STATE"
            Dim res As Integer
            Dim loopGuard As Integer = 0
            Do
                Dim rVals(3000) As String
                res = imsapi.trGetWorkOrderForStation(sessionContext, stn, filterArr, rKeys, rVals)
                If res = 0 OrElse res = 3 OrElse res = -116 Then
                    Dim i As Integer = 0
                    While i < rVals.Length - 2
                        If rVals(i) Is Nothing Then Exit While
                        If rVals(i) = woNumber Then
                            state = rVals(i + 2)
                            Integer.TryParse(rVals(i + 1), qty)
                            Return True
                        End If
                        i += 3
                    End While
                Else
                    Return False
                End If
                loopGuard += 1
            Loop While res = 3 AndAlso loopGuard < 50
            Return False ' WO not found in results
        Catch ex As Exception
            LastErrorMessage = ex.Message
            Return False
        End Try
    End Function

    Public Function GetWOsForStation(stn As String, dtFrom As DateTime, dtTo As DateTime,
                                      ByRef wos As List(Of String)) As Boolean
        wos = New List(Of String)()
        Try
            Dim records As New List(Of ProductQtyRecord)()
            If Not GET_ProductQuantity(stn, dtFrom, dtTo, records) Then
                Return False
            End If
            For Each r In records
                If Not String.IsNullOrEmpty(r.WorkorderNumber) AndAlso Not wos.Contains(r.WorkorderNumber) Then
                    wos.Add(r.WorkorderNumber)
                End If
            Next
            Return True
        Catch ex As Exception
            LastErrorMessage = ex.Message : Return False
        End Try
    End Function

    Public Function GetSNListForWOs(wos As List(Of String), stn As String, state As Integer,
                                     ByRef snList As List(Of String),
                                     ByRef snWOs As List(Of String)) As Boolean
        snList = New List(Of String)() : snWOs = New List(Of String)()
        Try
            For Each wo In wos
                Dim keys(1) As String : keys(0) = "SERIAL_NUMBER" : keys(1) = "SERIAL_NUMBER_STATE"
                Dim vals(10000) As String
                Dim res As Integer
                Do
                    res = imsapi.trGetSerialNumberForWorkOrderAndWorkstep(
                        sessionContext, stn, 2, wo, 0, 0, 0, state, 500, 0, 0, keys, vals)
                    If res = 0 OrElse res = 3 Then
                        Dim i As Integer = 0
                        While i < vals.Length - 1
                            If vals(i) Is Nothing Then Exit While
                            If Not snList.Contains(vals(i)) Then snList.Add(vals(i)) : snWOs.Add(wo)
                            i += 2
                        End While
                    End If
                Loop While res = 3
            Next
            Return True
        Catch ex As Exception
            LastErrorMessage = ex.Message : Return False
        End Try
    End Function

    Public Function GetBookingsForStation(sn As String, stn As String, firstOnly As Boolean,
                                           ByRef result As List(Of BookingRow)) As Boolean
        result = New List(Of BookingRow)()
        Try
            Dim bk(4) As String
            bk(0) = "BOOK_STATE" : bk(1) = "CYCLE_TIME"
            bk(2) = "STATION_DESC" : bk(3) = "STATION_NUMBER" : bk(4) = "BOOK_DATE"
            Dim bv(6000) As String
            Dim fk(0) As String : fk(0) = "ERROR_CODE" : Dim fv(10) As String
            Dim wo As String = "" : Dim pn As String = "" : Dim cpn As String = ""
            Dim pd As String = "" : Dim qty As String = "" : Dim lrd As Long = 0
            Dim lot As String = "" : Dim lk As Integer = 0
            Dim r As Integer = imsapi.trGetSerialNumberHistoryData(
                sessionContext, stn, sn, "-1", 2, 0, 0,
                bk, bv, fk, fv, fk, fv, fk, fv, wo, pn, cpn, pd, qty, lrd, lot, lk)
            If r = 0 OrElse r = -116 Then
                Dim i As Integer = 0
                While i < bv.Length - 4
                    If bv(i) Is Nothing Then Exit While
                    If bv(i + 3) = stn Then
                        result.Add(New BookingRow With {
                            .State = bv(i), .CycleTime = bv(i + 1),
                            .StationDesc = bv(i + 2), .StationNo = bv(i + 3),
                            .PartNumber = pn, .PartDesc = pd, .CustomerPartNumber = cpn,
                            .LastReportDate = MsToDateTimeStr(CLng(Val(bv(i + 4)))), .WO = wo})
                        If firstOnly Then Exit While
                    End If
                    i += 5
                End While
            Else
                LastErrorMessage = "trGetSerialNumberHistoryData=" & r
                Return False
            End If
            Return True
        Catch ex As Exception
            LastErrorMessage = ex.Message : Return False
        End Try
    End Function

    ''' Get ALL bookings for SN across all stations, with failures matched to
    ''' the failing booking of the same station (for inline expand on click).
    Public Function GetAllBookings(sn As String, stn As String,
                                    ByRef bookings As List(Of BookingRow),
                                    ByRef failures As List(Of FailureRow)) As Boolean
        bookings = New List(Of BookingRow)()
        failures = New List(Of FailureRow)()
        Try
            Dim bk(6) As String
            bk(0) = "BOOK_STATE" : bk(1) = "CYCLE_TIME" : bk(2) = "STATION_DESC"
            bk(3) = "STATION_NUMBER" : bk(4) = "PART_NUMBER" : bk(5) = "PART_DESC" : bk(6) = "BOOK_DATE"
            Dim bv(6000) As String
            Dim fk(2) As String
            fk(0) = "FAILURE_TYPE_CODE" : fk(1) = "FAILURE_TYPE_DESC" : fk(2) = "FAILURE_TYPE_INFO"
            Dim fv(1000) As String
            Dim slipKeys(0) As String : slipKeys(0) = "BOOK_DATE" : Dim slipVals(1000) As String
            Dim measKeys(-1) As String : Dim measVals(100) As String
            Dim wo As String = "" : Dim pn As String = "" : Dim cpn As String = ""
            Dim pd As String = "" : Dim qty As String = "" : Dim lrd As Long = 0
            Dim lot As String = "" : Dim lk As Integer = 0
            Dim r As Integer = imsapi.trGetSerialNumberHistoryData(
                sessionContext, stn, sn, "-1", 2, 0, 0,
                bk, bv, fk, fv, slipKeys, slipVals, measKeys, measVals, wo, pn, cpn, pd, qty, lrd, lot, lk)
            If r = 0 OrElse r = -116 Then
                ' Bookings
                Dim i As Integer = 0
                While i < bv.Length - 6
                    If bv(i) Is Nothing Then Exit While
                    bookings.Add(New BookingRow With {
                        .State = bv(i), .CycleTime = bv(i + 1), .StationDesc = bv(i + 2),
                        .StationNo = bv(i + 3), .PartNumber = pn, .PartDesc = bv(i + 5),
                        .CustomerPartNumber = cpn, .LastReportDate = MsToDateTimeStr(CLng(Val(bv(i + 6)))),
                        .BookDateMs = CLng(Val(bv(i + 6))), .WO = wo})
                    i += 7
                End While

                ' Failures: fk/fv paralel dengan slipVals(BOOK_DATE) — exact join ke booking via BOOK_DATE
                Dim failList As New List(Of FailureRow)()
                Dim j As Integer = 0
                While j < fv.Length - 2
                    If fv(j) Is Nothing Then Exit While
                    Dim fr As New FailureRow With {.FailureCode = fv(j), .FailureDesc = fv(j + 1), .FailureInfo = fv(j + 2)}
                    fr.BookDateMs = If(slipVals(j \ 3) IsNot Nothing, CLng(Val(slipVals(j \ 3))), 0)
                    failList.Add(fr)
                    j += 3
                End While
                failures.AddRange(failList)

                For Each b In bookings
                    If b.State <> "0" Then
                        b.Failures = failList.Where(Function(f) f.BookDateMs = b.BookDateMs).ToList()
                    End If
                Next
            End If
            Return True
        Catch ex As Exception
            LastErrorMessage = ex.Message : Return False
        End Try
    End Function

#End Region

#Region "GET PRODUCT QUANTITY"

    Public Class ProductQtyRecord
        Public Property PartNumber As String
        Public Property StationNumber As String
        Public Property WorkorderNumber As String
        Public Property WorkorderState As String
        Public Property QtyPass As Integer
        Public Property QtyFail As Integer
        Public Property QtyOpen As Integer
        Public Property QtyWOFinished As Integer
        Public Property QtyWOStarted As Integer
        Public Property QtyWOTotal As Integer
    End Class

    Public Function GET_ProductQuantity(stationNumber As String, dateFrom As DateTime, dateTo As DateTime,
                                         ByRef records As List(Of ProductQtyRecord)) As Boolean
        records = New List(Of ProductQtyRecord)()
        Try
            Dim workorderFilters(1) As KeyValue
            workorderFilters(0) = New KeyValue("DATE_FROM", GetMillisecondPlain(dateFrom))
            workorderFilters(1) = New KeyValue("DATE_TO", GetMillisecondPlain(dateTo))

            Dim filterDataArray(-1) As KeyValue

            Dim resultKeys(9) As String
            resultKeys(0) = "PART_NUMBER"
            resultKeys(1) = "QUANTITY_FAIL"
            resultKeys(2) = "QUANTITY_OPEN"
            resultKeys(3) = "QUANTITY_PASS"
            resultKeys(4) = "QUANTITY_WORKORDER_FINISHED"
            resultKeys(5) = "QUANTITY_WORKORDER_STARTED"
            resultKeys(6) = "QUANTITY_WORKORDER_TOTAL"
            resultKeys(7) = "STATION_NUMBER"
            resultKeys(8) = "WORKORDER_NUMBER"
            resultKeys(9) = "WORKORDER_STATE"

            Dim colCount As Integer = resultKeys.Length
            Dim res As Integer
            Dim loopGuard As Integer = 0
            Do
                Dim resultValues(5000) As String
                res = imsapi.trGetProductQuantity(sessionContext, stationNumber, 2, 0,
                                                   workorderFilters, filterDataArray, resultKeys, resultValues)

                If res = 0 OrElse res = 3 OrElse res = -116 Then
                    Dim idx As Integer = 0
                    While idx < resultValues.Length - (colCount - 1)
                        If resultValues(idx) Is Nothing Then Exit While
                        Dim r As New ProductQtyRecord()
                        r.PartNumber = resultValues(idx)
                        r.QtyFail = ToIntSafe(resultValues(idx + 1))
                        r.QtyOpen = ToIntSafe(resultValues(idx + 2))
                        r.QtyPass = ToIntSafe(resultValues(idx + 3))
                        r.QtyWOFinished = ToIntSafe(resultValues(idx + 4))
                        r.QtyWOStarted = ToIntSafe(resultValues(idx + 5))
                        r.QtyWOTotal = ToIntSafe(resultValues(idx + 6))
                        r.StationNumber = resultValues(idx + 7)
                        r.WorkorderNumber = resultValues(idx + 8)
                        r.WorkorderState = resultValues(idx + 9)
                        records.Add(r)
                        idx += colCount
                    End While
                ElseIf loopGuard = 0 Then
                    LastErrorCode = res.ToString()
                    LastErrorMessage = "trGetProductQuantity=" & res
                    Return False
                End If
                loopGuard += 1
            Loop While res = 3 AndAlso loopGuard < 50

            Return True
        Catch ex As Exception
            LastErrorMessage = ex.Message
            Return False
        End Try
    End Function

    Private Function ToIntSafe(s As String) As Integer
        Dim v As Integer
        Integer.TryParse(s, v)
        Return v
    End Function

#End Region

End Class