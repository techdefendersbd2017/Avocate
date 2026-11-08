using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Avocate.CaseManagement.CasesInformation
{
    public partial class ClientEntry : System.Web.UI.Page
    {
        DatabaseConnection conn = new DatabaseConnection();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                BindClientGrid();

                // CaseEntry এর "+ Add New Case" থেকে এলে সরাসরি নতুন ক্লায়েন্ট ফর্ম খুলবে
                if (Request.QueryString["Mode"] == "AddClient")
                {
                    ClearClientForm();
                    pnlList.Visible = false;
                    pnlDetails.Visible = true;
                }
            }
        }

        // ================= LIST / SEARCH =================

        private void BindClientGrid()
        {
            SqlConnection con = null;
            try
            {
                con = conn.openConnection();

                using (SqlCommand cmd = new SqlCommand("techdefendersbd.Pro_Clients_Search", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;

                    // ClientID ফিল্টার নেই, তাই DBNull পাঠানো হলো
                    cmd.Parameters.AddWithValue("@ClientID", DBNull.Value);

                    cmd.Parameters.AddWithValue("@ClientName",
                        string.IsNullOrWhiteSpace(txtFilterClientName.Text) ? (object)DBNull.Value : txtFilterClientName.Text.Trim());

                    cmd.Parameters.AddWithValue("@FatherName",
                        string.IsNullOrWhiteSpace(txtFilterFatherName.Text) ? (object)DBNull.Value : txtFilterFatherName.Text.Trim());

                    cmd.Parameters.AddWithValue("@Phone",
                        string.IsNullOrWhiteSpace(txtFilterClientPhone.Text) ? (object)DBNull.Value : txtFilterClientPhone.Text.Trim());

                    // লিস্টের ফিল্টার বক্স (txtFile) থেকে ভ্যালু নেওয়া হচ্ছে
                    cmd.Parameters.AddWithValue("@FileNo",
                        string.IsNullOrWhiteSpace(txtFile.Text) ? (object)DBNull.Value : txtFile.Text.Trim());

                    using (SqlDataAdapter sda = new SqlDataAdapter(cmd))
                    {
                        DataTable dt = new DataTable();
                        sda.Fill(dt);

                        gvClientList.DataSource = dt;
                        gvClientList.DataBind();
                    }
                }
            }
            catch (Exception ex)
            {
                lblMsg.ForeColor = System.Drawing.Color.Red;
                lblMsg.Text = "তালিকা লোড করতে সমস্যা হয়েছে: " + ex.Message;
            }
            finally
            {
                if (con != null && con.State != ConnectionState.Closed)
                    con.Close();
            }
        }

        protected void btnShow_Click(object sender, EventArgs e)
        {
            BindClientGrid();
        }

        // ================= GRID ROW ACTIONS =================

        protected void gvClientList_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (!int.TryParse(e.CommandArgument?.ToString(), out int clientId))
            {
                lblMsg.ForeColor = System.Drawing.Color.Red;
                lblMsg.Text = "অবৈধ Client ID।";
                return;
            }

            switch (e.CommandName)
            {
                case "EditClient":
                    LoadClientIntoForm(clientId);
                    pnlList.Visible = false;
                    pnlDetails.Visible = true;
                    break;

                case "DeleteClient":
                    lblMsg.ForeColor = System.Drawing.Color.Red;
                    lblMsg.Text = "Delete এখনো বাস্তবায়ন করা হয়নি।";
                    break;

                case "AddCaseForClient":
                    Response.Redirect("CaseEntry.aspx?ClientID=" + clientId + "&Mode=Add", false);
                    Context.ApplicationInstance.CompleteRequest();
                    break;

                case "EditCase":
                case "ViewCase":
                    Response.Redirect("CaseEntry.aspx?ClientID=" + clientId + "&Mode=View", false);
                    Context.ApplicationInstance.CompleteRequest();
                    break;
            }
        }

        // ================= ADD / EDIT FORM =================

        protected void btnAddNewClient_Click(object sender, EventArgs e)
        {
            ClearClientForm();
            pnlList.Visible = false;
            pnlDetails.Visible = true;
        }

        private void ClearClientForm()
        {
            // hidden ClientID ক্লিয়ার না করলে পরের "Add New" আগের ক্লায়েন্টকেই update করে ফেলত
            hdnClientID.Value = string.Empty;

            txtCliantID.Text = string.Empty;
            txtFileNo.Text = string.Empty;
            txtClientName.Text = string.Empty;
            txtClientNameBangla.Text = string.Empty;
            txtClientFatherName.Text = string.Empty;
            txtClientFatherNameBangla.Text = string.Empty;
            txtClientMother.Text = string.Empty;
            txtClientMotherBangla.Text = string.Empty;
            txtClientPhone.Text = string.Empty;
            txtClientPhone2.Text = string.Empty;
            txtClientPhone3.Text = string.Empty;
            txtClientPhone4.Text = string.Empty;
            txtClientPhone5.Text = string.Empty;
            txtClientAddress.Text = string.Empty;
            txtClientAddressBangla.Text = string.Empty;
            txtParmanetAddress.Text = string.Empty;
            txtParmanetAddressBangla.Text = string.Empty;

            imgClientPhotoPreview.ImageUrl = "~/Images/no-photo.png";
            lblMsg.Text = string.Empty;
        }

        private void LoadClientIntoForm(int clientId)
        {
            SqlConnection con = null;
            try
            {
                con = conn.openConnection();

                using (SqlCommand cmd = new SqlCommand("techdefendersbd.Pro_Clients_Search", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@ClientID", clientId);
                    cmd.Parameters.AddWithValue("@ClientName", DBNull.Value);
                    cmd.Parameters.AddWithValue("@FatherName", DBNull.Value);
                    cmd.Parameters.AddWithValue("@Phone", DBNull.Value);
                    cmd.Parameters.AddWithValue("@FileNo", DBNull.Value);

                    using (SqlDataAdapter sda = new SqlDataAdapter(cmd))
                    {
                        DataTable dt = new DataTable();
                        sda.Fill(dt);

                        if (dt.Rows.Count > 0)
                        {
                            DataRow row = dt.Rows[0];

                            hdnClientID.Value = row["ClientID"].ToString();
                            txtFileNo.Text = row["FileNo"].ToString();
                            txtCliantID.Text = row["ClientID"].ToString();
                            txtClientName.Text = row["ClientName"].ToString();

                            SetIfExists(dt, row, "ClientNameBangla", txtClientNameBangla);
                            SetIfExists(dt, row, "FatherName", txtClientFatherName);
                            SetIfExists(dt, row, "FatherNameBangla", txtClientFatherNameBangla);
                            SetIfExists(dt, row, "MotherName", txtClientMother);
                            SetIfExists(dt, row, "MotherNameBangla", txtClientMotherBangla);
                            SetIfExists(dt, row, "Phone", txtClientPhone);
                            SetIfExists(dt, row, "Phone2", txtClientPhone2);
                            SetIfExists(dt, row, "Phone3", txtClientPhone3);
                            SetIfExists(dt, row, "Phone4", txtClientPhone4);
                            SetIfExists(dt, row, "Phone5", txtClientPhone5);
                            SetIfExists(dt, row, "Address", txtClientAddress);
                            SetIfExists(dt, row, "AddressBangla", txtClientAddressBangla);
                            SetIfExists(dt, row, "PermanentAddress", txtParmanetAddress);
                            SetIfExists(dt, row, "PermanentAddressBangla", txtParmanetAddressBangla);

                            // ===== ক্লায়েন্টের ছবি লোড =====
                            imgClientPhotoPreview.ImageUrl = "~/Images/no-photo.png";

                            if (dt.Columns.Contains("Clients_Photo")
                                && row["Clients_Photo"] != DBNull.Value)
                            {
                                byte[] bytes = (byte[])row["Clients_Photo"];
                                if (bytes.Length > 0)
                                    imgClientPhotoPreview.ImageUrl = "data:image/jpeg;base64," + Convert.ToBase64String(bytes);
                            }

                            lblMsg.Text = "";
                        }
                        else
                        {
                            lblMsg.ForeColor = System.Drawing.Color.Red;
                            lblMsg.Text = "ক্লায়েন্ট খুঁজে পাওয়া যায়নি (ClientID: " + clientId + ")";
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                lblMsg.ForeColor = System.Drawing.Color.Red;
                lblMsg.Text = "ক্লায়েন্ট লোড করতে সমস্যা হয়েছে: " + ex.Message;

                ScriptManager.RegisterStartupScript(this, this.GetType(), "loadErr",
                    "alert('" + ex.Message.Replace("'", "").Replace("\r", " ").Replace("\n", " ") + "');", true);
            }
            finally
            {
                if (con != null && con.State != ConnectionState.Closed) con.Close();
            }
        }

        private void SetIfExists(DataTable dt, DataRow row, string columnName, TextBox target)
        {
            if (dt.Columns.Contains(columnName)) target.Text = row[columnName]?.ToString() ?? "";
        }

        protected void btnSaveClient_Click(object sender, EventArgs e)
        {
            SqlConnection con = null;

            // নতুন ক্লায়েন্ট কিনা — ফর্ম ক্লিয়ার করার আগেই নির্ধারণ
            bool isNewClient = string.IsNullOrWhiteSpace(hdnClientID.Value) || hdnClientID.Value.Trim() == "0";
            int savedClientId = 0;
            bool saveSuccess = false;

            try
            {
                // ছবির সাইজ চেক (সর্বোচ্চ 2 MB)
                if (fuClientPhoto.HasFile && fuClientPhoto.PostedFile.ContentLength > 2 * 1024 * 1024)
                {
                    lblMsg.ForeColor = System.Drawing.Color.Red;
                    lblMsg.Text = "Photo size must be less than 2 MB";
                    return;
                }

                con = conn.openConnection();

                using (SqlCommand cmd = new SqlCommand("Pro_Clients", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;

                    // ClientID: নতুন হলে DBNull, এডিট হলে int
                    if (isNewClient)
                        cmd.Parameters.AddWithValue("@ClientID", DBNull.Value);
                    else
                        cmd.Parameters.AddWithValue("@ClientID", Convert.ToInt32(hdnClientID.Value.Trim()));

                    cmd.Parameters.AddWithValue("@ClientName", txtClientName.Text.Trim());
                    cmd.Parameters.AddWithValue("@ClientNameBangla", string.IsNullOrEmpty(txtClientNameBangla.Text) ? (object)DBNull.Value : txtClientNameBangla.Text.Trim());

                    cmd.Parameters.AddWithValue("@FatherName", string.IsNullOrEmpty(txtClientFatherName.Text) ? (object)DBNull.Value : txtClientFatherName.Text.Trim());
                    cmd.Parameters.AddWithValue("@FatherNameBangla", string.IsNullOrEmpty(txtClientFatherNameBangla.Text) ? (object)DBNull.Value : txtClientFatherNameBangla.Text.Trim());

                    cmd.Parameters.AddWithValue("@MotherName", string.IsNullOrEmpty(txtClientMother.Text) ? (object)DBNull.Value : txtClientMother.Text.Trim());
                    cmd.Parameters.AddWithValue("@MotherNameBangla", string.IsNullOrEmpty(txtClientMotherBangla.Text) ? (object)DBNull.Value : txtClientMotherBangla.Text.Trim());

                    cmd.Parameters.AddWithValue("@Phone", txtClientPhone.Text.Trim());
                    cmd.Parameters.AddWithValue("@Phone2", string.IsNullOrEmpty(txtClientPhone2.Text) ? (object)DBNull.Value : txtClientPhone2.Text.Trim());
                    cmd.Parameters.AddWithValue("@Phone3", string.IsNullOrEmpty(txtClientPhone3.Text) ? (object)DBNull.Value : txtClientPhone3.Text.Trim());
                    cmd.Parameters.AddWithValue("@Phone4", string.IsNullOrEmpty(txtClientPhone4.Text) ? (object)DBNull.Value : txtClientPhone4.Text.Trim());
                    cmd.Parameters.AddWithValue("@Phone5", string.IsNullOrEmpty(txtClientPhone5.Text) ? (object)DBNull.Value : txtClientPhone5.Text.Trim());

                    cmd.Parameters.AddWithValue("@Address", string.IsNullOrEmpty(txtClientAddress.Text) ? (object)DBNull.Value : txtClientAddress.Text.Trim());
                    cmd.Parameters.AddWithValue("@AddressBangla", string.IsNullOrEmpty(txtClientAddressBangla.Text) ? (object)DBNull.Value : txtClientAddressBangla.Text.Trim());

                    cmd.Parameters.AddWithValue("@PermanentAddress", string.IsNullOrEmpty(txtParmanetAddress.Text) ? (object)DBNull.Value : txtParmanetAddress.Text.Trim());
                    cmd.Parameters.AddWithValue("@PermanentAddressBangla", string.IsNullOrEmpty(txtParmanetAddressBangla.Text) ? (object)DBNull.Value : txtParmanetAddressBangla.Text.Trim());

                    // ===== File No =====
                    cmd.Parameters.AddWithValue("@FileNO", txtFileNo.Text.Trim());

                    // ===== Client Photo (image column) =====
                    SqlParameter pPhoto = cmd.Parameters.Add("@Clients_Photo", SqlDbType.Image);
                    if (fuClientPhoto.HasFile)
                        pPhoto.Value = fuClientPhoto.FileBytes;
                    else
                        pPhoto.Value = DBNull.Value;

                    // Insert হলে SP নতুন ClientID রিটার্ন করে (SELECT SCOPE_IDENTITY())
                    object result = cmd.ExecuteScalar();

                    if (result != null && result != DBNull.Value)
                    {
                        hdnClientID.Value = result.ToString();
                        txtCliantID.Text = result.ToString();
                        int.TryParse(result.ToString(), out savedClientId);
                    }
                }

                saveSuccess = true;

                lblMsg.ForeColor = System.Drawing.Color.Green;
                ScriptManager.RegisterStartupScript(this, this.GetType(), "alert", "alert('Save Successfully!');", true);

                ClearClientForm();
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

            // CaseEntry থেকে "Add New" এর মাধ্যমে এসে নতুন ক্লায়েন্ট সেভ হলে সরাসরি ওই ক্লায়েন্টের কেস ফর্মে যাবে
            if (saveSuccess && isNewClient && savedClientId > 0 && Request.QueryString["Mode"] == "AddClient")
            {
                Response.Redirect("CaseEntry.aspx?ClientID=" + savedClientId + "&Mode=Add", false);
                Context.ApplicationInstance.CompleteRequest();
                return;
            }

            pnlDetails.Visible = false;
            pnlList.Visible = true;
            BindClientGrid();
        }

        protected void btnBackToList_Click(object sender, EventArgs e)
        {
            pnlDetails.Visible = false;
            pnlList.Visible = true;
            BindClientGrid();
        }

        protected void btnCancel_Click(object sender, EventArgs e)
        {
            btnBackToList_Click(sender, e);
        }
    }
}
