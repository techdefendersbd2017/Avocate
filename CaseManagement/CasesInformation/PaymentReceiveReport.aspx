<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="PaymentReceiveReport.aspx.cs" Inherits="Avocate.CaseManagement.CasesInformation.PaymentReceiveReport" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Daily Payment Receive Report</title>
    <meta charset="utf-8" />
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet" />
    <style>
        body { background: #eef1f5; font-family: "Nirmala UI", "Kalpurush", Arial, sans-serif; font-size: 13px; }
        .toolbar { max-width: 210mm; margin: 14px auto 0; display: flex; gap: 8px; align-items: end; flex-wrap: wrap; }
        .sheet { background: #fff; max-width: 210mm; margin: 12px auto 30px; padding: 14mm 12mm; box-shadow: 0 1px 6px rgba(0,0,0,.15); }
        .rpt-head { text-align: center; border-bottom: 2px solid #1f4e78; padding-bottom: 8px; margin-bottom: 12px; }
        .rpt-head .org { font-size: 20px; font-weight: 700; color: #1f4e78; }
        .rpt-head .sub { font-size: 12px; color: #555; }
        .rpt-title { text-align: center; font-size: 16px; font-weight: 700; margin: 6px 0 2px; }
        .rpt-date { text-align: center; margin-bottom: 12px; }
        table.rpt { width: 100%; border-collapse: collapse; }
        table.rpt th, table.rpt td { border: 1px solid #444; padding: 4px 6px; font-size: 12px; }
        table.rpt th { background: #e9eef5; text-align: center; }
        table.rpt td.num { text-align: right; white-space: nowrap; }
        table.rpt td.ctr { text-align: center; }
        table.rpt tfoot td { font-weight: 700; background: #f4f6f9; }
        table.summary { border-collapse: collapse; margin-top: 16px; min-width: 260px; }
        table.summary th, table.summary td { border: 1px solid #444; padding: 4px 10px; font-size: 12px; }
        table.summary th { background: #e9eef5; }
        .sign-row { display: flex; justify-content: space-between; margin-top: 60px; }
        .sign-row div { width: 30%; text-align: center; border-top: 1px solid #333; padding-top: 4px; font-size: 12px; }
        .printed { margin-top: 18px; font-size: 11px; color: #666; }
        .empty { text-align: center; padding: 30px; color: #777; }

        @media print {
            @page { size: A4; margin: 8mm; }
            body { background: #fff; }
            .no-print { display: none !important; }
            .sheet { box-shadow: none; margin: 0; padding: 0; max-width: 100%; }
            table.rpt th, table.summary th, table.rpt tfoot td { -webkit-print-color-adjust: exact; print-color-adjust: exact; }
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <div class="toolbar no-print">
            <div>
                <label class="form-label small fw-bold mb-1">Report Date (তারিখ)</label>
                <asp:TextBox ID="txtReportDate" runat="server" TextMode="Date" CssClass="form-control form-control-sm"></asp:TextBox>
            </div>
            <asp:Button ID="btnShow" runat="server" Text="Show (দেখান)" CssClass="btn btn-primary btn-sm" OnClick="btnShow_Click" />
            <button type="button" class="btn btn-success btn-sm" onclick="window.print();">🖨 Print (প্রিন্ট)</button>
            <button type="button" class="btn btn-secondary btn-sm" onclick="window.close();">Close (বন্ধ)</button>
        </div>

        <div class="sheet">
            <asp:Literal ID="litReport" runat="server"></asp:Literal>
        </div>
    </form>
</body>
</html>
