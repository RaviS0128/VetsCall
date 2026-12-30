using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Net;
using System.Net.Http;
using System.Net.Http.Headers;
using System.Security;
using System.Text;
using System.Web.Script.Serialization;
using VetsCall.DAL;

namespace VetsCall.BAL
{
    public class AccountingSyncResult
    {
        public bool Success { get; set; }
        public string Payload { get; set; }
        public string Message { get; set; }
    }

    public class AccountingSyncService
    {
        private static readonly HttpClient SharedHttp = new HttpClient { Timeout = TimeSpan.FromSeconds(30) };
        private readonly MessagingGatewayService _cfg = new MessagingGatewayService();

        public DataTable GetInvoicesForSync(int clinicId, DateTime fromDate, DateTime toDate)
        {
            const string sql = @"
                SELECT i.InvoiceID, i.InvoiceNumber, i.InvoiceCategory, i.InvoiceDate,
                       ISNULL(CONCAT(c.FirstName, ' ', ISNULL(c.LastName, '')), 'Walk-in OTC') AS PartyName,
                       ISNULL(i.ClientGSTIN, '') AS ClientGSTIN,
                       i.IsInterState, i.TaxableTotal, i.CgstTotal, i.SgstTotal, i.IgstTotal, i.GrandTotal
                FROM dbo.Invoices i
                LEFT JOIN dbo.Clients c ON c.ClientID = i.ClientID
                WHERE i.ClinicID = @C
                  AND i.IsCancelled = 0
                  AND CAST(i.InvoiceDate AS DATE) BETWEEN @From AND @To
                ORDER BY i.InvoiceDate ASC, i.InvoiceID ASC;";
            return SqlHelper.ExecuteDataTable(sql, CommandType.Text,
                new SqlParameter("@C", clinicId),
                new SqlParameter("@From", fromDate.Date),
                new SqlParameter("@To", toDate.Date));
        }

        public string BuildTallySalesXml(int clinicId, DateTime fromDate, DateTime toDate)
        {
            DataTable invoices = GetInvoicesForSync(clinicId, fromDate, toDate);
            var sb = new StringBuilder();
            sb.AppendLine("<?xml version=\"1.0\" encoding=\"utf-8\"?>");
            sb.AppendLine("<ENVELOPE>");
            sb.AppendLine("  <HEADER><TALLYREQUEST>Import Data</TALLYREQUEST></HEADER>");
            sb.AppendLine("  <BODY><IMPORTDATA>");
            sb.AppendLine("    <REQUESTDESC><REPORTNAME>Vouchers</REPORTNAME></REQUESTDESC>");
            sb.AppendLine("    <REQUESTDATA>");

            foreach (DataRow inv in invoices.Rows)
            {
                string invNo = SecurityElement.Escape(Convert.ToString(inv["InvoiceNumber"]));
                string party = SecurityElement.Escape(Convert.ToString(inv["PartyName"]));
                string category = Convert.ToString(inv["InvoiceCategory"]);
                string dateStr = Convert.ToDateTime(inv["InvoiceDate"]).ToString("yyyyMMdd");
                decimal grand = Convert.ToDecimal(inv["GrandTotal"]);
                decimal taxable = Convert.ToDecimal(inv["TaxableTotal"]);
                decimal cgst = Convert.ToDecimal(inv["CgstTotal"]);
                decimal sgst = Convert.ToDecimal(inv["SgstTotal"]);
                decimal igst = Convert.ToDecimal(inv["IgstTotal"]);
                string salesLedger = category == "SERVICE" ? "Veterinary Services Sales" : "Pharmacy Goods Sales";

                sb.AppendLine("      <TALLYMESSAGE xmlns:UDF=\"TallyUDF\">");
                sb.AppendLine("        <VOUCHER VCHTYPE=\"Sales\" ACTION=\"Create\">");
                sb.AppendLine("          <DATE>" + dateStr + "</DATE>");
                sb.AppendLine("          <VOUCHERTYPENAME>Sales</VOUCHERTYPENAME>");
                sb.AppendLine("          <VOUCHERNUMBER>" + invNo + "</VOUCHERNUMBER>");
                sb.AppendLine("          <PARTYLEDGERNAME>" + party + "</PARTYLEDGERNAME>");
                sb.AppendLine("          <NARRATION>Vets Call GST Sync - " + invNo + "</NARRATION>");
                sb.AppendLine("          <ALLLEDGERENTRIES.LIST>");
                sb.AppendLine("            <LEDGERNAME>" + party + "</LEDGERNAME>");
                sb.AppendLine("            <ISDEEMEDPOSITIVE>Yes</ISDEEMEDPOSITIVE>");
                sb.AppendLine("            <AMOUNT>-" + grand.ToString("0.00") + "</AMOUNT>");
                sb.AppendLine("          </ALLLEDGERENTRIES.LIST>");
                sb.AppendLine("          <ALLLEDGERENTRIES.LIST>");
                sb.AppendLine("            <LEDGERNAME>" + salesLedger + "</LEDGERNAME>");
                sb.AppendLine("            <ISDEEMEDPOSITIVE>No</ISDEEMEDPOSITIVE>");
                sb.AppendLine("            <AMOUNT>" + taxable.ToString("0.00") + "</AMOUNT>");
                sb.AppendLine("          </ALLLEDGERENTRIES.LIST>");
                if (cgst > 0)
                    AppendLedger(sb, "Output CGST", cgst);
                if (sgst > 0)
                    AppendLedger(sb, "Output SGST", sgst);
                if (igst > 0)
                    AppendLedger(sb, "Output IGST", igst);
                sb.AppendLine("        </VOUCHER>");
                sb.AppendLine("      </TALLYMESSAGE>");
            }

            sb.AppendLine("    </REQUESTDATA>");
            sb.AppendLine("  </IMPORTDATA></BODY>");
            sb.AppendLine("</ENVELOPE>");
            return sb.ToString();
        }

        private static void AppendLedger(StringBuilder sb, string ledgerName, decimal amount)
        {
            sb.AppendLine("          <ALLLEDGERENTRIES.LIST>");
            sb.AppendLine("            <LEDGERNAME>" + ledgerName + "</LEDGERNAME>");
            sb.AppendLine("            <ISDEEMEDPOSITIVE>No</ISDEEMEDPOSITIVE>");
            sb.AppendLine("            <AMOUNT>" + amount.ToString("0.00") + "</AMOUNT>");
            sb.AppendLine("          </ALLLEDGERENTRIES.LIST>");
        }

        public AccountingSyncResult PushToTallyServer(int clinicId, DateTime fromDate, DateTime toDate, int userId)
        {
            string xml = BuildTallySalesXml(clinicId, fromDate, toDate);
            string endpoint = _cfg.GetSetting(clinicId, "TALLY.ENDPOINT_URL", "Tally:EndpointUrl");
            if (string.IsNullOrEmpty(endpoint)) endpoint = "http://localhost:9000";

            try
            {
                var content = new StringContent(xml, Encoding.UTF8, "text/xml");
                HttpResponseMessage resp = SharedHttp.PostAsync(endpoint, content).GetAwaiter().GetResult();
                string body = resp.Content.ReadAsStringAsync().GetAwaiter().GetResult();
                bool ok = resp.IsSuccessStatusCode && !body.Contains("LINEERROR");
                LogSync(clinicId, null, "TALLY_XML", "LIVE_PUSH", null, ok ? "SUCCESS" : "FAILED", xml, body, userId);
                return new AccountingSyncResult { Success = ok, Payload = xml, Message = ok ? "Pushed to Tally Prime successfully." : body };
            }
            catch (Exception ex)
            {
                LogSync(clinicId, null, "TALLY_XML", "LIVE_PUSH", null, "FAILED", xml, ex.Message, userId);
                return new AccountingSyncResult { Success = false, Payload = xml, Message = ex.Message };
            }
        }

        public string BuildQuickBooksBatchJson(int clinicId, DateTime fromDate, DateTime toDate)
        {
            DataTable invoices = GetInvoicesForSync(clinicId, fromDate, toDate);
            var batch = new List<object>();

            foreach (DataRow inv in invoices.Rows)
            {
                batch.Add(new
                {
                    DocNumber = Convert.ToString(inv["InvoiceNumber"]),
                    TxnDate = Convert.ToDateTime(inv["InvoiceDate"]).ToString("yyyy-MM-dd"),
                    CustomerRef = new { name = Convert.ToString(inv["PartyName"]) },
                    PrivateNote = "Vets Call Category: " + Convert.ToString(inv["InvoiceCategory"]),
                    TotalAmt = Convert.ToDecimal(inv["GrandTotal"]),
                    Line = new[]
                    {
                        new
                        {
                            Amount = Convert.ToDecimal(inv["TaxableTotal"]),
                            DetailType = "SalesItemLineDetail",
                            Description = Convert.ToString(inv["InvoiceCategory"]) + " Charges"
                        }
                    }
                });
            }

            return new JavaScriptSerializer().Serialize(batch);
        }

        public AccountingSyncResult PushToQuickBooksOnline(int clinicId, DateTime fromDate, DateTime toDate, int userId)
        {
            string realmId = _cfg.GetSetting(clinicId, "QB.REALM_ID", "QuickBooks:RealmId");
            string accessToken = _cfg.GetSetting(clinicId, "QB.ACCESS_TOKEN", "QuickBooks:AccessToken");
            string json = BuildQuickBooksBatchJson(clinicId, fromDate, toDate);

            if (string.IsNullOrEmpty(realmId) || string.IsNullOrEmpty(accessToken))
                return new AccountingSyncResult { Success = false, Payload = json, Message = "QuickBooks Realm ID or Access Token is not configured." };

            try
            {
                ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12;
                DataTable invoices = GetInvoicesForSync(clinicId, fromDate, toDate);
                var ser = new JavaScriptSerializer();
                int synced = 0;

                foreach (DataRow inv in invoices.Rows)
                {
                    long invId = Convert.ToInt64(inv["InvoiceID"]);
                    var singlePayload = new
                    {
                        DocNumber = Convert.ToString(inv["InvoiceNumber"]),
                        TxnDate = Convert.ToDateTime(inv["InvoiceDate"]).ToString("yyyy-MM-dd"),
                        CustomerRef = new { value = "1", name = Convert.ToString(inv["PartyName"]) },
                        Line = new[]
                        {
                            new
                            {
                                Amount = Convert.ToDecimal(inv["TaxableTotal"]),
                                DetailType = "SalesItemLineDetail",
                                SalesItemLineDetail = new { Qty = 1, UnitPrice = Convert.ToDecimal(inv["TaxableTotal"]) }
                            }
                        }
                    };

                    string url = "https://quickbooks.api.intuit.com/v3/company/" + Uri.EscapeDataString(realmId) + "/invoice?minorversion=65";
                    string bodyStr = ser.Serialize(singlePayload);
                    var req = new HttpRequestMessage(HttpMethod.Post, url);
                    req.Headers.Authorization = new AuthenticationHeaderValue("Bearer", accessToken);
                    req.Headers.Accept.Add(new MediaTypeWithQualityHeaderValue("application/json"));
                    req.Content = new StringContent(bodyStr, Encoding.UTF8, "application/json");

                    HttpResponseMessage resp = SharedHttp.SendAsync(req).GetAwaiter().GetResult();
                    string respBody = resp.Content.ReadAsStringAsync().GetAwaiter().GetResult();
                    LogSync(clinicId, invId, "QUICKBOOKS", "LIVE_PUSH", Convert.ToString(inv["InvoiceNumber"]),
                        resp.IsSuccessStatusCode ? "SUCCESS" : "FAILED", bodyStr, respBody, userId);
                    if (resp.IsSuccessStatusCode) synced++;
                }

                return new AccountingSyncResult { Success = true, Payload = json, Message = "Synced " + synced + " of " + invoices.Rows.Count + " invoice(s) to QuickBooks Online." };
            }
            catch (Exception ex)
            {
                LogSync(clinicId, null, "QUICKBOOKS", "LIVE_PUSH", null, "FAILED", json, ex.Message, userId);
                return new AccountingSyncResult { Success = false, Payload = json, Message = ex.Message };
            }
        }

        public void LogSync(int clinicId, long? invoiceId, string platform, string mode, string voucherNo,
            string status, string payload, string responseMsg, int userId)
        {
            SqlHelper.ExecuteNonQuery(@"
                INSERT INTO dbo.AccountingSyncLogs
                    (ClinicID, InvoiceID, Platform, SyncMode, ExternalVoucherNo, SyncStatus, RequestPayload, ResponseMessage, SyncedBy)
                VALUES
                    (@C, @Inv, @P, @M, @V, @S, @Pay, @Resp, @U);",
                CommandType.Text,
                new SqlParameter("@C", clinicId),
                new SqlParameter("@Inv", (object)invoiceId ?? DBNull.Value),
                new SqlParameter("@P", platform),
                new SqlParameter("@M", mode),
                new SqlParameter("@V", (object)voucherNo ?? DBNull.Value),
                new SqlParameter("@S", status),
                new SqlParameter("@Pay", payload ?? string.Empty),
                new SqlParameter("@Resp", (responseMsg ?? string.Empty).Length > 2000
                    ? responseMsg.Substring(0, 2000) : (responseMsg ?? string.Empty)),
                new SqlParameter("@U", userId));
        }

        public DataTable GetSyncLogs(int clinicId)
        {
            const string sql = @"
                SELECT TOP 50 SyncLogID, Platform, SyncMode, ExternalVoucherNo, SyncStatus, ResponseMessage, SyncedAt
                FROM dbo.AccountingSyncLogs
                WHERE ClinicID = @C
                ORDER BY SyncedAt DESC;";
            return SqlHelper.ExecuteDataTable(sql, CommandType.Text, new SqlParameter("@C", clinicId));
        }
    }
}