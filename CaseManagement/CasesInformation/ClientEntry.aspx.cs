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
                BindClientGrid(); // পেজ প্রথমবার লোড হলে সব ক্লায়েন্ট দেখাবে
            }
        }

        // ================= LIST / SEARCH =================

        private void BindClientGrid(int? clientId = null, string clientName = null, string fatherName = null, string phone = null)
        {
            SqlConnection con = null;
            try
            {
                con = conn.openConnection(); // ধরে নিচ্ছি এই মেথড কানেকশনটা খুলেই রিটার্ন করে

                using (SqlCommand cmd = new SqlCommand("techdefendersbd.Pro_Clients_Search", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;

                    cmd.Parameters.AddWithValue("@ClientID", clientId.HasValue ? (object)clientId.Value : DBNull.Value);
                    cmd.Parameters.AddWithValue("@ClientName", string.IsNullOrEmpty(clientName) ? (object)DBNull.Value : clientName);
                    cmd.Parameters.AddWithValue("@FatherName", string.IsNullOrEmpty(fatherName) ? (object)DBNull.Value : fatherName);
                    cmd.Parameters.AddWithValue("@Phone", string.IsNullOrEmpty(phone) ? (object)DBNull.Value : phone);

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
                if (con != null && con.State != ConnectionState.Closed) con.Close();
            }
        }

        protected void btnShow_Click(object sender, EventArgs e)
        {
            BindClientGrid(
                null,
                txtFilterClientName.Text.Trim(),
                txtFilterFatherName.Text.Trim(),
                txtFilterClientPhone.Text.Trim());
        }

        // ================= GRID ROW ACTIONS =================

        protected void gvClientList_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            int clientId = Convert.ToInt32(e.CommandArgument);
            if (e.CommandName == "EditClient")
            {
                LoadClientIntoForm(clientId);
                pnlList.Visible = false;
                pnlDetails.Visible = true;
            }
            else if (e.CommandName == "DeleteClient")
            {
                lblMsg.ForeColor = System.Drawing.Color.Red;
                lblMsg.Text = "Delete এখনো বাস্তবায়ন করা হয়নি।";
            }
            else if (e.CommandName == "AddCaseForClient")
            {
                Response.Redirect("CaseEntry.aspx?ClientID=" + clientId, false);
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
            hdnClientID.Value = "";
            txtCliantID.Text = "";
            txtClientName.Text = "";
            txtClientFatherName.Text = "";
            txtClientPhone.Text = "";
            txtClientAddress.Text = "";
            lblMsg.Text = "";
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

                    using (SqlDataAdapter sda = new SqlDataAdapter(cmd))
                    {
                        DataTable dt = new DataTable();
                        sda.Fill(dt);

                        if (dt.Rows.Count > 0)
                        {
                            DataRow row = dt.Rows[0];
                            hdnClientID.Value = row["ClientID"].ToString();
                            txtCliantID.Text = row["ClientID"].ToString(); // ফর্মে ID দেখানোর জন্য যোগ করা হয়েছে
                            txtClientName.Text = row["ClientName"].ToString();
                            txtClientFatherName.Text = row["FatherName"].ToString();
                            txtClientPhone.Text = row["Phone"].ToString();
                            txtClientAddress.Text = row["Address"].ToString();
                        }
                    }
                }
                lblMsg.Text = "";
            }
            catch (Exception ex)
            {
                lblMsg.ForeColor = System.Drawing.Color.Red;
                lblMsg.Text = "ক্লায়েন্ট লোড করতে সমস্যা হয়েছে: " + ex.Message;
            }
            finally
            {
                if (con != null && con.State != ConnectionState.Closed) con.Close();
            }
        }

        protected void btnSaveClient_Click(object sender, EventArgs e)
        {
            SqlConnection con = null;
            try
            {
                con = conn.openConnection();

                using (SqlCommand cmd = new SqlCommand("Pro_Clients", con)) // নাম ঠিক করা হয়েছে: Pro_Client -> Pro_Clients
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@ClientID", txtCliantID.Text.Trim());
                    cmd.Parameters.AddWithValue("@ClientName", txtClientName.Text.Trim());
                    cmd.Parameters.AddWithValue("@FatherName", string.IsNullOrEmpty(txtClientFatherName.Text) ? (object)DBNull.Value : txtClientFatherName.Text.Trim());
                    cmd.Parameters.AddWithValue("@Phone", txtClientPhone.Text.Trim());
                    cmd.Parameters.AddWithValue("@Address", string.IsNullOrEmpty(txtClientAddress.Text) ? (object)DBNull.Value : txtClientAddress.Text.Trim());
                    cmd.ExecuteNonQuery();
                }

                lblMsg.ForeColor = System.Drawing.Color.Green;
                ScriptManager.RegisterStartupScript(this, this.GetType(), "alert", "alert('Save Successfully!');", true);

                ClearClientForm();
                BindClientGrid();
            }
            catch (Exception ex)
            {
                lblMsg.ForeColor = System.Drawing.Color.Red;
                ScriptManager.RegisterStartupScript(this, this.GetType(), "alert", "alert('" + ex.Message + "');", true);
            }
            finally
            {
                if (con != null && con.State != ConnectionState.Closed) con.Close();
            }

            pnlDetails.Visible = false;
            pnlList.Visible = true;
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
