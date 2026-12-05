<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="ExpenseForm.aspx.cs" Inherits="Avocate.CaseManagement.CasesInformation.ExpenseForm" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Expense</title>
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet" />
    <!-- jQuery -->
    <script src="https://cdnjs.cloudflare.com/ajax/libs/jquery/3.6.0/jquery.min.js"></script>
    <!-- Select2 (searchable dropdown) + Bootstrap 5 theme -->
    <link href="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/css/select2.min.css" rel="stylesheet" />
    <link href="https://cdn.jsdelivr.net/npm/select2-bootstrap-5-theme@1.3.0/dist/select2-bootstrap-5-theme.min.css" rel="stylesheet" />
    <script src="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/js/select2.min.js"></script>

    <style>
        body { background-color: #f4f6f9; font-size: 14px; }
        .page-wrapper { width: 100%; max-width: 100%; padding-left: 24px; padding-right: 24px; box-sizing: border-box; }
        @media (max-width: 575.98px) { .page-wrapper { padding-left: 10px; padding-right: 10px; } }

        .card-header-custom { background: linear-gradient(135deg, #1f4e78 0%, #2c6ca3 100%); color: #fff; font-weight: bold; letter-spacing: 0.3px; }
        .card { border: none; border-radius: 10px; overflow: hidden; }
        .card-body { background-color: #ffffff; }

        .grid { width: 100%; background: white; border: 1px solid #dee2e6; border-radius: 6px; overflow: hidden; }
        .grid th { background-color: #1f4e78; color: white; padding: 10px; }
        .grid td { padding: 8px; border-bottom: 1px solid #eef0f2; vertical-align: middle; }
        .grid td.amount-cell { text-align: right; font-weight: 600; color: #c62828; }

        .list-toolbar { display: flex; justify-content: space-between; align-items: center; margin-bottom: 18px; }
        .list-title { font-size: 1.3rem; font-weight: 700; color: #1f4e78; }

        fieldset.section-box { background-color: #fbfcfe; border: 1px solid #e1e6ec !important; border-radius: 10px !important; padding: 18px 20px !important; margin-bottom: 22px !important; box-shadow: 0 1px 3px rgba(0, 0, 0, 0.04); }
        fieldset.section-box legend { background-color: #eaf2fa; padding: 4px 14px !important; border-radius: 20px; color: #1f4e78 !important; font-size: 0.95rem !important; }
        /* Expense section = red/orange tone (Payment Receive = green) */
        fieldset.section-box.expense-box { background-color: #fffaf6; border: 1px solid #ffccbc !important; }
        fieldset.section-box.expense-box legend { background-color: #ffe0b2; color: #bf360c !important; }

        .form-label.small.fw-bold { font-size: 0.78rem; text-transform: uppercase; letter-spacing: 0.3px; color: #495057; }
        .req::after { content: " *"; color: #dc3545; }
        .form-footer-actions { border-top: 1px solid #e9ecef; padding-top: 16px; margin-top: 8px; }

        /* ===== TYPE SELECTOR (General / Salary / Daily) ===== */
        .mode-box { background: #fff; border: 1px dashed #ff8a65; border-radius: 8px; padding: 8px 14px; }
        .mode-box table { margin: 0; }
        .mode-box td { padding-right: 24px; }
        .mode-box label { margin-left: 4px; cursor: pointer; }

        /* ===== SALARY SUMMARY BOXES ===== */
        .summary-box { border: 1px solid #e1e6ec; border-radius: 8px; padding: 8px 14px; background: #fff; }
        .summary-box .summary-label { font-size: 0.75rem; color: #6c757d; }
        .summary-box .summary-value { font-size: 1.1rem; font-weight: 700; }
        .summary-box.fee .summary-value { color: #1f4e78; }
        .summary-box.paid .summary-value { color: #2e7d32; }
        .summary-box.due .summary-value { color: #c62828; }

        .select2-container { width: 100% !important; }
        .select2-container--bootstrap-5 .select2-selection { font-size: 0.875rem; }
        .select2-container--bootstrap-5 .select2-dropdown { font-size: 0.875rem; }
        .select2-container--bootstrap-5 .select2-search--dropdown .select2-search__field { font-size: 0.875rem; }

        .list-total { text-align: right; margin-top: 10px; font-size: 1rem; font-weight: 700; color: #c62828; }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <asp:ScriptManager ID="ScriptManager1" runat="server" EnablePageMethods="true"></asp:ScriptManager>

        <div class="page-wrapper my-4">

            <!-- ================= 1. EXPENSE LIST PANEL ================= -->
            <asp:Panel ID="pnlList" runat="server">
                <div>
                    <div class="list-toolbar">
                        <div class="list-title">Expense List (খরচের তালিকা)</div>
                        <div class="d-flex gap-2">
                            <asp:Button ID="btnExpenseReport" runat="server" Text="🖨 Report / Print (রিপোর্ট)" CssClass="btn btn-outline-primary btn-sm" CausesValidation="False" UseSubmitBehavior="False" OnClientClick="window.open('ExpenseReport.aspx', '_blank'); return false;" />
                            <asp:Button ID="btnAddNewExpense" runat="server" Text="+ New Expense (নতুন খরচ)" CssClass="btn btn-danger btn-sm" OnClick="btnAddNewExpense_Click" />
                        </div>
                    </div>

                    <asp:Label ID="lblListMsg" runat="server" CssClass="d-block mb-2 text-center fw-bold" />

                    <fieldset class="section-box">
                        <div class="row g-3 align-items-end">
                            <div class="col-md-2">
                                <label class="form-label fw-bold">Type (ধরন)</label>
                                <asp:DropDownList ID="ddlFilterType" runat="server" CssClass="form-select form-select-sm">
                                    <asp:ListItem Value="" Text="All (সব)" Selected="True"></asp:ListItem>
                                    <asp:ListItem Value="General" Text="General (সাধারণ খরচ)"></asp:ListItem>
                                    <asp:ListItem Value="Salary" Text="Monthly Salary (মাসিক বেতন)"></asp:ListItem>
                                    <asp:ListItem Value="Daily" Text="Daily Payment (দৈনিক পেমেন্ট)"></asp:ListItem>
                                </asp:DropDownList>
                            </div>
                            <div class="col-md-3">
                                <label class="form-label fw-bold">Employee / Paid To (নাম)</label>
                                <asp:TextBox ID="txtFilterName" runat="server" CssClass="form-control form-control-sm" placeholder="Search by name..."></asp:TextBox>
                            </div>
                            <div class="col-md-2">
                                <label class="form-label fw-bold">Voucher No (ভাউচার নং)</label>
                                <asp:TextBox ID="txtFilterVoucherNo" runat="server" CssClass="form-control form-control-sm" placeholder="EX-00001"></asp:TextBox>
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

                    <asp:GridView ID="gvExpenseList" runat="server" AutoGenerateColumns="False" CssClass="grid" ShowHeaderWhenEmpty="True"
                        DataKeyNames="ExpenseID" OnRowCommand="gvExpenseList_RowCommand" OnRowDataBound="gvExpenseList_RowDataBound">
                        <EmptyDataTemplate>
                            <div style="color: #777; padding: 12px; font-size: 12px; text-align: center;">
                                No expense found in list (কোনো খরচ পাওয়া যায়নি)
                            </div>
                        </EmptyDataTemplate>
                        <Columns>
                            <asp:TemplateField HeaderText="SL (ক্রম)">
                                <ItemTemplate><%# Container.DataItemIndex + 1 %></ItemTemplate>
                                <ItemStyle Width="4%" />
                            </asp:TemplateField>

                            <asp:BoundField DataField="VoucherNo" HeaderText="Voucher (ভাউচার)" ItemStyle-Width="8%" />
                            <asp:BoundField DataField="ExpenseDate" HeaderText="Date (তারিখ)" DataFormatString="{0:dd-MMM-yyyy}" ItemStyle-Width="8%" />
                            <asp:BoundField DataField="TypeLabel" HeaderText="Type (ধরন)" ItemStyle-Width="13%" />
                            <asp:BoundField DataField="Category" HeaderText="Category (খাত)" ItemStyle-Width="11%" />
                            <asp:BoundField DataField="PayeeName" HeaderText="Employee / Paid To (নাম)" ItemStyle-Width="14%" />
                            <asp:BoundField DataField="Mobile" HeaderText="Mobile (মোবাইল)" ItemStyle-Width="8%" />
                            <asp:BoundField DataField="SalaryMonth" HeaderText="Salary Month (বেতনের মাস)" DataFormatString="{0:MMM-yyyy}" ItemStyle-Width="8%" />
                            <asp:BoundField DataField="PaymentMethod" HeaderText="Method (মাধ্যম)" ItemStyle-Width="7%" />
                            <asp:BoundField DataField="Amount" HeaderText="Amount (টাকা)" DataFormatString="{0:N2}" ItemStyle-CssClass="amount-cell" ItemStyle-Width="8%" />

<%--                            <asp:TemplateField HeaderText="Action (কার্যক্রম)">
                                <ItemTemplate>
                                    <div style="display: flex; gap: 5px; align-items: center; flex-wrap: wrap;">
                                        <asp:LinkButton ID="lnkEditExpense" runat="server" Text="Edit (এডিট)" CommandName="EditExpense" CommandArgument='<%# Eval("ExpenseID") %>'
                                            Style="background-color: #e3f2fd; color: #1976d2; padding: 4px 10px; border-radius: 4px; font-size: 12px; font-weight: 600; text-decoration: none; border: 1px solid #90caf9;" />

                                        <asp:LinkButton ID="lnkDeleteExpense" runat="server" Visible="false" Text="Delete (মুছুন)" CommandName="DeleteExpense" CommandArgument='<%# Eval("ExpenseID") %>'
                                            Style="background-color: #ffebee; color: #c62828; padding: 4px 10px; border-radius: 4px; font-size: 12px; font-weight: 600; text-decoration: none; border: 1px solid #ef9a9a;"
                                            OnClientClick="return confirm('Are you sure you want to delete this expense?');" />
                                    </div>
                                </ItemTemplate>
                                <ItemStyle Width="11%" />
                            </asp:TemplateField>--%>
                        </Columns>
                    </asp:GridView>

                    <div class="list-total">
                        Total Expense (মোট খরচ): ৳ <asp:Label ID="lblTotalAmount" runat="server" Text="0.00"></asp:Label>
                    </div>
                </div>
            </asp:Panel>

            <!-- ================= 2. EXPENSE FORM PANEL (ADD / EDIT) ================= -->
            <asp:Panel ID="pnlDetails" runat="server" Visible="false">
                <div>
                    <div class="card shadow-sm">
                        <div class="card-header card-header-custom text-center py-2 d-flex justify-content-between align-items-center">
                            <span>Expense Form (খরচ ফরম)</span>
                            <asp:Button ID="btnBackToList" runat="server" class="btn btn-light btn-sm text-dark fw-bold" Text="← Back to List (তালিকায় ফিরুন)" CausesValidation="False" OnClick="btnBackToList_Click" />
                        </div>
                        <div class="card-body p-4">

                            <asp:UpdatePanel ID="updExpenseForm" runat="server">
                                <ContentTemplate>

                                    <asp:HiddenField ID="hdnExpenseID" runat="server" />

                                    <fieldset class="section-box expense-box">
                                        <legend>Expense Information (খরচের তথ্য)</legend>
                                        <div class="row g-3">

                                            <!-- Type selector: সাধারণ খরচ / মাসিক বেতন / দৈনিক পেমেন্ট -->
                                            <div class="col-12">
                                                <div class="mode-box">
                                                    <asp:RadioButtonList ID="rblType" runat="server" RepeatDirection="Horizontal"
                                                        RepeatLayout="Table" CssClass="small fw-bold"
                                                        AutoPostBack="true" OnSelectedIndexChanged="rblType_SelectedIndexChanged">
                                                        <asp:ListItem Value="General" Text="সাধারণ খরচ (General Expense)" Selected="True"></asp:ListItem>
                                                        <asp:ListItem Value="Salary" Text="মাসিক বেতন (Monthly Salary)"></asp:ListItem>
                                                        <asp:ListItem Value="Daily" Text="দৈনিক পেমেন্ট (Daily Payment)"></asp:ListItem>
                                                    </asp:RadioButtonList>
                                                </div>
                                            </div>

                                            <div class="col-md-2">
                                                <label class="form-label small fw-bold">Voucher No (ভাউচার নং)</label>
                                                <asp:TextBox ID="txtVoucherNo" runat="server" ReadOnly="true" CssClass="form-control form-control-sm" Text="Auto (স্বয়ংক্রিয়)"></asp:TextBox>
                                            </div>

                                            <div class="col-md-2">
                                                <label class="form-label small fw-bold req">Date (তারিখ)</label>
                                                <asp:TextBox ID="txtExpenseDate" runat="server" TextMode="Date" CssClass="form-control form-control-sm"></asp:TextBox>
                                                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtExpenseDate"
                                                    ErrorMessage="Please select the date" CssClass="text-danger small" Display="Dynamic" ValidationGroup="ExpenseForm" />
                                            </div>

                                            <!-- Employee (শুধু Salary / Daily) -->
                                            <asp:Panel ID="pnlEmployee" runat="server" Visible="false" CssClass="col-md-5">
                                                <label class="form-label small fw-bold req">Employee (কর্মচারী)</label>
                                                <asp:DropDownList ID="ddlEmployee" runat="server" CssClass="form-select form-select-sm js-select2"
                                                    AutoPostBack="true" OnSelectedIndexChanged="ddlEmployee_SelectedIndexChanged"></asp:DropDownList>
                                                <asp:RequiredFieldValidator runat="server" ControlToValidate="ddlEmployee" InitialValue=""
                                                    ErrorMessage="Please select an employee" CssClass="text-danger small" Display="Dynamic" ValidationGroup="ExpenseForm" />
                                            </asp:Panel>

                                            <!-- Salary month (শুধু Salary) -->
                                            <asp:Panel ID="pnlSalaryMonth" runat="server" Visible="false" CssClass="col-md-3">
                                                <label class="form-label small fw-bold req">Salary Month (বেতনের মাস)</label>
                                                <asp:TextBox ID="txtSalaryMonth" runat="server" TextMode="Month" CssClass="form-control form-control-sm"
                                                    AutoPostBack="true" OnTextChanged="txtSalaryMonth_TextChanged"></asp:TextBox>
                                                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtSalaryMonth"
                                                    ErrorMessage="Please select the salary month" CssClass="text-danger small" Display="Dynamic" ValidationGroup="ExpenseForm" />
                                            </asp:Panel>

                                            <!-- Paid To (শুধু General) -->
                                            <asp:Panel ID="pnlPaidTo" runat="server" CssClass="col-md-4">
                                                <label class="form-label small fw-bold">Paid To (কাকে / কোথায় দেওয়া হলো)</label>
                                                <asp:TextBox ID="txtPaidTo" runat="server" CssClass="form-control form-control-sm" placeholder="Shop / person / office name"></asp:TextBox>
                                            </asp:Panel>

                                            <!-- Salary summary -->
                                            <asp:Panel ID="pnlSummary" runat="server" Visible="false" CssClass="col-12">
                                                <div class="row g-3">
                                                    <div class="col-md-4">
                                                        <div class="summary-box fee">
                                                            <div class="summary-label">Monthly Salary (মাসিক বেতন)</div>
                                                            <div class="summary-value">৳ <asp:Label ID="lblSalary" runat="server" Text="0.00"></asp:Label></div>
                                                        </div>
                                                    </div>
                                                    <div class="col-md-4">
                                                        <div class="summary-box paid">
                                                            <div class="summary-label">Already Paid This Month (এ মাসে আগে দেওয়া)</div>
                                                            <div class="summary-value">৳ <asp:Label ID="lblPaidSoFar" runat="server" Text="0.00"></asp:Label></div>
                                                        </div>
                                                    </div>
                                                    <div class="col-md-4">
                                                        <div class="summary-box due">
                                                            <div class="summary-label">Remaining Before This Payment (বাকি)</div>
                                                            <div class="summary-value">৳ <asp:Label ID="lblRemaining" runat="server" Text="0.00"></asp:Label></div>
                                                        </div>
                                                    </div>
                                                </div>
                                            </asp:Panel>

                                            <!-- Category (Salary তে লুকানো — স্বয়ংক্রিয় "Monthly Salary") -->
                                            <asp:Panel ID="pnlCategory" runat="server" CssClass="col-md-3">
                                                <label class="form-label small fw-bold req">Category (খাত)</label>
                                                <asp:DropDownList ID="ddlCategory" runat="server" CssClass="form-select form-select-sm js-select2"></asp:DropDownList>
                                                <asp:RequiredFieldValidator runat="server" ControlToValidate="ddlCategory" InitialValue=""
                                                    ErrorMessage="Please select a category" CssClass="text-danger small" Display="Dynamic" ValidationGroup="ExpenseForm" />
                                            </asp:Panel>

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
                                                    ErrorMessage="Please enter the amount" CssClass="text-danger small" Display="Dynamic" ValidationGroup="ExpenseForm" />
                                                <asp:CompareValidator runat="server" ControlToValidate="txtAmount" Operator="GreaterThan" Type="Double" ValueToCompare="0"
                                                    ErrorMessage="Amount must be greater than 0" CssClass="text-danger small" Display="Dynamic" ValidationGroup="ExpenseForm" />
                                            </div>
                                            <div class="col-md-3">
                                                <label class="form-label small fw-bold">Trx / Cheque / Ref No (রেফারেন্স নং)</label>
                                                <asp:TextBox ID="txtReferenceNo" runat="server" CssClass="form-control form-control-sm" placeholder="Required if not cash"></asp:TextBox>
                                            </div>
                                            <div class="col-md-3">
                                                <label class="form-label small fw-bold">Paid By (পরিশোধকারী)</label>
                                                <asp:TextBox ID="txtPaidBy" runat="server" CssClass="form-control form-control-sm" ReadOnly="True"></asp:TextBox>
                                            </div>
                                            <div class="col-md-9">
                                                <label class="form-label small fw-bold">Remarks (মন্তব্য)</label>
                                                <asp:TextBox ID="txtRemarks" runat="server" CssClass="form-control form-control-sm" TextMode="MultiLine" Rows="2" placeholder="Remarks"></asp:TextBox>
                                            </div>
                                        </div>
                                    </fieldset>

                                    <asp:Label ID="lblMsg" runat="server" CssClass="d-block mb-2 text-center fw-bold" />
                                    <div class="d-flex gap-2 form-footer-actions">
                                        <asp:Button ID="btnSaveExpense" runat="server" CssClass="btn btn-danger px-4" Text="✅ Save Expense (সংরক্ষণ করুন)" ValidationGroup="ExpenseForm" OnClick="btnSaveExpense_Click" />
                                        <asp:Button ID="btnCancel" runat="server" CssClass="btn btn-secondary px-4" Text="Cancel (বাতিল)" CausesValidation="False" OnClick="btnCancel_Click" />
                                    </div>

                                </ContentTemplate>
                                <Triggers>
                                    <asp:PostBackTrigger ControlID="btnSaveExpense" />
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
        if ($el.hasClass('select2-hidden-accessible')) { return; }

        $el.select2({
            theme: 'bootstrap-5',
            width: '100%',
            selectionCssClass: 'select2--small',
            dropdownCssClass: 'select2--small',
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
