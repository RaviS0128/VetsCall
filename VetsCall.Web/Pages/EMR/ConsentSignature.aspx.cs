using System;
using VetsCall.BAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.EMR
{
    public partial class ConsentSignature : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "EMR.CONSENT.SIGN";
        protected void btnSaveSig_Click(object sender, EventArgs e)
        {
            string path = "/Uploads/Signatures/" + Guid.NewGuid().ToString("N") + ".png";
            new ConsentPdfService().SaveSignedConsent(Convert.ToInt64(Session["ActiveMedicalRecordID"] ?? 1), Convert.ToInt32(Session["ActivePatientID"] ?? 1), "Surgical Consent", path);
            litStatus.Text = "<div class='vc-alert-ok'>Digital consent saved to EMR.</div>";
        }
    }
}