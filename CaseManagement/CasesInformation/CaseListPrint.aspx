<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="CaseListPrint.aspx.cs" Inherits="Avocate.CaseManagement.CasesInformation.CaseListPrint" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Case List Print</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet" />
    <script src="https://cdnjs.cloudflare.com/ajax/libs/html2pdf.js/0.10.1/html2pdf.bundle.min.js"></script>
    <style>
        body { background: #f4f6f9; font-size: 13px; }
        .toolbar { max-width: 1100px; margin: 15px auto 0; display: flex; gap: 8px; justify-content: flex-end; }
        #printArea { background: #fff; max-width: 1100px; margin: 12px auto; padding: 24px; }
        .rpt-title { text-align: center; font-size: 20px; font-weight: 700; color: #1f4e78; }
        .rpt-sub { text-align: center; margin-bottom: 14px; color: #444; }
        table.rpt { width: 100%; border-collapse: collapse; }
        table.rpt th, table.rpt td { border: 1px solid #555; padding: 5px 6px; vertical-align: top; }
        table.rpt th { background: #1f4e78; color: #fff; text-align: center; }
        table.rpt tr { page-break-inside: avoid; }
        .remarks { min-width: 120px; }
        .rpt-foot { margin-top: 10px; font-size: 12px; }

        @media print {
            @page { size: A4 landscape; margin: 10mm; }
            body { background: #fff; }
            .toolbar { display: none !important; }
            #printArea { box-shadow: none; margin: 0; padding: 0; max-width: 100%; }
            table.rpt th { background: #1f4e78 !important; color: #fff !important;
                -webkit-print-color-adjust: exact; print-color-adjust: exact; }
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <div class="toolbar">
            <button type="button" class="btn btn-danger btn-sm" onclick="downloadPdf()">⬇ PDF Download</button>
            <button type="button" class="btn btn-success btn-sm" onclick="window.print()">🖨 Print</button>
            <button type="button" class="btn btn-secondary btn-sm" onclick="window.close()">✖ Close</button>
        </div>

        <div id="printArea">
            <div class="rpt-title">মামলার তালিকা (Case List)</div>
            <div class="rpt-sub">
                পরবর্তী শুনানির তারিখ (Next Hearing Date): <b><asp:Label ID="lblDate" runat="server"></asp:Label></b>
                &nbsp;|&nbsp; মোট মামলা: <b><asp:Label ID="lblTotal" runat="server"></asp:Label></b>
            </div>

            <table class="rpt">
                <thead>
                    <tr>
                        <th style="width:4%">Sl No</th>
                        <th style="width:8%">File No</th>
                        <th style="width:14%">Name</th>
                        <th style="width:8%">Case No</th>
                        <th style="width:6%">Year</th>
                        <th style="width:9%">Case Type</th>
                        <th style="width:15%">Court Name</th>
                        <th style="width:8%">District</th>
                        <th style="width:9%">Next Hearing</th>
                        <th style="width:19%">Remarks</th>
                    </tr>
                </thead>
                <tbody>
                    <asp:Literal ID="litRows" runat="server"></asp:Literal>
                </tbody>
            </table>

            <div class="rpt-foot">Printed on: <asp:Label ID="lblPrintedOn" runat="server"></asp:Label></div>
            <asp:Label ID="lblMsg" runat="server" ForeColor="Red"></asp:Label>
        </div>
    </form>

    <script>
        function downloadPdf() {
            var el = document.getElementById('printArea');
    var name = 'CaseList_' + '<%= lblDate.Text %>' + '.pdf';
    html2pdf().set({
        margin: 8,
        filename: name,
        image: { type: 'jpeg', quality: 0.98 },
        html2canvas: { scale: 2, useCORS: true },
        jsPDF: { unit: 'mm', format: 'a4', orientation: 'landscape' },
        pagebreak: { mode: ['css', 'avoid-all'] }
    }).from(el).save();
}
</script>
</body>
</html>
