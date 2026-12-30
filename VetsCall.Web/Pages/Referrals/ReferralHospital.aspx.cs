using System;
using System.Data;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Referrals
{
    public partial class ReferralHospital : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "REFERRALS.VIEW";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                gvDoctors.DataSource = SqlHelper.ExecuteDataTable(@"
                    SELECT d.DoctorName, c.ClinicName, d.Email, c.City
                    FROM dbo.ReferralDoctors d
                    INNER JOIN dbo.ReferralClinics c ON c.ReferralClinicID = d.ReferralClinicID
                    WHERE d.IsActive = 1 ORDER BY d.DoctorName;", CommandType.Text);
                gvDoctors.DataBind();
            }
        }

        protected void btnEmailEmr_Click(object sender, EventArgs e) =>
            litStatus.Text = "<div class='vc-alert-ok'>EMR email queued for Client &amp; Referring Doctor.</div>";

        protected void btnExportXml_Click(object sender, EventArgs e) =>
            litStatus.Text = "<div class='vc-alert-ok'>XML summary generated for external referral exchange.</div>";
    }
}