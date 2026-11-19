using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Text;

namespace Avocate.CaseManagement.CasesInformation
{
    public partial class ExpenseReport : System.Web.UI.Page
    {
        DatabaseConnection conn = new DatabaseConnection();
        private const string SessionUserKey = "UserName";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                txtFrom.Text = DateTime.Today.ToString("yyyy-MM-dd");
                txtTo.Text = DateTime.Today.ToString("yyyy-MM-dd");
                LoadReport();
            }
        }

        protected void btnShow_Click(object sender, EventArgs e)
        {
            LoadReport();
        }

        private static string H(object o)
        {
            return System.Web.HttpUtility.HtmlEncode(Convert.ToString(o));
        }

        private static string Fmt(object o, string f)
        {
            return (o == null || o == DBNull.Value) ? "" : Convert.ToDateTime(o).ToString(f);
        }

        private void LoadReport()
        {
            SqlConnection c = null;
            try
            {
                DateTime from, to;
                object pFrom = DateTime.TryParse(txtFrom.Text, out from) ? (object)from.Date : DBNull.Value;
                object pTo = DateTime.TryParse(txtTo.Text, out to) ? (object)to.Date : DBNull.Value;

                DataTable dt = new DataTable();
                c = conn.openConnection();
                if (c.State != ConnectionState.Open) c.Open();

                using (SqlCommand cmd = new SqlCommand("dbo.Pro_Expense_List", c))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@ExpenseType", ddlType.SelectedValue);
                    cmd.Parameters.AddWithValue("@Name", "");
                    cmd.Parameters.AddWithValue("@VoucherNo", "");
                    cmd.Parameters.AddWithValue("@FromDate", pFrom);
                    cmd.Parameters.AddWithValue("@ToDate", pTo);
                    using (SqlDataAdapter da = new SqlDataAdapter(cmd)) { da.Fill(dt); }
                }

                // ধরন (TypeLabel) অনুযায়ী গ্রুপ
                List<string> order = new List<string>();
                Dictionary<string, List<DataRow>> groups = new Dictionary<string, List<DataRow>>();
                foreach (DataRow r in dt.Rows)
                {
                    string key = Convert.ToString(r["TypeLabel"]);
                    if (!groups.ContainsKey(key)) { groups[key] = new List<DataRow>(); order.Add(key); }
                    groups[key].Add(r);
                }

                StringBuilder sb = new StringBuilder();
                decimal grand = 0;
                Dictionary<string, decimal> subTotals = new Dictionary<string, decimal>();

                foreach (string key in order)
                {
                    sb.Append("<div class='grp-title'>" + H(key) + "</div>");
                    sb.Append("<table class='rpt-grid'><thead><tr>" +
                        "<th>SL</th><th>Voucher (ভাউচার)</th><th>Date (তারিখ)</th><th>Category (খাত)</th>" +
                        "<th>Paid To (নাম)</th><th>Salary Month</th><th>Method (মাধ্যম)</th><th>Amount (টাকা)</th>" +
                        "</tr></thead><tbody>");

                    decimal sub = 0;
                    int sl = 1;
                    foreach (DataRow r in groups[key])
                    {
                        decimal amt = Convert.ToDecimal(r["Amount"]);
                        sub += amt;
                        sb.Append("<tr><td>" + (sl++) + "</td>" +
                            "<td>" + H(r["VoucherNo"]) + "</td>" +
                            "<td>" + Fmt(r["ExpenseDate"], "dd-MMM-yyyy") + "</td>" +
                            "<td>" + H(r["Category"]) + "</td>" +
                            "<td>" + H(r["PayeeName"]) + "</td>" +
                            "<td>" + Fmt(r["SalaryMonth"], "MMM-yyyy") + "</td>" +
                            "<td>" + H(r["PaymentMethod"]) + "</td>" +
                            "<td class='amt'>" + amt.ToString("N2") + "</td></tr>");
                    }

                    sb.Append("<tr class='sub'><td colspan='7' style='text-align:right'>Sub Total (উপমোট) - " + H(key) +
                              "</td><td class='amt'>" + sub.ToString("N2") + "</td></tr>");
                    sb.Append("</tbody></table>");

                    subTotals[key] = sub;
                    grand += sub;
                }

                if (order.Count == 0)
                {
                    sb.Append("<div style='text-align:center;padding:12px;color:#777;'>কোনো খরচ পাওয়া যায়নি (No expense found)</div>");
                }
                else if (order.Count > 1)
                {
                    sb.Append("<div class='grp-title'>Summary (সারাংশ)</div>");
                    sb.Append("<table class='rpt-grid'><thead><tr><th>Type (ধরন)</th><th>Amount (টাকা)</th></tr></thead><tbody>");
                    foreach (string key in order)
                    {
                        sb.Append("<tr><td>" + H(key) + "</td><td class='amt'>" + subTotals[key].ToString("N2") + "</td></tr>");
                    }
                    sb.Append("</tbody></table>");
                }

                litReport.Text = sb.ToString();
                lblTotal.Text = grand.ToString("N2");

                lblPeriod.Text = "Period (সময়): " +
                    (pFrom == DBNull.Value ? "—" : from.ToString("dd-MMM-yyyy")) + " to " +
                    (pTo == DBNull.Value ? "—" : to.ToString("dd-MMM-yyyy"));

                lblPrintedOn.Text = DateTime.Now.ToString("dd-MMM-yyyy hh:mm tt");
                string u = Convert.ToString(Session[SessionUserKey]);
                lblPrintedBy.Text = string.IsNullOrWhiteSpace(u) ? "System" : u;
                lblMsg.Text = "";
            }
            catch (Exception ex)
            {
                lblMsg.Text = "Error: " + Server.HtmlEncode(ex.Message);
            }
            finally
            {
                if (c != null && c.State == ConnectionState.Open) c.Close();
            }
        }
    }
}