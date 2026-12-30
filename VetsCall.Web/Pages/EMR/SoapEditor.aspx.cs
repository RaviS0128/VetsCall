using System;
using VetsCall.BAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.EMR
{
    public partial class SoapEditor : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "EMR.EDIT";
        protected void btnSave_Click(object sender, EventArgs e)
        {
            long recId = Convert.ToInt64(Session["ActiveMedicalRecordID"] ?? 1);
            long id = new EmrService().SaveSoap(recId, ddlSection.SelectedValue, txtContent.Text.Trim(), CurrentUserId, CurrentUserId);
            litStatus.Text = $"<div class='vc-alert-ok'>SOAP entry #{id} saved to record #{recId}.</div>";
            txtContent.Text = "";
        }
    }
}