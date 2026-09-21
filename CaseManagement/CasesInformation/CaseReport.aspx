<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="CaseReport.aspx.cs" Inherits="Avocate.CaseManagement.CasesInformation.CaseReport" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Legal Case Management Report</title>
    <style>
        body { font-family: 'SolaimanLipi', Arial, sans-serif; color: #333; margin: 20px; background: #eaeaea; }

        .no-print { margin-bottom: 15px; text-align: right; }

        .biodata-card {
            background: #fff;
            max-width: 850px;
            margin: 0 auto 30px auto;
            border: 3px double #2c3e50;
            padding: 25px 30px;
            page-break-after: always;
        }

        .biodata-header { text-align: center; border-bottom: 2px solid #2c3e50; padding-bottom: 12px; margin-bottom: 15px; }
        .biodata-header h2 { margin: 0; color: #2c3e50; letter-spacing: 1px; }
        .biodata-header p { margin: 4px 0; font-size: 13px; color: #555; }

        .biodata-title { text-align: center; font-weight: bold; font-size: 16px; background: #f8f9fa; border: 1px solid #ddd; padding: 8px; margin-bottom: 20px; }
        .biodata-title small { display: block; font-weight: normal; font-size: 12px; color: #666; margin-top: 2px; }

        .top-section { display: flex; justify-content: space-between; margin-bottom: 15px; }
        .photo-box {
            width: 110px; height: 130px; border: 1px solid #999;
            display: flex; align-items: center; justify-content: center;
            font-size: 11px; color: #888; text-align: center;
            flex-shrink: 0; margin-left: 15px;
        }

        .biodata-table { width: 100%; border-collapse: collapse; font-size: 13px; }
        .biodata-table td { padding: 5px 8px; vertical-align: top; border-bottom: 1px dashed #ccc; }
        .biodata-table td.label { font-weight: bold; color: #2c3e50; width: 30%; white-space: nowrap; }
        .biodata-table td.label .en-label { display: block; font-weight: normal; font-size: 11px; color: #888; }
        .biodata-table td.colon { width: 2%; }
        .en-val { display: block; font-size: 11px; color: #777; margin-top: 2px; }

        .section-heading { background: #2c3e50; color: #fff; font-weight: bold; font-size: 13px; padding: 6px 10px; margin: 15px 0 5px 0; }
        .section-heading small { font-weight: normal; color: #cdd6e0; }

        .biodata-footer { margin-top: 30px; display: flex; justify-content: space-between; font-size: 13px; }
        .signature-box { text-align: center; }
        .signature-line { border-top: 1px solid #333; width: 160px; margin-top: 40px; padding-top: 4px; }

        @media print {
            body { background: #fff; margin: 0; }
            .no-print { display: none; }
            .biodata-card { border: 2px solid #000; box-shadow: none; }
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">

        <div class="no-print">
            <asp:Button ID="btnPrint" runat="server" Text="প্রিন্ট করুন / Print" OnClientClick="window.print(); return false;" />
        </div>

        <asp:Repeater ID="rptClientCases" runat="server">
            <ItemTemplate>
                <div class="biodata-card">

                    <div class="biodata-header">
                        <h2>ADVOCATE ASADUZZAMAN</h2>
                        <p><b>High Court Chamber:</b> Flat-8B, 8th-Floor, Concord Emporium Shopping Complex, Dhaka-1207. <br />
                           <b>Judge Court Chamber:</b> Al-Modina, 159 Sarden Nasir Uddin Lane, Ray shaheb Bazar, Suttrapur Dhaka, Bangladesh</p>
                        <p><b>Phone:</b> +880 1916-821 604, +880 1729-609 129</p>
                        <p><b>Email:</b> support@advocateasaduzzaman.com</p>
                    </div>

                    <div class="biodata-title">
                        আইনগত মামলা বায়োডাটা
                        <small>Legal Case Bio-data</small>
                    </div>

                    <div class="top-section">
                        <table class="biodata-table" style="flex: 1;">
                            <tr>
                                <td class="label">ক্লায়েন্টের নাম<span class="en-label">Client Name</span></td>
                                <td class="colon">:</td>
                                <td>
                                    <%# GetBanglaOrFallback(Eval("ClientNameBangla"), Eval("ClientName")) %>
                                    <span class="en-val"><%# GetEnglishSubline(Eval("ClientNameBangla"), Eval("ClientName")) %></span>
                                </td>
                            </tr>
                            <tr>
                                <td class="label">পিতার নাম<span class="en-label">Father's Name</span></td>
                                <td class="colon">:</td>
                                <td>
                                    <%# GetBanglaOrFallback(Eval("FatherNameBangla"), Eval("FatherName")) %>
                                    <span class="en-val"><%# GetEnglishSubline(Eval("FatherNameBangla"), Eval("FatherName")) %></span>
                                </td>
                            </tr>
                            <tr>
                                <td class="label">মাতার নাম<span class="en-label">Mother's Name</span></td>
                                <td class="colon">:</td>
                                <td>
                                    <%# GetBanglaOrFallback(Eval("MotherNameBangla"), Eval("MotherName")) %>
                                    <span class="en-val"><%# GetEnglishSubline(Eval("MotherNameBangla"), Eval("MotherName")) %></span>
                                </td>
                            </tr>
                            <tr>
                                <td class="label">বর্তমান ঠিকানা<span class="en-label">Present Address</span></td>
                                <td class="colon">:</td>
                                <td>
                                    <%# GetBanglaOrFallback(Eval("AddressBangla"), Eval("Address")) %>
                                    <span class="en-val"><%# GetEnglishSubline(Eval("AddressBangla"), Eval("Address")) %></span>
                                </td>
                            </tr>
                            <tr>
                                <td class="label">স্থায়ী ঠিকানা<span class="en-label">Permanent Address</span></td>
                                <td class="colon">:</td>
                                <td>
                                    <%# GetBanglaOrFallback(Eval("PermanentAddressBangla"), Eval("PermanentAddress")) %>
                                    <span class="en-val"><%# GetEnglishSubline(Eval("PermanentAddressBangla"), Eval("PermanentAddress")) %></span>
                                </td>
                            </tr>
                            <tr>
                                <td class="label">ফোন নম্বর<span class="en-label">Phone Numbers</span></td>
                                <td class="colon">:</td>
                                <td><%# GetAllPhones(Eval("Phone"), Eval("Phone2"), Eval("Phone3"), Eval("Phone4"), Eval("Phone5")) %></td>
                            </tr>
                        </table>
                        <div class="photo-box">ছবি<br />Photo</div>
                    </div>

                    <div class="section-heading">
                        মামলার বিবরণ <small>/ Case Details</small>
                    </div>
                    <table class="biodata-table">
                        <tr>
                            <td class="label">কেস নং / বছর<span class="en-label">Case No / Year</span></td>
                            <td class="colon">:</td>
                            <td><%# Eval("CaseNo") %> / <%# Eval("CaseYear") %></td>
                        </tr>
                        <tr>
                            <td class="label">মামলার ধরন<span class="en-label">Case Type</span></td>
                            <td class="colon">:</td>
                            <td><%# Eval("CaseType") %></td>
                        </tr>
                        <tr>
                            <td class="label">ধারা<span class="en-label">Section</span></td>
                            <td class="colon">:</td>
                            <td><%# Eval("Section") %></td>
                        </tr>
                        <tr>
                            <td class="label">বিষয়<span class="en-label">Subject</span></td>
                            <td class="colon">:</td>
                            <td><%# Eval("Subject") %></td>
                        </tr>
                        <tr>
                            <td class="label">আদালত<span class="en-label">Court</span></td>
                            <td class="colon">:</td>
                            <td><%# Eval("CourtName") %> (<%# Eval("CourtType") %>)</td>
                        </tr>
                        <tr>
                            <td class="label">জেলা<span class="en-label">District</span></td>
                            <td class="colon">:</td>
                            <td><%# Eval("District") %></td>
                        </tr>
                        <tr>
                            <td class="label">দায়েরের তারিখ<span class="en-label">Filing Date</span></td>
                            <td class="colon">:</td>
                            <td><%# FormatDate(Eval("FilingDate")) %></td>
                        </tr>
                        <tr>
                            <td class="label">পরবর্তী তারিখ<span class="en-label">Next Hearing Date</span></td>
                            <td class="colon">:</td>
                            <td><%# FormatDate(Eval("NextHearingDate")) %></td>
                        </tr>
                        <tr>
                            <td class="label">অগ্রাধিকার<span class="en-label">Priority</span></td>
                            <td class="colon">:</td>
                            <td><%# Eval("Priority") %></td>
                        </tr>
                        <tr>
                            <td class="label">দাবীকৃত পরিমাণ<span class="en-label">Claim Amount</span></td>
                            <td class="colon">:</td>
                            <td>৳ <%# FormatMoney(Eval("ClaimAmount")) %></td>
                        </tr>
                    </table>

                    <div class="biodata-footer">
                        <div>রিপোর্ট তৈরির সময় / Generated on: <%= DateTime.Now.ToString("dd MMMM, yyyy") %></div>
                        <div class="signature-box">
                            <div class="signature-line">অথরাইজড সিগনেচার<br />Authorized Signature</div>
                        </div>
                    </div>

                </div>
            </ItemTemplate>
        </asp:Repeater>

        <asp:Label ID="lblEmpty" runat="server" Text="কোনো ডাটা পাওয়া যায়নি। / No data found." Visible="false" Font-Bold="true" style="display:block; text-align:center; margin-top:20px;" />

    </form>
</body>
</html>