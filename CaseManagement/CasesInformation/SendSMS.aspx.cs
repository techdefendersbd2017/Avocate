using Newtonsoft.Json; // NuGet: Install-Package Newtonsoft.Json
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Net.Http;
using System.Threading.Tasks;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Avocate.CaseManagement.CasesInformation
{
    public partial class SendSMS : Page
    {
        SqlConnection con;
        DatabaseConnection conn = new DatabaseConnection();

        private static readonly string ApiUrl = ConfigurationManager.AppSettings["AlphaSmsApiUrl"] ?? "https://api.sms.net.bd/sendsms";
        private static readonly string ApiKey = ConfigurationManager.AppSettings["AlphaSmsApiKey"] ?? "ux7G3nB3x9LU4LzOiDT1Jbday7LynZmKCSjxKpWt";
        private static readonly string BalanceApiUrl = ConfigurationManager.AppSettings["AlphaSmsBalanceApiUrl"] ?? "https://api.sms.net.bd/user/balance/";
        private static readonly HttpClient client = new HttpClient();
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                showCase();
            }
        }
        //private void BindGrid()
        //{
        //    var data = new List<SmsRow>
        //    {
        //        new SmsRow { Id = 1, SenderNumber = "01753839093", MessageText = "Hello, this is a test message, from Tech Defenders BD." },
        //        new SmsRow { Id = 2, SenderNumber = "01916821604", MessageText = "Hello, this is a test message, from Tech Defenders BD." }
        //    };

        //    gvSmsLists.DataSource = data;
        //    gvSmsLists.DataBind();
        //}
        protected async void gvSmsList_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "SendSms") return;
            int rowIndex = Convert.ToInt32(e.CommandArgument);
            GridViewRow row = gvSmsLists.Rows[rowIndex];
            var txtSender = (TextBox)row.FindControl("txtSender");
            var txtMessage = (TextBox)row.FindControl("txtMessage");
            string senderNumber = txtSender.Text.Trim();
            string messageText = txtMessage.Text.Trim();
            if (string.IsNullOrEmpty(senderNumber) || string.IsNullOrEmpty(messageText))
            {
                ShowMessage("Sender Number এবং Message Text দুটোই আবশ্যক।", false);
                return;
            }
            var result = await SendSmsAsync(senderNumber, messageText);
            ShowMessage(result.Message, result.Success);
        }

        protected async void btnSendAll_Click(object sender, EventArgs e)
        {
            int successCount = 0;
            int failCount = 0;
            foreach (GridViewRow row in gvSmsLists.Rows)
            {
                var txtSender = (TextBox)row.FindControl("txtSender");
                var txtMessage = (TextBox)row.FindControl("txtMessage");

                string senderNumber = txtSender.Text.Trim();
                string messageText = txtMessage.Text.Trim();

                if (string.IsNullOrEmpty(senderNumber) || string.IsNullOrEmpty(messageText))
                {
                    failCount++;
                    continue;
                }

                var result = await SendSmsAsync(senderNumber, messageText);
                if (result.Success) successCount++;
                else failCount++;
            }

            ShowMessage($"সম্পন্ন: {successCount} টি সফল, {failCount} টি ব্যর্থ।", failCount == 0);
        }

        /// <summary>
        /// Alpha SMS API-তে HTTP POST রিকোয়েস্ট পাঠায়।
        /// </summary>
        /// <param name="toNumber">প্রাপকের নম্বর (880 কোড সহ অথবা 01X ফরম্যাটে)</param>
        /// <param name="messageText">মেসেজের বডি</param>
        private async Task<SmsSendResult> SendSmsAsync(string toNumber, string messageText)
        {
            try
            {
                var postData = new Dictionary<string, string>
                {
                    { "api_key", ApiKey },
                    { "msg", messageText },
                    { "to", toNumber }
                    // ঐচ্ছিক প্যারামিটার প্রয়োজন হলে যোগ করুন:
                    // { "sender_id", "YourApprovedSenderId" },
                    // { "schedule", "2026-09-17 09:29:31" },
                    // { "content_id", "12345" },
                };

                using (var content = new FormUrlEncodedContent(postData))
                using (HttpResponseMessage response = await client.PostAsync(ApiUrl, content))
                {
                    string responseBody = await response.Content.ReadAsStringAsync();

                    if (!response.IsSuccessStatusCode)
                    {
                        return new SmsSendResult
                        {
                            Success = false,
                            Message = $"HTTP Error {(int)response.StatusCode}: {responseBody}"
                        };
                    }

                    // Alpha SMS সাধারণত JSON রেসপন্স দেয়: { "error": "0", "msg": "..." }
                    dynamic apiResponse = JsonConvert.DeserializeObject(responseBody);

                    bool isSuccess = apiResponse?.error == "0";
                    string apiMessage = apiResponse?.msg?.ToString() ?? responseBody;

                    return new SmsSendResult
                    {
                        Success = isSuccess,
                        Message = isSuccess
                            ? $"SMS সফলভাবে পাঠানো হয়েছে ({toNumber})। প্রতিক্রিয়া: {apiMessage}"
                            : $"SMS পাঠাতে ব্যর্থ ({toNumber})। কারণ: {apiMessage}"
                    };
                }
            }
            catch (HttpRequestException httpEx)
            {
                // নেটওয়ার্ক/সংযোগ সংক্রান্ত এরর
                return new SmsSendResult
                {
                    Success = false,
                    Message = $"নেটওয়ার্ক এরর: {httpEx.Message}"
                };
            }
            catch (TaskCanceledException)
            {
                // Timeout
                return new SmsSendResult
                {
                    Success = false,
                    Message = "রিকোয়েস্ট টাইমআউট হয়েছে। আবার চেষ্টা করুন।"
                };
            }
            catch (Exception ex)
            {
                // অন্য যেকোনো অপ্রত্যাশিত এরর
                return new SmsSendResult
                {
                    Success = false,
                    Message = $"অপ্রত্যাশিত এরর: {ex.Message}"
                };
            }
        }

        private void ShowMessage(string message, bool success)
        {
            pnlMessage.Visible = true;
            pnlMessage.CssClass = success ? "msg-success" : "msg-error";
            litMessage.Text = message;
        }

        protected void btnShow_Click(object sender, EventArgs e)
        {
            showCase();
        }

        /// <summary>
        /// Alpha SMS একাউন্টের বর্তমান ব্যালেন্স চেক করে এবং lblBalance-এ দেখায়।
        /// </summary>
        protected async void btnCheckBalance_Click(object sender, EventArgs e)
        {
            var result = await GetBalanceAsync();
            if (result.Success)
            {
                lblBalance.Text = $"বর্তমান ব্যালেন্স: {result.Balance} টাকা";
                lblBalance.ForeColor = System.Drawing.Color.Green;
            }
            else
            {
                lblBalance.Text = result.Message;
                lblBalance.ForeColor = System.Drawing.Color.Red;
            }
        }

        /// <summary>
        /// Alpha SMS Balance API-তে HTTP GET রিকোয়েস্ট পাঠিয়ে বর্তমান ব্যালেন্স ফেরত দেয়।
        /// </summary>
        private async Task<BalanceResult> GetBalanceAsync()
        {
            try
            {
                string url = $"{BalanceApiUrl}?api_key={ApiKey}";

                using (HttpResponseMessage response = await client.GetAsync(url))
                {
                    string responseBody = await response.Content.ReadAsStringAsync();

                    if (!response.IsSuccessStatusCode)
                    {
                        return new BalanceResult
                        {
                            Success = false,
                            Message = $"HTTP Error {(int)response.StatusCode}: {responseBody}"
                        };
                    }

                    // Balance API রেসপন্স: { "error": 0, "msg": "Success", "data": { "balance": "00.0000" } }
                    dynamic apiResponse = JsonConvert.DeserializeObject(responseBody);
                    bool isSuccess = apiResponse?.error?.ToString() == "0";

                    if (isSuccess)
                    {
                        string balance = apiResponse?.data?.balance?.ToString() ?? "0";
                        return new BalanceResult { Success = true, Balance = balance };
                    }
                    else
                    {
                        string apiMessage = apiResponse?.msg?.ToString() ?? responseBody;
                        return new BalanceResult
                        {
                            Success = false,
                            Message = $"ব্যালেন্স চেক করতে ব্যর্থ। কারণ: {apiMessage}"
                        };
                    }
                }
            }
            catch (HttpRequestException httpEx)
            {
                return new BalanceResult
                {
                    Success = false,
                    Message = $"নেটওয়ার্ক এরর: {httpEx.Message}"
                };
            }
            catch (TaskCanceledException)
            {
                return new BalanceResult
                {
                    Success = false,
                    Message = "রিকোয়েস্ট টাইমআউট হয়েছে। আবার চেষ্টা করুন।"
                };
            }
            catch (Exception ex)
            {
                return new BalanceResult
                {
                    Success = false,
                    Message = $"অপ্রত্যাশিত এরর: {ex.Message}"
                };
            }
        }

        private void showCase()
        {
            SqlConnection con = null;
            try
            {
                con = conn.openConnection();
                using (SqlCommand cmd = new SqlCommand("usp_CaseSearchForSMS", con))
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

                        if (!dt.Columns.Contains("MessageText"))
                            dt.Columns.Add("MessageText", typeof(string));

                        foreach (DataRow row in dt.Rows)
                        {
                            row["MessageText"] = BuildHearingMessage(dt, row);
                        }

                        gvSmsLists.DataSource = dt;
                        gvSmsLists.DataBind();
                    }
                }
            }
            catch (Exception ex)
            {
                pnlMessage.Visible = true;
                pnlMessage.CssClass = "msg-error";
                litMessage.Text = "কেস লোড করতে সমস্যা হয়েছে: " + ex.Message;
            }
            finally
            {
                if (con != null && con.State != ConnectionState.Closed) con.Close();
            }
        }

        private string BuildHearingMessage(DataTable dt, DataRow row)
        {
            string clientName = dt.Columns.Contains("ClientName") ? row["ClientName"]?.ToString() : "";
            string hearingDate = "";
            if (dt.Columns.Contains("NextHearingDate") && row["NextHearingDate"] != DBNull.Value) hearingDate = Convert.ToDateTime(row["NextHearingDate"]).ToString("dd-MM-yyyy");
            return $"জনাব {clientName}, আপনার মামলার পরবর্তী শুনানির তারিখ {hearingDate}।অনুগ্রহ করে তারিখটি মনে রাখবেন। ধন্যবাদ। আইনজীবীঃ মোঃ আসাদুজ্জামান।";
        }
    }

    public class SmsRow
    {
        public int Id { get; set; }
        public string SenderNumber { get; set; }
        public string MessageText { get; set; }
    }

    public class SmsSendResult
    {
        public bool Success { get; set; }
        public string Message { get; set; }
    }

    public class BalanceResult
    {
        public bool Success { get; set; }
        public string Balance { get; set; }
        public string Message { get; set; }
    }
}
