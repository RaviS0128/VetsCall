using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;

namespace VetsCall.BAL
{
    public class CommunicationService
    {
        public DataTable GetUnread(int userId) =>
            SqlHelper.ExecuteDataTable("dbo.usp_GetUnreadAlertsForUser", CommandType.StoredProcedure, new SqlParameter("@UserID", userId));

        public void PostMessage(int clinicId, int senderId, string body, string priority = "NORMAL", bool isPublic = false) =>
            SqlHelper.ExecuteNonQuery("dbo.usp_PostMessageWithAudit", CommandType.StoredProcedure,
                new SqlParameter("@ClinicID", clinicId), new SqlParameter("@SenderID", senderId),
                new SqlParameter("@BodyText", body), new SqlParameter("@Priority", priority), new SqlParameter("@IsPublic", isPublic));
    }
}