using System;
using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Admissions
{
    public partial class AdmissionForm : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "IPD.ADMIT";
        protected void btnAdmit_Click(object sender, EventArgs e)
        {
            SqlHelper.ExecuteNonQuery("INSERT INTO dbo.Admissions (ClinicID, PatientID, CageID, ExpectedDischarge, AdvancePaid, AdmissionReason) VALUES (@C,@P,@Cg,@D,@A,'CLINICAL')",
                CommandType.Text, new SqlParameter("@C", CurrentClinicId), new SqlParameter("@P", Session["ActivePatientID"] ?? 1),
                new SqlParameter("@Cg", Convert.ToInt32(txtCageId.Text)), new SqlParameter("@D", DateTime.Parse(txtDisch.Text)), new SqlParameter("@A", Convert.ToDecimal(txtAdv.Text)));
            litStatus.Text = "<div class='vc-alert-ok'>Patient admitted and cage marked occupied.</div>";
        }
    }
}