using System;
using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Admissions
{
    public partial class Whiteboard : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "IPD.WHITEBOARD.VIEW";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                rptWhiteboard.DataSource = SqlHelper.ExecuteDataTable(@"
                    SELECT CONCAT(c.FirstName,' ',c.LastName) AS OwnerName, p.PatientName, cg.CageNumber,
                           p.CurrentWeightKg AS WeightKg, a.ClinicalCondition,
                           (SELECT COUNT(*) FROM dbo.InpatientFlowEntries f WHERE f.AdmissionID=a.AdmissionID AND f.FlowDate=CAST(GETDATE() AS DATE) AND f.CellStatus='DUE') AS PendingCount,
                           (SELECT COUNT(*) FROM dbo.InpatientFlowEntries f WHERE f.AdmissionID=a.AdmissionID AND f.FlowDate=CAST(GETDATE() AS DATE) AND f.CellStatus='DONE') AS DoneCount
                    FROM dbo.Admissions a
                    INNER JOIN dbo.Patients p ON p.PatientID = a.PatientID
                    INNER JOIN dbo.Clients c ON c.ClientID = p.ClientID
                    INNER JOIN dbo.Cages cg ON cg.CageID = a.CageID
                    WHERE a.ClinicID = @C AND a.ActualDischargeAt IS NULL;",
                    CommandType.Text, new SqlParameter("@C", CurrentClinicId));
                rptWhiteboard.DataBind();
            }
        }
    }
}