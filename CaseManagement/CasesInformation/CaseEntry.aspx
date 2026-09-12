<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="CaseEntry.aspx.cs" Inherits="Avocate.CaseManagement.CasesInformation.CaseEntry" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Case Entry</title>

    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet" />
    <!-- Select2 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/css/select2.min.css" rel="stylesheet" />
    <!-- Select2 Bootstrap 5 Theme -->
    <link href="https://cdn.jsdelivr.net/npm/select2-bootstrap-5-theme@1.3.0/dist/select2-bootstrap-5-theme.min.css" rel="stylesheet" />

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
        .table-dark-custom {
            background-color: #1f4e78;
            color: white;
        }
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

        /* ================= PANEL SWITCH ================= */
        .panel {
            display: none;
        }
        .panel.active {
            display: block;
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

        /* ================= INLINE INPUT ROW (Party Entry) ================= */
        .entry-row {
            background: linear-gradient(180deg, #f7fafd 0%, #eef3f9 100%);
            border: 1px solid #dbe6f2;
            border-radius: 10px;
            padding: 16px 14px 12px 14px;
            margin-bottom: 14px;
            box-shadow: 0 1px 3px rgba(31, 78, 120, 0.06);
        }
        .entry-row .form-label {
            color: #495057;
            margin-bottom: 3px;
        }
        .entry-row .form-control,
        .entry-row .form-select {
            border: 1px solid #d3dfec;
            transition: box-shadow 0.15s ease-in-out, border-color 0.15s ease-in-out;
        }
        .entry-row .form-control:focus,
        .entry-row .form-select:focus {
            border-color: #1f4e78;
            box-shadow: 0 0 0 0.15rem rgba(31, 78, 120, 0.15);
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

        /* ================= SUMMARY BOX ================= */
        .summary-box .input-group-text {
            background-color: #eef2f7;
            color: #1f4e78;
        }
        .summary-box .input-group-text.grand-total {
            background-color: #1f4e78 !important;
            color: #fff !important;
        }
        .summary-box .form-control {
            font-weight: 600;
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

        /* ================= REFRESH ICON BUTTON ================= */
        .refresh-icon-btn {
            width: 34px;
            min-width: 34px;
            height: 34px;
            margin-left: 6px;
            border-radius: 8px !important;
            background-color: #eaf2fa !important;
            color: #1f4e78 !important;
            border: 1px solid #cfe0f0 !important;
            transition: all 0.2s ease-in-out;
            flex-shrink: 0;
        }
        .refresh-icon-btn:hover {
            background-color: #1f4e78 !important;
            color: #fff !important;
            transform: rotate(90deg);
        }

        .entry-row .d-flex,
        .col-md-3 > .d-flex {
            flex-wrap: nowrap;
        }
        .d-flex .select2-container,
        .d-flex select.form-select {
            min-width: 0;
            flex: 1 1 auto;
        }

        .add-variant-btn {
            background: linear-gradient(135deg, #28a745 0%, #1e7e34 100%);
            border: none;
            font-weight: 600;
            letter-spacing: 0.3px;
            box-shadow: 0 2px 6px rgba(40, 167, 69, 0.35);
            transition: all 0.2s ease-in-out;
        }
        .add-variant-btn:hover {
            box-shadow: 0 4px 10px rgba(40, 167, 69, 0.45);
            transform: translateY(-1px);
        }
        .variant-grid-title {
            font-size: 0.95rem;
            font-weight: 700;
            color: #1f4e78;
            display: flex;
            align-items: center;
            gap: 6px;
            margin: 4px 0 10px 0;
        }
        @media (max-width: 575.98px) {
            .entry-row {
                padding: 12px 8px 8px 8px;
            }
        }

        .badge-plaintiff { background: #0d6efd; }
        .badge-defendant { background: #dc3545; }
        .badge-witness { background: #6c757d; }

        .status-box {
            background-color: #f8f9fa;
            border: 1px solid #dee2e6;
            border-left: 4px solid #0d3b66;
            border-radius: 6px;
            padding: 14px 16px;
            height: 100%;
        }
        .status-label {
            display: block;
            font-weight: 600;
            font-size: 0.85rem;
            color: #495057;
            margin-bottom: 6px;
            text-transform: uppercase;
            letter-spacing: 0.03em;
        }
        .status-select {
            font-weight: 500;
            border-radius: 4px;
        }
        .auto-style1 {
            font-weight: bold;
            font-size: 18px;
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
    </style>

    <script type="text/javascript">
        // =====================================================================
        // PANEL (List / Form) SWITCHING — with state persisted in sessionStorage
        // =====================================================================
        function applyPanel(panelId) {
            document.querySelectorAll('.panel').forEach(function (p) {
                p.classList.remove('active');
            });
            var el = document.getElementById(panelId);
            if (el) { el.classList.add('active'); }
        }

        function showPanel(panelId) {
            applyPanel(panelId);
            try { sessionStorage.setItem('case_panel', panelId); } catch (e) { }
        }

        function restoreUIState() {
            try {
                var panel = sessionStorage.getItem('case_panel') || 'pnlList';
                applyPanel(panel);

                var scrollY = sessionStorage.getItem('case_scrollY');
                if (scrollY !== null) {
                    setTimeout(function () {
                        window.scrollTo(0, parseInt(scrollY, 10) || 0);
                    }, 0);
                }
            } catch (e) { }
        }

        var _caseScrollSaveTimer = null;
        window.addEventListener('scroll', function () {
            if (_caseScrollSaveTimer) { clearTimeout(_caseScrollSaveTimer); }
            _caseScrollSaveTimer = setTimeout(function () {
                try { sessionStorage.setItem('case_scrollY', window.scrollY); } catch (e) { }
            }, 150);
        });

        function calculateGrandTotal() {
            var totalFee = parseFloat(document.getElementById('<%= txtTotalFee.ClientID %>').value) || 0;
            var courtExp = parseFloat(document.getElementById('<%= txtCourtExpense.ClientID %>').value) || 0;
            var otherExp = parseFloat(document.getElementById('<%= txtOtherExpense.ClientID %>').value) || 0;
            var vatPercent = parseFloat(document.getElementById('<%= txtVat.ClientID %>').value) || 0;

            var subTotal = totalFee + courtExp + otherExp;
            var vatAmount = subTotal * (vatPercent / 100);
            var grandTotal = subTotal + vatAmount;

            document.getElementById('<%= txtSubTotalAmount.ClientID %>').value = subTotal.toFixed(2);
            document.getElementById('<%= txtGrandTotalAmount.ClientID %>').value = grandTotal.toFixed(2);
        }

        $(document).ready(function () {
            initializeSelect2();
            initializeAutocompleteFields();
            restoreUIState();
        });

        function pageLoad(sender, args) {
            initializeSelect2();
            initializeAutocompleteFields();
            restoreUIState();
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

        // =====================================================================
        // AUTOCOMPLETE (Client / Court Name / Advocate / Case Type)
        // =====================================================================
        var _acDebounceTimer = null;

        function initializeAutocompleteFields() {
            // Client search — form panel (new case client picker)
            bindAutocomplete('<%= txtClientName.ClientID %>', '<%= lstClientSuggest.ClientID %>', 'GetClientSuggestions', onClientSuggestionPicked);

            // Client search — list filter panel
            bindAutocomplete('<%= txtFilterClientName.ClientID %>', '<%= lstFilterClientSuggest.ClientID %>', 'GetClientSuggestions');

            bindAutocomplete('<%= txtCourtName.ClientID %>', '<%= lstCourtSuggest.ClientID %>', 'GetCourtSuggestions');
            bindAutocomplete('<%= txtAdvocate.ClientID %>', '<%= lstAdvocateSuggest.ClientID %>', 'GetAdvocateSuggestions');
            bindAutocomplete('<%= txtOppositeCounsel.ClientID %>', '<%= lstOppositeCounselSuggest.ClientID %>', 'GetAdvocateSuggestions');
        }

        // Called when the user picks an existing client from the suggestion list.
        // Clears the linked ClientID hidden field whenever the name is typed/edited
        // manually, and shows/hides the "existing client selected" pill.
        function onClientSuggestionPicked(item) {
            var $hdn = $('#<%= hdnClientID.ClientID %>');
            var $pill = $('#clientSelectedPill');

            if (item && item.clientId) {
                $hdn.val(item.clientId);
                $pill.addClass('show');

                if (item.phone) { $('#<%= txtClientPhone.ClientID %>').val(item.phone); }
                if (item.address) { $('#<%= txtClientAddress.ClientID %>').val(item.address); }
                if (item.fatherName) { $('#<%= txtClientFatherName.ClientID %>').val(item.fatherName); }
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

        // Each suggestion item can either be a plain string (existing behaviour,
        // e.g. Court/Advocate name) or an object like:
        //   { label: "Rahim Uddin", subLabel: "017xxxxxxxx", clientId: 12,
        //     phone: "017xxxxxxxx", address: "...", email: "...", nid: "..." }
        // Objects are used for the Client autocomplete so a pick can carry the
        // ClientID + contact details back to the form.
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

        <!-- Shared across steps: which Client this Client-Entry / Case-Entry flow is currently
             tied to. Kept OUTSIDE pnlClientEntry / pnlDetails so its value survives the
             Client Entry → Case Entry step change (a Panel with Visible="false" does not
             render its children, so anything only living inside it would be lost). -->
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
                            <div class="col-md-2">
                                <label class="form-label fw-bold">Client Name (ক্লায়েন্ট নাম)</label>
                                <div class="ac-wrapper">
                                    <asp:TextBox ID="txtFilterClientName" runat="server" CssClass="form-control form-control-sm"
                                        placeholder="Search client..." autocomplete="off"></asp:TextBox>
                                    <ul id="lstFilterClientSuggest" runat="server" class="ac-suggestion-list"></ul>
                                </div>
                            </div>

                            <!-- Case No -->
                            <div class="col-md-2">
                                <label class="form-label fw-bold">Case No (মামলা নং)</label>
                                <asp:TextBox ID="txtFilterCaseNo" runat="server" CssClass="form-control form-control-sm" Text=""></asp:TextBox>
                            </div>

                            <!-- Case Type -->
                            <div class="col-md-2">
                                <label class="form-label fw-bold">Case Type (মামলার ধরন)</label>
                                <asp:DropDownList ID="ddlFilterCaseType" runat="server" CssClass="form-select form-select-sm searchable-dropdown">
                                    <asp:ListItem Text="--All Type--" Value="0" />
                                    <asp:ListItem Text="Civil" Value="Civil" />
                                    <asp:ListItem Text="Criminal" Value="Criminal" />
                                    <asp:ListItem Text="Writ Petition" Value="Writ" />
                                    <asp:ListItem Text="Family" Value="Family" />
                                    <asp:ListItem Text="Company/Commercial" Value="Company" />
                                    <asp:ListItem Text="Cheque Dishonour" Value="Cheque" />
                                </asp:DropDownList>
                            </div>

                            <!-- Court Name -->
                            <div class="col-md-2">
                                <label class="form-label fw-bold">Court Name (আদালতের নাম)</label>
                                <asp:TextBox ID="txtFilterCourtName" runat="server" CssClass="form-control form-control-sm" Text=""></asp:TextBox>
                            </div>

                            <!-- Case Status -->
                            <div class="col-md-2">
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

                            <!-- Show Button -->
                            <div class="col-md-2">
                                <asp:Button ID="btnShow" runat="server" Text="Show (দেখান)" CssClass="btn btn-primary btn-sm w-100" OnClick="btnShow_Click" />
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

                            <asp:BoundField DataField="ClientName" HeaderText="Client Name (ক্লায়েন্ট নাম)" ItemStyle-Width="12%" />
                            <asp:BoundField DataField="CaseNoYear" HeaderText="Case No / Year (মামলা নং/সাল)" ItemStyle-Width="9%" />
                            <asp:BoundField DataField="CaseType" HeaderText="Case Type (মামলার ধরন)" ItemStyle-Width="8%" />
                            <asp:BoundField DataField="CourtName" HeaderText="Court Name (আদালতের নাম)" ItemStyle-Width="15%" />
                            <asp:BoundField DataField="Advocate" HeaderText="Lead Advocate (প্রধান আইনজীবী)" ItemStyle-Width="10%" />
                            <asp:BoundField DataField="NextHearingDate" HeaderText="Next Hearing (পরবর্তী শুনানি)" DataFormatString="{0:dd-MM-yyyy}" HtmlEncode="false" ItemStyle-Width="9%" />
                            <asp:BoundField DataField="Status" HeaderText="Status (অবস্থা)" ItemStyle-Width="7%" />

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

            <!-- ================= 2. CLIENT ENTRY PANEL (STEP 1) ================= -->
            <!-- One client can have multiple cases, so the client is always looked up
                 or created FIRST. Only after this step's "Next" button succeeds do we
                 move on to the actual Case Entry form, already tied to this client. -->
            <asp:Panel ID="pnlClientEntry" runat="server" Visible="false">
                <div>
                    <div class="card shadow-sm">
                        <div class="card-header card-header-custom text-center py-2 d-flex justify-content-between align-items-center">
                            <span>Step 1: Client Information (ধাপ ১: ক্লায়েন্ট তথ্য)</span>
                            <asp:Button ID="btnClientBackToList" runat="server" class="btn btn-light btn-sm text-dark fw-bold" Text="← Back to List (তালিকায় ফিরুন)" CausesValidation="False" OnClick="btnClientBackToList_Click" />
                        </div>
                        <div class="card-body p-4">
                            <asp:UpdatePanel ID="updClientEntry" runat="server">
                                <ContentTemplate>

                                    <fieldset class="section-box client-box">
                                        <legend>Client Information (ক্লায়েন্ট তথ্য)</legend>
                                        <div class="row g-3">
                                            <div class="col-md-4">
                                                <label class="form-label small fw-bold req">Client Name (ক্লায়েন্ট নাম)</label>
                                                <div class="ac-wrapper">
                                                    <asp:TextBox ID="txtClientName" runat="server" CssClass="form-control form-control-sm"
                                                        placeholder="Type to search an existing client, or enter a new name" autocomplete="off"></asp:TextBox>
                                                    <ul id="lstClientSuggest" runat="server" class="ac-suggestion-list"></ul>
                                                </div>
                                                <span id="clientSelectedPill" class="client-selected-pill">
                                                    ✓ Existing client selected
                                                    <span class="clear-client" onclick="clearSelectedClient()" title="Clear and enter as new client">✕</span>
                                                </span>
                                                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtClientName"
                                                    ErrorMessage="Please enter or select the client name" CssClass="text-danger small" Display="Dynamic" ValidationGroup="ClientStep" />
                                            </div>
                                            <div class="col-md-4">
                                                <label class="form-label small fw-bold">Father's Name (বাবার নাম)</label>
                                                <asp:TextBox ID="txtClientFatherName" runat="server" CssClass="form-control form-control-sm"></asp:TextBox>
                                            </div>
                                            <div class="col-md-4">
                                                <label class="form-label small fw-bold req">Client Mobile (ক্লায়েন্ট মোবাইল)</label>
                                                <asp:TextBox ID="txtClientPhone" runat="server" CssClass="form-control form-control-sm" placeholder="017xxxxxxxx"></asp:TextBox>
                                                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtClientPhone"
                                                    ErrorMessage="Please enter the client's mobile number" CssClass="text-danger small" Display="Dynamic" ValidationGroup="ClientStep" />
                                            </div>
                                            <div class="col-md-12">
                                                <label class="form-label small fw-bold">Client Address (ক্লায়েন্ট ঠিকানা)</label>
                                                <asp:TextBox ID="txtClientAddress" runat="server" CssClass="form-control form-control-sm"></asp:TextBox>
                                            </div>
                                        </div>
                                    </fieldset>

                                    <div class="d-flex justify-content-end form-footer-actions">
                                        <asp:Button ID="btnClientNext" runat="server" CssClass="btn btn-success px-4"
                                            Text="Next: Case Information → (পরবর্তী: মামলার তথ্য)" ValidationGroup="ClientStep" OnClick="btnClientNext_Click" />
                                    </div>

                                </ContentTemplate>
                            </asp:UpdatePanel>
                        </div>
                    </div>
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
                        <div class="card-body p-4">

                            <!-- Selected client, read-only summary — this case is being created/edited
                                 UNDER this client (see hdnClientID). "Change Client" sends the user back
                                 to Step 1 without losing anything already typed on this case. -->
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
                                <asp:LinkButton ID="lnkChangeClient" runat="server" CssClass="btn btn-outline-secondary btn-sm"
                                    Text="⇆ Change Client (ক্লায়েন্ট পরিবর্তন)" CausesValidation="False" OnClick="lnkChangeClient_Click" />
                            </div>

                            <asp:UpdatePanel ID="updFormContent" runat="server">
                                <ContentTemplate>

                                    <asp:HiddenField ID="hdnCaseID" runat="server" />
                                    <asp:HiddenField ID="hdnSelectedPartyIndex" runat="server" />

                                    <!-- ============ SECTION 1: CASE & COURT INFORMATION ============ -->
                                    <fieldset class="section-box">
                                        <legend>1. Case &amp; Court Information (মামলা ও আদালত তথ্য)</legend>
                                        <div class="row g-3">
                                            <div class="col-md-2">
                                                <label class="form-label small fw-bold req">Case No (মামলা নং)</label>
                                                <asp:TextBox ID="txtCaseNo" runat="server" CssClass="form-control form-control-sm" placeholder="e.g. 125"></asp:TextBox>
                                                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtCaseNo"
                                                    ErrorMessage="Please enter the case number" CssClass="text-danger small" Display="Dynamic" />
                                            </div>
                                            <div class="col-md-2">
                                                <label class="form-label small fw-bold req">Year (সাল)</label>
                                                <asp:TextBox ID="txtCaseYear" runat="server" CssClass="form-control form-control-sm" TextMode="Number" placeholder="2026"></asp:TextBox>
                                            </div>
                                            <div class="col-md-2">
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
                                            <div class="col-md-2">
                                                <label class="form-label small fw-bold">District (জেলা)</label>
                                                <asp:TextBox ID="txtDistrict" runat="server" CssClass="form-control form-control-sm" placeholder="Dhaka"></asp:TextBox>
                                            </div>
                                            <div class="col-md-2">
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
                                            <div class="col-md-2">
                                                <label class="form-label small fw-bold">Filing Date (দাখিলের তারিখ)</label>
                                                <asp:TextBox ID="txtFilingDate" runat="server" CssClass="form-control form-control-sm" TextMode="Date"></asp:TextBox>
                                            </div>

                                            <div class="col-md-2">
                                                <label class="form-label small fw-bold">Claim Amount (দাবির পরিমাণ)</label>
                                                <asp:TextBox ID="txtClaimAmount" runat="server" CssClass="form-control form-control-sm" TextMode="Number" placeholder="Amount"></asp:TextBox>
                                            </div>
                                        </div>
                                    </fieldset>

                                    <!-- ============ SECTION 3: PARTIES ============ -->
                                    <fieldset class="section-box">
                                        <legend>2. Parties Information (পক্ষগণের তথ্য)</legend>

                                        <div class="row g-3 mb-2">
                                            <div class="col-md-6">
                                                <label class="form-label small fw-bold">Opposite Party's Counsel Name (বিপক্ষের আইনজীবীর নাম)</label>
                                                <div class="ac-wrapper">
                                                    <asp:TextBox ID="txtOppositeCounsel" runat="server" CssClass="form-control form-control-sm" autocomplete="off"></asp:TextBox>
                                                    <ul id="lstOppositeCounselSuggest" runat="server" class="ac-suggestion-list"></ul>
                                                </div>
                                            </div>
                                            <div class="col-md-6">
                                                <label class="form-label small fw-bold">Opposite Counsel Phone (বিপক্ষের আইনজীবীর ফোন)</label>
                                                <asp:TextBox ID="txtOppositeCounselPhone" runat="server" CssClass="form-control form-control-sm"></asp:TextBox>
                                            </div>
                                        </div>

                                        <asp:UpdatePanel ID="UpdatePanelPartyEntry" runat="server" UpdateMode="Always">
                                            <ContentTemplate>
                                                <div class="row g-2 align-items-end entry-row">
                                                    <div class="col-md-2">
                                                        <label class="form-label small fw-bold">Type (ধরন)</label>
                                                        <asp:DropDownList ID="ddlPartyType" runat="server" CssClass="form-select form-select-sm searchable-dropdown">
                                                            <asp:ListItem Text="Plaintiff" Value="Plaintiff" />
                                                            <asp:ListItem Text="Defendant" Value="Defendant" />
                                                            <asp:ListItem Text="Witness" Value="Witness" />
                                                        </asp:DropDownList>
                                                    </div>
                                                    <div class="col-md-3">
                                                        <label class="form-label small fw-bold">Name (নাম)</label>
                                                        <asp:TextBox ID="txtPartyName" runat="server" CssClass="form-control form-control-sm"></asp:TextBox>
                                                    </div>
                                                    <div class="col-md-2">
                                                        <label class="form-label small fw-bold">Phone (ফোন)</label>
                                                        <asp:TextBox ID="txtPartyPhone" runat="server" CssClass="form-control form-control-sm"></asp:TextBox>
                                                    </div>
                                                    <div class="col-md-2">
                                                        <label class="form-label small fw-bold">NID (এনআইডি)</label>
                                                        <asp:TextBox ID="txtPartyNid" runat="server" CssClass="form-control form-control-sm"></asp:TextBox>
                                                    </div>
                                                    <div class="col-md-2">
                                                        <label class="form-label small fw-bold">Address (ঠিকানা)</label>
                                                        <asp:TextBox ID="txtPartyAddress" runat="server" CssClass="form-control form-control-sm"></asp:TextBox>
                                                    </div>
                                                    <div class="col-md-1">
                                                        <asp:Button ID="btnAddParty" runat="server" CssClass="btn add-variant-btn btn-sm w-100 text-white" Text="+ Add" OnClick="btnAddParty_Click" />
                                                    </div>
                                                </div>
                                            </ContentTemplate>
                                        </asp:UpdatePanel>

                                        <div class="variant-grid-title">
                                            <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" fill="currentColor" viewBox="0 0 16 16"><path d="M0 2a2 2 0 0 1 2-2h12a2 2 0 0 1 2 2v12a2 2 0 0 1-2 2H2a2 2 0 0 1-2-2zm15 2H1v9a1 1 0 0 0 1 1h12a1 1 0 0 0 1-1zM1 3h14V2a1 1 0 0 0-1-1H2a1 1 0 0 0-1 1z"/></svg>
                                            Added Parties List (যুক্ত পক্ষগণের তালিকা)
                                        </div>
                                        <div class="table-responsive mt-2">
                                            <asp:UpdatePanel ID="UpdatePanelPartyList" runat="server" UpdateMode="Always">
                                                <ContentTemplate>
                                                    <asp:GridView ID="gvParties" runat="server" CssClass="table table-bordered table-striped table-sm text-center align-middle"
                                                        AutoGenerateColumns="False" DataKeyNames="PartyID" EmptyDataText="No party has been added yet."
                                                        OnRowCommand="gvParties_RowCommand">
                                                        <HeaderStyle CssClass="table-dark-custom" />
                                                        <Columns>
                                                            <asp:TemplateField HeaderText="Type (ধরন)">
                                                                <ItemTemplate>
                                                                    <span class='badge <%# Eval("Type").ToString() == "Plaintiff" ? "badge-plaintiff" : (Eval("Type").ToString() == "Defendant" ? "badge-defendant" : "badge-witness") %>'>
                                                                        <%# Eval("Type") %>
                                                                    </span>
                                                                </ItemTemplate>
                                                            </asp:TemplateField>
                                                            <asp:BoundField DataField="Name" HeaderText="Name (নাম)" />
                                                            <asp:TemplateField HeaderText="Phone (ফোন)">
                                                                <ItemTemplate>
                                                                    <asp:TextBox ID="txtGridPhone" runat="server" CssClass="form-control form-control-sm text-center" Text='<%# Eval("Phone") %>'></asp:TextBox>
                                                                </ItemTemplate>
                                                            </asp:TemplateField>
                                                            <asp:TemplateField HeaderText="NID (এনআইডি)">
                                                                <ItemTemplate>
                                                                    <asp:TextBox ID="txtGridNid" runat="server" CssClass="form-control form-control-sm text-center" Text='<%# Eval("Nid") %>'></asp:TextBox>
                                                                </ItemTemplate>
                                                            </asp:TemplateField>
                                                            <asp:TemplateField HeaderText="Address (ঠিকানা)">
                                                                <ItemTemplate>
                                                                    <asp:TextBox ID="txtGridAddress" runat="server" CssClass="form-control form-control-sm text-center" Text='<%# Eval("Address") %>'></asp:TextBox>
                                                                </ItemTemplate>
                                                            </asp:TemplateField>
                                                            <asp:TemplateField HeaderText="Action (কার্যক্রম)">
                                                                <ItemTemplate>
                                                                    <asp:LinkButton ID="lnkRemoveParty" runat="server" CommandName="RemoveParty" CommandArgument='<%# Container.DataItemIndex %>'
                                                                        CssClass="btn btn-sm btn-outline-danger" OnClientClick="return confirm('Are you sure you want to delete this?');">✕</asp:LinkButton>
                                                                </ItemTemplate>
                                                            </asp:TemplateField>
                                                        </Columns>
                                                    </asp:GridView>
                                                </ContentTemplate>
                                            </asp:UpdatePanel>
                                        </div>
                                    </fieldset>

                                    <!-- ============ SECTION 4: ADVOCATE & DATES ============ -->
                                    <fieldset class="section-box">
                                        <legend>3. Assigned Advocate &amp; Dates (নিযুক্ত আইনজীবী ও তারিখ)</legend>
                                        <div class="row g-3">
                                            <div class="col-md-3">
                                                <label class="form-label small fw-bold req">Lead Advocate (প্রধান আইনজীবী)</label>
                                                <div class="ac-wrapper">
                                                    <asp:TextBox ID="txtAdvocate" runat="server" CssClass="form-control form-control-sm" autocomplete="off"></asp:TextBox>
                                                    <ul id="lstAdvocateSuggest" runat="server" class="ac-suggestion-list"></ul>
                                                </div>
                                            </div>
                                            <div class="col-md-3">
                                                <label class="form-label small fw-bold">Junior Advocate (জুনিয়র আইনজীবী)</label>
                                                <asp:TextBox ID="txtJuniorAdvocate" runat="server" CssClass="form-control form-control-sm"></asp:TextBox>
                                            </div>
                                            <div class="col-md-3">
                                                <label class="form-label small fw-bold">Paralegal / Clerk (প্যারালিগ্যাল/কেরানি)</label>
                                                <asp:TextBox ID="txtParalegal" runat="server" CssClass="form-control form-control-sm"></asp:TextBox>
                                            </div>
                                            <div class="col-md-3">
                                                <label class="form-label small fw-bold">Case Stage (মামলার পর্যায়)</label>
                                                <asp:DropDownList ID="ddlStage" runat="server" CssClass="form-select form-select-sm searchable-dropdown">
                                                    <asp:ListItem Text="--Select--" Value="0" />
                                                    <asp:ListItem Text="Filing" Value="Filing" />
                                                    <asp:ListItem Text="Summon / Notice" Value="Summon" />
                                                    <asp:ListItem Text="Written Statement" Value="WrittenStatement" />
                                                    <asp:ListItem Text="Framing of Issues" Value="Issues" />
                                                    <asp:ListItem Text="Evidence" Value="Evidence" />
                                                    <asp:ListItem Text="Cross Examination" Value="CrossExam" />
                                                    <asp:ListItem Text="Argument" Value="Argument" />
                                                    <asp:ListItem Text="Judgment" Value="Judgment" />
                                                </asp:DropDownList>
                                            </div>

                                            <div class="col-md-3">
                                                <label class="form-label small fw-bold">Next Hearing Date (পরবর্তী শুনানির তারিখ)</label>
                                                <asp:TextBox ID="txtNextDate" runat="server" CssClass="form-control form-control-sm" TextMode="Date"></asp:TextBox>
                                            </div>
                                            <div class="col-md-3">
                                                <label class="form-label small fw-bold">Reminder (রিমাইন্ডার)</label>
                                                <asp:DropDownList ID="ddlReminder" runat="server" CssClass="form-select form-select-sm searchable-dropdown">
                                                    <asp:ListItem Text="No" Value="No" />
                                                    <asp:ListItem Text="1 Day Before (SMS)" Value="1Day" />
                                                    <asp:ListItem Text="3 Days Before (SMS)" Value="3Day" />
                                                    <asp:ListItem Text="7 Days Before (SMS+Email)" Value="7Day" />
                                                </asp:DropDownList>
                                            </div>
                                        </div>
                                    </fieldset>

                                    <!-- ============ SECTION 5: FEES & BILLING ============ -->
                                    <fieldset class="section-box">
                                        <legend>4. Fees &amp; Billing (ফি ও বিলিং)</legend>
                                        <div class="row g-3">
                                            <div class="col-md-3">
                                                <label class="form-label small fw-bold">Fee Type (ফি এর ধরন)</label>
                                                <asp:DropDownList ID="ddlFeeType" runat="server" CssClass="form-select form-select-sm searchable-dropdown">
                                                    <asp:ListItem Text="Fixed" Value="Fixed" />
                                                    <asp:ListItem Text="Hourly" Value="Hourly" />
                                                    <asp:ListItem Text="Retainer" Value="Retainer" />
                                                    <asp:ListItem Text="Contingency" Value="Contingency" />
                                                </asp:DropDownList>
                                            </div>
                                            <div class="col-md-3">
                                                <label class="form-label small fw-bold">Total Case Fee (৳) (মোট মামলার ফি)</label>
                                                <asp:TextBox ID="txtTotalFee" runat="server" CssClass="form-control form-control-sm" TextMode="Number" onkeyup="calculateGrandTotal()"></asp:TextBox>
                                            </div>
                                            <div class="col-md-3">
                                                <label class="form-label small fw-bold">Advance Paid (৳) (অগ্রিম পরিশোধ)</label>
                                                <asp:TextBox ID="txtAdvancePaid" runat="server" CssClass="form-control form-control-sm" TextMode="Number"></asp:TextBox>
                                            </div>
                                            <div class="col-md-3">
                                                <label class="form-label small fw-bold">Payment Mode (পরিশোধের মাধ্যম)</label>
                                                <asp:DropDownList ID="ddlPaymentMode" runat="server" CssClass="form-select form-select-sm searchable-dropdown">
                                                    <asp:ListItem Text="Cash" Value="Cash" />
                                                    <asp:ListItem Text="bKash" Value="bKash" />
                                                    <asp:ListItem Text="Nagad" Value="Nagad" />
                                                    <asp:ListItem Text="Bank Transfer" Value="Bank" />
                                                    <asp:ListItem Text="Cheque" Value="Cheque" />
                                                </asp:DropDownList>
                                            </div>

                                            <div class="col-md-3">
                                                <label class="form-label small fw-bold">Court Fee / Expense (৳) (কোর্ট ফি/খরচ)</label>
                                                <asp:TextBox ID="txtCourtExpense" runat="server" CssClass="form-control form-control-sm" TextMode="Number" onkeyup="calculateGrandTotal()"></asp:TextBox>
                                            </div>
                                            <div class="col-md-3">
                                                <label class="form-label small fw-bold">Other Expenses (৳) (অন্যান্য খরচ)</label>
                                                <asp:TextBox ID="txtOtherExpense" runat="server" CssClass="form-control form-control-sm" TextMode="Number" onkeyup="calculateGrandTotal()"></asp:TextBox>
                                            </div>
                                            <div class="col-md-3">
                                                <label class="form-label small fw-bold">VAT / Tax (%) (ভ্যাট/কর)</label>
                                                <asp:TextBox ID="txtVat" runat="server" CssClass="form-control form-control-sm" TextMode="Number" placeholder="0" onkeyup="calculateGrandTotal()"></asp:TextBox>
                                            </div>
                                            <div class="col-md-3">
                                                <label class="form-label small fw-bold">Receipt No (রশিদ নং)</label>
                                                <asp:TextBox ID="txtReceiptNo" runat="server" CssClass="form-control form-control-sm"></asp:TextBox>
                                            </div>
                                        </div>

                                        <div class="row justify-content-between align-items-start mt-3">
                                            <!-- LEFT SIDE: Status Box -->
                                            <div class="col-md-4">
                                                <div class="status-box">
                                                    <label class="status-label">Case Status (মামলার অবস্থা)</label>
                                                    <asp:DropDownList ID="ddlStatus" runat="server" CssClass="form-select form-select-sm status-select">
                                                        <asp:ListItem Text="Active" Value="Active" />
                                                        <asp:ListItem Text="Stayed" Value="Stayed" />
                                                        <asp:ListItem Text="Disposed" Value="Disposed" />
                                                        <asp:ListItem Text="Withdrawn" Value="Withdrawn" />
                                                        <asp:ListItem Text="Appealed" Value="Appealed" />
                                                    </asp:DropDownList>
                                                </div>
                                            </div>

                                            <!-- RIGHT SIDE: Totals Summary -->
                                            <div class="col-md-4 summary-box">
                                                <div class="input-group input-group-sm mb-2">
                                                    <span class="input-group-text fw-bold w-50">Sub Total (উপ-মোট)</span>
                                                    <asp:TextBox ID="txtSubTotalAmount" runat="server" CssClass="form-control text-end" Text="0.00" ReadOnly="true"></asp:TextBox>
                                                </div>
                                                <div class="input-group input-group-sm">
                                                    <span class="input-group-text fw-bold w-50 grand-total">Grand Total (সর্বমোট)</span>
                                                    <asp:TextBox ID="txtGrandTotalAmount" runat="server" CssClass="form-control text-end fw-bold" Text="0.00" ReadOnly="true"></asp:TextBox>
                                                </div>
                                            </div>
                                        </div>
                                    </fieldset>

                                    <!-- ============ SECTION 6: DOCUMENTS & NOTES ============ -->
                                    <fieldset class="section-box">
                                        <legend>5. Notes and Documents (নোট ও ডকুমেন্ট)</legend>
                                        <div class="row g-3">
                                            <div class="col-md-12">
                                                <label class="form-label small fw-bold">Brief Description / Last Order Notes (সংক্ষিপ্ত বিবরণ/সর্বশেষ আদেশের নোট)</label>
                                                <asp:TextBox ID="txtDescription" runat="server" CssClass="form-control form-control-sm"
                                                    TextMode="MultiLine" Rows="4" placeholder="Detailed notes about the case..."></asp:TextBox>
                                            </div>
                                            <div class="col-md-12">
                                                <label class="form-label small fw-bold">To-Do (করণীয়)</label>
                                                <asp:TextBox ID="txtTodo" runat="server" CssClass="form-control form-control-sm"
                                                    TextMode="MultiLine" Rows="2" placeholder="Next steps..."></asp:TextBox>
                                            </div>
                                            <div class="col-md-6">
                                                <label class="form-label small fw-bold">Document Type (ডকুমেন্টের ধরন)</label>
                                                <asp:DropDownList ID="ddlDocType" runat="server" CssClass="form-select form-select-sm searchable-dropdown">
                                                    <asp:ListItem Text="--Select--" Value="0" />
                                                    <asp:ListItem Text="Pleading (Plaint/Written Statement)" Value="Pleading" />
                                                    <asp:ListItem Text="Power of Attorney" Value="Power" />
                                                    <asp:ListItem Text="Affidavit" Value="Affidavit" />
                                                    <asp:ListItem Text="Order Copy" Value="Order" />
                                                    <asp:ListItem Text="Land / Deed" Value="Deed" />
                                                    <asp:ListItem Text="Other" Value="Other" />
                                                </asp:DropDownList>
                                            </div>
                                            <div class="col-md-6">
                                                <label class="form-label small fw-bold">Attach Files (multiple files allowed) (ফাইল সংযুক্ত করুন — একাধিক ফাইল করা যাবে)</label>
                                                <asp:FileUpload ID="fuCaseDoc" runat="server" CssClass="form-control form-control-sm" AllowMultiple="true" />
                                                <small class="text-muted">PDF / JPG / PNG / DOCX — max 10 MB per file</small>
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
                                <asp:Button ID="Button3" runat="server" class="btn btn-light btn-sm text-dark fw-bold" Text="← Back to List (তালিকায় ফিরুন)" CausesValidation="False" OnClick="Button2_Click" />
                            </div>

                        </div>
                    </div>
                </div>
            </asp:Panel>
        </div>
    </form>
</body>
</html>
