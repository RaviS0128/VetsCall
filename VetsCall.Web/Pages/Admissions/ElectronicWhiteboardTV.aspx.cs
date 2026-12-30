using System;
using System.Data;
using VetsCall.DAL;

namespace VetsCall.Web.Pages.Admissions
{
    public partial class ElectronicWhiteboardTV : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            gvTv.DataSource = SqlHelper.ExecuteDataTable("SELECT a.AdmissionID, p.PatientName, cg.CageNumber, a.ClinicalCondition, a.ExpectedDischarge FROM dbo.Admissions a INNER JOIN dbo.Patients p ON p.PatientID=a.PatientID INNER JOIN dbo.Cages cg ON cg.CageID=a.CageID WHERE a.ActualDischargeAt IS NULL", CommandType.Text);
            gvTv.DataBind();
        }
    }
}