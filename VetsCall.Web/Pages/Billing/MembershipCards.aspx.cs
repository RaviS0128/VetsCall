using System;
using System.Data;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Billing
{
    public partial class MembershipCards : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "MEMBERSHIP.VIEW";
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) { gvCards.DataSource = SqlHelper.ExecuteDataTable("SELECT CardID, ClientID, CardNumber, CardTier, CurrentBalance, ExpiryDate FROM dbo.MembershipCards WHERE IsActive=1", CommandType.Text); gvCards.DataBind(); }
        }
    }
}