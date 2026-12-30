using System;
using System.Data;
using System.Data.SqlClient;

namespace VetsCall.DAL
{
    public class SearchRepository
    {
        public DataTable Search(int? clinicId, string query)
        {
            return SqlHelper.ExecuteDataTable("dbo.usp_SearchClientsPatients_GoogleStyle", CommandType.StoredProcedure,
                new SqlParameter("@ClinicID", clinicId.HasValue ? (object)clinicId.Value : DBNull.Value),
                new SqlParameter("@Query", query ?? string.Empty));
        }
    }
}