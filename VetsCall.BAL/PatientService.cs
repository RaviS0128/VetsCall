using System.Data;
using System.Data.SqlClient;
using VetsCall.BAL.Models;
using VetsCall.DAL;

namespace VetsCall.BAL
{
    public class PatientService
    {
        public int SavePatient(PatientDto dto)
        {
            var outId = new SqlParameter("@OutPatientID", SqlDbType.Int) { Direction = ParameterDirection.Output };
            SqlHelper.ExecuteNonQuery("dbo.usp_UpsertPatient", CommandType.StoredProcedure,
                new SqlParameter("@PatientID", dto.PatientId == 0 ? (object)System.DBNull.Value : dto.PatientId),
                new SqlParameter("@ClientID", dto.ClientId),
                new SqlParameter("@HomeClinicID", dto.HomeClinicId),
                new SqlParameter("@PatientName", dto.PatientName),
                new SqlParameter("@SpeciesID", dto.SpeciesId),
                new SqlParameter("@BreedID", dto.BreedId ?? (object)System.DBNull.Value),
                new SqlParameter("@Gender", dto.Gender),
                new SqlParameter("@WeightKg", dto.WeightKg),
                outId);
            return (int)outId.Value;
        }
    }
}