using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;

namespace VetsCall.BAL
{
    public class ConsentPdfService
    {
        public void SaveSignedConsent(long recordId, int patientId, string title, string signaturePath) =>
            SqlHelper.ExecuteNonQuery(@"INSERT INTO dbo.ConsentForms (MedicalRecordID, PatientID, FormTitle, SignatureImagePath, SignedAt)
                VALUES (@R, @P, @T, @S, SYSUTCDATETIME())", CommandType.Text,
                new SqlParameter("@R", recordId), new SqlParameter("@P", patientId),
                new SqlParameter("@T", title), new SqlParameter("@S", signaturePath));
    }
}