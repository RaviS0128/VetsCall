using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Net;
using System.Net.Http;
using System.Net.Http.Headers;
using System.Text;
using System.Web.Script.Serialization;
using VetsCall.DAL;

namespace VetsCall.BAL
{
    public class ZoomMeetingResult
    {
        public bool Success { get; set; }
        public string MeetingId { get; set; }
        public string JoinUrl { get; set; }
        public string StartUrl { get; set; }
        public string Passcode { get; set; }
        public string ErrorMessage { get; set; }
    }

    public class ZoomVideoService
    {
        private static readonly HttpClient SharedHttp = new HttpClient { Timeout = TimeSpan.FromSeconds(25) };
        private readonly MessagingGatewayService _cfg = new MessagingGatewayService();

        public string GetAccessToken(int clinicId, out string error)
        {
            error = string.Empty;
            string accountId = _cfg.GetSetting(clinicId, "ZOOM.ACCOUNT_ID", "Zoom:AccountId");
            string clientId = _cfg.GetSetting(clinicId, "ZOOM.CLIENT_ID", "Zoom:ClientId");
            string clientSecret = _cfg.GetSetting(clinicId, "ZOOM.CLIENT_SECRET", "Zoom:ClientSecret");

            if (string.IsNullOrEmpty(accountId) || string.IsNullOrEmpty(clientId) || string.IsNullOrEmpty(clientSecret))
            {
                error = "Zoom Account ID, Client ID, or Client Secret is not configured. Open Gateway Settings first.";
                return string.Empty;
            }

            try
            {
                ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12;
                string tokenUrl = "https://zoom.us/oauth/token?grant_type=account_credentials&account_id=" + Uri.EscapeDataString(accountId);
                var req = new HttpRequestMessage(HttpMethod.Post, tokenUrl);
                string basic = Convert.ToBase64String(Encoding.ASCII.GetBytes(clientId + ":" + clientSecret));
                req.Headers.Authorization = new AuthenticationHeaderValue("Basic", basic);

                HttpResponseMessage resp = SharedHttp.SendAsync(req).GetAwaiter().GetResult();
                string json = resp.Content.ReadAsStringAsync().GetAwaiter().GetResult();
                if (!resp.IsSuccessStatusCode)
                {
                    error = "Zoom OAuth failed: " + json;
                    return string.Empty;
                }

                var ser = new JavaScriptSerializer();
                var parsed = ser.Deserialize<Dictionary<string, object>>(json);
                return parsed != null && parsed.ContainsKey("access_token") ? Convert.ToString(parsed["access_token"]) : string.Empty;
            }
            catch (Exception ex)
            {
                error = ex.Message;
                return string.Empty;
            }
        }

        public ZoomMeetingResult CreateMeetingForAppointment(int clinicId, long appointmentId, string topic,
            DateTime startUtc, int durationMins, int userId)
        {
            string tokenErr;
            string accessToken = GetAccessToken(clinicId, out tokenErr);
            if (string.IsNullOrEmpty(accessToken))
                return new ZoomMeetingResult { Success = false, ErrorMessage = tokenErr };

            try
            {
                var payload = new
                {
                    topic = string.IsNullOrWhiteSpace(topic) ? "Vets Call Video Consultation" : topic,
                    type = 2,
                    start_time = startUtc.ToString("yyyy-MM-dd'T'HH:mm:ss'Z'"),
                    duration = durationMins > 0 ? durationMins : 20,
                    timezone = "Asia/Kolkata",
                    settings = new
                    {
                        join_before_host = false,
                        waiting_room = true,
                        host_video = true,
                        participant_video = true
                    }
                };

                var ser = new JavaScriptSerializer();
                var req = new HttpRequestMessage(HttpMethod.Post, "https://api.zoom.us/v2/users/me/meetings");
                req.Headers.Authorization = new AuthenticationHeaderValue("Bearer", accessToken);
                req.Content = new StringContent(ser.Serialize(payload), Encoding.UTF8, "application/json");

                HttpResponseMessage resp = SharedHttp.SendAsync(req).GetAwaiter().GetResult();
                string json = resp.Content.ReadAsStringAsync().GetAwaiter().GetResult();
                if (!resp.IsSuccessStatusCode)
                    return new ZoomMeetingResult { Success = false, ErrorMessage = "Zoom API error: " + json };

                var data = ser.Deserialize<Dictionary<string, object>>(json);
                var result = new ZoomMeetingResult
                {
                    Success = true,
                    MeetingId = Convert.ToString(data["id"]),
                    JoinUrl = Convert.ToString(data["join_url"]),
                    StartUrl = data.ContainsKey("start_url") ? Convert.ToString(data["start_url"]) : string.Empty,
                    Passcode = data.ContainsKey("password") ? Convert.ToString(data["password"]) : string.Empty
                };

                // Persist meeting session and update Appointments.ZoomJoinUrl
                SqlHelper.ExecuteNonQuery(@"
                    INSERT INTO dbo.VideoConsultSessions
                        (AppointmentID, ClinicID, ProviderName, ZoomMeetingId, Topic, JoinUrl, StartUrl, Passcode, DurationMins, ScheduledStartUtc, CreatedBy)
                    VALUES
                        (@ApptID, @ClinicID, 'ZOOM', @MeetingId, @Topic, @JoinUrl, @StartUrl, @Passcode, @Dur, @StartUtc, @UserID);

                    UPDATE dbo.Appointments
                    SET IsVideoConsult = 1, ZoomJoinUrl = @JoinUrl
                    WHERE AppointmentID = @ApptID AND ClinicID = @ClinicID;",
                    CommandType.Text,
                    new SqlParameter("@ApptID", appointmentId),
                    new SqlParameter("@ClinicID", clinicId),
                    new SqlParameter("@MeetingId", result.MeetingId),
                    new SqlParameter("@Topic", string.IsNullOrWhiteSpace(topic) ? "Vets Call Video Consultation" : topic),
                    new SqlParameter("@JoinUrl", result.JoinUrl),
                    new SqlParameter("@StartUrl", (object)result.StartUrl ?? DBNull.Value),
                    new SqlParameter("@Passcode", (object)result.Passcode ?? DBNull.Value),
                    new SqlParameter("@Dur", durationMins > 0 ? durationMins : 20),
                    new SqlParameter("@StartUtc", startUtc),
                    new SqlParameter("@UserID", userId));

                return result;
            }
            catch (Exception ex)
            {
                return new ZoomMeetingResult { Success = false, ErrorMessage = ex.Message };
            }
        }

        public DataTable GetVideoConsults(int clinicId)
        {
            const string sql = @"
                SELECT TOP 50 s.SessionID, s.AppointmentID, p.PatientName,
                       CONCAT(c.FirstName, ' ', ISNULL(c.LastName, '')) AS ClientName,
                       s.ZoomMeetingId, s.Topic, s.Passcode, s.DurationMins,
                       s.ScheduledStartUtc, s.JoinUrl, s.Status
                FROM dbo.VideoConsultSessions s
                INNER JOIN dbo.Appointments a ON a.AppointmentID = s.AppointmentID
                INNER JOIN dbo.Patients p ON p.PatientID = a.PatientID
                INNER JOIN dbo.Clients c ON c.ClientID = a.ClientID
                WHERE s.ClinicID = @C
                ORDER BY s.CreatedAt DESC;";
            return SqlHelper.ExecuteDataTable(sql, CommandType.Text, new SqlParameter("@C", clinicId));
        }

        public DataTable GetUpcomingAppointmentsForVideo(int clinicId)
        {
            const string sql = @"
                SELECT TOP 50 a.AppointmentID,
                       CONCAT('#', a.AppointmentID, ' - ', p.PatientName, ' (', FORMAT(a.StartDateTime, 'dd MMM HH:mm'), ')') AS DisplayLabel
                FROM dbo.Appointments a
                INNER JOIN dbo.Patients p ON p.PatientID = a.PatientID
                WHERE a.ClinicID = @C AND a.Status NOT IN ('CANCELLED','NOSHOW')
                ORDER BY a.StartDateTime DESC;";
            return SqlHelper.ExecuteDataTable(sql, CommandType.Text, new SqlParameter("@C", clinicId));
        }
    }
}