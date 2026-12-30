using System;
using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;

namespace VetsCall.BAL
{
    public class RbacService
    {
        public DataTable GetAllowedMenus(int userId) =>
            SqlHelper.ExecuteDataTable("dbo.usp_GetUserAllowedMenus", CommandType.StoredProcedure, new SqlParameter("@UserID", userId));

        public bool HasPermission(int userId, string menuKey, string action = "VIEW")
        {
            DataTable dt = SqlHelper.ExecuteDataTable("dbo.usp_CheckUserPermission", CommandType.StoredProcedure,
                new SqlParameter("@UserID", userId), new SqlParameter("@MenuKey", menuKey), new SqlParameter("@Action", action));
            return dt.Rows.Count > 0 && dt.Rows[0]["IsAllowed"] != DBNull.Value && Convert.ToInt32(dt.Rows[0]["IsAllowed"]) == 1;
        }
    }
}