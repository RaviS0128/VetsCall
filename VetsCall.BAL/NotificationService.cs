using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;

namespace VetsCall.BAL
{
    public class NotificationService
    {
        public void QueueMessage(int clinicId, string channel, string recipient, string subject, string body) =>
            SqlHelper.ExecuteNonQuery(@"INSERT INTO dbo.OutgoingMessageLog (ClinicID, Channel, Recipient, Subject, BodyText, Status)
                VALUES (@C, @Ch, @To, @Sub, @Body, 'QUEUED')", CommandType.Text,
                new SqlParameter("@C", clinicId), new SqlParameter("@Ch", channel),
                new SqlParameter("@To", recipient), new SqlParameter("@Sub", subject), new SqlParameter("@Body", body));
    }
}