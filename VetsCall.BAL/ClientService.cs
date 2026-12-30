using System.Data;
using System.Data.SqlClient;
using VetsCall.BAL.Models;
using VetsCall.DAL;

namespace VetsCall.BAL
{
    public class ClientService
    {
        public int SaveClient(ClientDto dto)
        {
            var outId = new SqlParameter("@OutClientID", SqlDbType.Int) { Direction = ParameterDirection.Output };
            SqlHelper.ExecuteNonQuery("dbo.usp_UpsertClient", CommandType.StoredProcedure,
                new SqlParameter("@ClientID", dto.ClientId == 0 ? (object)System.DBNull.Value : dto.ClientId),
                new SqlParameter("@HomeClinicID", dto.HomeClinicId),
                new SqlParameter("@Title", dto.Title ?? "Mr"),
                new SqlParameter("@FirstName", dto.FirstName),
                new SqlParameter("@LastName", dto.LastName ?? (object)System.DBNull.Value),
                new SqlParameter("@PhonePrimary", dto.PhonePrimary),
                new SqlParameter("@Email", dto.Email ?? (object)System.DBNull.Value),
                new SqlParameter("@Gstin", dto.Gstin ?? (object)System.DBNull.Value),
                new SqlParameter("@City", dto.City ?? (object)System.DBNull.Value),
                outId);
            return (int)outId.Value;
        }
    }
}