using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;

namespace VetsCall.BAL
{
    public class ConfigService
    {
        public DataTable GetAll(int clinicId) =>
            SqlHelper.ExecuteDataTable("dbo.usp_GetClinicConfig", CommandType.StoredProcedure, new SqlParameter("@ClinicID", clinicId));

        public void Save(int clinicId, string key, string value, string group = "GENERAL") =>
            SqlHelper.ExecuteNonQuery("dbo.usp_SaveClinicParameter", CommandType.StoredProcedure,
                new SqlParameter("@ClinicID", clinicId), new SqlParameter("@ParamKey", key),
                new SqlParameter("@ParamValue", value), new SqlParameter("@ParamGroup", group));
    }
}