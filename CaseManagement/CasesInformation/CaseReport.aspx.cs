using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Avocate.CaseManagement.CasesInformation
{
    public partial class CaseReport : System.Web.UI.Page
    {
        DatabaseConnection conn = new DatabaseConnection();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                BindCaseReport();
            }
        }

        private void BindCaseReport()
        {
            const string query = @"SELECT TOP 1000 
                                [CaseID], [ClientID], [ClientName], [FatherName], [Phone], [Address], 
                                [CaseNo], [CaseYear], [CaseType], [Section], [Priority], [CourtName], 
                                [District], [CourtType], [Subject], [FilingDate], [NextHearingDate], 
                                [ClaimAmount], [CreatedDate], [CreatedBy]
                             FROM [dbo].[vw_ClientCases]
                             WHERE [IsDeleted] = 0
                             ORDER BY [NextHearingDate] ASC";

            try
            {
                using (SqlConnection con = conn.openConnection())
                using (SqlCommand cmd = new SqlCommand(query, con))
                using (SqlDataAdapter sda = new SqlDataAdapter(cmd))
                {
                    DataTable dt = new DataTable();
                    sda.Fill(dt);
                    gvClientCases.DataSource = dt;
                    gvClientCases.DataBind();
                }
            }
            catch (Exception ex)
            {
                // লগ করুন (ELMAH / log file ইত্যাদি) — শুধু user কে জেনেরিক মেসেজ দেখান
                //lblMsg.ForeColor = System.Drawing.Color.Red;
                //lblMsg.Text = "রিপোর্ট লোড করতে সমস্যা হয়েছে। পরে আবার চেষ্টা করুন।";
                // ঐচ্ছিক: System.Diagnostics.Trace.TraceError(ex.ToString());
            }
        }
    }
}