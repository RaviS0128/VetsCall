using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Net;
using System.Net.Http;
using System.Net.Http.Headers;
using System.Net.Mail;
using System.Text;
using System.Web.Script.Serialization;
using VetsCall.DAL;

namespace VetsCall.BAL
{
    public class GatewaySendResult
    {
        public bool Success { get; set; }
        public string ExternalId { get; set; }
        public string ResponseMessage { get; set; }
    }

    public class MessagingGatewayService
    {
        private static readonly HttpClient SharedHttp = new HttpClient { Timeout = TimeSpan.FromSeconds(25) };

        public string GetSetting(int clinicId, string paramKey, string webConfigKey)
        {
            object dbVal = SqlHelper.ExecuteScalar(
                "SELECT ParamValue FROM dbo.ClinicParameters WHERE ClinicID=@C AND ParamKey=@K",
                CommandType.Text,
                new SqlParameter("@C", clinicId),
                new SqlParameter("@K", paramKey));
            string val = Convert.ToString(dbVal ?? string.Empty).Trim();
            if (!string.IsNullOrEmpty(val)) return val;
            return Convert.ToString(ConfigurationManager.AppSettings[webConfigKey] ?? string.Empty).Trim();
        }

        public void SaveSetting(int clinicId, string paramKey, string paramValue, string groupName, string desc, int userId)
        {
            const string sql = @"
                MERGE dbo.ClinicParameters AS t
                USING (SELECT @C AS ClinicID, @K AS ParamKey) AS s
                ON t.ClinicID = s.ClinicID AND t.ParamKey = s.ParamKey
                WHEN MATCHED THEN
                    UPDATE SET ParamValue=@V, ParamGroup=@G, Description=@D, UpdatedBy=@U, UpdatedAt=SYSUTCDATETIME()
                WHEN NOT MATCHED THEN
                    INSERT (ClinicID, ParamKey, ParamValue, ParamGroup, Description, UpdatedBy)
                    VALUES (@C, @K, @V, @G, @D, @U);";
            SqlHelper.ExecuteNonQuery(sql, CommandType.Text,
                new SqlParameter("@C", clinicId),
                new SqlParameter("@K", paramKey),
                new SqlParameter("@V", paramValue ?? string.Empty),
                new SqlParameter("@G", groupName),
                new SqlParameter("@D", desc),
                new SqlParameter("@U", userId));
        }

        public long QueueMessage(int clinicId, int? clientId, string channel, string recipient,
            string subject, string body, string templateCode, int userId)
        {
            var outId = new SqlParameter("@OutLogID", SqlDbType.BigInt) { Direction = ParameterDirection.Output };
            SqlHelper.ExecuteNonQuery("dbo.usp_QueueOutboundMessage", CommandType.StoredProcedure,
                new SqlParameter("@ClinicID", clinicId),
                new SqlParameter("@ClientID", (object)clientId ?? DBNull.Value),
                new SqlParameter("@Channel", channel.ToUpperInvariant()),
                new SqlParameter("@Recipient", recipient),
                new SqlParameter("@SubjectLine", (object)subject ?? DBNull.Value),
                new SqlParameter("@BodyText", body),
                new SqlParameter("@TemplateCode", (object)templateCode ?? DBNull.Value),
                new SqlParameter("@CreatedBy", userId),
                outId);
            return Convert.ToInt64(outId.Value);
        }

        public GatewaySendResult DispatchQueuedMessage(long logId)
        {
            DataTable dt = SqlHelper.ExecuteDataTable(
                "SELECT LogID, ClinicID, Channel, Recipient, SubjectLine, BodyText FROM dbo.OutboundMessageLogs WHERE LogID=@ID",
                CommandType.Text, new SqlParameter("@ID", logId));
            if (dt.Rows.Count == 0)
                return new GatewaySendResult { Success = false, ResponseMessage = "Message log not found." };

            DataRow r = dt.Rows[0];
            int clinicId = Convert.ToInt32(r["ClinicID"]);
            string channel = Convert.ToString(r["Channel"]).ToUpperInvariant();
            string recipient = Convert.ToString(r["Recipient"]);
            string subject = Convert.ToString(r["SubjectLine"]);
            string body = Convert.ToString(r["BodyText"]);

            GatewaySendResult result;
            if (channel == "EMAIL")
                result = SendSmtpEmail(clinicId, recipient, subject, body);
            else if (channel == "SMS")
                result = SendTwilioSms(clinicId, recipient, body);
            else if (channel == "WHATSAPP")
                result = SendWhatsAppMessage(clinicId, recipient, body);
            else
                result = new GatewaySendResult { Success = false, ResponseMessage = "Unsupported channel: " + channel };

            SqlHelper.ExecuteNonQuery(@"
                UPDATE dbo.OutboundMessageLogs
                SET SendStatus = @Status,
                    ExternalMessageId = @ExtId,
                    ProviderResponse = @Resp,
                    AttemptCount = AttemptCount + 1,
                    SentAt = CASE WHEN @Ok = 1 THEN SYSUTCDATETIME() ELSE SentAt END
                WHERE LogID = @ID;",
                CommandType.Text,
                new SqlParameter("@Status", result.Success ? "SENT" : "FAILED"),
                new SqlParameter("@ExtId", (object)result.ExternalId ?? DBNull.Value),
                new SqlParameter("@Resp", (result.ResponseMessage ?? string.Empty).Length > 2000
                    ? result.ResponseMessage.Substring(0, 2000) : (result.ResponseMessage ?? string.Empty)),
                new SqlParameter("@Ok", result.Success ? 1 : 0),
                new SqlParameter("@ID", logId));

            return result;
        }

        public int ProcessPendingQueue(int clinicId, int batchSize = 25)
        {
            DataTable dt = SqlHelper.ExecuteDataTable("dbo.usp_GetPendingOutboundMessages",
                CommandType.StoredProcedure,
                new SqlParameter("@ClinicID", clinicId),
                new SqlParameter("@TopCount", batchSize));
            int sentCount = 0;
            foreach (DataRow row in dt.Rows)
            {
                GatewaySendResult res = DispatchQueuedMessage(Convert.ToInt64(row["LogID"]));
                if (res.Success) sentCount++;
            }
            return sentCount;
        }

        public GatewaySendResult SendSmtpEmail(int clinicId, string toEmail, string subject, string bodyHtml)
        {
            string host = GetSetting(clinicId, "SMTP.HOST", "Smtp:Host");
            string portRaw = GetSetting(clinicId, "SMTP.PORT", "Smtp:Port");
            string user = GetSetting(clinicId, "SMTP.USER", "Smtp:Username");
            string pass = GetSetting(clinicId, "SMTP.PASS", "Smtp:Password");
            string fromEmail = GetSetting(clinicId, "SMTP.FROM", "Smtp:FromEmail");
            string sslRaw = GetSetting(clinicId, "SMTP.SSL", "Smtp:EnableSsl");

            if (string.IsNullOrEmpty(host) || string.IsNullOrEmpty(fromEmail))
                return new GatewaySendResult { Success = false, ResponseMessage = "SMTP Host or From Email is not configured." };

            int port = 587;
            int.TryParse(portRaw, out port);
            if (port <= 0) port = 587;
            bool enableSsl = !string.Equals(sslRaw, "false", StringComparison.OrdinalIgnoreCase);

            try
            {
                using (var msg = new MailMessage(fromEmail, toEmail))
                {
                    msg.Subject = string.IsNullOrEmpty(subject) ? "Vets Call Notification" : subject;
                    msg.Body = bodyHtml ?? string.Empty;
                    msg.IsBodyHtml = true;

                    using (var smtp = new SmtpClient(host, port))
                    {
                        smtp.EnableSsl = enableSsl;
                        if (!string.IsNullOrEmpty(user))
                            smtp.Credentials = new NetworkCredential(user, pass);
                        smtp.Send(msg);
                    }
                }
                return new GatewaySendResult { Success = true, ExternalId = Guid.NewGuid().ToString("N"), ResponseMessage = "SMTP accepted message." };
            }
            catch (Exception ex)
            {
                return new GatewaySendResult { Success = false, ResponseMessage = ex.Message };
            }
        }

        public GatewaySendResult SendTwilioSms(int clinicId, string toPhoneE164, string bodyText)
        {
            string accountSid = GetSetting(clinicId, "TWILIO.ACCOUNT_SID", "Twilio:AccountSid");
            string authToken = GetSetting(clinicId, "TWILIO.AUTH_TOKEN", "Twilio:AuthToken");
            string fromNumber = GetSetting(clinicId, "TWILIO.FROM_NUMBER", "Twilio:FromNumber");

            if (string.IsNullOrEmpty(accountSid) || string.IsNullOrEmpty(authToken) || string.IsNullOrEmpty(fromNumber))
                return new GatewaySendResult { Success = false, ResponseMessage = "Twilio Account SID, Auth Token, or From Number is missing." };

            try
            {
                ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12;
                string url = "https://api.twilio.com/2010-04-01/Accounts/" + Uri.EscapeDataString(accountSid) + "/Messages.json";
                var req = new HttpRequestMessage(HttpMethod.Post, url);
                string basic = Convert.ToBase64String(Encoding.ASCII.GetBytes(accountSid + ":" + authToken));
                req.Headers.Authorization = new AuthenticationHeaderValue("Basic", basic);
                req.Content = new FormUrlEncodedContent(new[]
                {
                    new KeyValuePair<string, string>("To", toPhoneE164),
                    new KeyValuePair<string, string>("From", fromNumber),
                    new KeyValuePair<string, string>("Body", bodyText ?? string.Empty)
                });

                HttpResponseMessage resp = SharedHttp.SendAsync(req).GetAwaiter().GetResult();
                string json = resp.Content.ReadAsStringAsync().GetAwaiter().GetResult();
                if (!resp.IsSuccessStatusCode)
                    return new GatewaySendResult { Success = false, ResponseMessage = json };

                var ser = new JavaScriptSerializer();
                var parsed = ser.Deserialize<Dictionary<string, object>>(json);
                string sid = parsed != null && parsed.ContainsKey("sid") ? Convert.ToString(parsed["sid"]) : string.Empty;
                return new GatewaySendResult { Success = true, ExternalId = sid, ResponseMessage = "Twilio SMS queued." };
            }
            catch (Exception ex)
            {
                return new GatewaySendResult { Success = false, ResponseMessage = ex.Message };
            }
        }

        public GatewaySendResult SendWhatsAppMessage(int clinicId, string toPhoneDigits, string bodyText)
        {
            string phoneNumberId = GetSetting(clinicId, "WHATSAPP.PHONE_NUMBER_ID", "WhatsApp:PhoneNumberId");
            string accessToken = GetSetting(clinicId, "WHATSAPP.ACCESS_TOKEN", "WhatsApp:AccessToken");

            if (string.IsNullOrEmpty(phoneNumberId) || string.IsNullOrEmpty(accessToken))
                return new GatewaySendResult { Success = false, ResponseMessage = "WhatsApp Phone Number ID or Access Token is missing." };

            try
            {
                ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12;
                string normalizedPhone = (toPhoneDigits ?? string.Empty).Replace("+", "").Replace(" ", "").Replace("-", "");
                string url = "https://graph.facebook.com/v19.0/" + Uri.EscapeDataString(phoneNumberId) + "/messages";

                var payload = new
                {
                    messaging_product = "whatsapp",
                    recipient_type = "individual",
                    to = normalizedPhone,
                    type = "text",
                    text = new { preview_url = false, body = bodyText ?? string.Empty }
                };

                var ser = new JavaScriptSerializer();
                var req = new HttpRequestMessage(HttpMethod.Post, url);
                req.Headers.Authorization = new AuthenticationHeaderValue("Bearer", accessToken);
                req.Content = new StringContent(ser.Serialize(payload), Encoding.UTF8, "application/json");

                HttpResponseMessage resp = SharedHttp.SendAsync(req).GetAwaiter().GetResult();
                string json = resp.Content.ReadAsStringAsync().GetAwaiter().GetResult();
                if (!resp.IsSuccessStatusCode)
                    return new GatewaySendResult { Success = false, ResponseMessage = json };

                return new GatewaySendResult { Success = true, ExternalId = "wa-" + DateTime.UtcNow.Ticks, ResponseMessage = json };
            }
            catch (Exception ex)
            {
                return new GatewaySendResult { Success = false, ResponseMessage = ex.Message };
            }
        }

        public DataTable GetQueueLogs(int clinicId, string statusFilter)
        {
            const string sql = @"
                SELECT TOP 100 LogID, Channel, Recipient, SubjectLine, SendStatus,
                       ExternalMessageId, AttemptCount, ProviderResponse, CreatedAt, SentAt
                FROM dbo.OutboundMessageLogs
                WHERE ClinicID = @C AND (@S = '' OR SendStatus = @S)
                ORDER BY CreatedAt DESC;";
            return SqlHelper.ExecuteDataTable(sql, CommandType.Text,
                new SqlParameter("@C", clinicId),
                new SqlParameter("@S", statusFilter ?? string.Empty));
        }
    }
}