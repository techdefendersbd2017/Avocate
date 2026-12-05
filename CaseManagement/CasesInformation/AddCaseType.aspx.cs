using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Avocate.CaseManagement.CasesInformation
{
    public partial class AddCaseType : System.Web.UI.Page
    {
        DatabaseConnection conn = new DatabaseConnection();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                // পেজ প্রথমবার লোড হওয়ার সময় hidden field খালি না রেখে "0" সেট করা
                hfCaseTypeId.Value = "0";
                BindGrid();
            }
        }

        // ১. গ্রিডভিউতে ডাটা বাইন্ড করার মেথড (try-catch-finally সহ)
        private void BindGrid()
        {
            SqlConnection con = null;
            try
            {
                con = conn.openConnection();
                using (SqlCommand cmd = new SqlCommand("sp_GetCaseTypes", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    using (SqlDataAdapter sda = new SqlDataAdapter(cmd))
                    {
                        DataTable dt = new DataTable();
                        sda.Fill(dt);
                        gvCaseTypes.DataSource = dt;
                        gvCaseTypes.DataBind();
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("ত্রুটি: " + ex.Message, "alert alert-danger");
            }
            finally
            {
                if (con != null && con.State == ConnectionState.Open)
                {
                    con.Close();
                    con.Dispose();
                }
            }
        }

        // ২. Save বা Update বাটন ক্লিক হ্যান্ডলার (try-catch-finally সহ)
        protected void btnSave_Click(object sender, EventArgs e)
        {
            string typeName = txtTypeName.Text.Trim();
            string typeCode = txtTypeCode.Text.Trim();

            if (string.IsNullOrEmpty(typeName))
            {
                ShowMessage("নাম ফিল্ড পূরণ করুন!", "alert alert-danger");
                return;
            }

            // Convert.ToInt32 এর বদলে TryParse — খালি বা ইনভ্যালিড ভ্যালুতেও crash করবে না
            int caseTypeId;
            if (!int.TryParse(hfCaseTypeId.Value, out caseTypeId))
            {
                caseTypeId = 0;
            }

            SqlConnection con = null;
            try
            {
                con = conn.openConnection();
                using (SqlCommand cmd = new SqlCommand("sp_SaveCaseType", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;

                    cmd.Parameters.AddWithValue("@Id", caseTypeId);
                    cmd.Parameters.AddWithValue("@TypeName", typeName);
                    cmd.Parameters.AddWithValue("@TypeCode", typeCode);

                    cmd.ExecuteNonQuery();
                }

                string successMsg = caseTypeId == 0 ? "সফলভাবে কেস টাইপ সংরক্ষিত হয়েছে!" : "সফলভাবে কেস টাইপ আপডেট হয়েছে!";
                ShowMessage(successMsg, "alert alert-success");

                ClearForm();
                BindGrid();
            }
            catch (SqlException sqlEx)
            {
                // SQL-নির্দিষ্ট এরর (যেমন duplicate TypeCode, missing parameter) আলাদাভাবে ধরা
                ShowMessage("ডাটাবেজ ত্রুটি: " + sqlEx.Message, "alert alert-danger");
            }
            catch (Exception ex)
            {
                ShowMessage("ত্রুটি: " + ex.Message, "alert alert-danger");
            }
            finally
            {
                if (con != null && con.State == ConnectionState.Open)
                {
                    con.Close();
                    con.Dispose();
                }
            }
        }

        // ৩. গ্রিডভিউয়ের এডিট বাটনে ক্লিক করলে
        protected void gvCaseTypes_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "EditCase")
            {
                int id = Convert.ToInt32(e.CommandArgument);
                LoadDataForEdit(id);
            }
        }

        // ৪. নির্দিষ্ট আইডি দিয়ে ডাটা এনে ফর্মে সেট করা (try-catch-finally সহ)
        private void LoadDataForEdit(int id)
        {
            SqlConnection con = null;
            try
            {
                con = conn.openConnection();
                using (SqlCommand cmd = new SqlCommand("sp_GetCaseTypeById", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@Id", id);

                    using (SqlDataReader reader = cmd.ExecuteReader())
                    {
                        if (reader.Read())
                        {
                            hfCaseTypeId.Value = reader["Id"].ToString();
                            txtTypeName.Text = reader["TypeName"].ToString();
                            txtTypeCode.Text = reader["TypeCode"].ToString();

                            btnSave.Text = "Update";
                            btnSave.CssClass = "btn btn-warning w-50 text-white";
                            formHeader.InnerText = "Edit Case Type (ID: " + id + ")";
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("ত্রুটি: " + ex.Message, "alert alert-danger");
            }
            finally
            {
                if (con != null && con.State == ConnectionState.Open)
                {
                    con.Close();
                    con.Dispose();
                }
            }
        }

        // ৫. ফর্ম রিসেট বা ক্যানসেল করার জন্য
        protected void btnClear_Click(object sender, EventArgs e)
        {
            ClearForm();
            ShowMessage("অপারেশন বাতিল করা হয়েছে।", "alert alert-info");
        }

        private void ClearForm()
        {
            hfCaseTypeId.Value = "0";
            txtTypeName.Text = "";
            txtTypeCode.Text = "";
            btnSave.Text = "Save";
            btnSave.CssClass = "btn btn-success w-50";
            formHeader.InnerText = "Add New Case Type";
        }

        private void ShowMessage(string message, string cssClass)
        {
            lblMessage.Text = message;
            lblMessage.CssClass = "mb-3 d-block " + cssClass;
        }
    }
}