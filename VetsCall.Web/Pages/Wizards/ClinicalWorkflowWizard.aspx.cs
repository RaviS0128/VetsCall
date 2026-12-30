using System;
using VetsCall.BAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Wizards
{
    public partial class ClinicalWorkflowWizard : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "WIZARD.USE";
        protected void wizVisit_Finish(object sender, System.Web.UI.WebControls.WizardNavigationEventArgs e)
        {
            long recId = Convert.ToInt64(Session["ActiveMedicalRecordID"] ?? 1);
            new EmrService().SaveSoap(recId, "S", txtComp.Text.Trim(), CurrentUserId, CurrentUserId);
            new EmrService().SaveSoap(recId, "O", txtExam.Text.Trim(), CurrentUserId, CurrentUserId);
            Response.Redirect("~/Pages/Billing/PlanBuilder.aspx");
        }
    }
}