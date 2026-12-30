using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;

namespace VetsCall.BAL
{
    public class EmailService
    {
        public void QueueEmail(int clinicId, string to, string subject, string htmlBody) =>
            SqlHelper.ExecuteNonQuery("INSERT INTO dbo.OutgoingMessageLog (ClinicID, Channel, Recipient, Subject, BodyText, Status) VALUES (@C,'EMAIL',@T,@S,@B,'QUEUED')",
                CommandType.Text, new SqlParameter("@C", clinicId), new SqlParameter("@T", to), new SqlParameter("@S", subject), new SqlParameter("@B", htmlBody));
    }
}