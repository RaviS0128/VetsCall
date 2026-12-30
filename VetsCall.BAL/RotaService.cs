using System;
using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;

namespace VetsCall.BAL
{
    public class RotaService
    {
        public DataTable GetRotaByDate(int clinicId, DateTime date) =>
            SqlHelper.ExecuteDataTable(@"SELECT r.RotaID, u.FullName, r.ShiftName, r.StartTime, r.EndTime, r.IsLeave
                FROM dbo.StaffRota r INNER JOIN dbo.Users u ON u.UserID=r.UserID
                WHERE r.ClinicID=@C AND r.ShiftDate=@D", CommandType.Text,
                new SqlParameter("@C", clinicId), new SqlParameter("@D", date.Date));
    }
}