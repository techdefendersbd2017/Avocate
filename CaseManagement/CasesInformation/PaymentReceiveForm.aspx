<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="PaymentReceiveForm.aspx.cs" Inherits="Avocate.CaseManagement.CasesInformation.PaymentReceiveForm" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Payment Receive</title>
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet" />
    <!-- jQuery -->
    <script src="https://cdnjs.cloudflare.com/ajax/libs/jquery/3.6.0/jquery.min.js"></script>
    <!-- Select2 (searchable dropdown) + Bootstrap 5 theme -->
    <link href="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/css/select2.min.css" rel="stylesheet" />
    <link href="https://cdn.jsdelivr.net/npm/select2-bootstrap-5-theme@1.3.0/dist/select2-bootstrap-5-theme.min.css" rel="stylesheet" />
    <script src="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/js/select2.min.js"></script>

    <style>
        body {
            background-color: #f4f6f9;
            font-size: 14px;
        }
        /* ================= FULL WIDTH PAGE LAYOUT ================= */
        .page-wrapper {
            width: 100%;
            max-width: 100%;
            padding-left: 24px;
            padding-right: 24px;
            box-sizing: border-box;
        }
        @media (max-width: 575.98px) {
            .page-wrapper {
                padding-left: 10px;
                padding-right: 10px;
            }
        }
        /* ================= CARD / HEADER ================= */
        .card-header-custom {
            background: linear-gradient(135deg, #1f4e78 0%, #2c6ca3 100%);
            color: #fff;
            font-weight: bold;
            letter-spacing: 0.3px;
        }
        .card {
            border: none;
            border-radius: 10px;
            overflow: hidden;
        }
        .card-body {
            background-color: #ffffff;
        }

        /* ================= TABLE / GRID ================= */
        .grid {
            width: 100%;
            background: white;
            border: 1px solid #dee2e6;
            border-radius: 6px;
            overflow: hidden;
        }
        .grid th {
            background-color: #1f4e78;
            color: white;
            padding: 10px;
        }
        .grid td {
            padding: 8px;
            border-bottom: 1px solid #eef0f2;
            vertical-align: middle;
        }
        .grid td.amount-cell {
            text-align: right;
            font-weight: 600;
            color: #1b5e20;
        }

        /* ================= LIST TOOLBAR ================= */
        .list-toolbar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 18px;
        }
        .list-title {
            font-size: 1.3rem;
            font-weight: 700;
            color: #1f4e78;
        }

        /* ================= FIELDSET / SECTION CARDS ================= */
        fieldset.section-box {
            background-color: #fbfcfe;
            border: 1px solid #e1e6ec !important;
            border-radius: 10px !important;
            padding: 18px 20px !important;
            margin-bottom: 22px !important;
            box-shadow: 0 1px 3px rgba(0, 0, 0, 0.04);
        }
        fieldset.section-box legend {
            background-color: #eaf2fa;
            padding: 4px 14px !important;
            border-radius: 20px;
            color: #1f4e78 !important;
            font-size: 0.95rem !important;
        }
        /* Payment section = green tone (Client section = yellow tone) */
        fieldset.section-box.payment-box {
            background-color: #f6fbf6;
            border: 1px solid #c8e6c9 !important;
        }
        fieldset.section-box.payment-box legend {
            background-color: #dcedc8;
            color: #2e7d32 !important;
        }

        .form-label.small.fw-bold {
            font-size: 0.78rem;
            text-transform: uppercase;
            letter-spacing: 0.3px;
            color: #495057;
        }
        .req::after {
            content: " *";
            color: #dc3545;
        }

        .form-footer-actions {
            border-top: 1px solid #e9ecef;
            padding-top: 16px;
            margin-top: 8px;
        }

        /* ================= MODE SELECTOR (Today / All) ================= */
        .mode-box {
            background: #fff;
            border: 1px dashed #81c784;
            border-radius: 8px;
            padding: 8px 14px;
        }
        .mode-box table { margin: 0; }
        .mode-box td { padding-right: 24px; }
        .mode-box label { margin-left: 4px; cursor: pointer; }

        /* ================= FEE SUMMARY BOXES ================= */
        .summary-box {
            border: 1px solid #e1e6ec;
            border-radius: 8px;
            padding: 8px 14px;
            background: #fff;
        }
        .summary-box .summary-label {
            font-size: 0.75rem;
            color: #6c757d;
        }
        .summary-box .summary-value {
            font-size: 1.1rem;
            font-weight: 700;
        }
        .summary-box.fee .summary-value { color: #1f4e78; }
        .summary-box.paid .summary-value { color: #2e7d32; }
        .summary-box.due .summary-value { color: #c62828; }

        /* ================= SELECT2 (searchable dropdown) ================= */
        .select2-container { width: 100% !important; }
        .select2-container--bootstrap-5 .select2-selection { font-size: 0.875rem; }
        .select2-container--bootstrap-5 .select2-dropdown { font-size: 0.875rem; }
        .select2-container--bootstrap-5 .select2-search--dropdown .select2-search__field { font-size: 0.875rem; }

        /* ================= LIST TOTAL ================= */
        .list-total {
            text-align: right;
            margin-top: 10px;
            font-size: 1rem;
            font-weight: 700;
            color: #1f4e78;
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <asp:ScriptManager ID="ScriptManager1" runat="server" EnablePageMethods="true"></asp:ScriptManager>

        <div class="page-wrapper my-4">

            <!-- ================= 1. PAYMENT LIST PANEL ================= -->
            <asp:Panel ID="pnlList" runat="server">
                <div>
                    <div class="list-toolbar">
                        <div class="list-title">Payment Receive List (পেমেন্ট গ্রহণ তালিকা)</div>
                        <div class="d-flex gap-2">
                            <!-- আজকের পেমেন্ট রিপোর্ট: আলাদা ট্যাবে খুলবে (postback হয় না) -->
                            <asp:Button ID="btnTodayReport" runat="server" Text="🖨 Today's Report (আজকের রিপোর্ট)" CssClass="btn btn-outline-primary btn-sm"
                                CausesValidation="False" UseSubmitBehavior="False"
                                OnClientClick="window.open('PaymentReceiveReport.aspx', '_blank'); return false;" />
                            <asp:Button ID="btnAddNewPayment" runat="server" Text="+ Receive New Payment (নতুন পেমেন্ট)" CssClass="btn btn-success btn-sm" OnClick="btnAddNewPayment_Click" />
                        </div>
                    </div>

                    <asp:Label ID="lblListMsg" runat="server" CssClass="d-block mb-2 text-center fw-bold" />

                    <fieldset class="section-box">
                        <div class="row g-3 align-items-end">
                            <div class="col-md-3">
                                <label class="form-label fw-bold">Client Name (ক্লায়েন্ট নাম)</label>
                                <asp:TextBox ID="txtFilterClientName" runat="server" CssClass="form-control form-control-sm" placeholder="Search by name..."></asp:TextBox>
                            </div>
                            <div class="col-md-2">
                                <label class="form-label fw-bold">Mobile (মোবাইল)</label>
                                <asp:TextBox ID="txtFilterClientPhone" runat="server" CssClass="form-control form-control-sm" placeholder="017xxxxxxxx"></asp:TextBox>
                            </div>
                            <div class="col-md-2">
                                <label class="form-label fw-bold">Receipt No (রশিদ নং)</label>
                                <asp:TextBox ID="txtFilterReceiptNo" runat="server" CssClass="form-control form-control-sm" placeholder="PR-00001"></asp:TextBox>
                            </div>
                            <div class="col-md-2">
                                <label class="form-label fw-bold">From (হইতে)</label>
                                <asp:TextBox ID="txtFilterFromDate" runat="server" TextMode="Date" CssClass="form-control form-control-sm"></asp:TextBox>
                            </div>
                            <div class="col-md-2">
                                <label class="form-label fw-bold">To (পর্যন্ত)</label>
                                <asp:TextBox ID="txtFilterToDate" runat="server" TextMode="Date" CssClass="form-control form-control-sm"></asp:TextBox>
                            </div>
                            <div class="col-md-1">
                                <asp:Button ID="btnShow" runat="server" Text="Show (দেখান)" CssClass="btn btn-primary btn-sm w-100" OnClick="btnShow_Click" />
                            </div>
                        </div>
                    </fieldset>

                    <asp:GridView ID="gvPaymentList" runat="server" AutoGenerateColumns="False" CssClass="grid" ShowHeaderWhenEmpty="True"
                        DataKeyNames="PaymentID" OnRowCommand="gvPaymentList_RowCommand" OnRowDataBound="gvPaymentList_RowDataBound">
                        <EmptyDataTemplate>
                            <div style="color: #777; padding: 12px; font-size: 12px; text-align: center;">
                                No payment found in list (কোনো পেমেন্ট পাওয়া যায়নি)
                            </div>
                        </EmptyDataTemplate>
                        <Columns>
                            <asp:TemplateField HeaderText="SL (ক্রম)">
                                <ItemTemplate>
                                    <%# Container.DataItemIndex + 1 %>
                                </ItemTemplate>
                                <ItemStyle Width="5%" />
                            </asp:TemplateField>

                            <asp:BoundField DataField="ReceiptNo" HeaderText="Receipt No (রশিদ নং)" ItemStyle-Width="9%" />
                            <asp:BoundField DataField="PaymentDate" HeaderText="Date (তারিখ)" DataFormatString="{0:dd-MMM-yyyy}" ItemStyle-Width="9%" />
                            <asp:BoundField DataField="ClientName" HeaderText="Client Name (ক্লায়েন্ট নাম)" ItemStyle-Width="15%" />
                            <asp:BoundField DataField="Phone" HeaderText="Mobile (মোবাইল)" ItemStyle-Width="9%" />
                            <asp:BoundField DataField="CaseNo" HeaderText="Case No (মামলা নং)" ItemStyle-Width="9%" />
                            <asp:BoundField DataField="PaymentType" HeaderText="Type (ধরন)" ItemStyle-Width="10%" />
                            <asp:BoundField DataField="PaymentMethod" HeaderText="Method (মাধ্যম)" ItemStyle-Width="8%" />
                            <asp:BoundField DataField="Amount" HeaderText="Amount (টাকা)" DataFormatString="{0:N2}" ItemStyle-CssClass="amount-cell" ItemStyle-Width="9%" />
                            <asp:BoundField DataField="ReceivedBy" HeaderText="Received By (গ্রহণকারী)" ItemStyle-Width="9%" />

<%--                            <asp:TemplateField HeaderText="Action (কার্যক্রম)">
                                <ItemTemplate>
                                    <div style="display: flex; gap: 5px; align-items: center; flex-wrap: wrap;">
                                        <asp:LinkButton ID="lnkEditPayment" runat="server" Text="Edit (এডিট)" CommandName="EditPayment" CommandArgument='<%# Eval("PaymentID") %>'
                                            Style="background-color: #e3f2fd; color: #1976d2; padding: 4px 10px; border-radius: 4px; font-size: 12px; font-weight: 600; text-decoration: none; border: 1px solid #90caf9;" />

                                        <asp:LinkButton ID="lnkDeletePayment" runat="server" Visible="false" Text="Delete (মুছুন)" CommandName="DeletePayment" CommandArgument='<%# Eval("PaymentID") %>'
                                            Style="background-color: #ffebee; color: #c62828; padding: 4px 10px; border-radius: 4px; font-size: 12px; font-weight: 600; text-decoration: none; border: 1px solid #ef9a9a;"
                                            OnClientClick="return confirm('Are you sure you want to delete this payment?');" />
                                    </div>
                                </ItemTemplate>
                                <ItemStyle Width="12%" />
                            </asp:TemplateField>--%>
                        </Columns>
                    </asp:GridView>

                    <div class="list-total">
                        Total Received (মোট গ্রহণ): ৳ <asp:Label ID="lblTotalAmount" runat="server" Text="0.00"></asp:Label>
                    </div>
                </div>
            </asp:Panel>

            <!-- ================= 2. PAYMENT FORM PANEL (ADD / EDIT) ================= -->
            <asp:Panel ID="pnlDetails" runat="server" Visible="false">
                <div>
                    <div class="card shadow-sm">
                        <div class="card-header card-header-custom text-center py-2 d-flex justify-content-between align-items-center">
                            <span>Payment Receive Form (পেমেন্ট গ্রহণ ফরম)</span>
                            <asp:Button ID="btnBackToList" runat="server" class="btn btn-light btn-sm text-dark fw-bold" Text="← Back to List (তালিকায় ফিরুন)" CausesValidation="False" OnClick="btnBackToList_Click" />
                        </div>
                        <div class="card-body p-4">

                            <asp:UpdatePanel ID="updPaymentForm" runat="server">
                                <ContentTemplate>

                                    <asp:HiddenField ID="hdnPaymentID" runat="server" />

                                    <fieldset class="section-box payment-box">
                                        <legend>Payment Information (পেমেন্ট তথ্য)</legend>
                                        <div class="row g-3">

                                            <!-- Mode selector: আজকের মামলা / সব -->
                                            <div class="col-12">
                                                <div class="mode-box">
                                                    <asp:RadioButtonList ID="rblMode" runat="server" RepeatDirection="Horizontal"
                                                        RepeatLayout="Table" CssClass="small fw-bold"
                                                        AutoPostBack="true" OnSelectedIndexChanged="rblMode_SelectedIndexChanged">
                                                        <asp:ListItem Value="Today" Text="আজকের মামলা (Today's Cases)" Selected="True"></asp:ListItem>
                                                        <asp:ListItem Value="All" Text="সব ক্লায়েন্ট ও মামলা (All - তারিখ ছাড়া)"></asp:ListItem>
                                                    </asp:RadioButtonList>
                                                </div>
                                            </div>

                                            <div class="col-md-2">
                                                <label class="form-label small fw-bold">Receipt No (রশিদ নং)</label>
                                                <asp:TextBox ID="txtReceiptNo" runat="server" ReadOnly="true" CssClass="form-control form-control-sm" Text="Auto (স্বয়ংক্রিয়)"></asp:TextBox>
                                            </div>

                                            <div class="col-md-2">
                                                <label class="form-label small fw-bold req">Date (তারিখ)</label>
                                                <asp:TextBox ID="txtPaymentDate" runat="server" TextMode="Date" CssClass="form-control form-control-sm"></asp:TextBox>
                                                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtPaymentDate"
                                                    ErrorMessage="Please select the payment date" CssClass="text-danger small" Display="Dynamic" ValidationGroup="PaymentForm" />
                                            </div>

                                            <div class="col-md-4">
                                                <label class="form-label small fw-bold req">Client (ক্লায়েন্ট)</label>
                                                <asp:DropDownList ID="ddlClient" runat="server" CssClass="form-select form-select-sm js-select2"
                                                    AutoPostBack="true" OnSelectedIndexChanged="ddlClient_SelectedIndexChanged"></asp:DropDownList>
                                                <asp:RequiredFieldValidator runat="server" ControlToValidate="ddlClient" InitialValue=""
                                                    ErrorMessage="Please select a client" CssClass="text-danger small" Display="Dynamic" ValidationGroup="PaymentForm" />
                                            </div>

                                            <div class="col-md-4">
                                                <label class="form-label small fw-bold">Case (মামলা)</label>
                                                <asp:DropDownList ID="ddlCase" runat="server" CssClass="form-select form-select-sm js-select2"
                                                    AutoPostBack="true" OnSelectedIndexChanged="ddlCase_SelectedIndexChanged"></asp:DropDownList>
                                            </div>

                                            <!-- Fee summary (shown when a case is selected) -->
                                            <asp:Panel ID="pnlSummary" runat="server" Visible="false" CssClass="col-12">
                                                <div class="row g-3">
                                                    <div class="col-md-4">
                                                        <div class="summary-box fee">
                                                            <div class="summary-label">Total Fee (মোট ফি)</div>
                                                            <div class="summary-value">৳ <asp:Label ID="lblTotalFee" runat="server" Text="0.00"></asp:Label></div>
                                                        </div>
                                                    </div>
                                                    <div class="col-md-4">
                                                        <div class="summary-box paid">
                                                            <div class="summary-label">Previously Paid (আগে পরিশোধ)</div>
                                                            <div class="summary-value">৳ <asp:Label ID="lblPaidSoFar" runat="server" Text="0.00"></asp:Label></div>
                                                        </div>
                                                    </div>
                                                    <div class="col-md-4">
                                                        <div class="summary-box due">
                                                            <div class="summary-label">Due Before This Payment (বকেয়া)</div>
                                                            <div class="summary-value">৳ <asp:Label ID="lblDue" runat="server" Text="0.00"></asp:Label></div>
                                                        </div>
                                                    </div>
                                                </div>
                                            </asp:Panel>

                                            <div class="col-md-3">
                                                <label class="form-label small fw-bold req">Payment Type (পেমেন্টের ধরন)</label>
                                                <asp:DropDownList ID="ddlPaymentType" runat="server" CssClass="form-select form-select-sm js-select2" data-search="false">
                                                    <asp:ListItem Value="" Text="-- Select --"></asp:ListItem>
                                                    <asp:ListItem Value="Consultation Fee" Text="Consultation Fee (পরামর্শ ফি)"></asp:ListItem>
                                                    <asp:ListItem Value="Case Fee" Text="Case Fee (মামলার ফি)"></asp:ListItem>
                                                    <asp:ListItem Value="Court Fee" Text="Court Fee (কোর্ট ফি)"></asp:ListItem>
                                                    <asp:ListItem Value="Advance" Text="Advance (অগ্রিম)"></asp:ListItem>
                                                    <asp:ListItem Value="Other" Text="Other (অন্যান্য)"></asp:ListItem>
                                                </asp:DropDownList>
                                                <asp:RequiredFieldValidator runat="server" ControlToValidate="ddlPaymentType" InitialValue=""
                                                    ErrorMessage="Please select the payment type" CssClass="text-danger small" Display="Dynamic" ValidationGroup="PaymentForm" />
                                            </div>
                                            <div class="col-md-3">
                                                <label class="form-label small fw-bold req">Payment Method (পেমেন্ট মাধ্যম)</label>
                                                <asp:DropDownList ID="ddlPaymentMethod" runat="server" CssClass="form-select form-select-sm js-select2" data-search="false">
                                                    <asp:ListItem Value="Cash" Text="Cash (নগদ)" Selected="True"></asp:ListItem>
                                                    <asp:ListItem Value="Bank Transfer" Text="Bank Transfer (ব্যাংক)"></asp:ListItem>
                                                    <asp:ListItem Value="Cheque" Text="Cheque (চেক)"></asp:ListItem>
                                                    <asp:ListItem Value="bKash" Text="bKash (বিকাশ)"></asp:ListItem>
                                                    <asp:ListItem Value="Nagad" Text="Nagad (নগদ মোবাইল)"></asp:ListItem>
                                                    <asp:ListItem Value="Rocket" Text="Rocket (রকেট)"></asp:ListItem>
                                                </asp:DropDownList>
                                            </div>
                                            <div class="col-md-3">
                                                <label class="form-label small fw-bold req">Amount (টাকা)</label>
                                                <asp:TextBox ID="txtAmount" runat="server" CssClass="form-control form-control-sm text-end" placeholder="0.00"></asp:TextBox>
                                                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtAmount"
                                                    ErrorMessage="Please enter the amount" CssClass="text-danger small" Display="Dynamic" ValidationGroup="PaymentForm" />
                                                <asp:CompareValidator runat="server" ControlToValidate="txtAmount" Operator="GreaterThan" Type="Double" ValueToCompare="0"
                                                    ErrorMessage="Amount must be greater than 0" CssClass="text-danger small" Display="Dynamic" ValidationGroup="PaymentForm" />
                                            </div>
                                            <div class="col-md-3">
                                                <label class="form-label small fw-bold">Trx / Cheque / Ref No (রেফারেন্স নং)</label>
                                                <asp:TextBox ID="txtReferenceNo" runat="server" CssClass="form-control form-control-sm" placeholder="Required if not cash"></asp:TextBox>
                                            </div>
                                            <div class="col-md-3">
                                                <label class="form-label small fw-bold">Received By (গ্রহণকারী)</label>
                                                <asp:TextBox ID="txtReceivedBy" runat="server" CssClass="form-control form-control-sm" placeholder="Receiver name" ReadOnly="True"></asp:TextBox>
                                            </div>
                                            <div class="col-md-9">
                                                <label class="form-label small fw-bold">Remarks (মন্তব্য)</label>
                                                <asp:TextBox ID="txtRemarks" runat="server" CssClass="form-control form-control-sm" TextMode="MultiLine" Rows="2" placeholder="Remarks"></asp:TextBox>
                                            </div>
                                        </div>
                                    </fieldset>

                                    <asp:Label ID="lblMsg" runat="server" CssClass="d-block mb-2 text-center fw-bold" />
                                    <div class="d-flex gap-2 form-footer-actions">
                                        <asp:Button ID="btnSavePayment" runat="server" CssClass="btn btn-success px-4" Text="✅ Save Payment (সংরক্ষণ করুন)" ValidationGroup="PaymentForm" OnClick="btnSavePayment_Click" />
                                        <asp:Button ID="btnCancel" runat="server" CssClass="btn btn-secondary px-4" Text="Cancel (বাতিল)" CausesValidation="False" OnClick="btnCancel_Click" />
                                    </div>

                                </ContentTemplate>
                                <Triggers>
                                    <asp:PostBackTrigger ControlID="btnSavePayment" />
                                    <asp:PostBackTrigger ControlID="btnCancel" />
                                </Triggers>
                            </asp:UpdatePanel>
                        </div>
                    </div>
                </div>
            </asp:Panel>

        </div>

        <script type="text/javascript">
// Select2 init: প্রথম লোডে এবং প্রতিটি UpdatePanel (partial postback) এর পরে আবার চালু হয়
function initSelect2() {
    $('.js-select2').each(function () {
        var $el = $(this);
        if ($el.hasClass('select2-hidden-accessible')) { return; }   // আগে থেকেই init করা থাকলে বাদ

        $el.select2({
            theme: 'bootstrap-5',
            width: '100%',
            selectionCssClass: 'select2--small',
            dropdownCssClass: 'select2--small',
            // data-search="false" হলে সার্চ বক্স লুকানো থাকবে (ছোট লিস্টের জন্য)
            minimumResultsForSearch: ($el.data('search') === false) ? Infinity : 0,
            language: {
                noResults: function () { return 'কিছু পাওয়া যায়নি (No results found)'; },
                searching: function () { return 'খোঁজা হচ্ছে...'; }
            }
        });
    });
}

Sys.Application.add_load(initSelect2);
</script>
    </form>
</body>
</html>
