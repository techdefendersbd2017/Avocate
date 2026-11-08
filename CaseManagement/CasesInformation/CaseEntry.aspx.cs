using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Avocate.CaseManagement.CasesInformation
{
    public partial class CaseEntry : System.Web.UI.Page
    {
        SqlConnection con;
        DatabaseConnection conn = new DatabaseConnection();

        string clientIds;

        protected void Page_Load(object sender, EventArgs e)
        {
            // Dashboard (TodayOnly=1) থেকে এলে শুধু Next Hearing Date, Show ও গ্রিড দেখাবে
            if (Request.QueryString["TodayOnly"] == "1")
            {
                form1.Attributes["class"] = "today-only";
            }

            if (!IsPostBack)
            {
                LoadCaseTypes();
                showCase();
                string clientIdParam = Request.QueryString["ClientID"];
                string mode = Request.QueryString["Mode"];

                clientIds = clientIdParam;

                if (!string.IsNullOrEmpty(clientIdParam) && int.TryParse(clientIdParam, out int clientId))
                {
                    if (mode == "Add")
                    {
                        // ------- Step 2 ফর্ম খুলে ক্লায়েন্ট প্রি-লোড করা -------
                        LoadSelectedClientSummary(clientId);
                        hdnClientID.Value = clientId.ToString();

                        pnlList.Visible = false;
                        pnlDetails.Visible = true;
                    }
                    else
                    {
                        // ------- ViewCase / ডিফল্ট: লিস্ট প্যানেল, ক্লায়েন্ট দিয়ে ফিল্টার করা -------
                        txtFilterClientName.Text = GetClientNameById(clientId);

                        pnlList.Visible = true;
                        pnlDetails.Visible = false;

                        BindCaseGrid(clientId);
                    }
                }
                else
                {
                    // কোনো ClientID ছাড়া সরাসরি পেজ ওপেন হলে সাধারণ লিস্ট
                    pnlList.Visible = true;
                    pnlDetails.Visible = false;

                    if (Request.QueryString["TodayOnly"] == "1")
                    {
                        // Dashboard থেকে অটো-ওপেন: আজকের তারিখ ফিল্টারে বসিয়ে সার্চ করা
                        txtFilterNextDate.Text = DateTime.Today.ToString("yyyy-MM-dd");
                        showCase();
                    }
                    else
                    {
                        // মেনু লিংক থেকে এলে আগের মতোই
                        BindCaseGrid(null);
                    }
                }
            }
        }

        private void LoadCaseTypes()
        {
            try
            {
                con = conn.openConnection();
                string query = "SELECT * FROM CaseTypes ORDER BY TypeName";
                using (SqlCommand cmd = new SqlCommand(query, con))
                {
                    SqlDataAdapter da = new SqlDataAdapter(cmd);
                    DataTable dt = new DataTable();
                    da.Fill(dt);

                    // --- Filter dropdown (list panel) ---
                    ddlFilterCaseType.DataSource = dt;
                    ddlFilterCaseType.DataTextField = "TypeName";
                    ddlFilterCaseType.DataValueField = "Id";
                    ddlFilterCaseType.DataBind();
                    ddlFilterCaseType.Items.Insert(0, new ListItem("--All Type--", "0"));

                    // --- Case Entry form dropdown (Add/Edit) ---
                    ddlCaseType.DataSource = dt;
                    ddlCaseType.DataTextField = "TypeName";
                    ddlCaseType.DataValueField = "Id";
                    ddlCaseType.DataBind();
                    ddlCaseType.Items.Insert(0, new ListItem("--Select Case Type--", "0"));
                }
            }
            catch (Exception ex)
            {
                lblMsg.Text = ex.Message;
            }
            finally
            {
                if (con != null && con.State == ConnectionState.Open) con.Close();
            }
        }

        // ক্লায়েন্টের তথ্য টেনে এনে Step 2 এর উপরের entry-row (নাম + ফোন) এ বসায়
        private void LoadSelectedClientSummary(int clientId)
        {
            SqlConnection con = null;
            try
            {
                con = conn.openConnection();
                using (SqlCommand cmd = new SqlCommand("[techdefendersbd].[Pro_Clients_Search]", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@ClientID", clientId);
                    cmd.Parameters.AddWithValue("@ClientName", DBNull.Value);
                    cmd.Parameters.AddWithValue("@FatherName", DBNull.Value);
                    cmd.Parameters.AddWithValue("@Phone", DBNull.Value);

                    using (SqlDataReader rdr = cmd.ExecuteReader())
                    {
                        if (rdr.Read())
                        {
                            lblSelectedClientName.Text = rdr["ClientName"].ToString();
                            lblSelectedClientPhone.Text = rdr["Phone"] != DBNull.Value
                                ? "(" + rdr["Phone"].ToString() + ")"
                                : "";
                        }
                        else
                        {
                            lblSelectedClientName.Text = "—";
                            lblSelectedClientPhone.Text = "";
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                lblMsg.ForeColor = System.Drawing.Color.Red;
                lblMsg.Text = ex.Message;
            }
            finally
            {
                if (con != null && con.State != ConnectionState.Closed) con.Close();
            }
        }

        // শুধু নাম দরকার হলে (ফিল্টার বক্সে বসানোর জন্য) — একই SP পুনরায় ব্যবহার
        private string GetClientNameById(int clientId)
        {
            string name = "";
            SqlConnection con = null;
            try
            {
                con = conn.openConnection();
                using (SqlCommand cmd = new SqlCommand("[techdefendersbd].[Pro_Clients_Search]", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@ClientID", clientId);
                    cmd.Parameters.AddWithValue("@ClientName", DBNull.Value);
                    cmd.Parameters.AddWithValue("@FatherName", DBNull.Value);
                    cmd.Parameters.AddWithValue("@Phone", DBNull.Value);

                    using (SqlDataReader rdr = cmd.ExecuteReader())
                    {
                        if (rdr.Read())
                        {
                            name = rdr["ClientName"].ToString();
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                lblMsg.ForeColor = System.Drawing.Color.Red;
                lblMsg.Text = ex.Message;
            }
            finally
            {
                if (con != null && con.State != ConnectionState.Closed) con.Close();
            }
            return name;
        }

        private void BindCaseGrid(int? clientId = null)
        {
            SqlConnection con = null;
            try
            {
                con = conn.openConnection();
                using (SqlCommand cmd = new SqlCommand("usp_CaseSearchByClientID", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;

                    cmd.Parameters.AddWithValue("@ClientID", (object)clientId ?? DBNull.Value);

                    using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                    {
                        DataTable dt = new DataTable();
                        da.Fill(dt);
                        gvCaseList.DataSource = dt;
                        gvCaseList.DataBind();
                    }
                }
            }
            catch (Exception ex)
            {
                lblMsg.ForeColor = System.Drawing.Color.Red;
                lblMsg.Text = ex.Message;
            }
            finally
            {
                if (con != null && con.State != ConnectionState.Closed) con.Close();
            }
        }

        private void LoadClientAndOpenCaseForm(int clientId)
        {
            ClientInfo client = GetClientById(clientId);

            if (client == null)
            {
                lblMsg.CssClass = "d-block mb-2 text-center fw-bold text-danger";
                lblMsg.Text = "Client not found (ক্লায়েন্ট খুঁজে পাওয়া যায়নি)";

                pnlList.Visible = true;
                pnlDetails.Visible = false;
                return;
            }

            hdnClientID.Value = client.ClientID.ToString();
            lblSelectedClientName.Text = client.ClientName;
            lblSelectedClientPhone.Text = string.IsNullOrEmpty(client.Phone)
                ? ""
                : " | " + client.Phone;

            hdnCaseID.Value = "";
            ClearCaseFormFields();

            pnlList.Visible = false;
            pnlDetails.Visible = true;
        }

        private ClientInfo GetClientById(int clientId)
        {
            ClientInfo client = null;

            try
            {
                con = conn.openConnection();

                const string query = @"
            SELECT ClientID, ClientName, FatherName, Phone, Address
            FROM Clients
            WHERE ClientID = @ClientID";

                using (SqlCommand cmd = new SqlCommand(query, con))
                {
                    cmd.Parameters.Add("@ClientID", SqlDbType.Int).Value = clientId;

                    using (SqlDataReader reader = cmd.ExecuteReader())
                    {
                        if (reader.Read())
                        {
                            client = new ClientInfo
                            {
                                ClientID = Convert.ToInt32(reader["ClientID"]),
                                ClientName = reader["ClientName"] as string,
                                FatherName = reader["FatherName"] as string,
                                Phone = reader["Phone"] as string,
                                Address = reader["Address"] as string
                            };
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ScriptManager.RegisterStartupScript(this, this.GetType(), "alert",
                    "alert('" + ex.Message.Replace("'", "\\'") + "');", true);
            }
            finally
            {
                if (con != null && con.State != ConnectionState.Closed)
                    con.Close();
            }

            return client;
        }

        private void ClearCaseFormFields()
        {
            txtCaseNo.Text = "";
            txtCaseYear.Text = "";
            ddlCaseType.SelectedIndex = 0;
            txtSection.Text = "";
            ddlPriority.SelectedIndex = 0;
            txtCourtName.Text = "";
            txtDistrict.Text = "";
            ddlCourtType.SelectedIndex = 0;
            txtSubject.Text = "";
            txtFilingDate.Text = "";
            txtClaimAmount.Text = "";
            txtNextHearingDate.Text = "";

            lblMsg.Text = "";
        }

        // ===== "+ Add New Case" =====
        // নতুন ক্লায়েন্ট যোগ করতে ClientEntry পেজে পাঠানো হয় (সরাসরি নতুন ক্লায়েন্ট ফর্ম ওপেন হবে)।
        // ক্লায়েন্ট সেভ হলে ClientEntry থেকে স্বয়ংক্রিয়ভাবে এই পেজের কেস ফর্মে ফিরে আসবে।
        protected void BtnAddNew_Click(object sender, EventArgs e)
        {
            Response.Redirect("ClientEntry.aspx?Mode=AddClient", false);
            Context.ApplicationInstance.CompleteRequest();
        }

        protected void btnClientBackToList_Click(object sender, EventArgs e)
        {
            pnlList.Visible = true;
        }

        protected void btnClientNext_Click(object sender, EventArgs e)
        {
            ClearCaseFormFields();
            pnlDetails.Visible = true;
        }

        protected void lnkChangeClient_Click(object sender, EventArgs e)
        {
            pnlDetails.Visible = false;
        }

        protected void Button2_Click(object sender, EventArgs e)
        {
            pnlDetails.Visible = false;
            pnlList.Visible = true;
        }

        protected void btnShow_Click(object sender, EventArgs e)
        {
            showCase();
        }

        private void showCase()
        {
            SqlConnection con = null;
            try
            {
                con = conn.openConnection();
                using (SqlCommand cmd = new SqlCommand("usp_CaseSearchByName", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;

                    string clientName = txtFilterClientName.Text.Trim();
                    cmd.Parameters.AddWithValue("@ClientName", string.IsNullOrEmpty(clientName) ? (object)DBNull.Value : clientName);

                    string caseNo = txtFilterCaseNo.Text.Trim();
                    cmd.Parameters.AddWithValue("@CaseNo", string.IsNullOrEmpty(caseNo) ? (object)DBNull.Value : caseNo);

                    string caseType = ddlFilterCaseType.SelectedValue;
                    cmd.Parameters.AddWithValue("@CaseType", string.IsNullOrEmpty(caseType) || caseType == "0" ? (object)DBNull.Value : caseType);

                    string courtName = txtFilterCourtName.Text.Trim();
                    cmd.Parameters.AddWithValue("@CourtName", string.IsNullOrEmpty(courtName) ? (object)DBNull.Value : courtName);

                    string status = ddlFilterStatus.SelectedValue;
                    cmd.Parameters.AddWithValue("@Status", string.IsNullOrEmpty(status) || status == "0" ? (object)DBNull.Value : status);

                    string nextHearingDate = txtFilterNextDate.Text.Trim();
                    cmd.Parameters.AddWithValue("@NextHearingDate", string.IsNullOrEmpty(nextHearingDate) ? (object)DBNull.Value : (object)Convert.ToDateTime(nextHearingDate));

                    using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                    {
                        DataTable dt = new DataTable();
                        da.Fill(dt);
                        gvCaseList.DataSource = dt;
                        gvCaseList.DataBind();
                    }
                }
            }
            catch (Exception ex)
            {
                lblMsg.ForeColor = System.Drawing.Color.Red;
                lblMsg.Text = ex.Message;
            }
            finally
            {
                if (con != null && con.State != ConnectionState.Closed) con.Close();
            }
        }

        protected void gvCaseList_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "EditRow")
            {
                int caseId = Convert.ToInt32(e.CommandArgument);
                LoadCaseForEdit(caseId);
            }
            else if (e.CommandName == "DeleteRow")
            {
                int caseId = Convert.ToInt32(e.CommandArgument);
                // পরে DeleteCase(caseId); বসাতে পারবেন
            }
            else if (e.CommandName == "ReportView")
            {
                int caseId = Convert.ToInt32(e.CommandArgument);

                // দ্রষ্টব্য: CaseReport.aspx যদি Request.QueryString["CaseID"] পড়ে, তবে নিচের "ClientID" বদলে "CaseID" দিন।
                string url = "CaseReport.aspx?ClientID=" + caseId;

                // নতুন ট্যাবে পেজ ওপেন করার জন্য জাভাস্ক্রিপ্ট স্ক্রিপ্ট রেজিস্টার করা
                string script = "window.open('" + url + "', '_blank');";
                ClientScript.RegisterStartupScript(this.GetType(), "OpenWin", script, true);
            }
        }

        private void LoadCaseForEdit(int caseId)
        {
            SqlConnection con = null;
            try
            {
                con = conn.openConnection();
                using (SqlCommand cmd = new SqlCommand("usp_CaseEntries_GetByID", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@CaseID", caseId);

                    using (SqlDataReader rdr = cmd.ExecuteReader())
                    {
                        if (rdr.Read())
                        {
                            // ---- হিডেন ফিল্ড ----
                            hdnCaseID.Value = rdr["CaseID"].ToString();
                            hdnClientID.Value = rdr["ClientID"].ToString();

                            // ---- ক্লায়েন্ট সামারি (উপরের entry-row) ----
                            lblSelectedClientName.Text = rdr["ClientName"].ToString();
                            lblSelectedClientPhone.Text = rdr["Phone"] != DBNull.Value
                                ? "(" + rdr["Phone"].ToString() + ")"
                                : "";

                            // ---- ফর্ম ফিল্ড পূরণ ----
                            txtCaseNo.Text = rdr["CaseNo"].ToString();
                            txtCaseYear.Text = rdr["CaseYear"].ToString();

                            SetDropDownValue(ddlCaseType, rdr["CaseType"]);
                            txtSection.Text = rdr["Section"] != DBNull.Value ? rdr["Section"].ToString() : "";
                            SetDropDownValue(ddlPriority, rdr["Priority"]);
                            txtCourtName.Text = rdr["CourtName"].ToString();
                            txtDistrict.Text = rdr["District"] != DBNull.Value ? rdr["District"].ToString() : "";
                            SetDropDownValue(ddlCourtType, rdr["CourtType"]);
                            txtSubject.Text = rdr["Subject"] != DBNull.Value ? rdr["Subject"].ToString() : "";

                            txtFilingDate.Text = rdr["FilingDate"] != DBNull.Value
                                ? Convert.ToDateTime(rdr["FilingDate"]).ToString("yyyy-MM-dd")
                                : "";

                            txtClaimAmount.Text = rdr["ClaimAmount"] != DBNull.Value ? rdr["ClaimAmount"].ToString() : "";

                            txtNextHearingDate.Text = rdr["NextHearingDate"] != DBNull.Value
                                ? Convert.ToDateTime(rdr["NextHearingDate"]).ToString("yyyy-MM-dd")
                                : "";

                            // ---- প্যানেল সুইচ ----
                            pnlList.Visible = false;
                            pnlDetails.Visible = true;
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ScriptManager.RegisterStartupScript(this, this.GetType(), "err",
                    "alert('" + ex.Message.Replace("'", "\\'") + "');", true);
            }
            finally
            {
                if (con != null && con.State != ConnectionState.Closed) con.Close();
            }
        }

        // DropDownList এ ভ্যালু সেট করার সময় Item না থাকলে error না দেওয়ার জন্য সেফ হেল্পার
        private void SetDropDownValue(DropDownList ddl, object value)
        {
            if (value == DBNull.Value || value == null) return;

            ListItem item = ddl.Items.FindByValue(value.ToString());
            if (item != null)
            {
                ddl.ClearSelection();
                item.Selected = true;
            }
        }

        protected void btnAddParty_Click(object sender, EventArgs e)
        {
        }

        protected void gvParties_RowCommand(object sender, GridViewCommandEventArgs e)
        {
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            if (string.IsNullOrEmpty(hdnClientID.Value))
            {
                lblMsg.ForeColor = System.Drawing.Color.Red;
                lblMsg.Text = "অনুগ্রহ করে প্রথমে ক্লায়েন্ট নির্বাচন করুন।";
                return;
            }

            // সাল ভ্যালিডেশন (খালি/ভুল হলে Exception না দিয়ে মেসেজ দেখানো)
            int caseYear;
            if (!int.TryParse(txtCaseYear.Text.Trim(), out caseYear))
            {
                lblMsg.ForeColor = System.Drawing.Color.Red;
                lblMsg.Text = "অনুগ্রহ করে সঠিক সাল (Year) লিখুন।";
                return;
            }

            // ফিক্স: নতুন নাকি আপডেট — সেভ করার আগেই নির্ধারণ করা হচ্ছে
            // (আগে সেভের পর hdnCaseID এ নতুন ID বসে যেত, ফলে সবসময় "আপডেট" মেসেজ আসত)
            bool isNew = string.IsNullOrEmpty(hdnCaseID.Value) || hdnCaseID.Value == "0";

            SqlConnection con = null;
            try
            {
                con = conn.openConnection();
                using (SqlCommand cmd = new SqlCommand("usp_CaseEntries_Insert", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;

                    if (isNew)
                    {
                        cmd.Parameters.AddWithValue("@CaseID", DBNull.Value);
                    }
                    else
                    {
                        cmd.Parameters.AddWithValue("@CaseID", Convert.ToInt32(hdnCaseID.Value));
                    }

                    cmd.Parameters.AddWithValue("@ClientID", Convert.ToInt32(hdnClientID.Value));
                    cmd.Parameters.AddWithValue("@CaseNo", txtCaseNo.Text.Trim());
                    cmd.Parameters.AddWithValue("@CaseYear", caseYear);
                    cmd.Parameters.AddWithValue("@CaseType", ddlCaseType.SelectedValue);

                    cmd.Parameters.AddWithValue("@Section",
                        string.IsNullOrEmpty(txtSection.Text) ? (object)DBNull.Value : txtSection.Text.Trim());

                    cmd.Parameters.AddWithValue("@Priority", ddlPriority.SelectedValue);

                    cmd.Parameters.AddWithValue("@CourtName", txtCourtName.Text.Trim());

                    cmd.Parameters.AddWithValue("@District",
                        string.IsNullOrEmpty(txtDistrict.Text) ? (object)DBNull.Value : txtDistrict.Text.Trim());

                    cmd.Parameters.AddWithValue("@CourtType",
                        ddlCourtType.SelectedValue == "0" ? (object)DBNull.Value : ddlCourtType.SelectedValue);

                    cmd.Parameters.AddWithValue("@Subject",
                        string.IsNullOrEmpty(txtSubject.Text) ? (object)DBNull.Value : txtSubject.Text.Trim());

                    cmd.Parameters.AddWithValue("@FilingDate",
                        string.IsNullOrEmpty(txtFilingDate.Text) ? (object)DBNull.Value : (object)Convert.ToDateTime(txtFilingDate.Text.Trim()));

                    cmd.Parameters.AddWithValue("@ClaimAmount",
                        string.IsNullOrEmpty(txtClaimAmount.Text) ? (object)DBNull.Value : (object)Convert.ToDecimal(txtClaimAmount.Text.Trim()));

                    cmd.Parameters.AddWithValue("@NextHearingDate",
                        string.IsNullOrEmpty(txtNextHearingDate.Text) ? (object)DBNull.Value : (object)Convert.ToDateTime(txtNextHearingDate.Text.Trim()));

                    cmd.Parameters.AddWithValue("@CreatedBy",
                        (object)(Session["UserName"] ?? DBNull.Value));

                    // প্রসিডিউরে আউটপুট প্যারামিটারের নাম @ResultCaseID
                    SqlParameter outParam = new SqlParameter("@ResultCaseID", SqlDbType.Int)
                    {
                        Direction = ParameterDirection.Output
                    };
                    cmd.Parameters.Add(outParam);

                    cmd.ExecuteNonQuery();

                    int caseIdResult = Convert.ToInt32(outParam.Value);
                    hdnCaseID.Value = caseIdResult.ToString();
                }

                lblMsg.ForeColor = System.Drawing.Color.Green;

                string successMsg = isNew
                                    ? "মামলাটি সফলভাবে সংরক্ষণ করা হয়েছে!"
                                    : "মামলার তথ্য সফলভাবে আপডেট করা হয়েছে!";

                ScriptManager.RegisterStartupScript(this, this.GetType(), "alert", "alert('" + successMsg + "');", true);

                // সেভের পর ফর্ম রিসেট করে লিস্টে ফেরা, যেন পরের বার পুরনো ডাটা/ID না থেকে যায়
                hdnCaseID.Value = "";
                ClearCaseFormFields();

                pnlDetails.Visible = false;
                pnlList.Visible = true;
            }
            catch (Exception ex)
            {
                lblMsg.ForeColor = System.Drawing.Color.Red;
                ScriptManager.RegisterStartupScript(this, this.GetType(), "alert",
                    "alert('" + ex.Message.Replace("'", "\\'").Replace("\r", " ").Replace("\n", " ") + "');", true);
            }
            finally
            {
                if (con != null && con.State != ConnectionState.Closed) con.Close();
            }
            showCase();
        }

        protected void btnCancel_Click(object sender, EventArgs e)
        {
            pnlDetails.Visible = false;
            pnlList.Visible = true;
        }
    }

    public class ClientInfo
    {
        public int ClientID { get; set; }
        public string ClientName { get; set; }
        public string FatherName { get; set; }
        public string Phone { get; set; }
        public string Address { get; set; }
    }
}
