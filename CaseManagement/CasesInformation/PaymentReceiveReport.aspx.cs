using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Text;

namespace Avocate.CaseManagement.CasesInformation
{
    public partial class PaymentReceiveReport : System.Web.UI.Page
    {
        // প্রজেক্টের DatabaseConnection class (PaymentReceiveForm এর মতোই)
        DatabaseConnection conn = new DatabaseConnection();
        private const string SessionUserKey = "UserName";

        private string CurrentUser
        {
            get
            {
                string u = Convert.ToString(Session[SessionUserKey]);
                return string.IsNullOrWhiteSpace(u) ? "System" : u;
            }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                txtReportDate.Text = DateTime.Today.ToString("yyyy-MM-dd");
                BuildReport();
            }
        }

        protected void btnShow_Click(object sender, EventArgs e)
        {
            BuildReport();
        }

        // ------------------------------------------------------------
        // DB helper
        // ------------------------------------------------------------
        private SqlConnection GetOpenConnection()
        {
            SqlConnection c = conn.openConnection();
            if (c.State != ConnectionState.Open) c.Open();
            return c;
        }

        private DataTable ExecTable(string sqlOrProc, bool isProc, params SqlParameter[] parameters)
        {
            DataTable dt = new DataTable();
            SqlConnection c = null;
            try
            {
                c = GetOpenConnection();
                using (SqlCommand cmd = new SqlCommand(sqlOrProc, c))
                {
                    if (isProc) cmd.CommandType = CommandType.StoredProcedure;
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

        private static string H(object o)
        {
            return System.Net.WebUtility.HtmlEncode(Convert.ToString(o) ?? "");
        }

        // ------------------------------------------------------------
        // Report
        // ------------------------------------------------------------
        private void BuildReport()
        {
            try
            {
                DateTime d;
                if (!DateTime.TryParse(txtReportDate.Text, out d)) d = DateTime.Today;
                d = d.Date;

                // আগের SP ই ব্যবহার হচ্ছে: From = To = নির্দিষ্ট তারিখ
                DataTable dt = ExecTable("dbo.Pro_PaymentReceive_List", true,
                    new SqlParameter("@ClientName", ""),
                    new SqlParameter("@Phone", ""),
                    new SqlParameter("@ReceiptNo", ""),
                    new SqlParameter("@FromDate", d),
                    new SqlParameter("@ToDate", d));

                // Receipt অনুযায়ী ক্রমানুসারে (পুরনো আগে)
                DataView dv = dt.DefaultView;
                dv.Sort = "PaymentID ASC";
                dt = dv.ToTable();

                string orgName = "", orgSub = "";
                LoadOrg(out orgName, out orgSub);

                StringBuilder sb = new StringBuilder();
                //sb.Append("<div class='rpt-head'>");
                //sb.Append("<div class='org'>" + H(orgName) + "</div>");
                //if (orgSub != "") sb.Append("<div class='sub'>" + H(orgSub) + "</div>");
                //sb.Append("</div>");
                sb.Append("<div class='rpt-title'>Daily Payment Receive Report (দৈনিক পেমেন্ট গ্রহণ প্রতিবেদন)</div>");
                sb.Append("<div class='rpt-date'>Date (তারিখ): <b>" + d.ToString("dd-MMM-yyyy", CultureInfo.InvariantCulture) + "</b></div>");

                if (dt.Rows.Count == 0)
                {
                    sb.Append("<div class='empty'>এই তারিখে কোনো পেমেন্ট পাওয়া যায়নি (No payment found)</div>");
                    litReport.Text = sb.ToString();
                    return;
                }

                sb.Append("<table class='rpt'><thead><tr>");
                sb.Append("<th style='width:5%'>SL<br/>(ক্রম)</th>");
                sb.Append("<th style='width:10%'>Receipt No<br/>(রশিদ নং)</th>");
                sb.Append("<th>Client<br/>(ক্লায়েন্ট)</th>");
                sb.Append("<th style='width:12%'>Mobile<br/>(মোবাইল)</th>");
                sb.Append("<th style='width:10%'>Case No<br/>(মামলা নং)</th>");
                sb.Append("<th style='width:12%'>Type<br/>(ধরন)</th>");
                sb.Append("<th style='width:9%'>Method<br/>(মাধ্যম)</th>");
                sb.Append("<th style='width:11%'>Amount<br/>(টাকা)</th>");
                sb.Append("<th style='width:10%'>Received By<br/>(গ্রহণকারী)</th>");
                sb.Append("</tr></thead><tbody>");

                decimal total = 0;
                int sl = 0;
                Dictionary<string, decimal> byMethod = new Dictionary<string, decimal>();

                foreach (DataRow r in dt.Rows)
                {
                    sl++;
                    decimal amt = Convert.ToDecimal(r["Amount"]);
                    total += amt;

                    string method = Convert.ToString(r["PaymentMethod"]);
                    if (byMethod.ContainsKey(method)) byMethod[method] += amt; else byMethod[method] = amt;

                    sb.Append("<tr>");
                    sb.Append("<td class='ctr'>" + sl + "</td>");
                    sb.Append("<td class='ctr'>" + H(r["ReceiptNo"]) + "</td>");
                    sb.Append("<td>" + H(r["ClientName"]) + "</td>");
                    sb.Append("<td>" + H(r["Phone"]) + "</td>");
                    sb.Append("<td class='ctr'>" + H(r["CaseNo"]) + "</td>");
                    sb.Append("<td>" + H(r["PaymentType"]) + "</td>");
                    sb.Append("<td class='ctr'>" + H(method) + "</td>");
                    sb.Append("<td class='num'>" + amt.ToString("N2", CultureInfo.InvariantCulture) + "</td>");
                    sb.Append("<td>" + H(r["ReceivedBy"]) + "</td>");
                    sb.Append("</tr>");
                }

                sb.Append("</tbody><tfoot><tr>");
                sb.Append("<td colspan='7' style='text-align:right'>Total Received (মোট গ্রহণ) — " + sl + " Receipt(s)</td>");
                sb.Append("<td class='num'>" + total.ToString("N2", CultureInfo.InvariantCulture) + "</td>");
                sb.Append("<td></td>");
                sb.Append("</tr></tfoot></table>");

                // মাধ্যম অনুযায়ী সারাংশ
                sb.Append("<table class='summary'><thead><tr><th>Method (মাধ্যম)</th><th>Amount (টাকা)</th></tr></thead><tbody>");
                foreach (KeyValuePair<string, decimal> kv in byMethod)
                {
                    sb.Append("<tr><td>" + H(kv.Key) + "</td><td style='text-align:right'>" +
                              kv.Value.ToString("N2", CultureInfo.InvariantCulture) + "</td></tr>");
                }
                sb.Append("</tbody></table>");

                sb.Append("<div class='sign-row'><div>Prepared By (প্রস্তুতকারী)</div><div>Checked By (যাচাইকারী)</div><div>Authorized By (অনুমোদনকারী)</div></div>");
                sb.Append("<div class='printed'>Printed by: " + H(CurrentUser) + " | Printed on: " +
                          DateTime.Now.ToString("dd-MMM-yyyy hh:mm tt", CultureInfo.InvariantCulture) + "</div>");

                litReport.Text = sb.ToString();
            }
            catch (Exception ex)
            {
                litReport.Text = "<div class='text-danger fw-bold text-center'>Error: " + H(ex.Message) + "</div>";
            }
        }

        // হেডারে প্রতিষ্ঠানের নাম/ঠিকানা (Branch_Information থেকে; না পেলে ডিফল্ট)
        private void LoadOrg(out string name, out string sub)
        {
            name = "Payment Receive Report";
            sub = "";
            try
            {
                DataTable b = ExecTable(
                    "SELECT TOP 1 Branch_Name, Address, Phone_No FROM dbo.Branch_Information WHERE ISNULL(Is_Active,1) = 1 ORDER BY Branch_ID",
                    false);
                if (b.Rows.Count > 0)
                {
                    string n = Convert.ToString(b.Rows[0]["Branch_Name"]);
                    if (!string.IsNullOrWhiteSpace(n)) name = n;

                    string addr = Convert.ToString(b.Rows[0]["Address"]);
                    string ph = Convert.ToString(b.Rows[0]["Phone_No"]);
                    sub = addr;
                    if (!string.IsNullOrWhiteSpace(ph)) sub += (sub != "" ? " | " : "") + "Phone: " + ph;
                }
            }
            catch { /* হেডার না পেলেও রিপোর্ট চলবে */ }
        }
    }
}
