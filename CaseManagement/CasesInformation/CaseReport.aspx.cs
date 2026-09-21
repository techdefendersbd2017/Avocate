using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Text;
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
            const string query = @"SELECT
                        Clients.ClientID, Clients.ClientName, Clients.FatherName, Clients.Phone, Clients.Address, Clients.CreatedDate,
                        Clients.ClientNameBangla, Clients.FatherNameBangla, Clients.MotherName, Clients.MotherNameBangla,
                        Clients.Phone2, Clients.Phone3, Clients.Phone4, Clients.Phone5, Clients.AddressBangla,
                        Clients.PermanentAddress, Clients.PermanentAddressBangla,
                        dbo.CaseEntries.CaseID, dbo.CaseEntries.ClientID AS CaseClientID,
                        dbo.CaseEntries.CaseNo, dbo.CaseEntries.CaseYear, dbo.CaseEntries.CaseType, dbo.CaseEntries.Section,
                        dbo.CaseEntries.Priority, dbo.CaseEntries.CourtName, dbo.CaseEntries.District, dbo.CaseEntries.CourtType,
                        dbo.CaseEntries.Subject, dbo.CaseEntries.FilingDate, dbo.CaseEntries.ClaimAmount,
                        dbo.CaseEntries.CreatedDate AS CaseCreatedDate, dbo.CaseEntries.CreatedBy,
                        dbo.CaseEntries.ModifiedDate, dbo.CaseEntries.ModifiedBy, dbo.CaseEntries.IsDeleted,
                        dbo.CaseEntries.NextHearingDate
                    FROM Clients INNER JOIN
                        dbo.CaseEntries ON Clients.ClientID = dbo.CaseEntries.ClientID
                    WHERE dbo.CaseEntries.IsDeleted = 0
                    ORDER BY dbo.CaseEntries.NextHearingDate ASC";

            try
            {
                using (SqlConnection con = conn.openConnection())
                using (SqlCommand cmd = new SqlCommand(query, con))
                using (SqlDataAdapter sda = new SqlDataAdapter(cmd))
                {
                    DataTable dt = new DataTable();
                    sda.Fill(dt);

                    if (dt.Rows.Count > 0)
                    {
                        rptClientCases.DataSource = dt;
                        rptClientCases.DataBind();
                        lblEmpty.Visible = false;
                    }
                    else
                    {
                        rptClientCases.DataSource = null;
                        rptClientCases.DataBind();
                        lblEmpty.Visible = true;
                    }
                }
            }
            catch (Exception ex)
            {
                // লগ করুন (ELMAH / log file ইত্যাদি) — শুধু user কে জেনেরিক মেসেজ দেখান
                lblEmpty.Text = "রিপোর্ট লোড করতে সমস্যা হয়েছে। পরে আবার চেষ্টা করুন। / Failed to load report.";
                lblEmpty.Visible = true;
                // ঐচ্ছিক: System.Diagnostics.Trace.TraceError(ex.ToString());
            }
        }

        // ===== মার্কআপ থেকে কল করার জন্য হেল্পার মেথড =====

        /// <summary>
        /// একই ফিল্ডের বাংলা ভ্যালু থাকলে সেটা, না থাকলে ইংরেজি ভ্যালু ফলব্যাক হিসেবে রিটার্ন করে।
        /// </summary>
        protected string GetBanglaOrFallback(object banglaValue, object englishValue)
        {
            string bn = SafeString(banglaValue);
            return !string.IsNullOrWhiteSpace(bn) ? bn : SafeString(englishValue);
        }

        /// <summary>
        /// ইংরেজি ভ্যালুটা সাব-লাইনে দেখানোর জন্য — বাংলা আর ইংরেজি একই হলে ডুপ্লিকেট দেখাবে না।
        /// </summary>
        protected string GetEnglishSubline(object banglaValue, object englishValue)
        {
            string bn = SafeString(banglaValue);
            string en = SafeString(englishValue);
            if (string.IsNullOrWhiteSpace(en)) return "";
            if (string.Equals(bn, en, StringComparison.OrdinalIgnoreCase)) return "";
            return en;
        }

        /// <summary>
        /// Phone থেকে Phone5 পর্যন্ত যেগুলো খালি নয়, কমা দিয়ে জোড়া লাগিয়ে রিটার্ন করে।
        /// </summary>
        protected string GetAllPhones(object p1, object p2, object p3, object p4, object p5)
        {
            var parts = new[] { SafeString(p1), SafeString(p2), SafeString(p3), SafeString(p4), SafeString(p5) };
            var sb = new StringBuilder();
            foreach (var p in parts)
            {
                if (string.IsNullOrWhiteSpace(p)) continue;
                if (sb.Length > 0) sb.Append(", ");
                sb.Append(p.Trim());
            }
            return sb.Length > 0 ? sb.ToString() : "-";
        }

        protected string SafeString(object value)
        {
            if (value == null || value == DBNull.Value) return "";
            return value.ToString();
        }

        protected string FormatDate(object value)
        {
            if (value == null || value == DBNull.Value) return "-";
            if (value is DateTime dt) return dt.ToString("dd MMMM, yyyy");
            DateTime parsed;
            return DateTime.TryParse(value.ToString(), out parsed) ? parsed.ToString("dd MMMM, yyyy") : "-";
        }

        protected string FormatMoney(object value)
        {
            if (value == null || value == DBNull.Value) return "0";
            decimal amount;
            return decimal.TryParse(value.ToString(), out amount) ? amount.ToString("N0") : SafeString(value);
        }
    }
}