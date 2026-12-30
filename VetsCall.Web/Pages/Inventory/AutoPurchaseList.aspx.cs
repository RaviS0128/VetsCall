using System;
using VetsCall.BAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Inventory
{
    public partial class AutoPurchaseList : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "INVENTORY.BUYLIST.VIEW";
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) { gvBuy.DataSource = new PurchaseOrderService().GetAutoBuyList(CurrentClinicId); gvBuy.DataBind(); }
        }
    }
}