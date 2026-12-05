using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Web.UI.WebControls;

namespace Avocate.CaseManagement.CasesInformation
{
    public partial class PaymentReceiveForm : System.Web.UI.Page
    {
        // আপনার প্রজেক্টের DatabaseConnection class (openConnection() দিয়ে SqlConnection পাওয়া যায়)
        DatabaseConnection conn = new DatabaseConnection();
        private const string SessionUserKey = "UserName";

        // ------------------------------------------------------------------
        // ডাটাবেস অনুযায়ী আসল নাম (script.sql থেকে নেওয়া)
        //   ClientsTable = ক্লায়েন্ট টেবিল (স্কিমা techdefendersbd)
        //   CasesTable   = মামলার টেবিল
        //   CaseDateCol  = যে তারিখ দিয়ে "আজকের মামলা" ধরা হবে (পরবর্তী শুনানির তারিখ)
        // ------------------------------------------------------------------
        private const string ClientsTable = "[techdefendersbd].[Clients]";
        private const string CasesTable = "[dbo].[CaseEntries]";
        private const string CaseDateCol = "[NextHearingDate]";

        private string CurrentUser
        {
            get
            {
                string u = Convert.ToString(Session[SessionUserKey]);
                return string.IsNullOrWhiteSpace(u) ? "System" : u;
            }
        }

        // Delete বাটন দেখানোর নিয়ম — ডিফল্ট হিডেন। Admin রোল হলে true রিটার্ন করান।
        private bool CanDeletePayment()
        {
            return false;
        }

        // true = শুধু আজকের মামলা, false = সব ক্লায়েন্ট ও সব মামলা
        private bool TodayOnly
        {
            get { return rblMode.SelectedValue == "Today"; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                ShowList();
            }
        }

        // =================================================================
        // DATABASE HELPERS (stored procedure caller)
        // =================================================================
        private static SqlParameter P(string name, object value)
        {
            return new SqlParameter(name, value ?? DBNull.Value);
        }

        private static object DbStr(string s)
        {
            return string.IsNullOrWhiteSpace(s) ? (object)DBNull.Value : s.Trim();
        }

        /// <summary>নতুন connection নেয় এবং নিশ্চিত করে যে সেটি Open আছে।</summary>
        private SqlConnection GetOpenConnection()
        {
            SqlConnection c = conn.openConnection();
            if (c.State != ConnectionState.Open) c.Open();
            return c;
        }

        /// <summary>Stored procedure চালিয়ে DataTable ফেরত দেয়।</summary>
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

        /// <summary>Inline SQL চালিয়ে DataTable ফেরত দেয় (parameter সহ)।</summary>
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

        /// <summary>Stored procedure চালায় (Insert/Update/Delete)।</summary>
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

                DataTable dt = ExecTable("dbo.Pro_PaymentReceive_List",
                    P("@ClientName", txtFilterClientName.Text.Trim()),
                    P("@Phone", txtFilterClientPhone.Text.Trim()),
                    P("@ReceiptNo", txtFilterReceiptNo.Text.Trim()),
                    P("@FromDate", pFrom),
                    P("@ToDate", pTo));

                decimal total = 0;
                foreach (DataRow r in dt.Rows)
                {
                    total += Convert.ToDecimal(r["Amount"]);
                }

                gvPaymentList.DataSource = dt;
                gvPaymentList.DataBind();
                lblTotalAmount.Text = total.ToString("N2");
            }
            catch (Exception ex)
            {
                ShowMsg(lblListMsg, "Error: " + Server.HtmlEncode(ex.Message), false);
            }
        }

        protected void gvPaymentList_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            if (e.Row.RowType == DataControlRowType.DataRow)
            {
                LinkButton del = (LinkButton)e.Row.FindControl("lnkDeletePayment");
                if (del != null) del.Visible = CanDeletePayment();
            }
        }

        protected void gvPaymentList_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            int paymentId;
            if (!int.TryParse(Convert.ToString(e.CommandArgument), out paymentId)) return;

            if (e.CommandName == "EditPayment")
            {
                LoadPaymentForEdit(paymentId);
            }
            else if (e.CommandName == "DeletePayment")
            {
                DeletePayment(paymentId);
            }
        }

        // =================================================================
        // 2. ADD / EDIT FORM
        // =================================================================
        protected void btnAddNewPayment_Click(object sender, EventArgs e)
        {
            try
            {
                ClearForm();          // মোড = Today (ডিফল্ট)
                LoadClients();        // আজকের মামলা আছে এমন ক্লায়েন্ট
                LoadCases(0);
                txtPaymentDate.Text = DateTime.Today.ToString("yyyy-MM-dd");
                txtReceivedBy.Text = CurrentUser;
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
            hdnPaymentID.Value = "";
            txtReceiptNo.Text = "Auto (স্বয়ংক্রিয়)";
            txtPaymentDate.Text = "";
            txtAmount.Text = "";
            txtReferenceNo.Text = "";
            txtReceivedBy.Text = "";
            txtRemarks.Text = "";
            ddlPaymentType.SelectedIndex = 0;
            SetSelected(ddlPaymentMethod, "Cash");
            pnlSummary.Visible = false;
            lblMsg.Text = "";
            rblMode.SelectedValue = "Today";   // নতুন পেমেন্টে ডিফল্ট = আজকের মামলা
        }

        // ---------- Mode change (Today <-> All) ----------
        protected void rblMode_SelectedIndexChanged(object sender, EventArgs e)
        {
            try
            {
                LoadClients();
                LoadCases(0);
                pnlSummary.Visible = false;
                lblMsg.Text = "";
            }
            catch (Exception ex)
            {
                ShowMsg(lblMsg, "Error: " + Server.HtmlEncode(ex.Message), false);
            }
        }

        // ---------- Client / Case dropdown ----------
        private void LoadClients()
        {
            // NULL থাকলে যেন পুরো নাম ফাঁকা না হয় — তাই ISNULL/NULLIF
            string query = @"
                SELECT c.[ClientID],
                       ISNULL(c.[ClientName], '')
                       + ISNULL(' - ' + NULLIF(c.[FatherName], ''), '')
                       + ISNULL(' - ' + NULLIF(c.[MotherName], ''), '')
                       + ISNULL(' - ' + NULLIF(c.[Phone], ''), '') AS Client
                FROM " + ClientsTable + @" c ";

            DataTable dt;
            if (TodayOnly)
            {
                // শুধু যাদের আজকের তারিখে শুনানি আছে
                query += @"
                WHERE EXISTS (SELECT 1 FROM " + CasesTable + @" cs
                              WHERE cs.[ClientID] = c.[ClientID]
                                AND cs.[IsDeleted] = 0
                                AND CAST(cs." + CaseDateCol + @" AS date) = @Today)
                ORDER BY c.[ClientName]";
                dt = ExecQuery(query, P("@Today", DateTime.Today));
            }
            else
            {
                // সব ক্লায়েন্ট
                query += " ORDER BY c.[ClientName]";
                dt = ExecQuery(query);
            }

            ddlClient.DataSource = dt;
            ddlClient.DataTextField = "Client";
            ddlClient.DataValueField = "ClientID";
            ddlClient.DataBind();
            // value = "" (0 নয়) — যাতে ক্লায়েন্ট না বেছে Save করলে Required validator ধরতে পারে
            ddlClient.Items.Insert(0, new ListItem("-- Select Client (ক্লায়েন্ট বাছাই করুন) --", ""));
        }

        private void LoadCases(int clientId)
        {
            ddlCase.Items.Clear();
            ddlCase.Items.Add(new ListItem("-- General / No Case (কেস ছাড়া) --", ""));
            if (clientId <= 0) return;

            DataTable dt;
            if (TodayOnly)
            {
                // ঐ ক্লায়েন্টের শুধু আজকের তারিখের মামলা
                string q = "SELECT [CaseID], [CaseNo] FROM " + CasesTable +
                           " WHERE [ClientID] = @ClientID" +
                           " AND [IsDeleted] = 0" +
                           " AND CAST(" + CaseDateCol + " AS date) = @Today" +
                           " ORDER BY [CaseNo]";
                dt = ExecQuery(q, P("@ClientID", clientId), P("@Today", DateTime.Today));
            }
            else
            {
                // ঐ ক্লায়েন্টের সব মামলা (আগের SP)
                dt = ExecTable("dbo.Pro_PaymentReceive_CaseList", P("@ClientID", clientId));
            }

            foreach (DataRow r in dt.Rows)
            {
                ddlCase.Items.Add(new ListItem(Convert.ToString(r["CaseNo"]), Convert.ToString(r["CaseID"])));
            }
        }

        protected void ddlClient_SelectedIndexChanged(object sender, EventArgs e)
        {
            try
            {
                int clientId;
                int.TryParse(ddlClient.SelectedValue, out clientId);
                LoadCases(clientId);
                LoadSummary();
                lblMsg.Text = "";
            }
            catch (Exception ex)
            {
                ShowMsg(lblMsg, "Error: " + Server.HtmlEncode(ex.Message), false);
            }
        }

        protected void ddlCase_SelectedIndexChanged(object sender, EventArgs e)
        {
            try
            {
                LoadSummary();
            }
            catch (Exception ex)
            {
                ShowMsg(lblMsg, "Error: " + Server.HtmlEncode(ex.Message), false);
            }
        }

        // ---------- Fee summary (Total / Paid / Due) ----------
        private void LoadSummary()
        {
            int caseId;
            if (!int.TryParse(ddlCase.SelectedValue, out caseId))
            {
                pnlSummary.Visible = false;
                return;
            }

            int paymentId;
            int.TryParse(hdnPaymentID.Value, out paymentId); // Edit করার সময় বর্তমান পেমেন্ট বাদ যাবে

            DataTable dt = ExecTable("dbo.Pro_PaymentReceive_Summary",
                P("@CaseID", caseId),
                P("@ExcludePaymentID", paymentId));

            if (dt.Rows.Count == 0)
            {
                pnlSummary.Visible = false;
                return;
            }

            decimal fee = Convert.ToDecimal(dt.Rows[0]["TotalFee"]);
            decimal paid = Convert.ToDecimal(dt.Rows[0]["PaidSoFar"]);
            lblTotalFee.Text = fee.ToString("N2");
            lblPaidSoFar.Text = paid.ToString("N2");
            lblDue.Text = (fee - paid).ToString("N2");
            pnlSummary.Visible = true;
        }

        // ---------- Load for edit ----------
        private void LoadPaymentForEdit(int paymentId)
        {
            try
            {
                DataTable dt = ExecTable("dbo.Pro_PaymentReceive_GetByID", P("@PaymentID", paymentId));
                if (dt.Rows.Count == 0)
                {
                    ShowMsg(lblListMsg, "Payment not found (পেমেন্ট পাওয়া যায়নি)", false);
                    return;
                }

                DataRow r = dt.Rows[0];

                ClearForm();
                // Edit এর সময় সব ক্লায়েন্ট/মামলা লোড হবে, যাতে পুরনো পেমেন্টের ক্লায়েন্ট ও মামলা লিস্টে থাকে
                rblMode.SelectedValue = "All";

                hdnPaymentID.Value = paymentId.ToString();
                txtReceiptNo.Text = Convert.ToString(r["ReceiptNo"]);
                txtPaymentDate.Text = Convert.ToDateTime(r["PaymentDate"]).ToString("yyyy-MM-dd");
                txtAmount.Text = Convert.ToDecimal(r["Amount"]).ToString("0.00", CultureInfo.InvariantCulture);
                txtReferenceNo.Text = Convert.ToString(r["ReferenceNo"]);
                txtReceivedBy.Text = Convert.ToString(r["ReceivedBy"]);
                txtRemarks.Text = Convert.ToString(r["Remarks"]);

                string clientId = Convert.ToString(r["ClientID"]);
                string caseId = r["CaseID"] == DBNull.Value ? "" : Convert.ToString(r["CaseID"]);

                LoadClients();
                SetSelected(ddlClient, clientId);
                LoadCases(int.Parse(clientId));
                SetSelected(ddlCase, caseId);
                SetSelected(ddlPaymentType, Convert.ToString(r["PaymentType"]));
                SetSelected(ddlPaymentMethod, Convert.ToString(r["PaymentMethod"]));

                LoadSummary();
                ShowForm(true);
            }
            catch (Exception ex)
            {
                ShowMsg(lblListMsg, "Error: " + Server.HtmlEncode(ex.Message), false);
            }
        }

        // ---------- Save (Insert / Update) ----------
        protected void btnSavePayment_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            DateTime payDate;
            int clientId;
            decimal amount;

            if (!DateTime.TryParse(txtPaymentDate.Text, out payDate))
            {
                ShowMsg(lblMsg, "Invalid payment date (তারিখ সঠিক নয়)", false);
                return;
            }
            if (!int.TryParse(ddlClient.SelectedValue, out clientId))
            {
                ShowMsg(lblMsg, "Please select a client (ক্লায়েন্ট বাছাই করুন)", false);
                return;
            }
            if (!decimal.TryParse(txtAmount.Text.Trim(), NumberStyles.Number, CultureInfo.InvariantCulture, out amount) || amount <= 0)
            {
                ShowMsg(lblMsg, "Invalid amount (টাকার পরিমাণ সঠিক নয়)", false);
                return;
            }

            int paymentId;
            int.TryParse(hdnPaymentID.Value, out paymentId); // খালি হলে 0 = নতুন পেমেন্ট
            bool isEdit = paymentId > 0;

            object caseId = string.IsNullOrEmpty(ddlCase.SelectedValue) ? (object)DBNull.Value : int.Parse(ddlCase.SelectedValue);

            SqlParameter pSavedId = new SqlParameter("@SavedPaymentID", SqlDbType.Int) { Direction = ParameterDirection.Output };
            SqlParameter pReceipt = new SqlParameter("@ReceiptNo", SqlDbType.VarChar, 20) { Direction = ParameterDirection.Output };

            try
            {
                // ভ্যালিডেশন (amount, client/case মিল, non-cash এ রেফারেন্স) stored procedure এও আছে
                ExecNonQuery("dbo.Pro_PaymentReceive_Save",
                    P("@PaymentID", paymentId),
                    P("@PaymentDate", payDate.Date),
                    P("@ClientID", clientId),
                    P("@CaseID", caseId),
                    P("@PaymentType", ddlPaymentType.SelectedValue),
                    P("@PaymentMethod", ddlPaymentMethod.SelectedValue),
                    P("@Amount", amount),
                    P("@ReferenceNo", DbStr(txtReferenceNo.Text)),
                    P("@ReceivedBy", DbStr(txtReceivedBy.Text)),
                    P("@Remarks", DbStr(txtRemarks.Text)),
                    P("@User", CurrentUser),
                    pSavedId,
                    pReceipt);

                string receiptNo = Convert.ToString(pReceipt.Value);

                ShowForm(false);
                ShowList();
                ShowMsg(lblListMsg,
                    (isEdit ? "Payment updated (পেমেন্ট আপডেট হয়েছে)" : "Payment saved (পেমেন্ট সংরক্ষিত হয়েছে)") +
                    " — Receipt No: " + Server.HtmlEncode(receiptNo), true);
            }
            catch (SqlException ex)
            {
                // SP এর THROW মেসেজ (50001–50005) সরাসরি ইউজারকে দেখানো হচ্ছে
                ShowMsg(lblMsg, Server.HtmlEncode(ex.Message), false);
            }
            catch (Exception ex)
            {
                ShowMsg(lblMsg, "Error: " + Server.HtmlEncode(ex.Message), false);
            }
        }

        // ---------- Delete (soft delete) ----------
        private void DeletePayment(int paymentId)
        {
            if (!CanDeletePayment())
            {
                ShowMsg(lblListMsg, "You do not have permission to delete (মুছার অনুমতি নেই)", false);
                return;
            }

            try
            {
                ExecNonQuery("dbo.Pro_PaymentReceive_Delete",
                    P("@PaymentID", paymentId),
                    P("@User", CurrentUser));

                ShowList();
                ShowMsg(lblListMsg, "Payment deleted (পেমেন্ট মুছে ফেলা হয়েছে)", true);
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