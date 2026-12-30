using System;
using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Labs
{
    public partial class AnesthesiaReport : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "LABS.ANESTHESIA.EDIT";
        protected void btnSave_Click(object sender, EventArgs e)
        {
            SqlHelper.ExecuteNonQuery("INSERT INTO dbo.AnesthesiaReports (MedicalRecordID, PatientID, ProtocolName, PreMedDrug, InductionDrug, MaintenanceGas, DoctorID) VALUES (@R,@P,@Pr,@PM,@I,@G,@D)",
                CommandType.Text, new SqlParameter("@R", Session["ActiveMedicalRecordID"] ?? 1), new SqlParameter("@P", Session["ActivePatientID"] ?? 1),
                new SqlParameter("@Pr", txtProto.Text), new SqlParameter("@PM", txtPreMed.Text), new SqlParameter("@I", txtInd.Text),
                new SqlParameter("@G", txtGas.Text), new SqlParameter("@D", CurrentUserId));
            litStatus.Text = "<div class='vc-alert-ok'>Anesthesia report saved.</div>";
        }
    }
}