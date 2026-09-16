<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="CaseReport.aspx.cs" Inherits="Avocate.CaseManagement.CasesInformation.CaseReport" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Legal Case Management Report</title>
    <style>
        body { font-family: 'SolaimanLipi', Arial, sans-serif; color: #333; margin: 20px; }
        .header { text-align: center; border-bottom: 2px solid #2c3e50; padding-bottom: 15px; margin-bottom: 20px; }
        .header h2 { margin: 0; color: #2c3e50; }
        .header p { margin: 5px 0; font-size: 14px; color: #555; }
        .report-title { text-align: center; background: #f8f9fa; padding: 10px; font-weight: bold; font-size: 16px; margin-bottom: 20px; border: 1px solid #ddd; }
        .grid-view { width: 100%; border-collapse: collapse; margin-top: 10px; font-size: 13px; }
        .grid-view th, .grid-view td { border: 1px solid #ddd; padding: 8px; text-align: center; }
        .grid-view th { background-color: #2c3e50; color: white; }
        .grid-view tr:nth-child(even) { background-color: #f9f9f9; }
        .footer { margin-top: 30px; display: flex; justify-content: space-between; font-size: 13px; }
        .no-print { margin-bottom: 15px; }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        
        <!-- প্রিন্ট বা এক্সপোর্ট বাটন -->
        <div class="no-print" style="text-align: right;">
            <asp:Button ID="btnPrint" runat="server" Text="প্রিন্ট করুন" OnClientClick="window.print(); return false;" />
        </div>

        <!-- স্ট্যান্ডার্ড হেডার -->
        <div class="header">
            <h2>NEXA LAW FIRM & ERP MANAGEMENT</h2>
            <p>প্রধান কার্যালয়, ঢাকা, বাংলাদেশ | হটলাইন: ০১৭০০-০০০০০০</p>
            <p>ইমেল: support@nexalawfirm.com</p>
        </div>

        <div class="report-title">
            আইনগত মামলা ব্যবস্থাপনা রিপোর্ট (Legal Case Management Report)
        </div>

        <!-- ডাটা দেখানোর জন্য GridView -->
        <asp:GridView ID="gvClientCases" runat="server" AutoGenerateColumns="False" CssClass="grid-view" EmptyDataText="কোনো ডাটা পাওয়া যায়নি।">
            <Columns>
                <asp:BoundField DataField="CaseNo" HeaderText="কেস নং" />
                <asp:BoundField DataField="CaseYear" HeaderText="বছর" />
                <asp:BoundField DataField="ClientName" HeaderText="ক্লায়েন্টের নাম" />
                <asp:BoundField DataField="Phone" HeaderText="ফোন" />
                <asp:BoundField DataField="CourtName" HeaderText="আদালত" />
                <asp:BoundField DataField="District" HeaderText="জেলা" />
                <asp:BoundField DataField="CaseType" HeaderText="মামলার ধরন" />
                <asp:BoundField DataField="NextHearingDate" HeaderText="পরবর্তী তারিখ" DataFormatString="{0:yyyy-MM-dd}" />
                <asp:BoundField DataField="Priority" HeaderText="অগ্রাধিকার" />
                <asp:BoundField DataField="ClaimAmount" HeaderText="দাবীকৃত পরিমাণ (৳)" />
            </Columns>
        </asp:GridView>

        <!-- ফুটার অংশ -->
        <div class="footer">
            <div>রিপোর্ট তৈরির সময়: <span id="lblDate"><%= DateTime.Now.ToString("dd MMMM, yyyy") %></span></div>
            <div>অথরাইজড সিগনেচার</div>
        </div>

    </form>
</body>
</html>