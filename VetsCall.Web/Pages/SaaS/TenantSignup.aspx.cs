using System;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;
using VetsCall.BAL;

namespace VetsCall.Web.Pages.SaaS
{
    public partial class TenantSignup : Page
    {
        private readonly SaaSTenantService _saas = new SaaSTenantService();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                DataTable dt = _saas.GetPlans();
                foreach (DataRow r in dt.Rows)
                {
                    string label = r["PlanName"] + " (" + r["MaxUsers"] + " users, " + r["MaxClinics"] + " branch)";
                    ddlPlan.Items.Add(new ListItem(label, r["PlanID"].ToString()));
                }
            }
        }

        protected void btnSignup_Click(object sender, EventArgs e)
        {
            int planId;
            if (!int.TryParse(ddlPlan.SelectedValue, out planId))
            {
                litStatus.Text = "<div class='vc-alert-err'>Select a valid SaaS plan.</div>";
                return;
            }

            string logoErr;
            string logoPath = _saas.SaveUploadedLogo(fuLogo.HasFile ? fuLogo.PostedFile : null, Server, out logoErr);
            if (!string.IsNullOrEmpty(logoErr))
            {
                litStatus.Text = "<div class='vc-alert-err'>" + Server.HtmlEncode(logoErr) + "</div>";
                return;
            }

            var req = new TenantProvisionRequest
            {
                ClinicName = txtClinicName.Text,
                AddressLine1 = txtAddress.Text,
                City = txtCity.Text,
                StateName = txtStateName.Text,
                StateCode = txtStateCode.Text,
                ZipCode = txtZipCode.Text,
                LogoPath = logoPath,
                OwnerName = txtOwnerName.Text,
                OwnerEmail = txtOwnerEmail.Text,
                OwnerPhone = txtOwnerPhone.Text,
                CompanyGSTIN = txtGstin.Text,
                DrugLicenseNo = txtDrugLicense.Text,
                PlanId = planId,
                BillingCycle = "MONTHLY",
                RegistrationSource = "SELF_TRIAL",
                SubscriptionStatus = "TRIAL",
                ValidityDays = 14,
                AdminUsername = txtAdminUser.Text,
                PlainPassword = txtAdminPass.Text
            };

            TenantProvisionResult res = _saas.ProvisionNewTenant(req);
            if (!res.Success)
            {
                pnlCredentials.Visible = false;
                litStatus.Text = "<div class='vc-alert-err'>" + Server.HtmlEncode(res.Message) + "</div>";
                return;
            }

            litStatus.Text = "<div class='vc-alert-ok'>" + Server.HtmlEncode(res.Message) + "</div>";
            litIssuedCode.Text = Server.HtmlEncode(res.TenantCode);
            litIssuedUser.Text = Server.HtmlEncode(res.AdminUsername);
            litIssuedPass.Text = Server.HtmlEncode(res.GeneratedPassword);
            litIssuedExpiry.Text = res.ValidUntil.ToString("dd MMM yyyy") + " (14-Day Free Trial)";
            if (!string.IsNullOrEmpty(res.LogoPath))
            {
                imgIssuedLogo.ImageUrl = ResolveUrl(res.LogoPath);
                imgIssuedLogo.Visible = true;
            }
            else
            {
                imgIssuedLogo.Visible = false;
            }
            pnlCredentials.Visible = true;
        }
    }
}