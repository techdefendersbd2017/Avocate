<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="ClientEntry.aspx.cs" Inherits="Avocate.CaseManagement.CasesInformation.ClientEntry" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Client Entry</title>
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet" />
    <!-- jQuery -->
    <script src="https://cdnjs.cloudflare.com/ajax/libs/jquery/3.6.0/jquery.min.js"></script>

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

        .badge-case-count {
            background-color: #eaf2fa;
            color: #1f4e78;
            font-weight: 600;
            border-radius: 12px;
            padding: 4px 10px;
        }
        /* ================= CLIENT PHOTO ================= */
        .client-photo-box {
            display: flex;
            flex-direction: column;
            align-items: center;
            gap: 8px;
        }
        .client-photo-preview {
            width: 110px;
            height: 130px;
            object-fit: cover;
            border: 1px solid #dee2e6;
            border-radius: 8px;
            background-color: #f1f3f5;
        }
        .grid-thumb {
            width: 40px;
            height: 40px;
            object-fit: cover;
            border-radius: 50%;
            border: 1px solid #dee2e6;
        }
    </style>
    <!-- jQuery -->
<script src="https://cdnjs.cloudflare.com/ajax/libs/jquery/3.6.0/jquery.min.js"></script>

<!-- Client Photo Preview -->
<%--<script>
    function previewClientPhoto(input, imgId) {
        // প্রথমে ID দিয়ে খোঁজে, না পেলে একই বক্সের ভেতরের ছবিটা নেয়
        var img = document.getElementById(imgId);
        if (!img) {
            var box = input.closest('.client-photo-box');
            img = box ? box.querySelector('img.client-photo-preview') : null;
        }
        if (!img) return;

        if (input.files && input.files[0]) {
            var file = input.files[0];
            if (!/^image\//.test(file.type)) return; // শুধু ইমেজ ফাইল

            var reader = new FileReader();
            reader.onload = function (e) {
                img.src = e.target.result;
            };
            reader.readAsDataURL(file);
        }
    }
</script>--%>
</head>
<body>
    <form id="form1" runat="server">
        <asp:ScriptManager ID="ScriptManager1" runat="server" EnablePageMethods="true"></asp:ScriptManager>

        <div class="page-wrapper my-4">

            <!-- ================= 1. CLIENT LIST PANEL ================= -->
            <asp:Panel ID="pnlList" runat="server">
                <div>
                    <div class="list-toolbar">
                        <div class="list-title">Client List (ক্লায়েন্ট তালিকা)</div>
                        <asp:Button ID="btnAddNewClient" runat="server" Text="+ Add New Client (নতুন ক্লায়েন্ট)" CssClass="btn btn-success btn-sm" OnClick="btnAddNewClient_Click" />
                    </div>

                    <fieldset class="section-box">
                        <div class="row g-3 align-items-end">
                            <div class="col-md-3">
                                <label class="form-label fw-bold">File No</label>
                                <asp:TextBox ID="txtFile" runat="server" CssClass="form-control form-control-sm" placeholder="File No..."></asp:TextBox>
                            </div>
                            <div class="col-md-3">
                                <label class="form-label fw-bold">Client Name (ক্লায়েন্ট নাম)</label>
                                <asp:TextBox ID="txtFilterClientName" runat="server" CssClass="form-control form-control-sm" placeholder="Search by name..."></asp:TextBox>
                            </div>
                            <div class="col-md-3">
                                <label class="form-label fw-bold">Mobile (মোবাইল)</label>
                                <asp:TextBox ID="txtFilterClientPhone" runat="server" CssClass="form-control form-control-sm" placeholder="017xxxxxxxx"></asp:TextBox>
                            </div>
                            <div class="col-md-3">
                                <label class="form-label fw-bold">Father's Name (বাবার নাম)</label>
                                <asp:TextBox ID="txtFilterFatherName" runat="server" CssClass="form-control form-control-sm"></asp:TextBox>
                            </div>
                            <div class="col-md-3">
                                <asp:Button ID="btnShow" runat="server" Text="Show (দেখান)" CssClass="btn btn-primary btn-sm w-100" OnClick="btnShow_Click" />
                            </div>
                        </div>
                    </fieldset>

                    <asp:GridView ID="gvClientList" runat="server" AutoGenerateColumns="False" CssClass="grid" ShowHeaderWhenEmpty="True" OnRowCommand="gvClientList_RowCommand">
                        <EmptyDataTemplate>
                            <div style="color: #777; padding: 12px; font-size: 12px; text-align: center;">
                                No client found in list (কোনো ক্লায়েন্ট পাওয়া যায়নি)
                            </div>
                        </EmptyDataTemplate>
                        <Columns>
                            <asp:TemplateField HeaderText="SL (ক্রম)">
                                <ItemTemplate>
                                    <%# Container.DataItemIndex + 1 %>
                                </ItemTemplate>
                                <ItemStyle Width="5%" />
                            </asp:TemplateField>

                            <asp:BoundField DataField="ClientID" HeaderText="Client ID" ItemStyle-Width="5%" />
                            <asp:BoundField DataField="FileNo" HeaderText="File No (ফাইল নম্বর)" ItemStyle-Width="5%" />
                            <asp:BoundField DataField="ClientName" HeaderText="Client Name (ক্লায়েন্ট নাম)" ItemStyle-Width="10%" />
                            <asp:BoundField DataField="FatherName" HeaderText="Father's Name (বাবার নাম)" ItemStyle-Width="10%" />
                            <asp:BoundField DataField="Phone" HeaderText="Mobile (মোবাইল)" ItemStyle-Width="10%" />
                            <asp:BoundField DataField="Address" HeaderText="Address (ঠিকানা)" ItemStyle-Width="15%" />

                            <asp:TemplateField HeaderText="Cases (মামলা)" ItemStyle-Width="5%">
                                <ItemTemplate>
                                    <span class="badge-case-count"><%# Eval("CaseCount") %></span>
                                </ItemTemplate>
                            </asp:TemplateField>

                            <asp:TemplateField HeaderText="Action (কার্যক্রম)" ItemStyle-Width="40%">
                                <ItemTemplate>
                                    <div style="display: flex; gap: 5px; align-items: center; flex-wrap: wrap;">
                                        <asp:LinkButton ID="LinkButton1" runat="server" Text="View Case (কেস দেখুন)" CommandName="ViewCase" CommandArgument='<%# Eval("ClientID") %>'
                                            Style="background-color: #e3f2fd; color: #1976d2; padding: 4px 10px; border-radius: 4px; font-size: 12px; font-weight: 600; text-decoration: none; border: 1px solid #90caf9;" />

                                        <asp:LinkButton ID="lnkViewCase" runat="server" Text="Edit Case (এডিট কেস)" CommandName="EditCase" CommandArgument='<%# Eval("ClientID") %>'
                                            Style="background-color: #e3f2fd; color: #1976d2; padding: 4px 10px; border-radius: 4px; font-size: 12px; font-weight: 600; text-decoration: none; border: 1px solid #90caf9;" />
                                        
                                        <asp:LinkButton ID="lnkEditClient" runat="server" Text="Edit (এডিট)" CommandName="EditClient" CommandArgument='<%# Eval("ClientID") %>'
                                            Style="background-color: #e3f2fd; color: #1976d2; padding: 4px 10px; border-radius: 4px; font-size: 12px; font-weight: 600; text-decoration: none; border: 1px solid #90caf9;" />

                                        <asp:LinkButton ID="lnkDeleteClient" runat="server" Visible="false" Text="Delete (মুছুন)" CommandName="DeleteClient" CommandArgument='<%# Eval("ClientID") %>'
                                            Style="background-color: #ffebee; color: #c62828; padding: 4px 10px; border-radius: 4px; font-size: 12px; font-weight: 600; text-decoration: none; border: 1px solid #ef9a9a;"
                                            OnClientClick="return confirm('Are you sure you want to delete this client?');" />

                                        <asp:LinkButton ID="lnkAddCase" runat="server" Text="+ New Case (নতুন মামলা)" CommandName="AddCaseForClient" CommandArgument='<%# Eval("ClientID") %>'
                                            Style="background-color: #e8f5e9; color: #2e7d32; padding: 4px 10px; border-radius: 4px; font-size: 12px; font-weight: 600; text-decoration: none; border: 1px solid #a5d6a7;" />
                                    </div>
                                </ItemTemplate>
                                <ItemStyle Width="220px" />
                            </asp:TemplateField>
                        </Columns>
                    </asp:GridView>
                </div>
            </asp:Panel>

            <!-- ================= 2. CLIENT FORM PANEL (ADD / EDIT) ================= -->
            <asp:Panel ID="pnlDetails" runat="server" Visible="false">
                <div>
                    <div class="card shadow-sm">
                        <div class="card-header card-header-custom text-center py-2 d-flex justify-content-between align-items-center">
                            <span>Client Entry Form (ক্লায়েন্ট এন্ট্রি ফরম)</span>
                            <asp:Button ID="btnBackToList" runat="server" class="btn btn-light btn-sm text-dark fw-bold" Text="← Back to List (তালিকায় ফিরুন)" CausesValidation="False" OnClick="btnBackToList_Click" />
                        </div>
                        <div class="card-body p-4">

                            <asp:UpdatePanel ID="updClientForm" runat="server">
                                <ContentTemplate>

                                    <asp:HiddenField ID="hdnClientID" runat="server" />
                                    <asp:HiddenField ID="hdnExistingPhotoPath" runat="server" />

                                    <fieldset class="section-box client-box">
                                        <legend>Client Information (ক্লায়েন্ট তথ্য)</legend>
                                        <div class="row g-3">
                                            <div class="col-md-1">
                                                <label class="form-label small fw-bold">Cliant ID</label>
                                                <asp:TextBox ID="txtCliantID" runat="server" ReadOnly="true" CssClass="form-control form-control-sm"></asp:TextBox>
                                            </div>

                                            <div class="col-md-2">
                                                <label class="form-label small fw-bold req">File No (ফাইল নং)</label>
                                                <asp:TextBox ID="txtFileNo" runat="server" CssClass="form-control form-control-sm" placeholder="File No"></asp:TextBox>
                                                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtFileNo"
                                                    ErrorMessage="Please enter the File" CssClass="text-danger small" Display="Dynamic" ValidationGroup="ClientForm" />
                                            </div>

                                            <div class="col-md-3">
                                                <label class="form-label small fw-bold req">Client Name English (ক্লায়েন্ট নাম)</label>
                                                <asp:TextBox ID="txtClientName" runat="server" CssClass="form-control form-control-sm" placeholder="Full name"></asp:TextBox>
                                                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtClientName"
                                                    ErrorMessage="Please enter the client name" CssClass="text-danger small" Display="Dynamic" ValidationGroup="ClientForm" />
                                            </div>

                                            <div class="col-md-3">
                                                <label class="form-label small fw-bold req">Client Name Bangla(ক্লায়েন্ট নাম)</label>
                                                <asp:TextBox ID="txtClientNameBangla" runat="server" CssClass="form-control form-control-sm" placeholder="Full name Bangla"></asp:TextBox>
                                                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtClientNameBangla"
                                                    ErrorMessage="Please enter the client name in Bangla" CssClass="text-danger small" Display="Dynamic" ValidationGroup="ClientForm" />
                                            </div>

                                            <div class="col-md-3">
                                                <label class="form-label small fw-bold">Father's Name English (বাবার নাম)</label>
                                                <asp:TextBox ID="txtClientFatherName" runat="server" CssClass="form-control form-control-sm" placeholder="Father's Name English"></asp:TextBox>
                                            </div>

                                            <div class="col-md-3">
                                                <label class="form-label small fw-bold">Father's Name Bangla (বাবার নাম)</label>
                                                <asp:TextBox ID="txtClientFatherNameBangla" runat="server" CssClass="form-control form-control-sm" placeholder="Father's Name Bangla"></asp:TextBox>
                                            </div>
                                            
                                            <div class="col-md-3">
                                                <label class="form-label small fw-bold">Mother's Name English (মায়ের নাম)</label>
                                                <asp:TextBox ID="txtClientMother" runat="server" CssClass="form-control form-control-sm" placeholder="Mother's Name English"></asp:TextBox>
                                            </div>
                                            
                                            <div class="col-md-3">
                                                <label class="form-label small fw-bold">Mother's Name Bangla (মায়ের নাম)</label>
                                                <asp:TextBox ID="txtClientMotherBangla" runat="server" CssClass="form-control form-control-sm" placeholder="Mother's Name Bangla"></asp:TextBox>
                                            </div>
                                            <div class="col-md-3">
                                                <label class="form-label small fw-bold req">Client Mobile-1 (ক্লায়েন্ট মোবাইল)</label>
                                                <asp:TextBox ID="txtClientPhone" runat="server" CssClass="form-control form-control-sm" placeholder="017xxxxxxxx"></asp:TextBox>
                                                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtClientPhone"
                                                    ErrorMessage="Please enter the client's mobile number" CssClass="text-danger small" Display="Dynamic" ValidationGroup="ClientForm" />
                                            </div>
                                            
                                            <div class="col-md-3">
                                                <label class="form-label small fw-bold">Client Mobile-2 (ক্লায়েন্ট মোবাইল)</label>
                                                <asp:TextBox ID="txtClientPhone2" runat="server" CssClass="form-control form-control-sm" placeholder="017xxxxxxxx"></asp:TextBox>
                                            </div>
                                            
                                            <div class="col-md-3">
                                                <label class="form-label small fw-bold">Client Mobile-3 (ক্লায়েন্ট মোবাইল)</label>
                                                <asp:TextBox ID="txtClientPhone3" runat="server" CssClass="form-control form-control-sm" placeholder="017xxxxxxxx"></asp:TextBox>
                                            </div>
                                            
                                            <div class="col-md-3">
                                                <label class="form-label small fw-bold">Client Mobile-4 (ক্লায়েন্ট মোবাইল)</label>
                                                <asp:TextBox ID="txtClientPhone4" runat="server" CssClass="form-control form-control-sm" placeholder="017xxxxxxxx"></asp:TextBox>
                                            </div>
                                            
                                            <div class="col-md-3">
                                                <label class="form-label small fw-bold">Client Mobile-5 (ক্লায়েন্ট মোবাইল)</label>
                                                <asp:TextBox ID="txtClientPhone5" runat="server" CssClass="form-control form-control-sm" placeholder="017xxxxxxxx"></asp:TextBox>
                                            </div>

                                            <div class="col-md-6">
                                                <label class="form-label small fw-bold">Present Address English (ক্লায়েন্ট বর্তমান ঠিকানা)</label>
                                                <asp:TextBox ID="txtClientAddress" runat="server" CssClass="form-control form-control-sm" TextMode="MultiLine" Rows="2" placeholder="Present Address English"></asp:TextBox>
                                            </div>

                                            <div class="col-md-6">
                                                <label class="form-label small fw-bold">Present Address Bangla (ক্লায়েন্ট বর্তমান ঠিকানা)</label>
                                                <asp:TextBox ID="txtClientAddressBangla" runat="server" CssClass="form-control form-control-sm" TextMode="MultiLine" Rows="2" placeholder="Present Address Bangla"></asp:TextBox>
                                            </div>
                                            
                                            <div class="col-md-6">
                                                <label class="form-label small fw-bold"> Parmanet Address English (ক্লায়েন্ট স্থায়ী ঠিকানা)</label>
                                                <asp:TextBox ID="txtParmanetAddress" runat="server" CssClass="form-control form-control-sm" TextMode="MultiLine" Rows="2" placeholder="Parmanet Address English"></asp:TextBox>
                                            </div>
                                            
                                            <div class="col-md-6">
                                                <label class="form-label small fw-bold"> Parmanet Address Bangla (ক্লায়েন্ট স্থায়ী ঠিকানা)</label>
                                                <asp:TextBox ID="txtParmanetAddressBangla" runat="server" CssClass="form-control form-control-sm" TextMode="MultiLine" Rows="2" placeholder="Parmanet Address Bangla"></asp:TextBox>
                                            </div>

                                            <!-- Photo upload + preview -->
                                            <div class="col-md-2">
                                                <label class="form-label small fw-bold">Client Photo (ছবি)</label>
                                                <div class="client-photo-box">
                                                    <asp:Image ID="imgClientPhotoPreview" runat="server"
                                                        CssClass="client-photo-preview"
                                                        ImageUrl="~/Images/no-photo.png" />
                                                    <asp:FileUpload ID="fuClientPhoto" runat="server"
                                                        CssClass="form-control form-control-sm"
                                                        onchange="previewClientPhoto(this, '<%= imgClientPhotoPreview.ClientID %>');" />
                                                    <asp:RegularExpressionValidator ID="revClientPhoto" runat="server"
                                                        ControlToValidate="fuClientPhoto"
                                                        ValidationExpression="^.+\.(jpg|jpeg|png|gif|JPG|JPEG|PNG|GIF)$"
                                                        ErrorMessage="Only image files are allowed (jpg, png, gif)"
                                                        CssClass="text-danger small" Display="Dynamic"
                                                        ValidationGroup="ClientForm" />
                                                </div>
                                            </div>
                                        </div>
                                    </fieldset>

                                    <asp:Label ID="lblMsg" runat="server" CssClass="d-block mb-2 text-center fw-bold" />
                                    <div class="d-flex gap-2 form-footer-actions">
                                        <asp:Button ID="btnSaveClient" runat="server" CssClass="btn btn-success px-4" Text="✅ Save Client (সংরক্ষণ করুন)" ValidationGroup="ClientForm" OnClick="btnSaveClient_Click" />
                                        <asp:Button ID="btnCancel" runat="server" CssClass="btn btn-secondary px-4" Text="Cancel (বাতিল)" CausesValidation="False" OnClick="btnCancel_Click" />
                                    </div>

                                </ContentTemplate>
                                <Triggers>
                                    <asp:PostBackTrigger ControlID="btnSaveClient" />
                                    <asp:PostBackTrigger ControlID="btnCancel" />
                                </Triggers>
                            </asp:UpdatePanel>
                        </div>
                    </div>
                </div>
            </asp:Panel>

        </div>
    </form>
</body>
</html>
