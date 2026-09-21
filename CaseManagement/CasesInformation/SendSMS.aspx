<%@ Page Language="C#" AutoEventWireup="true" Async="true" CodeBehind="SendSMS.aspx.cs" Inherits="Avocate.CaseManagement.CasesInformation.SendSMS" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">

<head runat="server">
    
    <title>Alpha SMS - Send SMS</title>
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
        body { font-family: Arial, sans-serif; margin: 30px; }
        table.grid { border-collapse: collapse; width: 100%; }
        table.grid th, table.grid td {
            border: 1px solid #ccc;
            padding: 8px 12px;
            text-align: left;
            vertical-align: top;
        }
        table.grid th { background-color: #3b7795; color: #fff; }
        .btn-send {
            background-color: #28a745;
            color: #fff;
            border: none;
            padding: 6px 16px;
            border-radius: 3px;
            cursor: pointer;
        }
        .btn-send:hover { background-color: #218838; }
        .msg-success { color: #155724; background: #d4edda; padding: 10px; border-radius: 4px; margin-bottom: 15px; }
        .msg-error { color: #721c24; background: #f8d7da; padding: 10px; border-radius: 4px; margin-bottom: 15px; }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <h2>Send SMS</h2>

        <%-- Success / Error ব্যানার --%>
        <asp:Panel ID="pnlMessage" runat="server" Visible="false">
            <asp:Literal ID="litMessage" runat="server" />
        </asp:Panel>

        <%-- ব্যালেন্স চেক --%>
        <div class="row mb-3 align-items-center">
            <div class="col-md-3">
                <asp:Button ID="btnCheckBalance" runat="server" Text="Check Balance (ব্যালেন্স দেখুন)"
                    CssClass="btn btn-info btn-sm" OnClick="btnCheckBalance_Click" />
            </div>
            <div class="col-md-9">
                <asp:Label ID="lblBalance" runat="server" CssClass="fw-bold" Text=""></asp:Label>
            </div>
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
        <asp:GridView
            ID="gvSmsLists"
            runat="server"
            AutoGenerateColumns="False"
            CssClass="grid"
            DataKeyNames="ClientID"
            OnRowCommand="gvSmsList_RowCommand"
            Width="100%">
            <Columns>
                <asp:BoundField DataField="ClientID" HeaderText="ID" ItemStyle-Width="40px" >

                <ItemStyle Width="40px"></ItemStyle>
                </asp:BoundField>
                <asp:BoundField DataField="ClientName" HeaderText="Name" />
                <asp:BoundField DataField="FatherName" HeaderText="Fathers Name" />
                <asp:BoundField DataField="MotherName" HeaderText="Mothers Name" />
                <asp:BoundField DataField="NextHearingDate" HeaderText="Next Hearing Date" DataFormatString="{0:dd-MM-yyyy}" />

                <asp:TemplateField HeaderText="Sender Number">
                    <ItemTemplate>
                        <asp:TextBox
                            ID="txtSender"
                            runat="server" ReadOnly="true"
                            Text='<%# Eval("Phone") %>'
                            placeholder="e.g. 8801XXXXXXXXX"
                            Width="180px" />
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Message Text">
                    <ItemTemplate>
                        <asp:TextBox
                            ID="txtMessage"
                            runat="server" ReadOnly="true"
                            Text='<%# Eval("MessageText") %>'
                            TextMode="MultiLine"
                            Rows="2"
                            Width="350px" />
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Action">
                    <ItemTemplate>
                        <asp:Button
                            ID="btnSend"
                            runat="server"
                            Text="Send"
                            CssClass="btn-send"
                            CommandName="SendSms"
                            CommandArgument='<%# Container.DataItemIndex %>' />
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>

        <br />

        <%-- ঐচ্ছিক: সব রো একসাথে পাঠানোর জন্য একটি Submit বাটন --%>
        <asp:Button
            ID="btnSendAll"
            runat="server"
            Text="Send All"
            CssClass="btn-send"
            OnClick="btnSendAll_Click" />
    </form>
</body>
</html>
