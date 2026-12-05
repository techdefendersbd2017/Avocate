using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Web.UI.WebControls;

namespace Avocate.CaseManagement.CasesInformation
{
    public partial class ExpenseForm : System.Web.UI.Page
    {
        // আপনার প্রজেক্টের DatabaseConnection class (openConnection() দিয়ে SqlConnection পাওয়া যায়)
        DatabaseConnection conn = new DatabaseConnection();
        private const string SessionUserKey = "UserName";

        // ExpenseType মান: General = সাধারণ খরচ | Salary = মাসিক বেতন | Daily = দৈনিক পেমেন্ট
        private const string TypeGeneral = "General";
        private const string TypeSalary = "Salary";
        private const string TypeDaily = "Daily";

        private string CurrentUser
        {
            get
            {
                string u = Convert.ToString(Session[SessionUserKey]);
                return string.IsNullOrWhiteSpace(u) ? "System" : u;
            }
        }

        // Delete বাটন দেখানোর নিয়ম — ডিফল্ট হিডেন। Admin রোল হলে true রিটার্ন করান।
        private bool CanDeleteExpense()
        {
            return false;
        }

        private string CurrentType
        {
            get { return rblType.SelectedValue; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                ShowList();
            }
        }

        // =================================================================
        // DATABASE HELPERS
        // =================================================================
        private static SqlParameter P(string name, object value)
        {
            return new SqlParameter(name, value ?? DBNull.Value);
        }

        private static object DbStr(string s)
        {
            return string.IsNullOrWhiteSpace(s) ? (object)DBNull.Value : s.Trim();
        }

        private SqlConnection GetOpenConnection()
        {
            SqlConnection c = conn.openConnection();
            if (c.State != ConnectionState.Open) c.Open();
            return c;
        }

        private DataTable ExecTable(string procName, params SqlParameter[] parameters)
        {
            DataTable dt = new DataTable();
            SqlConnection c = null;
            try
            {
                c = GetOpenConnection();
                using (SqlCommand cmd = new SqlCommand(procName, c))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    if (parameters != null) cmd.Parameters.AddRange(parameters);
                    using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                    {
                        da.Fill(dt);
                    }
                }
            }
            finally
            {
                if (c != null && c.State == ConnectionState.Open) c.Close();
            }
            return dt;
        }

        private DataTable ExecQuery(string sql, params SqlParameter[] parameters)
        {
            DataTable dt = new DataTable();
            SqlConnection c = null;
            try
            {
                c = GetOpenConnection();
                using (SqlCommand cmd = new SqlCommand(sql, c))
                {
                    if (parameters != null) cmd.Parameters.AddRange(parameters);
                    using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                    {
                        da.Fill(dt);
                    }
                }
            }
            finally
            {
                if (c != null && c.State == ConnectionState.Open) c.Close();
            }
            return dt;
        }

        private void ExecNonQuery(string procName, params SqlParameter[] parameters)
        {
            SqlConnection c = null;
            try
            {
                c = GetOpenConnection();
                using (SqlCommand cmd = new SqlCommand(procName, c))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    if (parameters != null) cmd.Parameters.AddRange(parameters);
                    cmd.ExecuteNonQuery();
                }
            }
            finally
            {
                if (c != null && c.State == ConnectionState.Open) c.Close();
            }
        }

        // =================================================================
        // 1. LIST
        // =================================================================
        protected void btnShow_Click(object sender, EventArgs e)
        {
            ShowList();
        }

        private void ShowList()
        {
            try
            {
                DateTime from, to;
                object pFrom = DateTime.TryParse(txtFilterFromDate.Text, out from) ? (object)from.Date : DBNull.Value;
                object pTo = DateTime.TryParse(txtFilterToDate.Text, out to) ? (object)to.Date : DBNull.Value;

                DataTable dt = ExecTable("dbo.Pro_Expense_List",
                    P("@ExpenseType", ddlFilterType.SelectedValue),
                    P("@Name", txtFilterName.Text.Trim()),
                    P("@VoucherNo", txtFilterVoucherNo.Text.Trim()),
                    P("@FromDate", pFrom),
                    P("@ToDate", pTo));

                decimal total = 0;
                foreach (DataRow r in dt.Rows)
                {
                    total += Convert.ToDecimal(r["Amount"]);
                }

                gvExpenseList.DataSource = dt;
                gvExpenseList.DataBind();
                lblTotalAmount.Text = total.ToString("N2");
            }
            catch (Exception ex)
            {
                ShowMsg(lblListMsg, "Error: " + Server.HtmlEncode(ex.Message), false);
            }
        }

        protected void gvExpenseList_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            if (e.Row.RowType == DataControlRowType.DataRow)
            {
                LinkButton del = (LinkButton)e.Row.FindControl("lnkDeleteExpense");
                if (del != null) del.Visible = CanDeleteExpense();
            }
        }

        protected void gvExpenseList_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            int expenseId;
            if (!int.TryParse(Convert.ToString(e.CommandArgument), out expenseId)) return;

            if (e.CommandName == "EditExpense")
            {
                LoadExpenseForEdit(expenseId);
            }
            else if (e.CommandName == "DeleteExpense")
            {
                DeleteExpense(expenseId);
            }
        }

        // =================================================================
        // 2. ADD / EDIT FORM
        // =================================================================
        protected void btnAddNewExpense_Click(object sender, EventArgs e)
        {
            try
            {
                ClearForm();               // ধরন = General (ডিফল্ট)
                LoadCategories();
                LoadEmployees(0);
                ApplyTypeUI();
                txtExpenseDate.Text = DateTime.Today.ToString("yyyy-MM-dd");
                txtPaidBy.Text = CurrentUser;
                ShowForm(true);
            }
            catch (Exception ex)
            {
                ShowMsg(lblListMsg, "Error: " + Server.HtmlEncode(ex.Message), false);
            }
        }

        protected void btnBackToList_Click(object sender, EventArgs e)
        {
            ShowForm(false);
        }

        protected void btnCancel_Click(object sender, EventArgs e)
        {
            ShowForm(false);
        }

        private void ShowForm(bool showForm)
        {
            pnlDetails.Visible = showForm;
            pnlList.Visible = !showForm;
        }

        private void ClearForm()
        {
            hdnExpenseID.Value = "";
            txtVoucherNo.Text = "Auto (স্বয়ংক্রিয়)";
            txtExpenseDate.Text = "";
            txtSalaryMonth.Text = "";
            txtPaidTo.Text = "";
            txtAmount.Text = "";
            txtReferenceNo.Text = "";
            txtPaidBy.Text = "";
            txtRemarks.Text = "";
            SetSelected(ddlPaymentMethod, "Cash");
            pnlSummary.Visible = false;
            lblMsg.Text = "";
            rblType.SelectedValue = TypeGeneral;
        }

        // ---------- ধরন অনুযায়ী ফিল্ড দেখানো/লুকানো ----------
        private void ApplyTypeUI()
        {
            string t = CurrentType;
            pnlPaidTo.Visible = (t == TypeGeneral);
            pnlEmployee.Visible = (t != TypeGeneral);
            pnlSalaryMonth.Visible = (t == TypeSalary);
            pnlCategory.Visible = (t != TypeSalary);       // বেতনে খাত স্বয়ংক্রিয় = "Monthly Salary"
            if (t != TypeSalary) pnlSummary.Visible = false;
        }

        protected void rblType_SelectedIndexChanged(object sender, EventArgs e)
        {
            try
            {
                LoadCategories();
                ApplyTypeUI();
                lblMsg.Text = "";

                if (CurrentType == TypeSalary && string.IsNullOrEmpty(txtSalaryMonth.Text))
                {
                    txtSalaryMonth.Text = DateTime.Today.ToString("yyyy-MM");
                }
                LoadSummary(false);
            }
            catch (Exception ex)
            {
                ShowMsg(lblMsg, "Error: " + Server.HtmlEncode(ex.Message), false);
            }
        }

        // ---------- Category dropdown (ধরন অনুযায়ী) ----------
        private void LoadCategories()
        {
            ddlCategory.Items.Clear();
            ddlCategory.Items.Add(new ListItem("-- Select Category (খাত বাছাই করুন) --", ""));

            if (CurrentType == TypeGeneral)
            {
                ddlCategory.Items.Add(new ListItem("Office Rent (অফিস ভাড়া)", "Office Rent"));
                ddlCategory.Items.Add(new ListItem("Electricity Bill (বিদ্যুৎ বিল)", "Electricity Bill"));
                ddlCategory.Items.Add(new ListItem("Internet & Phone (ইন্টারনেট ও ফোন)", "Internet & Phone"));
                ddlCategory.Items.Add(new ListItem("Stationery (স্টেশনারি)", "Stationery"));
                ddlCategory.Items.Add(new ListItem("Court Expense (আদালত খরচ)", "Court Expense"));
                ddlCategory.Items.Add(new ListItem("Transport (যাতায়াত)", "Transport"));
                ddlCategory.Items.Add(new ListItem("Refreshment (আপ্যায়ন)", "Refreshment"));
                ddlCategory.Items.Add(new ListItem("Maintenance (মেরামত)", "Maintenance"));
                ddlCategory.Items.Add(new ListItem("Other (অন্যান্য)", "Other"));
            }
            else if (CurrentType == TypeDaily)
            {
                ddlCategory.Items.Add(new ListItem("Daily Wage (দৈনিক মজুরি)", "Daily Wage"));
                ddlCategory.Items.Add(new ListItem("Tiffin / Food (টিফিন/খাবার)", "Tiffin / Food"));
                ddlCategory.Items.Add(new ListItem("Transport Allowance (যাতায়াত ভাতা)", "Transport Allowance"));
                ddlCategory.Items.Add(new ListItem("Advance (অগ্রিম)", "Advance"));
                ddlCategory.Items.Add(new ListItem("Bonus (বোনাস)", "Bonus"));
                ddlCategory.Items.Add(new ListItem("Other (অন্যান্য)", "Other"));
            }
        }

        // ---------- Employee dropdown ----------
        private void LoadEmployees(int includeEmployeeId)
        {
            DataTable dt = ExecQuery(@"
                SELECT e.[EmployeeID],
                       e.[EmployeeName]
                       + ISNULL(' - ' + NULLIF(e.[Designation], ''), '')
                       + ISNULL(' - ' + NULLIF(e.[Mobile], ''), '') AS Employee
                FROM [dbo].[Employees] e
                WHERE e.[IsDeleted] = 0
                  AND (e.[IsActive] = 1 OR e.[EmployeeID] = @Inc)
                ORDER BY e.[EmployeeName]",
                P("@Inc", includeEmployeeId));

            ddlEmployee.DataSource = dt;
            ddlEmployee.DataTextField = "Employee";
            ddlEmployee.DataValueField = "EmployeeID";
            ddlEmployee.DataBind();
            ddlEmployee.Items.Insert(0, new ListItem("-- Select Employee (কর্মচারী বাছাই করুন) --", ""));
        }

        protected void ddlEmployee_SelectedIndexChanged(object sender, EventArgs e)
        {
            try
            {
                LoadSummary(true);
                lblMsg.Text = "";
            }
            catch (Exception ex)
            {
                ShowMsg(lblMsg, "Error: " + Server.HtmlEncode(ex.Message), false);
            }
        }

        protected void txtSalaryMonth_TextChanged(object sender, EventArgs e)
        {
            try
            {
                LoadSummary(true);
                lblMsg.Text = "";
            }
            catch (Exception ex)
            {
                ShowMsg(lblMsg, "Error: " + Server.HtmlEncode(ex.Message), false);
            }
        }

        // ---------- বেতনের সারাংশ (মাসিক বেতন / আগে দেওয়া / বাকি) ----------
        // autoFillAmount = true হলে Amount ফাঁকা থাকলে বাকি টাকা বসিয়ে দেবে
        private void LoadSummary(bool autoFillAmount)
        {
            pnlSummary.Visible = false;
            if (CurrentType != TypeSalary) return;

            int employeeId;
            DateTime month;
            if (!int.TryParse(ddlEmployee.SelectedValue, out employeeId)) return;
            if (!DateTime.TryParseExact(txtSalaryMonth.Text.Trim(), "yyyy-MM", CultureInfo.InvariantCulture, DateTimeStyles.None, out month)) return;

            int expenseId;
            int.TryParse(hdnExpenseID.Value, out expenseId);   // Edit করার সময় বর্তমান রেকর্ড বাদ যাবে

            DataTable dt = ExecTable("dbo.Pro_Expense_SalarySummary",
                P("@EmployeeID", employeeId),
                P("@SalaryMonth", month),
                P("@ExcludeExpenseID", expenseId));

            if (dt.Rows.Count == 0) return;

            decimal salary = Convert.ToDecimal(dt.Rows[0]["MonthlySalary"]);
            decimal paid = Convert.ToDecimal(dt.Rows[0]["PaidSoFar"]);
            decimal remaining = salary - paid;

            lblSalary.Text = salary.ToString("N2");
            lblPaidSoFar.Text = paid.ToString("N2");
            lblRemaining.Text = remaining.ToString("N2");
            pnlSummary.Visible = true;

            if (autoFillAmount && string.IsNullOrWhiteSpace(txtAmount.Text) && remaining > 0)
            {
                txtAmount.Text = remaining.ToString("0.00", CultureInfo.InvariantCulture);
            }
        }

        // ---------- Load for edit ----------
        private void LoadExpenseForEdit(int expenseId)
        {
            try
            {
                DataTable dt = ExecTable("dbo.Pro_Expense_GetByID", P("@ExpenseID", expenseId));
                if (dt.Rows.Count == 0)
                {
                    ShowMsg(lblListMsg, "Expense not found (খরচ পাওয়া যায়নি)", false);
                    return;
                }

                DataRow r = dt.Rows[0];

                ClearForm();
                rblType.SelectedValue = Convert.ToString(r["ExpenseType"]);

                hdnExpenseID.Value = expenseId.ToString();
                txtVoucherNo.Text = Convert.ToString(r["VoucherNo"]);
                txtExpenseDate.Text = Convert.ToDateTime(r["ExpenseDate"]).ToString("yyyy-MM-dd");
                txtAmount.Text = Convert.ToDecimal(r["Amount"]).ToString("0.00", CultureInfo.InvariantCulture);
                txtReferenceNo.Text = Convert.ToString(r["ReferenceNo"]);
                txtPaidBy.Text = Convert.ToString(r["PaidBy"]);
                txtRemarks.Text = Convert.ToString(r["Remarks"]);
                txtPaidTo.Text = Convert.ToString(r["PaidTo"]);

                if (r["SalaryMonth"] != DBNull.Value)
                    txtSalaryMonth.Text = Convert.ToDateTime(r["SalaryMonth"]).ToString("yyyy-MM");

                int empId = r["EmployeeID"] == DBNull.Value ? 0 : Convert.ToInt32(r["EmployeeID"]);

                LoadCategories();
                LoadEmployees(empId);
                ApplyTypeUI();

                SetSelected(ddlCategory, Convert.ToString(r["Category"]));
                if (empId > 0) SetSelected(ddlEmployee, empId.ToString());
                SetSelected(ddlPaymentMethod, Convert.ToString(r["PaymentMethod"]));

                LoadSummary(false);
                ShowForm(true);
            }
            catch (Exception ex)
            {
                ShowMsg(lblListMsg, "Error: " + Server.HtmlEncode(ex.Message), false);
            }
        }

        // ---------- Save (Insert / Update) ----------
        protected void btnSaveExpense_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            DateTime expDate;
            decimal amount;

            if (!DateTime.TryParse(txtExpenseDate.Text, out expDate))
            {
                ShowMsg(lblMsg, "Invalid date (তারিখ সঠিক নয়)", false);
                return;
            }
            if (!decimal.TryParse(txtAmount.Text.Trim(), NumberStyles.Number, CultureInfo.InvariantCulture, out amount) || amount <= 0)
            {
                ShowMsg(lblMsg, "Invalid amount (টাকার পরিমাণ সঠিক নয়)", false);
                return;
            }

            string type = CurrentType;
            object employeeId = DBNull.Value;
            object salaryMonth = DBNull.Value;
            object paidTo = DBNull.Value;
            string category;

            if (type == TypeGeneral)
            {
                category = ddlCategory.SelectedValue;
                paidTo = DbStr(txtPaidTo.Text);
            }
            else
            {
                int empId;
                if (!int.TryParse(ddlEmployee.SelectedValue, out empId))
                {
                    ShowMsg(lblMsg, "Please select an employee (কর্মচারী বাছাই করুন)", false);
                    return;
                }
                employeeId = empId;

                if (type == TypeSalary)
                {
                    DateTime month;
                    if (!DateTime.TryParseExact(txtSalaryMonth.Text.Trim(), "yyyy-MM", CultureInfo.InvariantCulture, DateTimeStyles.None, out month))
                    {
                        ShowMsg(lblMsg, "Invalid salary month (বেতনের মাস সঠিক নয়)", false);
                        return;
                    }
                    salaryMonth = month;
                    category = "Monthly Salary";
                }
                else
                {
                    category = ddlCategory.SelectedValue;
                }
            }

            if (string.IsNullOrWhiteSpace(category))
            {
                ShowMsg(lblMsg, "Please select a category (খাত বাছাই করুন)", false);
                return;
            }

            int expenseId;
            int.TryParse(hdnExpenseID.Value, out expenseId);   // খালি হলে 0 = নতুন খরচ
            bool isEdit = expenseId > 0;

            SqlParameter pSavedId = new SqlParameter("@SavedExpenseID", SqlDbType.Int) { Direction = ParameterDirection.Output };
            SqlParameter pVoucher = new SqlParameter("@VoucherNo", SqlDbType.VarChar, 20) { Direction = ParameterDirection.Output };

            try
            {
                // ভ্যালিডেশন (বেতনের সীমা, যোগদানের আগের মাস, non-cash এ রেফারেন্স) stored procedure এও আছে
                ExecNonQuery("dbo.Pro_Expense_Save",
                    P("@ExpenseID", expenseId),
                    P("@ExpenseDate", expDate.Date),
                    P("@ExpenseType", type),
                    P("@Category", category),
                    P("@EmployeeID", employeeId),
                    P("@SalaryMonth", salaryMonth),
                    P("@PaidTo", paidTo),
                    P("@PaymentMethod", ddlPaymentMethod.SelectedValue),
                    P("@Amount", amount),
                    P("@ReferenceNo", DbStr(txtReferenceNo.Text)),
                    P("@PaidBy", DbStr(txtPaidBy.Text)),
                    P("@Remarks", DbStr(txtRemarks.Text)),
                    P("@User", CurrentUser),
                    pSavedId,
                    pVoucher);

                string voucherNo = Convert.ToString(pVoucher.Value);

                ShowForm(false);
                ShowList();
                ShowMsg(lblListMsg,
                    (isEdit ? "Expense updated (খরচ আপডেট হয়েছে)" : "Expense saved (খরচ সংরক্ষিত হয়েছে)") +
                    " — Voucher No: " + Server.HtmlEncode(voucherNo), true);
            }
            catch (SqlException ex)
            {
                // SP এর THROW মেসেজ (50011–50018) সরাসরি ইউজারকে দেখানো হচ্ছে
                ShowMsg(lblMsg, Server.HtmlEncode(ex.Message), false);
            }
            catch (Exception ex)
            {
                ShowMsg(lblMsg, "Error: " + Server.HtmlEncode(ex.Message), false);
            }
        }

        // ---------- Delete (soft delete) ----------
        private void DeleteExpense(int expenseId)
        {
            if (!CanDeleteExpense())
            {
                ShowMsg(lblListMsg, "You do not have permission to delete (মুছার অনুমতি নেই)", false);
                return;
            }

            try
            {
                ExecNonQuery("dbo.Pro_Expense_Delete",
                    P("@ExpenseID", expenseId),
                    P("@User", CurrentUser));

                ShowList();
                ShowMsg(lblListMsg, "Expense deleted (খরচ মুছে ফেলা হয়েছে)", true);
            }
            catch (Exception ex)
            {
                ShowMsg(lblListMsg, "Error: " + Server.HtmlEncode(ex.Message), false);
            }
        }

        // =================================================================
        // Helpers
        // =================================================================
        private static void SetSelected(DropDownList ddl, string value)
        {
            ddl.ClearSelection();
            ListItem item = ddl.Items.FindByValue(value ?? "");
            if (item != null) item.Selected = true;
        }

        private static void ShowMsg(Label lbl, string text, bool success)
        {
            lbl.Text = text;
            lbl.CssClass = "d-block mb-2 text-center fw-bold " + (success ? "text-success" : "text-danger");
        }
    }
}