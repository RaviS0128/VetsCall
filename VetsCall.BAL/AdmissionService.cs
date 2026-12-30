using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;

namespace VetsCall.BAL
{
    public class AdmissionService
    {
        public DataTable GetCageMap(int clinicId) =>
            SqlHelper.ExecuteDataTable("dbo.usp_CheckCageAvailability120Days", CommandType.StoredProcedure, new SqlParameter("@ClinicID", clinicId));
    }
}