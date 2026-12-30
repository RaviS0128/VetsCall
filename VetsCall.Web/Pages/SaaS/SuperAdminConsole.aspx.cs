using System;
using System.Data;
using System.Web.Security;
using VetsCall.BAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.SaaS
{
    public partial class SuperAdminConsole : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "PLATFORM.SAAS.ADMIN";
        private readonly SaaSTenantService _saas = new SaaSTenantService();

        protected void Page_Load(object sender, EventArgs e)
        {
            litAdminName.Text = Server.HtmlEncode(Convert.ToString(Session["FullName"] ?? "SaaS Admin"));
            if (!IsPostBack)
            {
                BindPlans();
                BindAll();
            }
        }

        private void BindPlans()
        {
            DataTable plans = _saas.GetPlans();
            ddlNewPlan.DataSource = plans;
            ddlNewPlan.DataTextField = "PlanName";
            ddlNewPlan.DataValueField = "PlanID";
            ddlNewPlan.DataBind();

            ddlPlan.DataSource = plans;
            ddlPlan.DataTextField = "PlanName";
            ddlPlan.DataValueField = "PlanID";
            ddlPlan.DataBind();
        }

        private void BindAll()
        {
            DataTable kpi = _saas.GetDashboardKpis();
            if (kpi.Rows.Count > 0)
            {
                DataRow r = kpi.Rows[0];
                litKpiTotal.Text = Convert.ToString(r["TotalTenants"]);
                litKpiActive.Text = Convert.ToString(r["ActivePaid"]);
                litKpiTrials.Text = Convert.ToString(r["ActiveTrials"]);
                litKpiExpiring.Text = Convert.ToString(r["ExpiringSoon"]);
                litKpiBlocked.Text = Convert.ToString(r["BlockedOrExpired"]);
            }

            DataTable tenants = _saas.GetAllTenants(ddlSourceFilter.SelectedValue);
            gvTenants.DataSource = tenants;
            gvTenants.DataBind();

            DataTable allForDropdown = _saas.GetAllTenants("");
            ddlTenant.DataSource = allForDropdown;
            ddlTenant.DataTextField = "ClinicGroupName";
            ddlTenant.DataValueField = "TenantID";
            ddlTenant.DataBind();
        }

        private static int? ParseOptionalInt(string raw)
        {
            int val;
            if (int.TryParse((raw ?? string.Empty).Trim(), out val) && val > 0) return val;
            return null;
        }

        protected void btnRegisterClinic_Click(object sender, EventArgs e)
        {
            int planId;
            if (!int.TryParse(ddlNewPlan.SelectedValue, out planId))
            {
                litStatus.Text = "<div class='vc-alert-err'>Select a SaaS plan.</div>";
                return;
            }

            int validityDays = 365;
            if (!int.TryParse(txtNewValidityDays.Text.Trim(), out validityDays) || validityDays < 1)
                validityDays = ddlNewStatus.SelectedValue == "TRIAL" ? 14 : 365;

            string logoErr;
            string logoPath = _saas.SaveUploadedLogo(fuNewLogo.HasFile ? fuNewLogo.PostedFile : null, Server, out logoErr);
            if (!string.IsNullOrEmpty(logoErr))
            {
                litStatus.Text = "<div class='vc-alert-err'>" + Server.HtmlEncode(logoErr) + "</div>";
                return;
            }

            var req = new TenantProvisionRequest
            {
                ClinicName = txtNewName.Text,
                AddressLine1 = txtNewAddress.Text,
                City = txtNewCity.Text,
                StateName = txtNewStateName.Text,
                StateCode = txtNewStateCode.Text,
                ZipCode = txtNewZip.Text,
                Website = txtNewWebsite.Text,
                LogoPath = logoPath,
                OwnerName = txtNewOwner.Text,
                OwnerEmail = txtNewEmail.Text,
                OwnerPhone = txtNewPhone.Text,
                CompanyGSTIN = txtNewGstin.Text,
                DrugLicenseNo = txtNewDrugLic.Text,
                PlanId = planId,
                BillingCycle = validityDays >= 360 ? "YEARLY" : "MONTHLY",
                RegistrationSource = "ADMIN",
                SubscriptionStatus = ddlNewStatus.SelectedValue,
                ValidityDays = validityDays,
                MaxUsersOverride = ParseOptionalInt(txtNewMaxUsers.Text),
                MaxClinicsOverride = ParseOptionalInt(txtNewMaxClinics.Text),
                CreatedByAdminUserId = CurrentUserId,
                AdminUsername = txtNewUser.Text,
                PlainPassword = txtNewPass.Text
            };

            TenantProvisionResult res = _saas.ProvisionNewTenant(req);
            if (!res.Success)
            {
                pnlCredCard.Visible = false;
                litStatus.Text = "<div class='vc-alert-err'>" + Server.HtmlEncode(res.Message) + "</div>";
                return;
            }

            litStatus.Text = "<div class='vc-alert-ok'>" + Server.HtmlEncode(res.Message) + "</div>";
            litCredClinic.Text = Server.HtmlEncode(txtNewName.Text.Trim());
            litCredCode.Text = Server.HtmlEncode(res.TenantCode);
            litCredUser.Text = Server.HtmlEncode(res.AdminUsername);
            litCredPass.Text = Server.HtmlEncode(res.GeneratedPassword);
            litCredExpiry.Text = res.ValidUntil.ToString("dd MMM yyyy") + " (" + validityDays + " days)";
            if (!string.IsNullOrEmpty(res.LogoPath))
            {
                imgCredLogo.ImageUrl = ResolveUrl(res.LogoPath);
                imgCredLogo.Visible = true;
            }
            else
            {
                imgCredLogo.Visible = false;
            }
            pnlCredCard.Visible = true;
            BindAll();
        }

        protected void btnRenew_Click(object sender, EventArgs e)
        {
            //if (ddlTenant.Items.Count == 0) return;
            //int tenantId = Convert.ToInt32(ddlTenant.SelectedValue);
            //int planId = Convert.ToInt32(ddlPlan.SelectedValue);
            //int days = Convert.ToInt32(ddlDays.SelectedValue);
            //_saas.RenewOrExtendTenant(tenantId, planId, days, txtPayRef.Text, ParseOptionalInt(txtEditMaxUsers.Text), ParseOptionalInt(txtEditMaxClinics.Text), CurrentUserId);
            //litStatus.Text = "<div class='vc-alert-ok'>Tenant subscription renewed, quotas updated &amp; 18% GST tax invoice issued.</div>";
            //BindAll();
        }

        protected void btnResetPwd_Click(object sender, EventArgs e)
        {
            if (ddlTenant.Items.Count == 0) return;
            int tenantId = Convert.ToInt32(ddlTenant.SelectedValue);
            string code, user, newPwd;
            if (!_saas.ResetTenantOwnerPassword(tenantId, out code, out user, out newPwd))
            {
                litStatus.Text = "<div class='vc-alert-err'>Owner account could not be found for this tenant.</div>";
                return;
            }
            litCredClinic.Text = Server.HtmlEncode(ddlTenant.SelectedItem.Text);
            litCredCode.Text = Server.HtmlEncode(code);
            litCredUser.Text = Server.HtmlEncode(user);
            litCredPass.Text = Server.HtmlEncode(newPwd);
            litCredExpiry.Text = "Password reset on " + DateTime.UtcNow.ToString("dd MMM yyyy HH:mm") + " UTC";
            imgCredLogo.Visible = false;
            pnlCredCard.Visible = true;
            litStatus.Text = "<div class='vc-alert-ok'>New temporary password generated for " + Server.HtmlEncode(user) + ".</div>";
        }

        protected void btnSuspend_Click(object sender, EventArgs e)
        {
            if (ddlTenant.Items.Count == 0) return;
            _saas.SetTenantStatus(Convert.ToInt32(ddlTenant.SelectedValue), "SUSPENDED");
            litStatus.Text = "<div class='vc-alert-err'>Clinic workspace suspended. Their users are blocked until reactivated.</div>";
            BindAll();
        }

        protected void btnActivate_Click(object sender, EventArgs e)
        {
            if (ddlTenant.Items.Count == 0) return;
            _saas.SetTenantStatus(Convert.ToInt32(ddlTenant.SelectedValue), "ACTIVE");
            litStatus.Text = "<div class='vc-alert-ok'>Clinic workspace reactivated.</div>";
            BindAll();
        }

        protected void ddlSourceFilter_Changed(object sender, EventArgs e)
        {
            BindAll();
        }

        protected void lnkSignOut_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();
            FormsAuthentication.SignOut();
            Response.Redirect("~/Pages/SaaS/AdminLogin.aspx", true);
        }
    }
}