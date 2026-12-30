using System;
using System.Data;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Billing
{
    public partial class CartStaging : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "BILLING.CART.VIEW";
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                gvCart.DataSource = SqlHelper.ExecuteDataTable("SELECT PlanItemID, PlanID, ItemID, Quantity, LineTotal, ItemStatus FROM dbo.TreatmentPlanItems WHERE ItemStatus='CARTED'", CommandType.Text);
                gvCart.DataBind();
            }
        }
    }
}