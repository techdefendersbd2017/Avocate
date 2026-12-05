using System;
using System.Data;
using System.Data.SqlClient;
using System.Text;
using System.Web;

namespace Avocate.CaseManagement.CasesInformation
{
    public partial class CaseListPrint : System.Web.UI.Page
    {
        DatabaseConnection conn = new DatabaseConnection();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadList();
            }
        }

        private static object NullIfEmpty(string v)
        {
            return string.IsNullOrWhiteSpace(v) ? (object)DBNull.Value : v.Trim();
        }

        // কলাম না থাকলে/NULL হলে ফাঁকা রিটার্ন করে
        private static string Col(DataRow r, params string[] names)
        {
            foreach (string n in names)
            {
                if (r.Table.Columns.Contains(n) && r[n] != DBNull.Value)
                    return r[n].ToString();
            }
            return "";
        }

        private void LoadList()
        {
            SqlConnection con = null;
            try
            {
                string dateStr = Request.QueryString["date"];
                DateTime hearingDate;
                if (!DateTime.TryParse(dateStr, out hearingDate))
                {
                    lblMsg.Text = "তারিখ সঠিক নয়।";
                    return;
                }

                string caseType = Request.QueryString["caseType"];
                string status = Request.QueryString["status"];

                con = conn.openConnection();
                using (SqlCommand cmd = new SqlCommand("usp_CaseSearchByName", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@ClientName", NullIfEmpty(Request.QueryString["clientName"]));
                    cmd.Parameters.AddWithValue("@CaseNo", NullIfEmpty(Request.QueryString["caseNo"]));
                    cmd.Parameters.AddWithValue("@CaseType", (string.IsNullOrEmpty(caseType) || caseType == "0") ? DBNull.Value : (object)caseType);
                    cmd.Parameters.AddWithValue("@CourtName", NullIfEmpty(Request.QueryString["court"]));
                    cmd.Parameters.AddWithValue("@Status", (string.IsNullOrEmpty(status) || status == "0") ? DBNull.Value : (object)status);
                    cmd.Parameters.AddWithValue("@NextHearingDate", hearingDate);

                    DataTable dt = new DataTable();
                    using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                    {
                        da.Fill(dt);
                    }

                    StringBuilder sb = new StringBuilder();
                    int sl = 1;
                    foreach (DataRow r in dt.Rows)
                    {
                        string next = "";
                        if (r.Table.Columns.Contains("NextHearingDate") && r["NextHearingDate"] != DBNull.Value)
                            next = Convert.ToDateTime(r["NextHearingDate"]).ToString("dd-MM-yyyy");

                        sb.Append("<tr>");
                        sb.Append("<td class='text-center'>" + sl++ + "</td>");
                        sb.Append("<td>" + Enc(Col(r, "FileNo", "FileNumber")) + "</td>");
                        sb.Append("<td>" + Enc(Col(r, "ClientName", "Name")) + "</td>");
                        sb.Append("<td>" + Enc(Col(r, "CaseNo")) + "</td>");
                        sb.Append("<td class='text-center'>" + Enc(Col(r, "CaseYear")) + "</td>");
                        sb.Append("<td>" + Enc(Col(r, "CaseType")) + "</td>");
                        sb.Append("<td>" + Enc(Col(r, "CourtName")) + "</td>");
                        sb.Append("<td>" + Enc(Col(r, "District")) + "</td>");
                        sb.Append("<td class='text-center'>" + Enc(next) + "</td>");
                        sb.Append("<td class='remarks'>" + Enc(Col(r, "Remarks")) + "</td>");
                        sb.Append("</tr>");
                    }

                    if (dt.Rows.Count == 0)
                    {
                        sb.Append("<tr><td colspan='10' class='text-center text-muted'>এই তারিখে কোনো মামলা পাওয়া যায়নি</td></tr>");
                    }

                    litRows.Text = sb.ToString();
                    lblTotal.Text = dt.Rows.Count.ToString();
                    lblDate.Text = hearingDate.ToString("dd-MM-yyyy");
                    lblPrintedOn.Text = DateTime.Now.ToString("dd-MM-yyyy hh:mm tt");
                }
            }
            catch (Exception ex)
            {
                lblMsg.Text = ex.Message;
            }
            finally
            {
                if (con != null && con.State != ConnectionState.Closed) con.Close();
            }
        }

        private static string Enc(string s)
        {
            return HttpUtility.HtmlEncode(s ?? "");
        }
    }
}
