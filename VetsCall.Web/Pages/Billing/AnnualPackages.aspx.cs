using System;
using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Billing
{
    public partial class AnnualPackages : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "MEMBERSHIP.PLANS.VIEW";
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) { gvPlans.DataSource = SqlHelper.ExecuteDataTable("SELECT PlanID, PlanName, ValidityDays, Price, DefaultDiscPct FROM dbo.MembershipPlans WHERE ClinicID=@C", CommandType.Text, new SqlParameter("@C", CurrentClinicId)); gvPlans.DataBind(); }
        }
    }
}