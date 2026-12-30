using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;

namespace VetsCall.BAL
{
    public class ClientPortalService
    {
        public DataTable GetSummary(int clientId) =>
            SqlHelper.ExecuteDataTable("dbo.usp_GetClientPortalSummary", CommandType.StoredProcedure, new SqlParameter("@ClientID", clientId));

        public DataTable ValidateToken(string tokenHash) =>
            SqlHelper.ExecuteDataTable("dbo.usp_ValidateAutoLoginToken", CommandType.StoredProcedure, new SqlParameter("@TokenHash", tokenHash));
    }
}