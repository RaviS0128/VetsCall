using System;
using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Labs
{
    public partial class OperativeReport : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "LABS.OPERATIVE.EDIT";
        protected void btnSave_Click(object sender, EventArgs e)
        {
            SqlHelper.ExecuteNonQuery("INSERT INTO dbo.OperativeReports (MedicalRecordID, PatientID, PreOpDiagnosis, PostOpDiagnosis, SurgeonID, AssistantsText, ProcedureNotes) VALUES (@R,@P,@Pre,@Post,@S,@A,@N)",
                CommandType.Text, new SqlParameter("@R", Session["ActiveMedicalRecordID"] ?? 1), new SqlParameter("@P", Session["ActivePatientID"] ?? 1),
                new SqlParameter("@Pre", txtPre.Text), new SqlParameter("@Post", txtPost.Text), new SqlParameter("@S", CurrentUserId),
                new SqlParameter("@A", txtAsst.Text), new SqlParameter("@N", txtNotes.Text));
            litStatus.Text = "<div class='vc-alert-ok'>Operative report saved to EMR.</div>";
        }
    }
}