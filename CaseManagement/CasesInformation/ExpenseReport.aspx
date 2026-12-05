<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="ExpenseReport.aspx.cs" Inherits="Avocate.CaseManagement.CasesInformation.ExpenseReport" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Expense Report</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet" />
    <style>
        body { background-color: #f4f6f9; font-size: 13px; }
        .report-sheet { background: #fff; max-width: 1100px; margin: 20px auto; padding: 24px; border-radius: 8px; box-shadow: 0 1px 4px rgba(0,0,0,.1); }
        .report-title { text-align: center; font-size: 1.4rem; font-weight: 700; color: #1f4e78; }
        .report-sub { text-align: center; color: #555; margin-bottom: 14px; }
        .rpt-grid { width: 100%; border-collapse: collapse; }
        .rpt-grid th { background: #1f4e78; color: #fff; padding: 7px; border: 1px solid #1f4e78; }
        .rpt-grid td { padding: 6px; border: 1px solid #ccc; }
        .rpt-grid td.amt { text-align: right; font-weight: 600; }
        .grp-title { background: #eaf2fa; color: #1f4e78; font-weight: 700; padding: 6px 8px; margin-top: 16px; border: 1px solid #1f4e78; border-bottom: none; }
        .rpt-grid tr.sub td { background: #f1f3f5; font-weight: 700; }
        .rpt-grid tr.sub td.amt { color: #c62828; }
        .rpt-grid tr { page-break-inside: avoid; }
        .rpt-total { text-align: right; font-weight: 700; font-size: 1.05rem; margin-top: 10px; }

        @media print {
            body { background: #fff; }
            .no-print { display: none !important; }
            .report-sheet { box-shadow: none; margin: 0; padding: 0; max-width: 100%; }
            .rpt-grid th { background: #1f4e78 !important; color: #fff !important; -webkit-print-color-adjust: exact; print-color-adjust: exact; }
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <div class="report-sheet">

            <!-- ফিল্টার ও বাটন (প্রিন্টে দেখা যাবে না) -->
            <div class="row g-2 align-items-end mb-3 no-print">
                <div class="col-md-2">
                    <label class="form-label fw-bold">From (হইতে)</label>
                    <asp:TextBox ID="txtFrom" runat="server" TextMode="Date" CssClass="form-control form-control-sm"></asp:TextBox>
                </div>
                <div class="col-md-2">
                    <label class="form-label fw-bold">To (পর্যন্ত)</label>
                    <asp:TextBox ID="txtTo" runat="server" TextMode="Date" CssClass="form-control form-control-sm"></asp:TextBox>
                </div>
                <div class="col-md-3">
                    <label class="form-label fw-bold">Type (ধরন)</label>
                    <asp:DropDownList ID="ddlType" runat="server" CssClass="form-select form-select-sm">
                        <asp:ListItem Value="" Text="All (সব)" Selected="True"></asp:ListItem>
                        <asp:ListItem Value="General" Text="General (সাধারণ খরচ)"></asp:ListItem>
                        <asp:ListItem Value="Salary" Text="Monthly Salary (মাসিক বেতন)"></asp:ListItem>
                        <asp:ListItem Value="Daily" Text="Daily Payment (দৈনিক পেমেন্ট)"></asp:ListItem>
                    </asp:DropDownList>
                </div>
                <div class="col-md-5 d-flex gap-2">
                    <asp:Button ID="btnShow" runat="server" Text="Show (দেখান)" CssClass="btn btn-primary btn-sm" OnClick="btnShow_Click" />
                    <button type="button" class="btn btn-success btn-sm" onclick="window.print();">🖨 Print (প্রিন্ট)</button>
                    <button type="button" class="btn btn-secondary btn-sm" onclick="window.close();">Close (বন্ধ)</button>
                </div>
            </div>

            <!-- রিপোর্ট -->
            <div class="report-title">Expense Report (খরচের রিপোর্ট)</div>
            <div class="report-sub">
                <asp:Label ID="lblPeriod" runat="server"></asp:Label>
            </div>

            <asp:Label ID="lblMsg" runat="server" CssClass="d-block text-center text-danger fw-bold mb-2" />

            <asp:Literal ID="litReport" runat="server"></asp:Literal>

            <div class="rpt-total">
                Grand Total (সর্বমোট খরচ): ৳ <asp:Label ID="lblTotal" runat="server" Text="0.00"></asp:Label>
            </div>

            <div class="mt-4 small text-muted">
                Printed on: <asp:Label ID="lblPrintedOn" runat="server"></asp:Label>
                &nbsp;|&nbsp; By: <asp:Label ID="lblPrintedBy" runat="server"></asp:Label>
            </div>
        </div>
    </form>
</body>
</html>
