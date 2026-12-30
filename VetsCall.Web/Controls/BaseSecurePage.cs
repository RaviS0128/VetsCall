using System;
using System.Web.UI;
using VetsCall.BAL;

namespace VetsCall.Web.Controls
{
    public abstract class BaseSecurePage : Page
    {
        protected abstract string RequiredPermissionKey { get; }
        protected int CurrentUserId => Convert.ToInt32(Session["UserID"] ?? 0);
        protected int CurrentRoleId => Convert.ToInt32(Session["RoleID"] ?? 0);
        protected int CurrentClinicId => Convert.ToInt32(Session["ActiveClinicID"] ?? 0);
        protected int CurrentClinicGroupId => Convert.ToInt32(Session["ClinicGroupID"] ?? 0);
        protected int CurrentTenantId => Convert.ToInt32(Session["TenantID"] ?? 0);
        protected bool IsPlatformAdmin => Convert.ToBoolean(Session["IsPlatformAdmin"] ?? false);

        protected override void OnInit(EventArgs e)
        {
            base.OnInit(e);
            if (User.Identity.IsAuthenticated && Session != null)
                ViewStateUserKey = Session.SessionID;
        }

        protected override void OnLoad(EventArgs e)
        {
            if (CurrentUserId == 0)
            {
                string target = RequiredPermissionKey == "PLATFORM.SAAS.ADMIN"
                    ? "~/Pages/SaaS/AdminLogin.aspx"
                    : "~/Login.aspx";
                Response.Redirect(target, true);
                return;
            }
            if (!string.IsNullOrEmpty(RequiredPermissionKey) && !SecurityHelper.HasPermission(CurrentRoleId, RequiredPermissionKey, "VIEW"))
            { Response.Redirect("~/AccessDenied.aspx", true); return; }
            if (!IsPlatformAdmin && RequiredPermissionKey != "PLATFORM.SAAS.ADMIN" && RequiredPermissionKey != "TENANT.BILLING.VIEW")
            {
                string blockReason;
                if (!new SaaSTenantService().ValidateTenantAccess(CurrentClinicId, out blockReason))
                { Response.Redirect("~/Pages/SaaS/MySubscription.aspx", true); return; }
            }
            base.OnLoad(e);
        }
    }
}