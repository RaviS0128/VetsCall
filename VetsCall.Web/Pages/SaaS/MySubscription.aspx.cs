using System;
using System.Data;
using VetsCall.BAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.SaaS
{
    public partial class MySubscription : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "TENANT.BILLING.VIEW";
        private readonly SaaSTenantService _saas = new SaaSTenantService();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) LoadSubscription();
        }

        private void LoadSubscription()
        {
            string reason;
            if (!_saas.ValidateTenantAccess(CurrentClinicId, out reason))
                litBanner.Text = "<div class='vc-alert-err'>" + Server.HtmlEncode(reason) + "</div>";

            DataTable dt = _saas.GetTenantByClinicId(CurrentClinicId);
            gvPlanDetails.DataSource = dt;
            gvPlanDetails.DataBind();

            if (dt.Rows.Count > 0)
            {
                DataRow r = dt.Rows[0];
                int tenantId = Convert.ToInt32(r["TenantID"]);
                int groupId = Convert.ToInt32(r["ClinicGroupID"]);
                string logo = Convert.ToString(r["LogoPath"]);
                if (!string.IsNullOrEmpty(logo))
                {
                    imgTenantLogo.ImageUrl = ResolveUrl(logo);
                    imgTenantLogo.Visible = true;
                }

                gvBranches.DataSource = _saas.GetTenantBranches(groupId);
                gvBranches.DataBind();

                gvUsers.DataSource = _saas.GetTenantUsers(groupId);
                gvUsers.DataBind();

                gvInvoices.DataSource = _saas.GetTenantInvoices(tenantId);
                gvInvoices.DataBind();
            }
        }

        protected void btnAddBranch_Click(object sender, EventArgs e)
        {
            DataTable dt = _saas.GetTenantByClinicId(CurrentClinicId);
            if (dt.Rows.Count == 0)
            {
                litBranchMsg.Text = "<div class='vc-alert-err'>No active tenant record found for this clinic.</div>";
                return;
            }
            int groupId = Convert.ToInt32(dt.Rows[0]["ClinicGroupID"]);
            int newClinicId;
            string err = _saas.AddBranchForTenant(groupId, CurrentUserId, txtBranchName.Text, txtBranchAddress.Text,
                txtBranchCity.Text, txtBranchState.Text, txtBranchStateCode.Text, txtBranchZip.Text,
                txtBranchPhone.Text, txtBranchEmail.Text, txtBranchGstin.Text, txtBranchDrugLic.Text, out newClinicId);

            if (!string.IsNullOrEmpty(err))
            {
                litBranchMsg.Text = "<div class='vc-alert-err'>" + Server.HtmlEncode(err) + "</div>";
                return;
            }
            litBranchMsg.Text = "<div class='vc-alert-ok'>New branch added! It is now available in your topbar Clinic Switcher.</div>";
            txtBranchName.Text = string.Empty;
            LoadSubscription();
        }
    }
}