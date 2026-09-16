<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="AddCaseType.aspx.cs" Inherits="Avocate.CaseManagement.CasesInformation.AddCaseType" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Manage Case Type</title>
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet" />
</head>
<body class="bg-light">
    <form id="form1" runat="server">
        <div class="container mt-5">
            <h2 class="mb-4 text-center">Case Type Management (মামলার ধরন ব্যবস্থাপনা)</h2>
            
            <!-- Success/Error Message -->
            <asp:Label ID="lblMessage" runat="server" CssClass="mb-3 d-block" />

            <div class="row">
                <!-- বাম পাশ: ফর্ম (Create & Edit Mode) -->
                <div class="col-md-5">
                    <div class="card shadow-sm">
                        <div class="card-header bg-primary text-white">
                            <h5 class="mb-0" id="formHeader" runat="server">Add New Case Type</h5>
                        </div>
                        <div class="card-body">
                            
                            <!-- Hidden Field to store ID during Edit -->
                            <asp:HiddenField ID="hfCaseTypeId" runat="server" Value="0" />

                            <!-- Case Type Name -->
                            <div class="mb-3">
                                <label class="form-label fw-bold">Case Type Name (যেমন: Civil)</label>
                                <asp:TextBox ID="txtTypeName" runat="server" CssClass="form-control" placeholder="Enter Case Type Name" />
                            </div>

                            <!-- Case Type Code/Value -->
                            <div class="mb-3">
                                <label class="form-label fw-bold">Type Code/Value (যেমন: Civil)</label>
                                <asp:TextBox ID="txtTypeCode" runat="server" CssClass="form-control" placeholder="Enter Code or Value" />
                            </div>

                            <!-- Buttons -->
                            <div class="d-flex gap-2">
                                <asp:Button ID="btnSave" runat="server" Text="Save" CssClass="btn btn-success w-50" OnClick="btnSave_Click" />
                                <asp:Button ID="btnClear" runat="server" Text="Cancel / Reset" CssClass="btn btn-secondary w-50" OnClick="btnClear_Click" CausesValidation="false" />
                            </div>

                        </div>
                    </div>
                </div>

                <!-- ডান পাশ: লিস্ট (Gridview) -->
                <div class="col-md-7">
                    <div class="card shadow-sm">
                        <div class="card-header bg-secondary text-white">
                            <h5 class="mb-0">Existing Case Types List</h5>
                        </div>
                        <div class="card-body">
                            <div class="table-responsive">
                                <asp:GridView ID="gvCaseTypes" runat="server" CssClass="table table-striped table-bordered align-middle" 
                                    AutoGenerateColumns="False" DataKeyNames="Id" OnRowCommand="gvCaseTypes_RowCommand">
                                    <Columns>
                                        <asp:BoundField DataField="Id" HeaderText="ID" />
                                        <asp:BoundField DataField="TypeName" HeaderText="Case Type Name" />
                                        <asp:BoundField DataField="TypeCode" HeaderText="Code" />
                                        <asp:TemplateField HeaderText="Action">
                                            <ItemTemplate>
                                                <!-- Edit Button -->
                                                <asp:Button ID="btnEdit" runat="server" Text="Edit" CommandName="EditCase" 
                                                    CommandArgument='<%# Eval("Id") %>' CssClass="btn btn-sm btn-primary" />
                                            </ItemTemplate>
                                        </asp:TemplateField>
                                    </Columns>
                                </asp:GridView>
                            </div>
                        </div>
                    </div>
                </div>

            </div>
        </div>
    </form>
</body>
</html>