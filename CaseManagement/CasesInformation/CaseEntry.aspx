<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="CaseEntry.aspx.cs" Inherits="Avocate.CaseManagement.CasesInformation.CaseEntry" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Case Entry</title>

    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet"/>
    <!-- Select2 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/css/select2.min.css" rel="stylesheet"/>
    <!-- Select2 Bootstrap 5 Theme -->
    <link href="https://cdn.jsdelivr.net/npm/select2-bootstrap-5-theme@1.3.0/dist/select2-bootstrap-5-theme.min.css" rel="stylesheet"/>
    <!-- jQuery (Must be loaded before Select2 JS) -->
    <script src="https://cdnjs.cloudflare.com/ajax/libs/jquery/3.6.0/jquery.min.js"></script>
    <!-- Select2 JS -->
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
        fieldset.section-box.client-box {
            background-color: #fbf9f0;
            border: 1px solid #ecdfb0 !important;
        }
        fieldset.section-box.client-box legend {
            background-color: #fbeecb;
            color: #8a6d1f !important;
        }

        /* ================= CLIENT SUMMARY ROW (Step 2 header) ================= */
        .entry-row {
            background: linear-gradient(180deg, #f7fafd 0%, #eef3f9 100%);
            border: 1px solid #dbe6f2;
            border-radius: 10px;
            padding: 16px 14px 12px 14px;
            margin-bottom: 14px;
            box-shadow: 0 1px 3px rgba(31, 78, 120, 0.06);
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
        .optional-tag {
            font-size: 0.7rem;
            font-weight: 500;
            text-transform: none;
            color: #8a97a6;
        }

        /* Select2 - rounded modern textbox look, no arrow */
        .select2-container--bootstrap-5 .select2-selection {
            border-radius: 0.375rem !important;
            min-height: calc(1.5em + 0.5rem + 2px);
            padding: 0.25rem 0.5rem;
            font-size: 0.875rem;
            border: 1px solid #ced4da;
            background-image: none !important;
        }
        .select2-container--bootstrap-5 .select2-selection .select2-selection__arrow {
            display: none !important;
        }
        .select2-container--bootstrap-5 .select2-dropdown {
            border-radius: 0.5rem !important;
            box-shadow: 0 0.5rem 1rem rgba(0, 0, 0, 0.15);
            border: 1px solid #86b7fe;
            padding: 6px;
        }
        .select2-container--bootstrap-5 .select2-search {
            padding: 4px;
        }
        .select2-container--bootstrap-5 .select2-search .select2-search__field {
            width: 85% !important;
            margin: 0 auto !important;
            display: block !important;
            border-radius: 50rem !important;
            padding: 0.25rem 0.75rem !important;
            font-size: 0.8rem !important;
            border: 1px solid #bce8f1 !important;
            background-color: #fdfdfe !important;
            outline: none;
            transition: all 0.2s ease-in-out;
        }
        .select2-container--bootstrap-5 .select2-search .select2-search__field:focus {
            border-color: #1f4e78 !important;
            box-shadow: 0 0 0 0.2rem rgba(31, 78, 120, 0.15) !important;
            background-color: #ffffff !important;
        }

        /* ================= AUTOCOMPLETE SUGGESTION DROPDOWN ================= */
        .ac-wrapper {
            position: relative;
        }
        .ac-suggestion-list {
            list-style: none;
            margin: 0;
            padding: 0;
            position: absolute;
            top: 100%;
            left: 0;
            right: 0;
            z-index: 2000;
            background: #fff;
            border: 1px solid #86b7fe;
            border-radius: 0.375rem;
            box-shadow: 0 0.5rem 1rem rgba(0, 0, 0, 0.15);
            max-height: 220px;
            overflow-y: auto;
            display: none;
        }
        .ac-suggestion-list.show {
            display: block;
        }
        .ac-suggestion-item {
            padding: 6px 12px;
            font-size: 0.85rem;
            cursor: pointer;
            color: #212529;
        }
        .ac-suggestion-item:hover,
        .ac-suggestion-item.active {
            background-color: #1f4e78;
            color: #fff;
        }
        .ac-suggestion-item .ac-sub {
            display: block;
            font-size: 0.72rem;
            color: #8a97a6;
        }
        .ac-suggestion-item:hover .ac-sub,
        .ac-suggestion-item.active .ac-sub {
            color: #dce9f7;
        }
        .ac-suggestion-empty {
            padding: 6px 12px;
            font-size: 0.8rem;
            color: #999;
        }

        /* ================= ACTION BUTTONS FOOTER ================= */
        .form-footer-actions {
            border-top: 1px solid #e9ecef;
            padding-top: 16px;
            margin-top: 8px;
        }

        @media (max-width: 575.98px) {
            .entry-row {
                padding: 12px 8px 8px 8px;
            }
        }

        /* ================= SELECTED CLIENT PILL ================= */
        .client-selected-pill {
            display: none;
            align-items: center;
            gap: 8px;
            background-color: #eaf7ee;
            border: 1px solid #b9e4c4;
            color: #1e7e34;
            border-radius: 20px;
            padding: 4px 12px;
            font-size: 0.78rem;
            font-weight: 600;
            margin-top: 6px;
        }
        .client-selected-pill.show {
            display: inline-flex;
        }
        .client-selected-pill .clear-client {
            cursor: pointer;
            color: #1e7e34;
            font-weight: 700;
        }

        /* ===== Dashboard (TodayOnly) মোডে অপ্রয়োজনীয় অংশ হাইড ===== */
        .today-only .list-toolbar,
        .today-only .flt-hide {
            display: none !important;
        }
    </style>

    <script type="text/javascript">
        $(document).ready(function () {
            initializeSelect2();
            initializeAutocompleteFields();
        });

        function pageLoad(sender, args) {
            initializeSelect2();
            initializeAutocompleteFields();
        }

        function initializeSelect2() {
            $('.searchable-dropdown').each(function () {
                if (!$(this).hasClass("select2-hidden-accessible")) {
                    $(this).select2({
                        theme: "bootstrap-5",
                        placeholder: "Search",
                        allowClear: true,
                        width: '100%'
                    });
                }
            });
        }

        // ===== List Print View: নির্বাচিত তারিখের মামলার তালিকা নতুন ট্যাবে খোলে =====
        function openListPrint() {
            var dt = $('#<%= txtFilterNextDate.ClientID %>').val();
            if (!dt) {
                alert('অনুগ্রহ করে Next Hearing Date নির্বাচন করুন।');
                return false;
            }
            var q = 'date=' + encodeURIComponent(dt)
                  + '&clientName=' + encodeURIComponent($('#<%= txtFilterClientName.ClientID %>').val() || '')
                  + '&caseNo=' + encodeURIComponent($('#<%= txtFilterCaseNo.ClientID %>').val() || '')
                  + '&caseType=' + encodeURIComponent($('#<%= ddlFilterCaseType.ClientID %>').val() || '0')
                  + '&court=' + encodeURIComponent($('#<%= txtFilterCourtName.ClientID %>').val() || '')
                  + '&status=' + encodeURIComponent($('#<%= ddlFilterStatus.ClientID %>').val() || '0');
            window.open('CaseListPrint.aspx?' + q, '_blank');
            return false; // postback বন্ধ
        }

        function onClientSuggestionPicked(item) {
            var $hdn = $('#<%= hdnClientID.ClientID %>');
            var $pill = $('#clientSelectedPill');

            if (item && item.clientId) {
                $hdn.val(item.clientId);
                $pill.addClass('show');
            } else {
                $hdn.val('');
                $pill.removeClass('show');
            }
        }

        function clearSelectedClient() {
    $('#<%= hdnClientID.ClientID %>').val('');
    $('#clientSelectedPill').removeClass('show');
}

function bindAutocomplete(inputId, listId, webMethodName, onPick) {
    var $input = $('#' + inputId);
    var $list = $('#' + listId);

    if ($input.length === 0 || $list.length === 0) return;
    if ($input.data('ac-bound')) return;
    $input.data('ac-bound', true);

    // If this field supports linking to an existing record (e.g. Client),
    // typing manually means the previous selection is no longer valid.
    $input.on('input', function () {
        if (typeof onPick === 'function') { onPick(null); }
    });

    $input.on('keyup', function (e) {
        if ([13, 27, 38, 40].indexOf(e.keyCode) !== -1) return;

        var term = $input.val().trim();
        if (_acDebounceTimer) clearTimeout(_acDebounceTimer);

        if (term.length < 1) {
            $list.removeClass('show').empty();
            return;
        }

        _acDebounceTimer = setTimeout(function () {
            fetchSuggestions(webMethodName, term, $list, $input, onPick);
        }, 250);
    });

    $input.on('keydown', function (e) {
        var $items = $list.find('.ac-suggestion-item');
        if ($items.length === 0) return;

        var $active = $list.find('.ac-suggestion-item.active');
        var idx = $items.index($active);

        if (e.keyCode === 40) {
            e.preventDefault();
            idx = (idx + 1) % $items.length;
            $items.removeClass('active');
            $items.eq(idx).addClass('active');
        } else if (e.keyCode === 38) {
            e.preventDefault();
            idx = (idx <= 0) ? $items.length - 1 : idx - 1;
            $items.removeClass('active');
            $items.eq(idx).addClass('active');
        } else if (e.keyCode === 13) {
            if ($active.length) {
                e.preventDefault();
                $active.trigger('mousedown');
            }
        } else if (e.keyCode === 27) {
            $list.removeClass('show').empty();
        }
    });

    $(document).on('click', function (e) {
        if (!$(e.target).closest($input.parent()).length) {
            $list.removeClass('show').empty();
        }
    });

    $input.on('blur', function () {
        setTimeout(function () { $list.removeClass('show').empty(); }, 150);
    });
}

function fetchSuggestions(webMethodName, term, $list, $input, onPick) {
    $.ajax({
        type: "POST",
        url: "CaseEntry.aspx/" + webMethodName,
        data: JSON.stringify({ prefixText: term }),
        contentType: "application/json; charset=utf-8",
        dataType: "json",
        success: function (response) {
            renderSuggestions(response.d, $list, $input, onPick);
        },
        error: function () {
            $list.removeClass('show').empty();
        }
    });
}

function renderSuggestions(items, $list, $input, onPick) {
    $list.empty();

    if (!items || items.length === 0) {
        $list.removeClass('show');
        return;
    }

    items.forEach(function (raw) {
        var isObject = typeof raw === 'object' && raw !== null;
        var label = isObject ? raw.label : raw;

        var $li = $('<li>').addClass('ac-suggestion-item');
        $li.append($('<span>').text(label));
        if (isObject && raw.subLabel) {
            $li.append($('<span>').addClass('ac-sub').text(raw.subLabel));
        }

        $li.on('mousedown', function (e) {
            e.preventDefault();
            $input.val(label);
            $list.removeClass('show').empty();
            if (typeof onPick === 'function') {
                onPick(isObject ? raw : null);
            }
        });
        $list.append($li);
    });

    $list.addClass('show');
}
</script>

</head>
<body>
    <form id="form1" runat="server" enctype="multipart/form-data">
        <asp:ScriptManager ID="ScriptManager1" runat="server" EnablePageMethods="true"></asp:ScriptManager>

        <asp:HiddenField ID="hdnClientID" runat="server" />

        <div class="page-wrapper my-4">

            <asp:Panel ID="pnlList" runat="server">
                <!-- ================= 1. LIST PANEL ================= -->
                <div>
                    <div class="list-toolbar">
                        <div class="list-title">Case Entry List (মামলা এন্ট্রি তালিকা)</div>
                        <asp:Button ID="BtnAddNew" runat="server" Text="+ Add New Case (নতুন মামলা)" CssClass="btn btn-success btn-sm" OnClick="BtnAddNew_Click" />
                    </div>

                    <fieldset class="section-box">
                        <div class="row g-3 align-items-end">
                            <!-- Client Name (search by client — a client can have multiple cases) -->
                            <div class="col-md-2 flt-hide">
                                <label class="form-label fw-bold">Client Name (ক্লায়েন্ট নাম)</label>
                                <div class="ac-wrapper">
                                    <asp:TextBox ID="txtFilterClientName" runat="server" CssClass="form-control form-control-sm"
                                        placeholder="Search client..." autocomplete="off"></asp:TextBox>
                                    <ul id="lstFilterClientSuggest" runat="server" class="ac-suggestion-list"></ul>
                                </div>
                            </div>

                            <!-- Case No -->
                            <div class="col-md-2 flt-hide">
                                <label class="form-label fw-bold">Case No (মামলা নং)</label>
                                <asp:TextBox ID="txtFilterCaseNo" runat="server" CssClass="form-control form-control-sm" Text=""></asp:TextBox>
                            </div>

                            <!-- Case Type -->
                            <div class="col-md-2 flt-hide">
                                <label class="form-label fw-bold">Case Type (মামলার ধরন)</label>
                                <asp:DropDownList ID="ddlFilterCaseType" runat="server" CssClass="form-select form-select-sm searchable-dropdown">
                                    <asp:ListItem Text="--All Type--" Value="0" />
                                </asp:DropDownList>
                            </div>

                            <!-- Court Name -->
                            <div class="col-md-2 flt-hide">
                                <label class="form-label fw-bold">Court Name (আদালতের নাম)</label>
                                <asp:TextBox ID="txtFilterCourtName" runat="server" CssClass="form-control form-control-sm" Text=""></asp:TextBox>
                            </div>

                            <!-- Case Status -->
                            <div class="col-md-2 flt-hide">
                                <label class="form-label fw-bold">Case Status (মামলার অবস্থা)</label>
                                <asp:DropDownList ID="ddlFilterStatus" runat="server" CssClass="form-select form-select-sm searchable-dropdown">
                                    <asp:ListItem Text="--All Status--" Value="0" />
                                    <asp:ListItem Text="Active" Value="Active" />
                                    <asp:ListItem Text="Stayed" Value="Stayed" />
                                    <asp:ListItem Text="Disposed" Value="Disposed" />
                                    <asp:ListItem Text="Withdrawn" Value="Withdrawn" />
                                    <asp:ListItem Text="Appealed" Value="Appealed" />
                                </asp:DropDownList>
                            </div>

                            <!-- Next Hearing Date -->
                            <div class="col-md-2">
                                <label class="form-label fw-bold">Next Hearing Date (পরবর্তী শুনানির তারিখ)</label>
                                <asp:TextBox ID="txtFilterNextDate" runat="server" CssClass="form-control form-control-sm" TextMode="Date"></asp:TextBox>
                            </div>

                            <!-- Show + List Print Buttons -->
                            <div class="col-md-3 d-flex gap-2">
                                <asp:Button ID="btnShow" runat="server" Text="Show (দেখান)" CssClass="btn btn-primary btn-sm w-50" OnClick="btnShow_Click" />
                                <asp:Button ID="btnListPrint" runat="server" Text="🖨 List Print View" CssClass="btn btn-dark btn-sm w-50"
                                    UseSubmitBehavior="false" CausesValidation="false" OnClientClick="return openListPrint();" />
                            </div>
                        </div>
                    </fieldset>

                    <asp:GridView ID="gvCaseList" runat="server" AutoGenerateColumns="False" CssClass="grid" ShowHeaderWhenEmpty="True" OnRowCommand="gvCaseList_RowCommand">
                        <EmptyDataTemplate>
                            <div style="color: #777; padding: 12px; font-size: 12px; text-align: center;">
                                No records found in list
                            </div>
                        </EmptyDataTemplate>
                        <Columns>
                            <asp:TemplateField HeaderText="SL (ক্রম)">
                                <ItemTemplate>
                                    <%# Container.DataItemIndex + 1 %>
                                </ItemTemplate>
                                <ItemStyle Width="4%" />
                            </asp:TemplateField>

                            <asp:BoundField DataField="ClientName" HeaderText="Name (নাম)" ItemStyle-Width="9%" />
                            <asp:BoundField DataField="CaseNo" HeaderText="Case No (মামলা নং)" ItemStyle-Width="9%" />
                            <asp:BoundField DataField="CaseYear" HeaderText="Year (সাল)" ItemStyle-Width="9%" />
                            <asp:BoundField DataField="CaseType" HeaderText="Case Type (মামলার ধরন)" ItemStyle-Width="8%" />
                            <asp:BoundField DataField="CourtName" HeaderText="Court Name (আদালতের নাম)" ItemStyle-Width="15%" />
                            <asp:BoundField DataField="District" HeaderText="District (জেলা)" ItemStyle-Width="10%" />
                            <asp:BoundField DataField="NextHearingDate" HeaderText="Next Hearing (পরবর্তী শুনানি)" DataFormatString="{0:dd-MM-yyyy}" HtmlEncode="false" ItemStyle-Width="9%" />
                            <%--<asp:BoundField DataField="Status" HeaderText="Status (অবস্থা)" ItemStyle-Width="7%" />--%>

                            <asp:TemplateField HeaderText="Action (কার্যক্রম)" ItemStyle-Width="26%">
                                <ItemTemplate>
                                    <div style="display: flex; gap: 5px; align-items: center;">
                                        <asp:LinkButton ID="lnkEdit" runat="server" Text="Edit (এডিট)" CommandName="EditRow" CommandArgument='<%# Eval("CaseID") %>'
                                            Style="background-color: #e3f2fd; color: #1976d2; padding: 4px 10px; border-radius: 4px; font-size: 12px; font-weight: 600; text-decoration: none; border: 1px solid #90caf9;" />

                                        <asp:LinkButton ID="lnkDelete" runat="server" Visible="false" Text="Delete (মুছুন)" CommandName="DeleteRow" CommandArgument='<%# Eval("CaseID") %>'
                                            Style="background-color: #ffebee; color: #c62828; padding: 4px 10px; border-radius: 4px; font-size: 12px; font-weight: 600; text-decoration: none; border: 1px solid #ef9a9a;"
                                            OnClientClick="return confirm('Are you sure you want to delete this item?');" />

                                        <asp:LinkButton ID="lnkPrintView" runat="server" Text="Case Report (মামলার রিপোর্ট)" CommandName="ReportView" CommandArgument='<%# Eval("CaseID") %>'
                                            Style="background-color: #e8f5e9; color: #2e7d32; padding: 4px 10px; border-radius: 4px; font-size: 12px; font-weight: 600; text-decoration: none; border: 1px solid #a5d6a7;" />
                                    </div>
                                </ItemTemplate>
                                <ItemStyle Width="180px" />
                            </asp:TemplateField>
                        </Columns>
                    </asp:GridView>
                </div>
            </asp:Panel>

            <!-- ================= 3. CASE ENTRY FORM PANEL (STEP 2) ================= -->
            <asp:Panel ID="pnlDetails" runat="server" Visible="false">
                <div>
                    <div class="card shadow-sm">
                        <div class="card-header card-header-custom text-center py-2 d-flex justify-content-between align-items-center">
                            <span>Step 2: Case Entry Form (ধাপ ২: মামলা এন্ট্রি ফরম) — Advocate Chamber ERP</span>
                            <asp:Button ID="Button2" runat="server" class="btn btn-light btn-sm text-dark fw-bold" Text="← Back to List (তালিকায় ফিরুন)" CausesValidation="False" OnClick="Button2_Click" />
                        </div>
                        <div class="card-body p-3">
                            <div class="entry-row d-flex justify-content-between align-items-center flex-wrap gap-2 mb-3">
                                <div>
                                    <span class="optional-tag d-block">CLIENT (ক্লায়েন্ট)</span>
                                    <span class="fw-bold" style="color:#1f4e78; font-size:1rem;">
                                        <asp:Label ID="lblSelectedClientName" runat="server" Text="—"></asp:Label>
                                    </span>
                                    <span class="text-muted ms-2">
                                        <asp:Label ID="lblSelectedClientPhone" runat="server" Text=""></asp:Label>
                                    </span>
                                </div>
                                <%--<asp:LinkButton ID="lnkChangeClient" runat="server" CssClass="btn btn-outline-secondary btn-sm"
                                    Text="⇆ Change Client (ক্লায়েন্ট পরিবর্তন)" CausesValidation="False" OnClick="lnkChangeClient_Click" />--%>
                            </div>

                            <asp:UpdatePanel ID="updFormContent" runat="server">
                                <ContentTemplate>

                                    <asp:HiddenField ID="hdnCaseID" runat="server" />
                                    <asp:HiddenField ID="hdnSelectedPartyIndex" runat="server" />

                                    <!-- ============ SECTION 1: CASE & COURT INFORMATION ============ -->
                                    <fieldset class="section-box">
                                        <legend>1. Case &amp; Court Information (মামলা ও আদালত তথ্য)</legend>
                                        <div class="row g-3">
                                            <div class="col-md-3">
                                                <label class="form-label small fw-bold req">Case No (মামলা নং)</label>
                                                <asp:TextBox ID="txtCaseNo" runat="server" CssClass="form-control form-control-sm" placeholder="e.g. 125"></asp:TextBox>
                                                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtCaseNo"
                                                    ErrorMessage="Please enter the case number" CssClass="text-danger small" Display="Dynamic" />
                                            </div>
                                            <div class="col-md-3">
                                                <label class="form-label small fw-bold req">Year (সাল)</label>
                                                <asp:TextBox ID="txtCaseYear" runat="server" CssClass="form-control form-control-sm" TextMode="Number" placeholder="2026"></asp:TextBox>
                                            </div>

                                            <div class="col-md-3">
                                                <label class="form-label small fw-bold">Filing Date (দাখিলের তারিখ)</label>
                                                <asp:TextBox ID="txtFilingDate" runat="server" CssClass="form-control form-control-sm" TextMode="Date"></asp:TextBox>
                                            </div>

                                            <div class="col-md-3">
                                                <label class="form-label small fw-bold req">Case Type (মামলার ধরন)</label>
                                                <asp:DropDownList ID="ddlCaseType" runat="server" CssClass="form-select form-select-sm searchable-dropdown">
                                                    <asp:ListItem Text="--Select--" Value="0" />
                                                    <asp:ListItem Text="Civil" Value="Civil" />
                                                    <asp:ListItem Text="Criminal" Value="Criminal" />
                                                    <asp:ListItem Text="Writ Petition" Value="Writ" />
                                                    <asp:ListItem Text="Family" Value="Family" />
                                                    <asp:ListItem Text="Company/Commercial" Value="Company" />
                                                    <asp:ListItem Text="Cheque Dishonour" Value="Cheque" />
                                                </asp:DropDownList>
                                            </div>
                                            <div class="col-md-3">
                                                <label class="form-label small fw-bold">Section (ধারা)</label>
                                                <asp:TextBox ID="txtSection" runat="server" CssClass="form-control form-control-sm"
                                                    placeholder="e.g. Section 138 NI Act / Order 7 Rule 1 CPC"></asp:TextBox>
                                            </div>
                                            <div class="col-md-3">
                                                <label class="form-label small fw-bold">Priority (অগ্রাধিকার)</label>
                                                <asp:DropDownList ID="ddlPriority" runat="server" CssClass="form-select form-select-sm searchable-dropdown">
                                                    <asp:ListItem Text="Normal" Value="Normal" />
                                                    <asp:ListItem Text="High" Value="High" />
                                                    <asp:ListItem Text="Urgent" Value="Urgent" />
                                                </asp:DropDownList>
                                            </div>

                                            <div class="col-md-3">
                                                <label class="form-label small fw-bold req">Court Name (আদালতের নাম)</label>
                                                <div class="ac-wrapper">
                                                    <asp:TextBox ID="txtCourtName" runat="server" CssClass="form-control form-control-sm"
                                                        placeholder="e.g. Joint District Judge, 1st Court" autocomplete="off"></asp:TextBox>
                                                    <ul id="lstCourtSuggest" runat="server" class="ac-suggestion-list"></ul>
                                                </div>
                                            </div>
                                            <div class="col-md-3">
                                                <label class="form-label small fw-bold">District (জেলা)</label>
                                                <asp:TextBox ID="txtDistrict" runat="server" CssClass="form-control form-control-sm" placeholder="Dhaka"></asp:TextBox>
                                            </div>
                                            <div class="col-md-3">
                                                <label class="form-label small fw-bold">Court Type (আদালতের ধরন)</label>
                                                <asp:DropDownList ID="ddlCourtType" runat="server" CssClass="form-select form-select-sm searchable-dropdown">
                                                    <asp:ListItem Text="--Select--" Value="0" />
                                                    <asp:ListItem Text="District Judge" Value="DJ" />
                                                    <asp:ListItem Text="Joint District Judge" Value="JointDJ" />
                                                    <asp:ListItem Text="Senior Assistant Judge" Value="SAJ" />
                                                    <asp:ListItem Text="Magistrate" Value="Magistrate" />
                                                    <asp:ListItem Text="Tribunal" Value="Tribunal" />
                                                    <asp:ListItem Text="High Court" Value="HighCourt" />
                                                    <asp:ListItem Text="Appellate Division" Value="Appellate" />
                                                </asp:DropDownList>
                                            </div>
                                            <div class="col-md-3">
                                                <label class="form-label small fw-bold">Subject Matter (বিষয়বস্তু)</label>
                                                <asp:TextBox ID="txtSubject" runat="server" CssClass="form-control form-control-sm" placeholder="e.g. Land dispute, Money recovery"></asp:TextBox>
                                            </div>

                                            <div class="col-md-3">
                                                <label class="form-label small fw-bold">Claim Amount (দাবির পরিমাণ)</label>
                                                <asp:TextBox ID="txtClaimAmount" runat="server" CssClass="form-control form-control-sm" TextMode="Number" placeholder="Amount"></asp:TextBox>
                                            </div>

                                            <div class="col-md-3">
                                                <label class="form-label small fw-bold">Next Hearing (পরবর্তী শুনানি)</label>
                                                <asp:TextBox ID="txtNextHearingDate" runat="server" CssClass="form-control form-control-sm" TextMode="date" placeholder="Amount"></asp:TextBox>
                                            </div>
                                        </div>
                                    </fieldset>
                                </ContentTemplate>
                            </asp:UpdatePanel>

                            <!-- Bottom Action Buttons -->
                            <asp:Label ID="lblMsg" runat="server" CssClass="d-block mb-2 text-center fw-bold" />
                            <div class="d-flex gap-2 form-footer-actions">
                                <asp:Button ID="btnSave" runat="server" CssClass="btn btn-success px-4" Text="✅ Save &amp; Submit Case (সংরক্ষণ ও জমা দিন)" OnClick="btnSave_Click" />
                                <asp:Button ID="btnCancel" runat="server" CssClass="btn btn-secondary px-4" Text="Cancel (বাতিল)" CausesValidation="False" OnClick="btnCancel_Click" />
                            </div>

                        </div>
                    </div>
                </div>
            </asp:Panel>
        </div>
    </form>
</body>
</html>
